import Foundation

struct BunnyMessage: Identifiable, Equatable, Sendable {
    enum Role: String, Sendable {
        case user
        case assistant
        case error
    }

    enum CommandStatus: Equatable, Sendable {
        case pending
        case running
        case completed(exitCode: Int32, output: String)
        case declined
    }

    let id: UUID
    let role: Role
    var text: String
    let timestamp: Date
    var pendingCommand: String?
    var commandStatus: CommandStatus?

    init(
        id: UUID = UUID(),
        role: Role,
        text: String,
        timestamp: Date = .now,
        pendingCommand: String? = nil,
        commandStatus: CommandStatus? = nil
    ) {
        self.id = id
        self.role = role
        self.text = text
        self.timestamp = timestamp
        self.pendingCommand = pendingCommand
        self.commandStatus = commandStatus
    }
}
