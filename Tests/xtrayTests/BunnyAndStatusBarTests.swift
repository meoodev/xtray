import XCTest
@testable import xtray

final class BunnyAndStatusBarTests: XCTestCase {
    @MainActor
    func testStatusBarTimerHidesOnNotchedDisplay() {
        XCTAssertFalse(StatusBarController.shouldShowTimerInMenuBar(isRunning: true, hasNotch: true))
        XCTAssertFalse(StatusBarController.shouldShowTimerInMenuBar(isRunning: false, hasNotch: true))
        XCTAssertFalse(StatusBarController.shouldShowTimerInMenuBar(isRunning: false, hasNotch: false))
        XCTAssertTrue(StatusBarController.shouldShowTimerInMenuBar(isRunning: true, hasNotch: false))
    }

    func testBunnyEndpointURLNormalization() {
        XCTAssertEqual(
            BunnyChatService.buildEndpointURL(baseURL: "https://api.openai.com")?.absoluteString,
            "https://api.openai.com/v1/chat/completions"
        )
        XCTAssertEqual(
            BunnyChatService.buildEndpointURL(baseURL: "https://api.openai.com/v1/")?.absoluteString,
            "https://api.openai.com/v1/chat/completions"
        )
        XCTAssertEqual(
            BunnyChatService.buildEndpointURL(baseURL: "http://localhost:11434/v1/chat/completions")?.absoluteString,
            "http://localhost:11434/v1/chat/completions"
        )
        XCTAssertNil(BunnyChatService.buildEndpointURL(baseURL: "   "))
    }

    func testBunnyExtractsTerminalTagCommand() {
        let reply = "Сейчас проверю файлы.\n<terminal>ls -la ~/Downloads</terminal>"
        let parsed = BunnyChatService.extractTagCommand(from: reply)
        XCTAssertNotNil(parsed)
        XCTAssertEqual(parsed?.command, "ls -la ~/Downloads")
        XCTAssertEqual(parsed?.cleanText, "Сейчас проверю файлы.")

        XCTAssertNil(BunnyChatService.extractTagCommand(from: "Просто обычный ответ без команд."))
        XCTAssertNil(BunnyChatService.extractTagCommand(from: "<terminal>   </terminal>"))
    }

    func testTerminalCommandRunnerExecutesAndCapturesExitCode() async {
        let ok = await TerminalCommandRunner.run("echo bunny_terminal_ok")
        XCTAssertEqual(ok.exitCode, 0)
        XCTAssertEqual(ok.output, "bunny_terminal_ok")

        let fail = await TerminalCommandRunner.run("exit 7")
        XCTAssertEqual(fail.exitCode, 7)
    }

    func testStripThinkingBlocksRemovesInternalReasoning() {
        let raw = "<think>Проверю сначала что в папке…</think>\nГотово, вот список файлов."
        XCTAssertEqual(BunnyChatService.stripThinkingBlocks(from: raw), "Готово, вот список файлов.")

        let multi = "<think>раз</think>Привет!<think>два</think> Как дела?"
        XCTAssertEqual(BunnyChatService.stripThinkingBlocks(from: multi), "Привет! Как дела?")
    }

    @MainActor
    func testClearHistoryCancelsSendingState() {
        let settings = AppSettings(store: UserDefaultsSettingsStore())
        let service = BunnyChatService(settings: settings)
        service.send("Привет")
        XCTAssertFalse(service.messages.isEmpty)

        service.clearHistory()
        XCTAssertTrue(service.messages.isEmpty)
        XCTAssertFalse(service.isSending)
    }

    func testBunnyConfigRoundTripAndPartialImport() throws {
        let original = BunnyConfig(
            baseURL: "http://localhost:1234/v1",
            model: "google/gemma-4-e4b",
            systemPrompt: "Короткий промпт",
            terminalEnabled: true,
            autoRunCommands: false,
            thinkingEnabled: false,
            apiKey: nil
        )
        let data = try original.encodedJSON()
        let decoded = try BunnyConfig.decode(from: data)
        XCTAssertEqual(decoded, original)

        let partialJSON = Data(#"{"model":"custom-model","thinkingEnabled":true}"#.utf8)
        let partial = try BunnyConfig.decode(from: partialJSON)
        XCTAssertEqual(partial.model, "custom-model")
        XCTAssertEqual(partial.thinkingEnabled, true)
        XCTAssertNil(partial.baseURL)
    }
}
