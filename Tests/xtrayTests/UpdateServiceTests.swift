import XCTest
@testable import xtray

final class UpdateServiceTests: XCTestCase {
    func testVersionComparison() {
        XCTAssertTrue(UpdateService.isVersionNewer("1.0.1", than: "1.0.0"))
        XCTAssertTrue(UpdateService.isVersionNewer("v1.1.0", than: "1.0.9"))
        XCTAssertTrue(UpdateService.isVersionNewer("2.0", than: "1.9.9"))
        XCTAssertFalse(UpdateService.isVersionNewer("1.0.0", than: "1.0.0"))
        XCTAssertFalse(UpdateService.isVersionNewer("v1.0.0", than: "1.0.0"))
        XCTAssertFalse(UpdateService.isVersionNewer("0.9.9", than: "1.0.0"))
        XCTAssertFalse(UpdateService.isVersionNewer("1.0.0-beta", than: "1.0.0"))
    }

    func testParseReleasePrefersDMGOverZIP() throws {
        let json = """
        {
          "tag_name": "v1.2.0",
          "html_url": "https://github.com/meoodev/xtray/releases/tag/v1.2.0",
          "body": "Bug fixes",
          "assets": [
            {
              "name": "xtray-v1.2.0-macOS.zip",
              "browser_download_url": "https://github.com/meoodev/xtray/releases/download/v1.2.0/xtray-v1.2.0-macOS.zip"
            },
            {
              "name": "xtray-v1.2.0-macOS.dmg",
              "browser_download_url": "https://github.com/meoodev/xtray/releases/download/v1.2.0/xtray-v1.2.0-macOS.dmg"
            }
          ]
        }
        """.data(using: .utf8)!

        let info = try XCTUnwrap(UpdateService.parseRelease(from: json))
        XCTAssertEqual(info.version, "1.2.0")
        XCTAssertEqual(info.tagName, "v1.2.0")
        XCTAssertEqual(info.assetName, "xtray-v1.2.0-macOS.dmg")
        XCTAssertEqual(info.notes, "Bug fixes")
    }

    func testParseReleaseFallsBackToZIPAndRejectsEmptyAssets() throws {
        let zipOnly = """
        {
          "tag_name": "v1.0.2",
          "html_url": "https://github.com/meoodev/xtray/releases/tag/v1.0.2",
          "assets": [
            {
              "name": "xtray-v1.0.2-macOS.zip",
              "browser_download_url": "https://github.com/meoodev/xtray/releases/download/v1.0.2/xtray-v1.0.2-macOS.zip"
            }
          ]
        }
        """.data(using: .utf8)!
        XCTAssertEqual(UpdateService.parseRelease(from: zipOnly)?.assetName, "xtray-v1.0.2-macOS.zip")

        let noAssets = """
        {
          "tag_name": "v1.0.3",
          "html_url": "https://github.com/meoodev/xtray/releases/tag/v1.0.3",
          "assets": []
        }
        """.data(using: .utf8)!
        XCTAssertNil(UpdateService.parseRelease(from: noAssets))
    }
}
