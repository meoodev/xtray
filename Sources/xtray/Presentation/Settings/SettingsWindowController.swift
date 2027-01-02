import AppKit
import Combine
import SwiftUI

@MainActor
final class SettingsWindowController: NSObject, NSWindowDelegate {
    private let settings: AppSettings
    private let clipboardMonitor: ClipboardMonitor
    private let shelfService: FileShelfService
    private let updateService: UpdateService
    private let navigation = SettingsNavigationState()
    private let onToggleIsland: () -> Void
    private var window: NSWindow?
    private var cancellables: Set<AnyCancellable> = []

    init(
        settings: AppSettings,
        clipboardMonitor: ClipboardMonitor,
        shelfService: FileShelfService,
        updateService: UpdateService,
        onToggleIsland: @escaping () -> Void
    ) {
        self.settings = settings
        self.clipboardMonitor = clipboardMonitor
        self.shelfService = shelfService
        self.updateService = updateService
        self.onToggleIsland = onToggleIsland
        super.init()
        bindAccentIcon()
    }

    private func bindAccentIcon() {
        Publishers.CombineLatest4(
            settings.$accentPreset,
            settings.$customAccentRed,
            settings.$customAccentGreen,
            settings.$customAccentBlue
        )
        .dropFirst()
        .debounce(for: .milliseconds(80), scheduler: RunLoop.main)
        .sink { [weak self] _, _, _, _ in
            guard let self else { return }
            AppIconGenerator.applyDockIcon(accentColor: self.settings.accentColor)
        }
        .store(in: &cancellables)
    }

    func show() {
        if let window {
            NSApp.setActivationPolicy(.regular)
            AppIconGenerator.applyDockIcon(accentColor: settings.accentColor)
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let view = SettingsView(
            settings: settings,
            clipboardMonitor: clipboardMonitor,
            shelfService: shelfService,
            updateService: updateService,
            navigation: navigation,
            onToggleIsland: onToggleIsland
        )

        let hostingController = NSHostingController(rootView: view)
        let window = NSWindow(contentViewController: hostingController)
        window.title = "xtray"
        window.styleMask = [.titled, .closable, .miniaturizable, .fullSizeContentView]
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isMovableByWindowBackground = true
        window.isOpaque = false
        window.backgroundColor = .clear
        window.appearance = NSAppearance(named: .darkAqua)
        window.setContentSize(NSSize(width: 640, height: 500))
        window.center()
        window.isReleasedWhenClosed = false
        window.level = .normal
        window.collectionBehavior = [.managed, .fullScreenNone]
        window.delegate = self

        let colorPanel = NSColorPanel.shared
        colorPanel.appearance = NSAppearance(named: .darkAqua)
        colorPanel.showsAlpha = true

        self.window = window
        NSApp.setActivationPolicy(.regular)
        AppIconGenerator.applyDockIcon(accentColor: settings.accentColor)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func windowWillClose(_ notification: Notification) {
        DispatchQueue.main.async {
            NSApp.setActivationPolicy(.accessory)
        }
    }
}
