import Foundation

/// Portable JSON configuration for Bunny.
/// API key is optional on import and omitted from exports by default so configs are safe to share.
struct BunnyConfig: Codable, Equatable, Sendable {
    var baseURL: String?
    var model: String?
    var systemPrompt: String?
    var terminalEnabled: Bool?
    var autoRunCommands: Bool?
    var thinkingEnabled: Bool?
    var apiKey: String?

    init(
        baseURL: String? = nil,
        model: String? = nil,
        systemPrompt: String? = nil,
        terminalEnabled: Bool? = nil,
        autoRunCommands: Bool? = nil,
        thinkingEnabled: Bool? = nil,
        apiKey: String? = nil
    ) {
        self.baseURL = baseURL
        self.model = model
        self.systemPrompt = systemPrompt
        self.terminalEnabled = terminalEnabled
        self.autoRunCommands = autoRunCommands
        self.thinkingEnabled = thinkingEnabled
        self.apiKey = apiKey
    }

    func encodedJSON() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(self)
    }

    static func decode(from data: Data) throws -> BunnyConfig {
        try JSONDecoder().decode(BunnyConfig.self, from: data)
    }
}
