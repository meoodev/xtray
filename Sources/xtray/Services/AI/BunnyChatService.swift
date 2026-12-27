import Foundation

@MainActor
final class BunnyChatService: ObservableObject {
    @Published private(set) var messages: [BunnyMessage] = []
    @Published private(set) var isSending: Bool = false
    @Published var expandedCommandIDs: Set<UUID> = []
    @Published var draft: String = ""

    private let settings: AppSettings
    private var activeRequestTask: Task<Void, Never>?
    private var activeCommandTask: Task<Void, Never>?
    private var sessionID = UUID()

    private static let terminalInstruction = """
    You have access to the macOS terminal (zsh). When you need to perform an action on files, folders, or the system, \
    propose ONE compact ready-to-run command (you can chain with &&) strictly inside <terminal>command</terminal> \
    and describe what it does in 1 short sentence. Do not split into many separate commands and do not fabricate output.
    """

    private static let noThinkingInstruction = "Respond directly with the final answer, without thinking aloud and without <think> tags."

    init(settings: AppSettings) {
        self.settings = settings
    }

    var isConfigured: Bool {
        let url = settings.bunnyBaseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !url.isEmpty, Self.buildEndpointURL(baseURL: url) != nil else { return false }
        let isLocal = url.contains("localhost") || url.contains("127.0.0.1")
        return isLocal || !settings.bunnyAPIKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func sendCurrentDraft() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isSending else { return }
        draft = ""
        send(text)
    }

    func send(_ userText: String) {
        let trimmed = userText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isSending else { return }

        messages.append(BunnyMessage(role: .user, text: trimmed))
        requestAssistantReply()
    }

    func approveCommand(for messageID: UUID) {
        guard let index = messages.firstIndex(where: { $0.id == messageID }),
              let command = messages[index].pendingCommand,
              messages[index].commandStatus == .pending else {
            return
        }

        let currentSession = sessionID
        messages[index].commandStatus = .running

        activeCommandTask?.cancel()
        activeCommandTask = Task { [weak self] in
            let result = await TerminalCommandRunner.run(command)
            guard !Task.isCancelled else { return }
            await MainActor.run { [weak self] in
                guard let self, self.sessionID == currentSession else { return }
                self.activeCommandTask = nil
                if let idx = self.messages.firstIndex(where: { $0.id == messageID }) {
                    self.messages[idx].commandStatus = .completed(
                        exitCode: result.exitCode,
                        output: result.output
                    )
                }

                let summaryOutput = result.output.isEmpty ? settings.tr(.bunnyEmptyOutput) : result.output
                let feedback = "Command result `\(command)` (exit code \(result.exitCode)):\n\(summaryOutput)"
                self.requestAssistantReply(extraUserContext: feedback)
            }
        }
    }

    func declineCommand(for messageID: UUID) {
        guard let index = messages.firstIndex(where: { $0.id == messageID }),
              messages[index].commandStatus == .pending else {
            return
        }
        messages[index].commandStatus = .declined
    }

    /// Cancels all in-flight generation/command tasks immediately and resets the chat session.
    func clearHistory() {
        sessionID = UUID()
        activeRequestTask?.cancel()
        activeRequestTask = nil
        activeCommandTask?.cancel()
        activeCommandTask = nil
        isSending = false
        expandedCommandIDs.removeAll()
        messages.removeAll()
    }

    func toggleCommandExpanded(_ messageID: UUID) {
        if expandedCommandIDs.contains(messageID) {
            expandedCommandIDs.remove(messageID)
        } else {
            expandedCommandIDs.insert(messageID)
        }
    }

