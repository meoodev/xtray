import AppKit
import Combine
import SwiftUI

@MainActor
final class NotchPanelController {
    let state = IslandState()

    private enum SwipeConfig {
        static let horizontalRatio: CGFloat = 1.15
        static let discreteWheelThreshold: CGFloat = 6
    }

    private let clipboardMonitor: ClipboardMonitor
    private let shelfService: FileShelfService
    private let converterService: QuickConverterService
    private let timerService: FocusTimerService
    private let calendarService: CalendarEventsService
    private let bunnyService: BunnyChatService
    private let textService: TextTabService
    private let settings: AppSettings
    private let geometryCalculator: NotchGeometryProviding
    private let onOpenSettings: () -> Void

    private var panel: IslandPanel?
    private var geometry: NotchGeometry
    private var hoverOpenWorkItem: DispatchWorkItem?
    private var hoverCloseWorkItem: DispatchWorkItem?
    private var monitors: [Any] = []
    private var notificationObservers: [NSObjectProtocol] = []
    private var isMenuTracking = false
    private var carousel = CarouselSwipeController(tabCount: IslandTab.allCases.count)
    private var isHorizontalSwipeActive = false
    private var lastObservedDragChangeCount: Int
    private var cancellables: Set<AnyCancellable> = []

    init(
        clipboardMonitor: ClipboardMonitor,
        shelfService: FileShelfService,
        converterService: QuickConverterService,
        timerService: FocusTimerService,
        calendarService: CalendarEventsService,
        bunnyService: BunnyChatService,
        textService: TextTabService,
        settings: AppSettings,
        geometryCalculator: NotchGeometryProviding,
        onOpenSettings: @escaping () -> Void
    ) {
        self.clipboardMonitor = clipboardMonitor
        self.shelfService = shelfService
        self.converterService = converterService
        self.timerService = timerService
        self.calendarService = calendarService
        self.bunnyService = bunnyService
        self.textService = textService
        self.settings = settings
        self.geometryCalculator = geometryCalculator
        self.onOpenSettings = onOpenSettings
        self.geometry = geometryCalculator.calculate(for: nil, config: settings.geometryConfig)
        self.lastObservedDragChangeCount = NSPasteboard(name: .drag).changeCount
        syncGeometryState()
        bindSettings()
    }

    func show() {
        let panel = IslandPanel(
            contentRect: geometry.panelFrame(for: geometry.expandedCanvasSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 3)
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.isMovable = false
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.ignoresMouseEvents = true

        let rootView = IslandView(
            state: state,
            settings: settings,
            clipboardMonitor: clipboardMonitor,
            shelfService: shelfService,
            converterService: converterService,
            timerService: timerService,
            calendarService: calendarService,
            bunnyService: bunnyService,
            textService: textService,
            onToggle: { [weak self] in self?.toggle() },
            onRequestCollapse: { [weak self] in self?.collapse() },
            onSelectTab: { [weak self] tab in self?.selectTab(tab) },
            onOpenSettings: { [weak self] in
                self?.collapse()
                self?.onOpenSettings()
            }
        )

        let container = DropTargetContainerView(frame: NSRect(origin: .zero, size: geometry.expandedCanvasSize))
        container.autoresizingMask = [.width, .height]
        container.onDragTargetedChange = { [weak self] targeted in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.state.isDropTargeted = targeted
                if targeted {
                    self.selectTab(.files, withHaptic: false)
                    if !self.state.isExpanded { self.expand() }
                }
            }
        }
        container.onFilesDropped = { [weak self] urls in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.shelfService.add(urls: urls)
                self.selectTab(.files, withHaptic: false)
                if !self.state.isExpanded { self.expand() }
            }
        }

        let hostingView = FirstMouseHostingView(rootView: rootView)
        hostingView.frame = container.bounds
        hostingView.autoresizingMask = [.width, .height]
        container.addSubview(hostingView)

        panel.contentView = container
        panel.orderFrontRegardless()
        self.panel = panel

