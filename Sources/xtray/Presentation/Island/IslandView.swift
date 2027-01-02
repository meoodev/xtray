import SwiftUI

struct IslandView: View {
    @ObservedObject var state: IslandState
    @ObservedObject var settings: AppSettings
    @ObservedObject var clipboardMonitor: ClipboardMonitor
    @ObservedObject var shelfService: FileShelfService
    @ObservedObject var converterService: QuickConverterService
    @ObservedObject var timerService: FocusTimerService
    @ObservedObject var calendarService: CalendarEventsService
    @ObservedObject var bunnyService: BunnyChatService
    @ObservedObject var textService: TextTabService

    let onToggle: () -> Void
    let onRequestCollapse: () -> Void
    let onSelectTab: (IslandTab) -> Void
    let onOpenSettings: () -> Void

    private var notchHeight: CGFloat {
        state.hasNotch ? state.physicalNotchSize.height : NotchGeometry.nonNotchBarHeight
    }

    private var activeWidth: CGFloat {
        if state.isExpanded { return state.expandedContentSize.width }
        return state.hasNotch ? max(100, state.physicalNotchSize.width - 2) : NotchGeometry.nonNotchCollapsedWidth
    }

    private var activeHeight: CGFloat {
        if state.isExpanded { return state.expandedContentSize.height }
        return state.hasNotch ? max(20, state.physicalNotchSize.height - 1) : NotchGeometry.nonNotchBarHeight
    }

    private var cornerRadius: CGFloat {
        state.isExpanded ? CGFloat(settings.bottomCornerRadius) : (state.hasNotch ? 10 : 13)
    }

    private var shouldShowCollapsedContour: Bool {
        state.hasNotch
            && !state.isExpanded
            && settings.glowEnabled
            && settings.contourVisibilityMode != .expandedOnly
    }

    private var shouldShowExpandedContour: Bool {
        state.isExpanded
            && settings.glowEnabled
            && settings.contourVisibilityMode != .collapsedOnly
    }

