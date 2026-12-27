import Foundation

struct TerminalCommandResult: Equatable, Sendable {
    let exitCode: Int32
    let output: String
}

/// Executes shell commands off the main thread via `/bin/zsh -lc`,
/// capturing combined stdout/stderr with a timeout and safe output truncation.
enum TerminalCommandRunner {
    static let maxOutputChars = 4000

    static func run(_ command: String, timeoutSeconds: TimeInterval = 15) async -> TerminalCommandResult {
        await Task.detached(priority: .userInitiated) {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/bin/zsh")
            process.arguments = ["-lc", command]

            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = pipe

            let timeoutWork = DispatchWorkItem { [weak process] in
                if let process, process.isRunning {
                    process.terminate()
                }
            }
            DispatchQueue.global().asyncAfter(deadline: .now() + timeoutSeconds, execute: timeoutWork)

            do {
                try process.run()
            } catch {
                timeoutWork.cancel()
                return TerminalCommandResult(exitCode: -1, output: error.localizedDescription)
            }

            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            timeoutWork.cancel()

            var text = String(data: data, encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if text.count > maxOutputChars {
                text = String(text.prefix(maxOutputChars)) + "\n… (обрезано)"
            }
            return TerminalCommandResult(exitCode: process.terminationStatus, output: text)
        }.value
    }
}
