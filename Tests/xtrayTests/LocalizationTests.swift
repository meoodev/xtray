import XCTest
@testable import xtray

final class LocalizationTests: XCTestCase {
    func testEveryKeyHasNonEmptyRussianAndEnglishTranslation() {
        for key in L10nKey.allCases {
            let ru = LocaleRU.strings[key]
            let en = LocaleEN.strings[key]
            XCTAssertNotNil(ru, "Missing RU translation for \(key.rawValue)")
            XCTAssertNotNil(en, "Missing EN translation for \(key.rawValue)")
            XCTAssertFalse((ru ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "Empty RU value for \(key.rawValue)")
            XCTAssertFalse((en ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "Empty EN value for \(key.rawValue)")
        }
    }

    func testL10nReturnsExpectedLanguageStrings() {
        XCTAssertEqual(L10n.string(for: .tabClipboard, language: .ru), "Буфер")
        XCTAssertEqual(L10n.string(for: .tabClipboard, language: .en), "Clipboard")
        XCTAssertEqual(L10n.string(for: .settingsGeneral, language: .ru), "Общие")
        XCTAssertEqual(L10n.string(for: .settingsGeneral, language: .en), "General")
    }
}