    private var surfaceOpacity: Double {
        if state.isExpanded || !state.hasNotch { return 1 }
        return settings.hideCompletelyWhenCollapsed ? 0 : 1
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.clear

            if shouldShowCollapsedContour {
                collapsedNotchContour
            }

            if !state.isExpanded && timerService.isRunning && state.hasNotch {
                collapsedTimerBadge
                    .padding(.top, notchHeight + NotchGeometry.detachedTopGap)
                    .transition(.opacity.combined(with: .scale(scale: 0.9, anchor: .top)))
            }

            dropCapsule
                .padding(.top, state.isExpanded ? notchHeight + NotchGeometry.detachedTopGap : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var collapsedTimerBadge: some View {
        Button {
            onSelectTab(.focus)
            if !state.isExpanded { onToggle() }
        } label: {
            HStack(spacing: 6) {
                Circle()
                    .fill(settings.accentColor)
                    .frame(width: 6, height: 6)

                Text(timerService.formattedRemaining)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(settings.primaryTextColor)
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(settings.surfaceBottomColor)
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        settings.glowEnabled ? settings.effectiveGlowColor.opacity(settings.glowIntensity * 0.85) : settings.subtleBorderColor,
                        lineWidth: 0.9
                    )
            )
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .shadow(color: Color.black.opacity(settings.showShadow ? settings.shadowOpacity * 0.8 : 0), radius: 8, y: 3)
    }

    private var collapsedNotchContour: some View {
        let offset = CGFloat(settings.contourCornerOffset)
        let shape = NotchShape(topCornerRadius: 0, bottomCornerRadius: 12)
        let primary = settings.collapsedContourMatchesExpanded
            ? settings.effectiveGlowColor
            : settings.customCollapsedContourColor.color
        let secondary = settings.collapsedContourMatchesExpanded
            ? settings.glowSecondaryColor
            : primary
        let intensity = settings.collapsedContourIntensity
        let gradient = LinearGradient(
            colors: [
                primary.opacity(settings.contourTopFade ? intensity * 0.12 : intensity),
                primary.opacity(intensity),
                secondary.opacity(intensity)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        let style = settings.contourLineStyle == .dashed
            ? StrokeStyle(lineWidth: CGFloat(settings.collapsedContourWidth), lineCap: .round, dash: [6, 4])
            : StrokeStyle(lineWidth: CGFloat(settings.collapsedContourWidth))

        return shape
            .stroke(gradient, style: style)
            .frame(
                width: max(100, state.physicalNotchSize.width) + offset,
                height: max(20, state.physicalNotchSize.height) + offset
            )
            .allowsHitTesting(false)
    }

    private var dropCapsule: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        return ZStack(alignment: .top) {
            if state.isExpanded {
                expandedContent
                    .frame(
                        width: state.expandedContentSize.width,
                        height: state.expandedContentSize.height,
                        alignment: .top
                    )
                    .transition(
                        settings.useContentBlur
                            ? .opacity.combined(with: .scale(scale: 0.88, anchor: .top))
                            : .opacity
                    )
            } else if !state.hasNotch {
                nonNotchPill
                    .transition(.opacity)
            }
        }
        .frame(width: activeWidth, height: activeHeight, alignment: .top)
        .background(capsuleBackground)
        .clipShape(shape)
        .overlay(
            shape.stroke(
                state.isExpanded ? settings.subtleBorderColor : (state.hasNotch ? .clear : Color.white.opacity(0.06)),
                lineWidth: 0.6
            )
        )
        .overlay {
            if shouldShowExpandedContour {
                shape
                    .stroke(expandedContourGradient, style: expandedContourStyle)
                    .allowsHitTesting(false)
            }
        }
        .shadow(
            color: (state.isExpanded && settings.showShadow) ? Color.black.opacity(settings.shadowOpacity) : .clear,
            radius: state.isExpanded ? 14 : 0,
            x: 0,
            y: state.isExpanded ? 6 : 0
        )
        .compositingGroup()
        .opacity(surfaceOpacity)
        .contentShape(Rectangle())
        .onTapGesture {
            if !state.isExpanded { onToggle() }
        }
    }

    private var expandedContourGradient: LinearGradient {
        let intensity = settings.glowIntensity
        return LinearGradient(
            colors: [
                settings.effectiveGlowColor.opacity(settings.contourTopFade ? intensity * 0.18 : intensity),
                settings.effectiveGlowColor.opacity(intensity),
                settings.glowSecondaryColor.opacity(intensity * 0.94)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var expandedContourStyle: StrokeStyle {
        settings.contourLineStyle == .dashed
            ? StrokeStyle(lineWidth: CGFloat(settings.glowWidth), lineCap: .round, dash: [7, 5])
            : StrokeStyle(lineWidth: CGFloat(settings.glowWidth))
    }

    private var capsuleBackground: some View {
        ZStack {
            LinearGradient(
                colors: state.hasNotch
                    ? [
                        state.isExpanded ? settings.surfaceTopColor : .black,
                        state.isExpanded ? settings.surfaceBottomColor : .black
                    ]
                    : [settings.surfaceTopColor, settings.surfaceBottomColor],
                startPoint: .top,
                endPoint: .bottom
            )

            if state.isExpanded && settings.ambientTintEnabled {
                RadialGradient(
                    colors: [
                        settings.effectiveGlowColor.opacity(settings.ambientTintOpacity),
                        settings.glowSecondaryColor.opacity(settings.ambientTintOpacity * 0.45),
                        Color.clear
                    ],
                    center: .top,
                    startRadius: 8,
                    endRadius: 280
                )
            }
        }
    }

    private var nonNotchPill: some View {
        HStack(spacing: 6) {
            if timerService.isRunning {
                Circle()
                    .fill(settings.accentColor)
                    .frame(width: 6, height: 6)
                Text(timerService.formattedRemaining)
                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                    .foregroundStyle(settings.primaryTextColor)
            } else {
                Image(systemName: "doc.on.clipboard")
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(settings.secondaryTextColor)
                Text("xtray")
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(settings.primaryTextColor)
                if !clipboardMonitor.items.isEmpty {
                    Spacer(minLength: 4)
                    Text("\(clipboardMonitor.items.count)")
                        .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(settings.secondaryTextColor)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(settings.controlFillColor, in: Capsule())
                }
            }
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var expandedContent: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 10)

            Rectangle()
                .fill(settings.dividerColor)
                .frame(height: 0.6)
                .padding(.horizontal, 14)

            swipeCarousel
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            bottomNavigationBar
                .padding(.bottom, 8)
                .padding(.top, 2)
        }
    }

    private var header: some View {
        HStack(spacing: 0) {
            HStack(spacing: 6) {
                Image(systemName: state.activeTab.systemImage)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(settings.accentColor)

                Text(settings.tr(state.activeTab.localizationKey))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(settings.primaryTextColor)

                if let count = activeTabCountBadge {
                    Text("\(count)")
                        .font(.system(size: 9.5, weight: .medium, design: .rounded))
                        .foregroundStyle(settings.mutedTextColor)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(settings.controlFillColor, in: Capsule())
                } else if timerService.isRunning && state.activeTab != .focus {
                    Button {
                        onSelectTab(.focus)
                    } label: {
                        Text(timerService.formattedRemaining)
                            .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                            .foregroundStyle(settings.accentColor)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 1.5)
                            .background(settings.accentColor.opacity(0.16), in: Capsule())
                        .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 6) {
                if activeTabHasClearableItems {
                    HeaderIconButton(
                        systemName: "trash",
                        helpText: state.activeTab == .clipboard
                            ? settings.tr(.clearHistory)
                            : (state.activeTab == .files ? settings.tr(.clearShelf) : settings.tr(.clear)),
                        settings: settings
                    ) {
                        clearActiveTab()
                    }
                }

                HeaderIconButton(
                    systemName: "gearshape",
                    helpText: settings.tr(.settingsTooltip),
                    settings: settings,
                    action: onOpenSettings
                )
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .frame(height: 24)
    }

    private var activeTabCountBadge: Int? {
        switch state.activeTab {
        case .clipboard: return clipboardMonitor.items.isEmpty ? nil : clipboardMonitor.items.count
        case .files: return shelfService.items.isEmpty ? nil : shelfService.items.count
        case .converter, .focus, .bunny, .text: return nil
        }
    }

    private var activeTabHasClearableItems: Bool {
        switch state.activeTab {
        case .clipboard: return clipboardMonitor.items.contains { !$0.isPinned }
        case .files: return !shelfService.items.isEmpty
        case .bunny: return !bunnyService.messages.isEmpty
        case .text: return textService.canClear
        case .converter, .focus: return false
        }
    }

    private var swipeCarousel: some View {
        let activeIndex = CGFloat(IslandTab.allCases.firstIndex(of: state.activeTab) ?? 0)

        return GeometryReader { geo in
            let pageWidth = max(1, geo.size.width)
            HStack(spacing: 0) {
                clipboardTabContent
                    .frame(width: pageWidth, height: geo.size.height)
                FileShelfView(shelfService: shelfService, state: state, settings: settings)
                    .frame(width: pageWidth, height: geo.size.height)
                ConverterTabView(converter: converterService, settings: settings, state: state)
                    .frame(width: pageWidth, height: geo.size.height)
                FocusTabView(timerService: timerService, calendarService: calendarService, settings: settings)
                    .frame(width: pageWidth, height: geo.size.height)
                BunnyTabView(bunnyService: bunnyService, settings: settings, onOpenSettings: onOpenSettings)
                    .frame(width: pageWidth, height: geo.size.height)
                TextTabView(textService: textService, settings: settings)
                    .frame(width: pageWidth, height: geo.size.height)
            }
            .offset(x: -activeIndex * pageWidth + state.swipeOffset)
        }
        .clipped()
    }

    private var bottomNavigationBar: some View {
        HStack(spacing: 8) {
            ForEach(IslandTab.allCases) { tab in
                let isSelected = state.activeTab == tab
                Button {
                    onSelectTab(tab)
                } label: {
                    HStack(spacing: 4) {
                        Capsule()
                            .fill(isSelected ? settings.accentColor : settings.mutedTextColor.opacity(0.45))
                            .frame(width: isSelected ? 20 : 6, height: 6)

                        if tab == .focus && timerService.isRunning && !isSelected {
                            Text(timerService.formattedRemaining)
                                .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                                .foregroundStyle(settings.accentColor)
                        }
                    }
                    .frame(
                        minWidth: HitTargetMetrics.navDotHitWidth,
                        minHeight: HitTargetMetrics.navDotHitHeight
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(settings.tr(tab.localizationKey))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 2)
        .background(Capsule().fill(settings.controlFillColor.opacity(0.7)))
        .overlay(Capsule().strokeBorder(settings.subtleBorderColor, lineWidth: 0.5))
    }

    private var filteredClipboardItems: [ClipboardItem] {
        clipboardMonitor.items.filter { $0.matches(query: state.clipboardSearchQuery) }
    }

    private var clipboardTabContent: some View {
        VStack(spacing: 0) {
            if !clipboardMonitor.items.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 10.5))
                        .foregroundStyle(settings.mutedTextColor)

                    TextField(settings.tr(.searchPlaceholder), text: $state.clipboardSearchQuery)
                        .textFieldStyle(.plain)
                        .font(.system(size: 11.5))
                        .foregroundStyle(settings.primaryTextColor)

                    if !state.clipboardSearchQuery.isEmpty {
                        Button {
                            state.clipboardSearchQuery = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 10.5))
                                .foregroundStyle(settings.mutedTextColor)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(settings.cardBackground, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .padding(.horizontal, 12)
                .padding(.top, 9)
            }

            if filteredClipboardItems.isEmpty {
                VStack(spacing: 7) {
                    Image(systemName: "clipboard")
                        .font(.system(size: 20, weight: .light))
                        .foregroundStyle(settings.mutedTextColor)
                    Text(settings.tr(.historyEmpty))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(settings.secondaryTextColor)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 5) {
                        ForEach(filteredClipboardItems) { item in
                            ClipboardRowView(
                                item: item,
                                settings: settings,
                                isCopied: state.copiedItemID == item.id,
                                isHovered: state.hoveredItemID == item.id,
                                onSelect: { selectClipboardItem(item) },
                                onTogglePin: { clipboardMonitor.togglePin(item) },
                                onDelete: { clipboardMonitor.remove(item) }
                            )
                            .onHover { hovering in
                                state.hoveredItemID = hovering
                                    ? item.id
                                    : (state.hoveredItemID == item.id ? nil : state.hoveredItemID)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }

    private func clearActiveTab() {
        switch state.activeTab {
        case .clipboard: clipboardMonitor.clear()
        case .files: shelfService.clear()
        case .bunny: bunnyService.clearHistory()
        case .text: textService.clear()
        case .converter, .focus: break
        }
    }

    private func selectClipboardItem(_ item: ClipboardItem) {
        clipboardMonitor.copyToPasteboard(item)
        state.copiedItemID = item.id

        let delay = max(0, settings.copyCloseDelay)
        if settings.collapseAfterCopy && delay <= 0.01 {
            onRequestCollapse()
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + max(0.15, delay)) {
            if state.copiedItemID == item.id {
                state.copiedItemID = nil
            }
            if settings.collapseAfterCopy && delay > 0.01 {
                onRequestCollapse()
            }
        }
    }
}
