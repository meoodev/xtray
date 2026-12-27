import AppKit
import SwiftUI

struct BunnyTabView: View {
    @ObservedObject var bunnyService: BunnyChatService
    @ObservedObject var settings: AppSettings
    let onOpenSettings: () -> Void

    private var quickPrompts: [String] {
        [
            settings.tr(.bunnyPromptDownloads),
            settings.tr(.bunnyPromptDiskSpace),
            settings.tr(.bunnyPromptDesktop)
        ]
    }

    var body: some View {
        VStack(spacing: 0) {
            if !bunnyService.isConfigured && bunnyService.messages.isEmpty {
                unconfiguredState
            } else {
                messagesArea
                inputBar
                    .padding(.horizontal, 12)
                    .padding(.top, 4)
                    .padding(.bottom, 8)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var unconfiguredState: some View {
        VStack(spacing: 10) {
            Image(systemName: "hare")
                .font(.system(size: 24, weight: .light))
                .foregroundStyle(settings.accentColor)

            Text("Bunny")
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundStyle(settings.primaryTextColor)

            Button {
                onOpenSettings()
            } label: {
                Text(settings.tr(.connectAPI))
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(settings.isLightTheme ? Color.white : Color.black.opacity(0.9))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(settings.accentColor, in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var messagesArea: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 7) {
                    if bunnyService.messages.isEmpty {
                        emptyChatSuggestions
                    } else {
                        ForEach(bunnyService.messages) { message in
                            messageRow(message)
                                .id(message.id)
                        }
                    }

                    if bunnyService.isSending {
                        HStack {
                            HStack(spacing: 5) {
                                ProgressView()
                                    .controlSize(.mini)
                                Text(settings.tr(.thinking))
                                    .font(.system(size: 10.5))
                                    .foregroundStyle(settings.mutedTextColor)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(settings.cardBackground, in: Capsule())
                            Spacer()
                        }
                        .id("typing-indicator")
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 8)
                .padding(.bottom, 6)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .onChange(of: bunnyService.messages.count) { _, _ in
                if let lastID = bunnyService.messages.last?.id {
                    withAnimation(UITheme.fadeAnimation) {
                        proxy.scrollTo(lastID, anchor: .bottom)
                    }
                }
            }
            .onChange(of: bunnyService.isSending) { _, sending in
                if sending {
                    withAnimation(UITheme.fadeAnimation) {
                        proxy.scrollTo("typing-indicator", anchor: .bottom)
                    }
                }
            }
        }
    }

    private var emptyChatSuggestions: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "hare")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(settings.accentColor)
                Text(settings.bunnyModel)
                    .font(.system(size: 10.5, design: .monospaced))
                    .foregroundStyle(settings.mutedTextColor)
                    .lineLimit(1)
            }
            .padding(.top, 18)

            VStack(spacing: 5) {
                ForEach(quickPrompts, id: \.self) { prompt in
                    Button {
                        bunnyService.send(prompt)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 9.5))
                                .foregroundStyle(settings.accentColor.opacity(0.85))
                            Text(prompt)
                                .font(.system(size: 11))
                                .foregroundStyle(settings.secondaryTextColor)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 9))
                                .foregroundStyle(settings.mutedTextColor)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(settings.cardBackground, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func messageRow(_ message: BunnyMessage) -> some View {
        VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 5) {
            if !message.text.isEmpty {
                HStack(alignment: .top, spacing: 4) {
                    if message.role == .user { Spacer(minLength: 42) }

                    Text(message.text)
                        .font(.system(size: 11.5))
                        .foregroundStyle(
                            message.role == .error
                                ? Color.orange.opacity(0.92)
                                : settings.primaryTextColor
                        )
                        .textSelection(.enabled)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6.5)
                        .background(
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .fill(
                                    message.role == .user
                                        ? settings.accentColor.opacity(0.22)
                                        : (message.role == .error ? Color.orange.opacity(0.10) : settings.cardBackground)
                                )
                        )

                    if message.role == .assistant {
                        Button {
                            let pb = NSPasteboard.general
                            pb.clearContents()
                            pb.setString(message.text, forType: .string)
                        } label: {
                            Image(systemName: "doc.on.doc")
                                .font(.system(size: 9))
                                .foregroundStyle(settings.mutedTextColor)
                                .frame(width: HitTargetMetrics.minimumInteractiveSize, height: HitTargetMetrics.minimumInteractiveSize)
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .help(settings.tr(.copy))
                    }

                    if message.role != .user { Spacer(minLength: 18) }
                }
            }

            if let command = message.pendingCommand, let status = message.commandStatus {
                commandCard(messageID: message.id, command: command, status: status)
            }
        }
    }

    private func commandCard(messageID: UUID, command: String, status: BunnyMessage.CommandStatus) -> some View {
        let isExpanded = bunnyService.expandedCommandIDs.contains(messageID)
        let color = statusColor(status)

        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                Button {
                    withAnimation(UITheme.controlAnimation) {
                        bunnyService.toggleCommandExpanded(messageID)
                    }
                } label: {
                    HStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(color)
                            .frame(width: 2.5, height: 14)

                        Image(systemName: "terminal")
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundStyle(color)

                        Text(settings.tr(.commandLabel))
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(settings.primaryTextColor)

                        statusBadge(status)

                        Spacer(minLength: 4)

                        Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                            .font(.system(size: 8.5, weight: .semibold))
                            .foregroundStyle(settings.mutedTextColor)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if status == .pending {
                    Button {
                        bunnyService.approveCommand(for: messageID)
                    } label: {
                        Image(systemName: "play.fill")
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundStyle(settings.isLightTheme ? Color.white : Color.black.opacity(0.9))
                            .frame(width: HitTargetMetrics.minimumInteractiveSize, height: HitTargetMetrics.minimumInteractiveSize)
                            .background(settings.accentColor, in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help(settings.tr(.runCommand))

                    Button {
                        bunnyService.declineCommand(for: messageID)
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(settings.secondaryTextColor)
                            .frame(width: HitTargetMetrics.minimumInteractiveSize, height: HitTargetMetrics.minimumInteractiveSize)
                            .background(settings.controlFillColor, in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help(settings.tr(.declineCommand))
                }
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 6)

            if isExpanded {
                VStack(alignment: .leading, spacing: 5) {
                    Text(command)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(settings.primaryTextColor)
                        .textSelection(.enabled)
                        .padding(6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            Color.black.opacity(settings.isLightTheme ? 0.06 : 0.32),
                            in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                        )

                    if case .completed(_, let output) = status, !output.isEmpty {
                        ScrollView {
                            Text(output)
                                .font(.system(size: 9.5, design: .monospaced))
                                .foregroundStyle(settings.secondaryTextColor)
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .scrollIndicators(.hidden)
                        .scrollBounceBehavior(.basedOnSize)
                        .frame(maxHeight: 60)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 4)
                        .background(
                            Color.black.opacity(settings.isLightTheme ? 0.04 : 0.22),
                            in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                        )
                    }
                }
                .padding(.horizontal, 9)
                .padding(.bottom, 8)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(settings.cardBackground, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(settings.subtleBorderColor, lineWidth: 0.6)
        )
    }

    @ViewBuilder
    private func statusBadge(_ status: BunnyMessage.CommandStatus) -> some View {
        switch status {
        case .pending:
            EmptyView()
        case .running:
            ProgressView().controlSize(.mini)
        case .declined:
            Text(settings.tr(.declined))
                .font(.system(size: 9))
                .foregroundStyle(settings.mutedTextColor)
        case .completed(let code, _):
            Text(code == 0 ? "OK" : "\(settings.tr(.exitCodePrefix)) \(code)")
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .foregroundStyle(code == 0 ? Color.green.opacity(0.85) : Color.orange.opacity(0.9))
        }
    }

    private func statusColor(_ status: BunnyMessage.CommandStatus) -> Color {
        switch status {
        case .pending, .running: return settings.accentColor
        case .completed(let code, _): return code == 0 ? Color.green.opacity(0.85) : Color.orange.opacity(0.9)
        case .declined: return settings.mutedTextColor
        }
    }

    private var inputBar: some View {
        HStack(spacing: 6) {
            if settings.bunnyTerminalEnabled {
                Image(systemName: "terminal")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(settings.accentColor.opacity(0.8))
                    .padding(.leading, 4)
                    .help(settings.tr(.terminalActive))
            }

            TextField(settings.tr(.askPlaceholder), text: $bunnyService.draft)
                .textFieldStyle(.plain)
                .font(.system(size: 11.5))
                .foregroundStyle(settings.primaryTextColor)
                .onSubmit {
                    bunnyService.sendCurrentDraft()
                }

            Button {
                bunnyService.sendCurrentDraft()
            } label: {
                Image(systemName: "arrow.up")
                    .font(.system(size: 10.5, weight: .bold))
                    .foregroundStyle(settings.isLightTheme ? Color.white : Color.black.opacity(0.9))
                    .frame(width: HitTargetMetrics.minimumInteractiveSize, height: HitTargetMetrics.minimumInteractiveSize)
                    .background(
                        Circle()
                            .fill(canSend ? settings.accentColor : settings.controlFillColor)
                    )
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .disabled(!canSend)
        }
        .padding(.leading, 9)
        .padding(.trailing, 5)
        .padding(.vertical, 5)
        .background(settings.cardBackground, in: Capsule())
        .overlay(
            Capsule()
                .strokeBorder(settings.subtleBorderColor, lineWidth: 0.6)
        )
    }

    private var canSend: Bool {
        !bunnyService.isSending && !bunnyService.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