        installEventMonitors()
        installMenuTrackingObservers()
        updateMouseHitTesting(at: NSEvent.mouseLocation, isDragging: false, isLocalEvent: false)
    }

    func toggle() {
        state.isExpanded ? collapse() : expand()
    }

    func expand() {
        hoverOpenWorkItem?.cancel()
        hoverCloseWorkItem?.cancel()
        guard !state.isExpanded else { return }
        panel?.ignoresMouseEvents = false
        panel?.allowKeyFocus = true
        withAnimation(settings.openAnimation) {
            state.isExpanded = true
        }
    }

    func collapse() {
        hoverOpenWorkItem?.cancel()
        hoverCloseWorkItem?.cancel()
        guard state.isExpanded else { return }
        panel?.allowKeyFocus = false
        if panel?.isKeyWindow == true { panel?.resignKey() }
        withAnimation(settings.closeAnimation) {
            state.isExpanded = false
            state.swipeOffset = 0
        }
        updateMouseHitTesting(at: NSEvent.mouseLocation, isDragging: false, isLocalEvent: false)
    }

    func updateGeometry() {
        geometry = geometryCalculator.calculate(for: nil, config: settings.geometryConfig)
        syncGeometryState()
        panel?.setFrame(geometry.panelFrame(for: geometry.expandedCanvasSize), display: true)
        updateMouseHitTesting(at: NSEvent.mouseLocation, isDragging: false, isLocalEvent: false)
    }

    func tearDown() {
        hoverOpenWorkItem?.cancel()
        hoverCloseWorkItem?.cancel()
        for monitor in monitors { NSEvent.removeMonitor(monitor) }
        monitors.removeAll()
        for observer in notificationObservers {
            NotificationCenter.default.removeObserver(observer)
        }
        notificationObservers.removeAll()
        panel?.close()
        panel = nil
    }

    private func bindSettings() {
        Publishers.CombineLatest3(
            settings.$expandedWidth,
            settings.$expandedHeight,
            settings.$extendedHoverZone
        )
        .dropFirst()
        .debounce(for: .milliseconds(40), scheduler: RunLoop.main)
        .sink { [weak self] _, _, _ in self?.updateGeometry() }
        .store(in: &cancellables)
    }

    private func syncGeometryState() {
        state.hasNotch = geometry.hasNotch
        state.physicalNotchSize = geometry.physicalNotchSize
        state.collapsedHitSize = geometry.collapsedHitSize
        state.expandedContentSize = geometry.expandedContentSize
    }

    private func isPointInteractive(_ location: NSPoint) -> Bool {
        let collapsedRect = geometry.panelFrame(for: geometry.collapsedHitSize)
        if state.isExpanded {
            return collapsedRect.contains(location) || geometry.detachedCardFrame().contains(location)
        }
        if timerService.isRunning && geometry.hasNotch {
            let badgeSize = CGSize(width: 96, height: 32)
            let base = geometry.panelFrame(for: badgeSize)
            let badgeRect = NSRect(
                x: base.origin.x,
                y: base.origin.y - geometry.detachedCardTopOffset,
                width: badgeSize.width,
                height: badgeSize.height
            )
            return collapsedRect.contains(location) || badgeRect.contains(location)
        }
        return collapsedRect.contains(location)
    }

    private func hasFreshDraggedFile() -> Bool {
        let dragPasteboard = NSPasteboard(name: .drag)
        guard dragPasteboard.changeCount != lastObservedDragChangeCount else { return false }
        let hasFile = dragPasteboard.canReadObject(
            forClasses: [NSURL.self],
            options: [.urlReadingFileURLsOnly: true]
        )
        if !hasFile {
            lastObservedDragChangeCount = dragPasteboard.changeCount
        }
        return hasFile
    }

    private func updateMouseHitTesting(at location: NSPoint, isDragging: Bool, isLocalEvent: Bool) {
        let isInside = isPointInteractive(location)
        panel?.ignoresMouseEvents = !isInside

        if isDragging,
           DragIntentGuard.shouldAutoSwitchToFiles(
               isExpanded: state.isExpanded,
               isLocalEvent: isLocalEvent,
               isPointerInsideCollapsedNotch: isInside,
               dragPasteboardHasFreshFile: hasFreshDraggedFile()
           ) {
            lastObservedDragChangeCount = NSPasteboard(name: .drag).changeCount
            selectTab(.files, withHaptic: false)
            expand()
            return
        }

        if isInside != state.isHoveringIsland {
            handleHoverChange(isInside)
        }
    }

    private func installMenuTrackingObservers() {
        let begin = NotificationCenter.default.addObserver(
            forName: NSMenu.didBeginTrackingNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.isMenuTracking = true
                self?.hoverCloseWorkItem?.cancel()
            }
        }
        let end = NotificationCenter.default.addObserver(
            forName: NSMenu.didEndTrackingNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.isMenuTracking = false
                self.updateMouseHitTesting(at: NSEvent.mouseLocation, isDragging: false, isLocalEvent: false)
            }
        }
        notificationObservers.append(contentsOf: [begin, end])
    }

    private func handleHoverChange(_ hovering: Bool) {
        state.isHoveringIsland = hovering
        if hovering {
            hoverCloseWorkItem?.cancel()
            guard settings.openOnHover, !state.isExpanded else { return }
            hoverOpenWorkItem?.cancel()
            let delay = max(0, settings.hoverOpenDelay)
            if delay == 0 {
                expand()
            } else {
                let item = DispatchWorkItem { [weak self] in self?.expand() }
                hoverOpenWorkItem = item
                DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
            }
        } else {
            hoverOpenWorkItem?.cancel()
            guard state.isExpanded, !isMenuTracking else { return }
            hoverCloseWorkItem?.cancel()
            let item = DispatchWorkItem { [weak self] in
                guard let self, !self.isMenuTracking else { return }
                self.collapse()
            }
            hoverCloseWorkItem = item
            DispatchQueue.main.asyncAfter(deadline: .now() + max(0.05, settings.hoverCloseDelay), execute: item)
        }
    }

    private func installEventMonitors() {
        let globalMove = NSEvent.addGlobalMonitorForEvents(
            matching: [.mouseMoved, .leftMouseDragged, .rightMouseDragged]
        ) { [weak self] event in
            let dragging = event.type == .leftMouseDragged
            Task { @MainActor [weak self] in
                self?.updateMouseHitTesting(at: NSEvent.mouseLocation, isDragging: dragging, isLocalEvent: false)
            }
        }
        if let globalMove { monitors.append(globalMove) }

        let localMove = NSEvent.addLocalMonitorForEvents(
            matching: [.mouseMoved, .leftMouseDragged]
        ) { [weak self] event in
            let dragging = event.type == .leftMouseDragged
            Task { @MainActor [weak self] in
                // Local drags inside the island must never trigger the Files tab.
                self?.updateMouseHitTesting(at: NSEvent.mouseLocation, isDragging: dragging, isLocalEvent: true)
            }
            return event
        }
        if let localMove { monitors.append(localMove) }

        let globalClick = NSEvent.addGlobalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown]
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.state.isExpanded, !self.isMenuTracking, !self.isPointInteractive(NSEvent.mouseLocation) else { return }
                self.collapse()
            }
        }
        if let globalClick { monitors.append(globalClick) }

        let scroll = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
            self?.handleScrollWheel(event)
        }
        if let scroll { monitors.append(scroll) }

        let keys = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleKeyDown(event)
        }
        if let keys { monitors.append(keys) }
    }

    private func handleScrollWheel(_ event: NSEvent) -> NSEvent? {
        guard state.isExpanded else { return event }
        let dx = event.scrollingDeltaX
        let dy = event.scrollingDeltaY

        let isClearlyHorizontal = abs(dx) > abs(dy) * SwipeConfig.horizontalRatio
        let pageWidth = max(120, geometry.expandedContentSize.width)
        let tabs = IslandTab.allCases

        if event.phase == .began {
            isHorizontalSwipeActive = false
            return event
        }

        if event.phase == .changed {
            if !isHorizontalSwipeActive {
                guard isClearlyHorizontal else { return event }
                isHorizontalSwipeActive = true
                if let currentIdx = tabs.firstIndex(of: state.activeTab), carousel.activeIndex != currentIdx {
                    carousel.selectIndex(currentIdx)
                }
                carousel.beginGesture(pageWidth: pageWidth)
            }

            if carousel.updateGesture(
                deltaX: dx,
                pageWidth: pageWidth,
                sensitivity: CGFloat(settings.swipeSensitivity)
            ) != nil {
                NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
            }
            state.swipeOffset = carousel.dragOffset
            return nil
        }

        if event.phase == .ended || event.phase == .cancelled {
            guard isHorizontalSwipeActive else { return event }
            isHorizontalSwipeActive = false
            carousel.endGesture(velocityX: dx * 10)
            let target = tabs[carousel.activeIndex]
            withAnimation(UITheme.controlAnimation) {
                state.activeTab = target
                state.swipeOffset = 0
            }
            return nil
        }

        if event.momentumPhase != [] {
            return event
        }

        if isClearlyHorizontal && event.phase == [] && event.momentumPhase == [] && abs(dx) > SwipeConfig.discreteWheelThreshold {
            carousel.step(by: dx < 0 ? 1 : -1)
            selectTab(tabs[carousel.activeIndex])
            return nil
        }

        return event
    }

    private func handleKeyDown(_ event: NSEvent) -> NSEvent? {
        guard state.isExpanded, event.modifierFlags.contains(.command),
              let chars = event.charactersIgnoringModifiers,
              let digit = Int(chars) else {
            return event
        }
        let tabs = IslandTab.allCases
        guard digit >= 1, digit <= tabs.count else { return event }
        selectTab(tabs[digit - 1])
        return nil
    }

    func selectTab(_ tab: IslandTab, withHaptic: Bool = true) {
        if let idx = IslandTab.allCases.firstIndex(of: tab) {
            carousel.selectIndex(idx)
        }
        if withHaptic {
            NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
        }
        withAnimation(UITheme.controlAnimation) {
            state.activeTab = tab
            state.swipeOffset = 0
        }
    }
}
