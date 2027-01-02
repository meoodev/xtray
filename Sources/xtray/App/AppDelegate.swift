import AppKit

/// Composition root: wires domain services, settings, and presentation controllers together.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let settings: AppSettings
    private let clipboardMonitor: ClipboardMonitor
    private let shelfService: FileShelfService
    private let converterService: QuickConverterService
    private let timerService: FocusTimerService
    private let calendarService: CalendarEventsService
    private let bunnyService: BunnyChatService
    private let textService: TextTabService
    private let updateService: UpdateService
    private let geometryCalculator: NotchGeometryProviding

    private var notchPanelController: NotchPanelController?
    private var settingsWindowController: SettingsWindowController?
    private var statusBarController: StatusBarController?

    override init() {
        let appSettings = AppSettings(store: UserDefaultsSettingsStore())
        self.settings = appSettings
        self.clipboardMonitor = ClipboardMonitor(settings: appSettings)
        self.shelfService = FileShelfService()
        self.converterService = QuickConverterService()
        self.timerService = FocusTimerService()
        self.calendarService = CalendarEventsService()
        self.bunnyService = BunnyChatService(settings: appSettings)
        self.textService = TextTabService()
        self.updateService = UpdateService(settings: appSettings)
        self.geometryCalculator = NotchGeometryCalculator()
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        installMainMenu()
        AppIconGenerator.applyDockIcon(accentColor: settings.accentColor)
        clipboardMonitor.start()

        let panelController = NotchPanelController(
            clipboardMonitor: clipboardMonitor,
            shelfService: shelfService,
            converterService: converterService,
            timerService: timerService,
            calendarService: calendarService,
            bunnyService: bunnyService,
            textService: textService,
            settings: settings,
            geometryCalculator: geometryCalculator,
            onOpenSettings: { [weak self] in
                self?.settingsWindowController?.show()
            }
        )
        panelController.show()
        self.notchPanelController = panelController

        let settingsController = SettingsWindowController(
            settings: settings,
            clipboardMonitor: clipboardMonitor,
            shelfService: shelfService,
            updateService: updateService,
            onToggleIsland: { [weak panelController] in
                panelController?.toggle()
            }
        )
        self.settingsWindowController = settingsController

        let statusBar = StatusBarController(
            timerService: timerService,
            settings: settings,
            updateService: updateService,
            onToggleIsland: { [weak panelController] in
                panelController?.toggle()
            },
            onOpenSettings: { [weak settingsController] in
                settingsController?.show()
            },
            onClearHistory: { [weak clipboardMonitor] in
                clipboardMonitor?.clear()
            },
            onQuit: {
                NSApp.terminate(nil)
            }
        )
        statusBar.install()
        self.statusBarController = statusBar
        updateService.startPeriodicChecks()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleScreenParametersChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    private func installMainMenu() {
        let mainMenu = NSMenu()
        let appItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "Quit xtray", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu
        mainMenu.addItem(appItem)

        let editItem = NSMenuItem()
        let editMenu = NSMenu(title: "Edit")
        editMenu.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        let redo = editMenu.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "z")
        redo.keyEquivalentModifierMask = [.command, .shift]
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editItem.submenu = editMenu
        mainMenu.addItem(editItem)

        NSApp.mainMenu = mainMenu
    }

    func applicationWillTerminate(_ notification: Notification) {
        updateService.stopPeriodicChecks()
        clipboardMonitor.stop()
        timerService.stop()
        notchPanelController?.tearDown()
    }

    @objc private func handleScreenParametersChanged() {
        notchPanelController?.updateGeometry()
    }
}
