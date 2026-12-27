import AppKit
import Foundation
import UserNotifications

struct AppReleaseInfo: Equatable, Sendable {
    let version: String
    let tagName: String
    let htmlURL: URL
    let assetName: String
    let downloadURL: URL
    let notes: String
}

enum UpdateStatus: Equatable, Sendable {
    case idle
    case checking
    case upToDate(currentVersion: String)
    case updateAvailable(AppReleaseInfo)
    case downloading(AppReleaseInfo)
    case installing(AppReleaseInfo)
    case error(String)
}

@MainActor
final class UpdateService: ObservableObject {
    @Published private(set) var status: UpdateStatus = .idle

    static let repository = "meoodev/xtray"
    static let latestReleaseEndpoint = URL(string: "https://api.github.com/repos/\(repository)/releases/latest")!
    private static let checkIntervalSeconds: TimeInterval = 6 * 60 * 60

    private let settings: AppSettings
    private var periodicTimer: Timer?
    private var notifiedVersions: Set<String> = []

    var currentVersion: String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .nilIfEmpty ?? "1.0.0"
    }

    var availableRelease: AppReleaseInfo? {
        if case .updateAvailable(let info) = status { return info }
        return nil
    }

    var isBusy: Bool {
        switch status {
        case .checking, .downloading, .installing: return true
        default: return false
        }
    }

    init(settings: AppSettings) {
        self.settings = settings
    }

    func startPeriodicChecks() {
        stopPeriodicChecks()
        guard settings.autoCheckUpdates else { return }

        // Initial silent check shortly after launch
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in
            guard let self, self.settings.autoCheckUpdates else { return }
            self.checkForUpdates(manual: false)
        }

        periodicTimer = Timer.scheduledTimer(
            withTimeInterval: Self.checkIntervalSeconds,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.settings.autoCheckUpdates else { return }
                self.checkForUpdates(manual: false)
            }
        }
    }

    func stopPeriodicChecks() {
        periodicTimer?.invalidate()
        periodicTimer = nil
    }

    func checkForUpdates(manual: Bool) {
        guard !isBusy else { return }
        status = .checking

        let current = currentVersion
        var request = URLRequest(url: Self.latestReleaseEndpoint, timeoutInterval: 15)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("xtray/\(current)", forHTTPHeaderField: "User-Agent")

        Task { [weak self] in
            do {
                let (data, response) = try await URLSession.shared.data(for: request)
                let code = (response as? HTTPURLResponse)?.statusCode ?? 0
                guard (200..<300).contains(code) else {
                    await MainActor.run { [weak self] in
                        guard let self else { return }
                        if manual {
                            self.status = .error("HTTP \(code)")
                        } else {
                            self.status = .idle
                        }
                    }
                    return
                }

                guard let release = Self.parseRelease(from: data) else {
                    await MainActor.run { [weak self] in
                        guard let self else { return }
                        self.status = manual ? .upToDate(currentVersion: current) : .idle
                    }
                    return
                }

                await MainActor.run { [weak self] in
                    guard let self else { return }
                    if Self.isVersionNewer(release.version, than: current) {
                        self.status = .updateAvailable(release)
                        self.sendNotificationIfNeeded(for: release)
                    } else {
                        self.status = .upToDate(currentVersion: current)
                    }
                }
            } catch {
                await MainActor.run { [weak self] in
                    guard let self else { return }
                    self.status = manual ? .error(error.localizedDescription) : .idle
                }
            }
        }
    }

    /// Downloads the release DMG and swaps the app bundle only after explicit user click.
    func installUpdate(_ release: AppReleaseInfo) {
        guard case .updateAvailable = status else { return }

        // If not running from an .app bundle (e.g. raw `swift run`), open the release page instead.
        let bundleURL = Bundle.main.bundleURL
        guard bundleURL.pathExtension == "app" else {
            NSWorkspace.shared.open(release.htmlURL)
            return
        }

        status = .downloading(release)
        let currentPID = ProcessInfo.processInfo.processIdentifier

        Task.detached(priority: .userInitiated) { [weak self] in
            let tempRoot = FileManager.default.temporaryDirectory
                .appendingPathComponent("xtray-update-\(UUID().uuidString)", isDirectory: true)
            let dmgURL = tempRoot.appendingPathComponent(release.assetName)
            let mountPoint = tempRoot.appendingPathComponent("mount", isDirectory: true)

            do {
                try FileManager.default.createDirectory(at: tempRoot, withIntermediateDirectories: true)
                let (downloadedTemp, response) = try await URLSession.shared.download(from: release.downloadURL)
                let code = (response as? HTTPURLResponse)?.statusCode ?? 0
                guard (200..<300).contains(code) else {
                    throw NSError(domain: "xtray.update", code: code, userInfo: [
                        NSLocalizedDescriptionKey: "HTTP \(code)"
                    ])
                }
                try FileManager.default.moveItem(at: downloadedTemp, to: dmgURL)

                await MainActor.run { [weak self] in
                    self?.status = .installing(release)
                }

                guard release.assetName.lowercased().hasSuffix(".dmg") else {
                    NSWorkspace.shared.open(release.htmlURL)
                    await MainActor.run { [weak self] in
                        self?.status = .updateAvailable(release)
                    }
                    return
                }

                try FileManager.default.createDirectory(at: mountPoint, withIntermediateDirectories: true)
                let attach = Process()
                attach.executableURL = URL(fileURLWithPath: "/usr/bin/hdiutil")
                attach.arguments = [
                    "attach", dmgURL.path,
                    "-mountpoint", mountPoint.path,
                    "-nobrowse", "-quiet"
                ]
                try attach.run()
                attach.waitUntilExit()
                guard attach.terminationStatus == 0 else {
                    throw NSError(domain: "xtray.update", code: Int(attach.terminationStatus), userInfo: [
                        NSLocalizedDescriptionKey: "Failed to mount DMG"
                    ])
                }

                let sourceApp = mountPoint.appendingPathComponent("xtray.app")
                guard FileManager.default.fileExists(atPath: sourceApp.path) else {
                    throw NSError(domain: "xtray.update", code: -1, userInfo: [
                        NSLocalizedDescriptionKey: "xtray.app not found inside DMG"
                    ])
                }

                let scriptURL = tempRoot.appendingPathComponent("install_update.sh")
                let script = """
                #!/bin/sh
                PID="\(currentPID)"
                SRC="\(sourceApp.path)"
                DEST="\(bundleURL.path)"
                MNT="\(mountPoint.path)"
                TMP="\(tempRoot.path)"

                while kill -0 "$PID" 2>/dev/null; do
                    sleep 0.2
                done

                rm -rf "$DEST"
                cp -R "$SRC" "$DEST"
                xattr -cr "$DEST" 2>/dev/null || true
                hdiutil detach "$MNT" -quiet 2>/dev/null || true
                rm -rf "$TMP"
                open "$DEST"
                """
                try script.write(to: scriptURL, atomically: true, encoding: .utf8)
                try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: scriptURL.path)

                let helper = Process()
                helper.executableURL = URL(fileURLWithPath: "/bin/sh")
                helper.arguments = [scriptURL.path]
                try helper.run()

                await MainActor.run {
                    NSApp.terminate(nil)
                }
            } catch {
                try? FileManager.default.removeItem(at: tempRoot)
                await MainActor.run { [weak self] in
                    self?.status = .error(error.localizedDescription)
                }
            }
        }
    }

    // MARK: - Notifications
    private func sendNotificationIfNeeded(for release: AppReleaseInfo) {
        guard !notifiedVersions.contains(release.version) else { return }
        notifiedVersions.insert(release.version)

        guard Bundle.main.bundleURL.pathExtension == "app" else { return }

        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { [weak self] granted, _ in
            guard granted else { return }
            Task { @MainActor [weak self] in
                guard let self else { return }
                let content = UNMutableNotificationContent()
                content.title = self.settings.tr(.updateNotificationTitle)
                content.body = "\(self.settings.tr(.updateAvailablePrefix)) v\(release.version)"
                content.sound = .default
                let req = UNNotificationRequest(
                    identifier: "xtray.update.\(release.version)",
                    content: content,
                    trigger: nil
                )
                try? await UNUserNotificationCenter.current().add(req)
            }
        }
    }

    // MARK: - Pure parsing & version helpers (testable)
    nonisolated static func parseRelease(from data: Data) -> AppReleaseInfo? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let tagName = json["tag_name"] as? String,
              let htmlString = json["html_url"] as? String,
              let htmlURL = URL(string: htmlString),
              let assets = json["assets"] as? [[String: Any]] else {
            return nil
        }

        let cleanVersion = tagName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "^[vV]", with: "", options: .regularExpression)

        // Prefer .dmg asset, fallback to .zip
        let chosenAsset = assets.first {
            ($0["name"] as? String)?.lowercased().hasSuffix(".dmg") == true
        } ?? assets.first {
            ($0["name"] as? String)?.lowercased().hasSuffix(".zip") == true
        }

        guard let asset = chosenAsset,
              let assetName = asset["name"] as? String,
              let urlString = asset["browser_download_url"] as? String,
              let downloadURL = URL(string: urlString) else {
            return nil
        }

        let notes = (json["body"] as? String) ?? ""
        return AppReleaseInfo(
            version: cleanVersion,
            tagName: tagName,
            htmlURL: htmlURL,
            assetName: assetName,
            downloadURL: downloadURL,
            notes: notes
        )
    }

    nonisolated static func isVersionNewer(_ candidate: String, than current: String) -> Bool {
        let a = parseVersionComponents(candidate)
        let b = parseVersionComponents(current)
        let maxCount = max(a.count, b.count)
        for i in 0..<maxCount {
            let av = i < a.count ? a[i] : 0
            let bv = i < b.count ? b[i] : 0
            if av != bv { return av > bv }
        }
        return false
    }

    nonisolated private static func parseVersionComponents(_ raw: String) -> [Int] {
        raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "^[vV]", with: "", options: .regularExpression)
            .split(separator: "-")
            .first?
            .split(separator: ".")
            .map { Int($0) ?? 0 } ?? [0]
    }
}

private extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