    private func requestAssistantReply(extraUserContext: String? = nil) {
        guard let endpoint = Self.buildEndpointURL(baseURL: settings.bunnyBaseURL) else {
            messages.append(BunnyMessage(role: .error, text: settings.tr(.bunnyErrorInvalidURL)))
            return
        }

        let currentSession = sessionID
        let apiKey = settings.bunnyAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
        let model = settings.bunnyModel.trimmingCharacters(in: .whitespacesAndNewlines)
        let basePrompt = settings.bunnySystemPrompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let terminalEnabled = settings.bunnyTerminalEnabled
        let thinkingEnabled = settings.bunnyThinkingEnabled

        var systemParts: [String] = []
        if !basePrompt.isEmpty { systemParts.append(basePrompt) }
        if terminalEnabled { systemParts.append(Self.terminalInstruction) }
        if !thinkingEnabled { systemParts.append(Self.noThinkingInstruction) }

        var payloadMessages: [[String: String]] = []
        if !systemParts.isEmpty {
            payloadMessages.append(["role": "system", "content": systemParts.joined(separator: "\n\n")])
        }

        let recentHistory = messages.filter { $0.role != .error }.suffix(16)
        for msg in recentHistory {
            if !msg.text.isEmpty {
                payloadMessages.append(["role": msg.role.rawValue, "content": msg.text])
            }
        }
        if let extraUserContext {
            payloadMessages.append(["role": "user", "content": extraUserContext])
        }

        var body: [String: Any] = [
            "model": model.isEmpty ? "gpt-4o-mini" : model,
            "messages": payloadMessages
        ]
        if !thinkingEnabled {
            // Instruct LM Studio / vLLM / OpenAI-compatible reasoning models to skip thinking.
            body["chat_template_kwargs"] = ["enable_thinking": false]
        }

        guard let bodyData = try? JSONSerialization.data(withJSONObject: body) else {
            messages.append(BunnyMessage(role: .error, text: settings.tr(.bunnyErrorRequestBuild)))
            return
        }

        var request = URLRequest(url: endpoint, timeoutInterval: 60)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if !apiKey.isEmpty {
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        }
        request.httpBody = bodyData

        isSending = true
        let capturedRequest = request
        let httpErrorPrefix = settings.tr(.bunnyErrorHTTPPrefix)

        activeRequestTask?.cancel()
        activeRequestTask = Task.detached(priority: .userInitiated) { [weak self] in
            do {
                let (data, response) = try await URLSession.shared.data(for: capturedRequest)
                guard !Task.isCancelled else { return }

                let status = (response as? HTTPURLResponse)?.statusCode ?? 0
                guard (200..<300).contains(status) else {
                    let message = Self.extractErrorMessage(from: data) ?? "\(httpErrorPrefix) \(status)"
                    await MainActor.run { [weak self] in
                        guard let self, self.sessionID == currentSession else { return }
                        self.activeRequestTask = nil
                        self.isSending = false
                        self.messages.append(BunnyMessage(role: .error, text: message))
                    }
                    return
                }

                guard let rawReply = Self.extractReply(from: data) else {
                    await MainActor.run { [weak self] in
                        guard let self, self.sessionID == currentSession else { return }
                        self.activeRequestTask = nil
                        self.isSending = false
                        self.messages.append(BunnyMessage(role: .error, text: self.settings.tr(.bunnyErrorEmptyResponse)))
                    }
                    return
                }

                let processedReply = thinkingEnabled
                    ? rawReply
                    : Self.stripThinkingBlocks(from: rawReply)

                await MainActor.run { [weak self] in
                    guard let self, self.sessionID == currentSession else { return }
                    self.activeRequestTask = nil
                    self.isSending = false

                    if self.settings.bunnyTerminalEnabled,
                       let extracted = Self.extractTagCommand(from: processedReply) {
                        let msg = BunnyMessage(
                            role: .assistant,
                            text: extracted.cleanText,
                            pendingCommand: extracted.command,
                            commandStatus: .pending
                        )
                        self.messages.append(msg)
                        if self.settings.bunnyAutoRunCommands {
                            self.approveCommand(for: msg.id)
                        }
                    } else if !processedReply.isEmpty {
                        self.messages.append(BunnyMessage(role: .assistant, text: processedReply))
                    }
                }
            } catch is CancellationError {
                return
            } catch {
                let nsError = error as NSError
                if nsError.code == NSURLErrorCancelled { return }
                let text = error.localizedDescription
                await MainActor.run { [weak self] in
                    guard let self, self.sessionID == currentSession else { return }
                    self.activeRequestTask = nil
                    self.isSending = false
                    self.messages.append(BunnyMessage(role: .error, text: text))
                }
            }
        }
    }

    /// Strips `<think>...</think>` blocks emitted by reasoning models when thinking mode is off.
    nonisolated static func stripThinkingBlocks(from text: String) -> String {
        var result = text
        while let start = result.range(of: "<think>"),
              let end = result.range(of: "</think>", range: start.upperBound..<result.endIndex) {
            result.removeSubrange(start.lowerBound..<end.upperBound)
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Extracts `<terminal>...</terminal>` command proposals from Bunny's reply.
    nonisolated static func extractTagCommand(from text: String) -> (cleanText: String, command: String)? {
        let openTag = "<terminal>"
        let closeTag = "</terminal>"
        guard let startRange = text.range(of: openTag),
              let endRange = text.range(of: closeTag, range: startRange.upperBound..<text.endIndex) else {
            return nil
        }

        let command = String(text[startRange.upperBound..<endRange.lowerBound])
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !command.isEmpty else { return nil }

        var clean = text
        clean.removeSubrange(startRange.lowerBound..<endRange.upperBound)
        clean = clean.trimmingCharacters(in: .whitespacesAndNewlines)
        return (clean, command)
    }

    /// Normalizes any OpenAI-compatible base URL into `.../chat/completions`.
    nonisolated static func buildEndpointURL(baseURL: String) -> URL? {
        var trimmed = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        while trimmed.hasSuffix("/") {
            trimmed.removeLast()
        }
        guard !trimmed.isEmpty else { return nil }

        if trimmed.hasSuffix("/chat/completions") {
            return URL(string: trimmed)
        }
        if trimmed.hasSuffix("/v1") {
            return URL(string: "\(trimmed)/chat/completions")
        }
        return URL(string: "\(trimmed)/v1/chat/completions")
    }

    nonisolated private static func extractReply(from data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let first = choices.first,
              let message = first["message"] as? [String: Any],
              let content = message["content"] as? String else {
            return nil
        }
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    nonisolated private static func extractErrorMessage(from data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        if let err = json["error"] as? [String: Any], let msg = err["message"] as? String {
            return msg
        }
        if let msg = json["message"] as? String {
            return msg
        }
        return nil
    }
}
