import AppKit
import Combine

@MainActor
final class StatusBarController: NSObject {
    private var statusItem: NSStatusItem?
    private let timerService: FocusTimerService
    private let settings: AppSettings?
    private var cancellables: Set<AnyCancellable> = []

    private var toggleItem: NSMenuItem?
    private var settingsItem: NSMenuItem?
    private var clearItem: NSMenuItem?
    private var quitItem: NSMenuItem?

    private let onToggleIsland: () -> Void
    private let onOpenSettings: () -> Void
    private let onClearHistory: () -> Void
    private let onQuit: () -> Void

    init(
        timerService: FocusTimerService,
        settings: AppSettings? = nil,
        onToggleIsland: @escaping () -> Void,
        onOpenSettings: @escaping () -> Void,
        onClearHistory: @escaping () -> Void,
        onQuit: @escaping () -> Void
    ) {
        self.timerService = timerService
        self.settings = settings
        self.onToggleIsland = onToggleIsland
        self.onOpenSettings = onOpenSettings
        self.onClearHistory = onClearHistory
        self.onQuit = onQuit
    }

    func install() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(
            systemSymbolName: "doc.on.clipboard",
            accessibilityDescription: "xtray"
        )
        item.button?.imagePosition = .imageLeading
        item.button?.font = NSFont.monospacedDigitSystemFont(ofSize: 11.5, weight: .medium)

        let menu = NSMenu()
        let toggle = menu.addItem(withTitle: "", action: #selector(handleToggle), keyEquivalent: "")
        let prefs = menu.addItem(withTitle: "", action: #selector(handleSettings), keyEquivalent: ",")
        let clear = menu.addItem(withTitle: "", action: #selector(handleClear), keyEquivalent: "")
        menu.addItem(.separator())
        let quit = menu.addItem(withTitle: "", action: #selector(handleQuit), keyEquivalent: "q")

        self.toggleItem = toggle
        self.settingsItem = prefs
        self.clearItem = clear
        self.quitItem = quit

        for menuItem in menu.items {
            menuItem.target = self
        }

        item.menu = menu
        self.statusItem = item
        updateMenuTitles(language: settings?.appLanguage ?? .ru)
        bindLanguage()
        bindTimer()
    }

    private func updateMenuTitles(language: AppLanguage) {
        toggleItem?.title = L10n.string(for: .menuToggleIsland, language: language)
        settingsItem?.title = L10n.string(for: .menuSettings, language: language)
        clearItem?.title = L10n.string(for: .menuClearHistory, language: language)
        quitItem?.title = L10n.string(for: .menuQuit, language: language)
    }

    private func bindLanguage() {
        settings?.$appLanguage
            .sink { [weak self] lang in
                self?.updateMenuTitles(language: lang)
            }
            .store(in: &cancellables)
    }

    static func shouldShowTimerInMenuBar(isRunning: Bool, hasNotch: Bool) -> Bool {
        // On notched Macs the live timer badge sits directly under the notch,
        // so avoid duplicating it in the menu bar icon.
        isRunning && !hasNotch
    }

    private func bindTimer() {
        Publishers.CombineLatest(
            timerService.$isRunning,
            timerService.$remainingSeconds
        )
        .sink { [weak self] isRunning, _ in
            guard let self, let item = self.statusItem else { return }
            let hasNotch = NSScreen.screens.contains { $0.safeAreaInsets.top > 0 }
            if Self.shouldShowTimerInMenuBar(isRunning: isRunning, hasNotch: hasNotch) {
                item.length = NSStatusItem.variableLength
                item.button?.title = " \(self.timerService.formattedRemaining)"
            } else {
                item.button?.title = ""
                item.length = NSStatusItem.squareLength
            }
        }
        .store(in: &cancellables)
    }

    @objc private func handleToggle() {
        onToggleIsland()
    }

    @objc private func handleSettings() {
        onOpenSettings()
    }

    @objc private func handleClear() {
        onClearHistory()
    }

    @objc private func handleQuit() {
        onQuit()
    }
}
