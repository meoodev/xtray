import XCTest
@testable import xtray

final class ClipboardAndServicesTests: XCTestCase {
    func testColorDetectionHexAndRGB() {
        let hex6 = ClipboardItem.detectColor(in: "#FF0000")
        XCTAssertNotNil(hex6)
        XCTAssertEqual(hex6?.red ?? -1, 1.0, accuracy: 0.01)
        XCTAssertEqual(hex6?.green ?? -1, 0.0, accuracy: 0.01)
        XCTAssertEqual(hex6?.blue ?? -1, 0.0, accuracy: 0.01)

        let hex3 = ClipboardItem.detectColor(in: "#0f0")
        XCTAssertNotNil(hex3)
        XCTAssertEqual(hex3?.green ?? -1, 1.0, accuracy: 0.01)

        let rgb = ClipboardItem.detectColor(in: "rgb(0, 128, 255)")
        XCTAssertNotNil(rgb)
        XCTAssertEqual(rgb?.blue ?? -1, 1.0, accuracy: 0.01)

        let rgba = ClipboardItem.detectColor(in: "rgba(255, 255, 255, 0.5)")
        XCTAssertNotNil(rgba)
        XCTAssertEqual(rgba?.alpha ?? -1, 0.5, accuracy: 0.01)

        XCTAssertNil(ClipboardItem.detectColor(in: "hello world"))
        XCTAssertNil(ClipboardItem.detectColor(in: "#12345"))
    }

    func testClipboardSearchMatches() {
        let textItem = ClipboardItem(text: "Hello Swift", kind: .text)
        XCTAssertTrue(textItem.matches(query: "swift"))
        XCTAssertFalse(textItem.matches(query: "kotlin"))

        let imageItem = ClipboardItem(text: "Изображение 100×100", kind: .image(Data([1, 2, 3])))
        XCTAssertTrue(imageItem.matches(query: "png"))

        let colorItem = ClipboardItem(text: "#abcdef", kind: .color(RGBAColor(red: 0.6, green: 0.8, blue: 0.9)))
        XCTAssertTrue(colorItem.matches(query: "цвет"))
    }

    @MainActor
    func testQuickConverterCalculations() {
        let converter = QuickConverterService()

        converter.category = .length
        converter.fromUnit = "m"
        converter.inputText = "2"
        let cm = converter.results.first(where: { $0.unit == "cm" })?.valueString
        XCTAssertEqual(cm, "200")

        converter.category = .temperature
        converter.fromUnit = "C"
        converter.inputText = "100"
        let f = converter.results.first(where: { $0.unit == "F" })?.valueString
        XCTAssertEqual(f, "212")

        converter.category = .css
        converter.fromUnit = "px"
        converter.inputText = "32"
        let rem = converter.results.first(where: { $0.unit == "rem" })?.valueString
        XCTAssertEqual(rem, "2")

        converter.category = .data
        converter.fromUnit = "GB"
        converter.inputText = "1"
        let mb = converter.results.first(where: { $0.unit == "MB" })?.valueString
        XCTAssertEqual(mb, "1024")
    }

    @MainActor
    func testFocusTimerPresetsAndReset() {
        let timer = FocusTimerService()
        timer.selectPreset(minutes: 15)
        XCTAssertEqual(timer.totalSeconds, 900)
        XCTAssertEqual(timer.remainingSeconds, 900)
        XCTAssertEqual(timer.formattedRemaining, "15:00")
        XCTAssertFalse(timer.isRunning)

        timer.start()
        XCTAssertTrue(timer.isRunning)

        timer.pause()
        XCTAssertFalse(timer.isRunning)

        timer.reset()
        XCTAssertEqual(timer.remainingSeconds, 900)
        XCTAssertEqual(timer.progress, 0, accuracy: 0.0001)
    }
}
