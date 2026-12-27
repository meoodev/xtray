import AppKit
import SwiftUI
import UniformTypeIdentifiers

enum SettingsSection: String, CaseIterable, Identifiable {
    case general
    case animation
    case appearance
    case behavior
    case clipboard
    case files
    case bunny

    var id: String { rawValue }

    var localizationKey: L10nKey {
        switch self {
        case .general: return .settingsGeneral
        case .animation: return .settingsAnimation
        case .appearance: return .settingsAppearance
        case .behavior: return .settingsBehavior
        case .clipboard: return .settingsClipboard
        case .files: return .settingsFiles
        case .bunny: return .settingsBunny
        }
    }

    var systemImage: String {
        switch self {
        case .general: return "gearshape"
        case .animation: return "waveform.path.ecg"
        case .appearance: return "paintpalette"
        case .behavior: return "slider.horizontal.3"
        case .clipboard: return "doc.on.clipboard"
        case .files: return "folder"
        case .bunny: return "hare"
        }
    }
}

@MainActor
final class SettingsNavigationState: ObservableObject {
    @Published var selectedSection: SettingsSection = .general
    @Published var configStatusMessage: String?
}

struct SettingsView: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject var clipboardMonitor: ClipboardMonitor
    @ObservedObject var shelfService: FileShelfService
    @ObservedObject var updateService: UpdateService
    @ObservedObject var navigation: SettingsNavigationState
    let onToggleIsland: () -> Void

    var body: some View {
        ZStack {
            // Deep dark Liquid Glass backdrop
            VisualEffectBackground(material: .hudWindow, blendingMode: .behindWindow)
            Color.black.opacity(0.62)

            // Soft ambient top-left specular sheen
            RadialGradient(
                colors: [
                    settings.accentColor.opacity(0.11),
                    Color.clear
                ],
                center: .topLeading,
                startRadius: 10,
                endRadius: 340
            )
            .allowsHitTesting(false)

            HStack(spacing: 0) {
                sidebar
                    .frame(width: 196)
                    .frame(maxHeight: .infinity, alignment: .top)

                Rectangle()
                    .fill(Color.white.opacity(0.07))
                    .frame(width: 0.7)
                    .frame(maxHeight: .infinity)

                contentPane
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
        .ignoresSafeArea(.container, edges: .all)
        .frame(width: 640, height: 500)
        .preferredColorScheme(.dark)
    }

    // MARK: - Sidebar
    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Brand header (clear of traffic lights)
            HStack(spacing: 10) {
                Image(nsImage: AppIconGenerator.makeIcon(accentColor: settings.accentColor, size: 128))
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 28, height: 28)

                Text("xtray")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.92))
            }
            .padding(.top, 42)
            .padding(.horizontal, 16)
            .padding(.bottom, 22)

            VStack(spacing: 4) {
                ForEach(SettingsSection.allCases) { section in
                    sidebarItem(section)
                }
            }
            .padding(.horizontal, 10)

            Spacer()

            VStack(spacing: 8) {
                Button(action: onToggleIsland) {
                    HStack(spacing: 6) {
                        Image(systemName: "rectangle.topthird.inset.filled")
                            .font(.system(size: 11, weight: .medium))
                        Text(settings.tr(.openIsland))
                            .font(.system(size: 11.5, weight: .medium))
                    }
                    .foregroundStyle(Color.white.opacity(0.92))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(settings.accentColor.opacity(0.24))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.26),
                                        Color.white.opacity(0.06)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 0.7
                            )
                    )
                    .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(14)
        }
        .background(Color.black.opacity(0.28))
    }

    private func sidebarItem(_ section: SettingsSection) -> some View {
        let isSelected = navigation.selectedSection == section
        return Button {
            withAnimation(UITheme.controlAnimation) {
                navigation.selectedSection = section
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: section.systemImage)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(isSelected ? settings.accentColor : Color.white.opacity(0.48))
                    .frame(width: 18)

                Text(settings.tr(section.localizationKey))
                    .font(.system(size: 12.5, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Color.white.opacity(0.94) : Color.white.opacity(0.62))

                Spacer()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                Group {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.white.opacity(0.085))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(
                                        LinearGradient(
                                            colors: [
                                                Color.white.opacity(0.20),
                                                Color.white.opacity(0.04)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 0.7
                                    )
                            )
                    }
                }
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Content Pane
    private var contentPane: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(settings.tr(navigation.selectedSection.localizationKey))
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.94))
                    .padding(.top, 8)

                switch navigation.selectedSection {
                case .general:
                    generalSection
                case .animation:
                    animationSection
                case .appearance:
                    appearanceSection
                case .behavior:
                    behaviorSection
                case .clipboard:
                    clipboardSection
                case .files:
                    filesSection
                case .bunny:
                    bunnySection
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 28)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
    }

    // MARK: - General
    private var generalSection: some View {
        VStack(spacing: 16) {
            GlassCard(title: settings.tr(.language)) {
                GlassSegmentedPicker(
                    options: AppLanguage.allCases,
                    selection: $settings.appLanguage,
                    title: \.title,
                    accentColor: settings.accentColor
                )
                .padding(.vertical, 6)
            }

            GlassCard(title: settings.tr(.sectionConfig)) {
                GlassRow(title: navigation.configStatusMessage ?? settings.tr(.configFileLabel)) {
                    HStack(spacing: 8) {
                        Button {
                            importBunnyConfig()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "square.and.arrow.down")
                                    .font(.system(size: 10))
                                Text(settings.tr(.importAction))
                                    .font(.system(size: 11.5, weight: .medium))
                            }
                            .foregroundStyle(Color.white.opacity(0.88))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: UITheme.controlRadius, style: .continuous))
                            .contentShape(RoundedRectangle(cornerRadius: UITheme.controlRadius, style: .continuous))
                        }
                        .buttonStyle(.plain)

                        Button {
                            exportBunnyConfig()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "square.and.arrow.up")
                                    .font(.system(size: 10))
                                Text(settings.tr(.exportAction))
                                    .font(.system(size: 11.5, weight: .medium))
                            }
                            .foregroundStyle(Color.white.opacity(0.88))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(settings.accentColor.opacity(0.24), in: RoundedRectangle(cornerRadius: UITheme.controlRadius, style: .continuous))
                            .contentShape(RoundedRectangle(cornerRadius: UITheme.controlRadius, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            GlassCard(title: settings.tr(.sectionManagement)) {
                GlassRow(title: settings.tr(.resetAllSettings)) {
                    Button {
                        settings.resetToDefaults()
                        navigation.configStatusMessage = settings.tr(.configResetDone)
                    } label: {
                        Text(settings.tr(.reset))
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(Color.orange.opacity(0.92))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: UITheme.controlRadius, style: .continuous))
                            .contentShape(RoundedRectangle(cornerRadius: UITheme.controlRadius, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }

            GlassCard(title: settings.tr(.sectionUpdates)) {
                toggleRow(settings.tr(.autoCheckUpdates), isOn: Binding(
                    get: { settings.autoCheckUpdates },
                    set: { newValue in
                        settings.autoCheckUpdates = newValue
                        if newValue {
                            updateService.startPeriodicChecks()
                        } else {
                            updateService.stopPeriodicChecks()
                        }
                    }
                ))

                GlassDivider()

                GlassRow(title: updateStatusLabel) {
                    if let release = updateService.availableRelease {
                        Button {
                            updateService.installUpdate(release)
                        } label: {
                            Text("\(settings.tr(.installUpdate)) v\(release.version)")
                                .font(.system(size: 11.5, weight: .semibold))
                                .foregroundStyle(Color.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 5)
                                .background(settings.accentColor.opacity(0.85), in: RoundedRectangle(cornerRadius: UITheme.controlRadius, style: .continuous))
                                .contentShape(RoundedRectangle(cornerRadius: UITheme.controlRadius, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    } else {
                        Button {
                            updateService.checkForUpdates(manual: true)
                        } label: {
                            Text(settings.tr(.checkForUpdates))
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(updateService.isBusy ? Color.white.opacity(0.35) : Color.white.opacity(0.88))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 5)
                                .background(Color.white.opacity(updateService.isBusy ? 0.04 : 0.09), in: RoundedRectangle(cornerRadius: UITheme.controlRadius, style: .continuous))
                                .contentShape(RoundedRectangle(cornerRadius: UITheme.controlRadius, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .disabled(updateService.isBusy)
                    }
                }
            }

            GlassCard(title: settings.tr(.sectionAbout)) {
                GlassRow(title: "xtray") {
                    Text("v\(updateService.currentVersion) · macOS 14+")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(Color.white.opacity(0.45))
                }
            }
        }
    }

    private var updateStatusLabel: String {
        switch updateService.status {
        case .idle:
            return "v\(updateService.currentVersion)"
        case .checking:
            return settings.tr(.checkingUpdates)
        case .upToDate(let v):
            return "\(settings.tr(.upToDate)) (v\(v))"
        case .updateAvailable(let release):
            return "\(settings.tr(.updateAvailablePrefix)) v\(release.version)"
        case .downloading(let release):
            return "\(settings.tr(.downloadingUpdate)) v\(release.version)"
        case .installing(let release):
            return "\(settings.tr(.installingUpdate)) v\(release.version)"
        case .error(let msg):
            return "\(settings.tr(.updateErrorPrefix)) \(msg)"
        }
    }

    // MARK: - Animation
    private var animationSection: some View {
        VStack(spacing: 16) {
            GlassCard(title: settings.tr(.sectionSpring)) {
                VStack(spacing: 8) {
                    GlassSegmentedPicker(
                        options: AnimationPreset.allCases,
                        selection: $settings.animationPreset,
                        title: { settings.tr($0.localizationKey) },
                        accentColor: settings.accentColor
                    )
                    .padding(.vertical, 6)

                    GlassDivider()

                    GlassSliderRow(
                        title: settings.tr(.speed),
                        value: $settings.springResponse,
                        range: 0.16...0.65,
                        step: 0.01,
                        format: secondsFormat,
                        tint: settings.accentColor,
                        onUserChange: { settings.animationPreset = .custom }
                    )

                    GlassDivider()

                    GlassSliderRow(
                        title: settings.tr(.damping),
                        value: $settings.springDamping,
                        range: 0.55...1.0,
                        step: 0.01,
                        format: "%.2f",
                        tint: settings.accentColor,
                        onUserChange: { settings.animationPreset = .custom }
                    )

                    GlassDivider()

                    toggleRow(settings.tr(.contentAnimation), isOn: $settings.useContentBlur)
                }
            }

            GlassCard(title: settings.tr(.sectionShapeAndSize)) {
                GlassSliderRow(
                    title: settings.tr(.width),
                    value: $settings.expandedWidth,
                    range: 340...580,
                    step: 10,
                    format: "%.0f pt",
                    tint: settings.accentColor
                )

                GlassDivider()

                GlassSliderRow(
                    title: settings.tr(.height),
                    value: $settings.expandedHeight,
                    range: 220...480,
                    step: 10,
                    format: "%.0f pt",
                    tint: settings.accentColor
                )

                GlassDivider()

                GlassSliderRow(
                    title: settings.tr(.cornerRadius),
                    value: $settings.bottomCornerRadius,
                    range: 14...32,
                    step: 1,
                    format: "%.0f pt",
                    tint: settings.accentColor
                )
            }
        }
    }

    // MARK: - Appearance
    private var appearanceSection: some View {
        VStack(spacing: 16) {
            GlassCard(title: settings.tr(.sectionBackground)) {
                GlassRow(title: settings.tr(.theme)) {
                    NativePopupPicker(
                        options: SurfacePreset.allCases,
                        selection: $settings.surfacePreset,
                        title: { settings.tr($0.localizationKey) },
                        width: 170
                    )
                    .frame(width: 170, height: 26)
                }

                if settings.surfacePreset != .custom && settings.surfacePreset != .light {
                    GlassDivider()

                    GlassSliderRow(
                        title: settings.tr(.brightness),
                        value: $settings.surfaceBrightness,
                        range: 0.0...0.16,
                        step: 0.005,
                        format: "%.0f%%",
                        multiplier: 100,
                        tint: settings.accentColor,
                        onUserChange: { settings.surfacePreset = .custom }
                    )

                    GlassDivider()

                    GlassSliderRow(
                        title: settings.tr(.textContrast),
                        value: $settings.textContrast,
                        range: 0.50...1.0,
                        step: 0.02,
                        format: "%.0f%%",
                        multiplier: 100,
                        tint: settings.accentColor
                    )
                }
            }

            if settings.surfacePreset == .custom {
                GlassCard(title: settings.tr(.sectionIslandColors)) {
                    colorPickerRow(settings.tr(.colorTop), keyPath: \.customTopColor, supportsOpacity: true)
                    GlassDivider()
                    colorPickerRow(settings.tr(.colorBottom), keyPath: \.customBottomColor, supportsOpacity: true)
                    GlassDivider()
                    colorPickerRow(settings.tr(.colorCards), keyPath: \.customCardColor, supportsOpacity: true)
                    GlassDivider()
                    colorPickerRow(settings.tr(.colorPrimaryText), keyPath: \.customPrimaryTextColor, supportsOpacity: true)
                    GlassDivider()
                    colorPickerRow(settings.tr(.colorSecondaryText), keyPath: \.customSecondaryTextColor, supportsOpacity: true)
                    GlassDivider()
                    colorPickerRow(settings.tr(.colorBorder), keyPath: \.customBorderColor, supportsOpacity: true)
                }
            }

            GlassCard(title: settings.tr(.sectionAccent)) {
                GlassRow(title: settings.tr(.colorLabel)) {
                    NativePopupPicker(
                        options: AccentPreset.allCases,
                        selection: $settings.accentPreset,
                        title: { settings.tr($0.localizationKey) },
                        swatchColor: { preset in
                            NSColor(preset == .custom ? settings.accentColor : preset.color)
                        },
                        width: 170
                    )
                    .frame(width: 170, height: 26)
                }

                if settings.accentPreset == .custom {
                    GlassDivider()
                    GlassRow(title: settings.tr(.palette)) {
                        HStack(spacing: 8) {
                            ForEach(Array(AccentPreset.quickPalette.enumerated()), id: \.offset) { _, color in
                                Button {
                                    settings.setCustomAccentColor(color)
                                } label: {
                                    Circle()
                                        .fill(color)
                                        .frame(width: 18, height: 18)
                                        .overlay(
                                            Circle()
                                                .strokeBorder(Color.white.opacity(0.28), lineWidth: 0.8)
                                        )
                                }
                                .buttonStyle(.plain)
                            }

                            ColorPicker(
                                "",
                                selection: Binding(
                                    get: { settings.accentColor },
                                    set: { settings.setCustomAccentColor($0) }
                                ),
                                supportsOpacity: false
                            )
                            .labelsHidden()
                            .frame(width: 28)
                        }
                    }
                }
            }

            GlassCard(title: settings.tr(.sectionContour)) {
                toggleRow(settings.tr(.contour), isOn: $settings.glowEnabled)

                if settings.glowEnabled {
                    GlassDivider()

                    GlassSegmentedPicker(
                        options: ContourVisibilityMode.allCases,
                        selection: $settings.contourVisibilityMode,
                        title: { settings.tr($0.localizationKey) },
                        accentColor: settings.accentColor
                    )
                    .padding(.vertical, 6)

                    GlassDivider()

                    GlassSegmentedPicker(
                        options: GlowColorMode.allCases,
                        selection: $settings.glowColorMode,
                        title: { settings.tr($0.localizationKey) },
                        accentColor: settings.accentColor
                    )
                    .padding(.vertical, 6)

                    if settings.glowColorMode == .custom {
                        GlassDivider()
                        GlassRow(title: settings.tr(.contourColor)) {
                            ColorPicker(
                                "",
                                selection: Binding(
                                    get: { settings.customGlowColor.color },
                                    set: { settings.customGlowColor = RGBAColor(color: $0) }
                                ),
                                supportsOpacity: false
                            )
                            .labelsHidden()
                        }
                    } else if settings.glowColorMode == .gradient {
                        GlassDivider()
                        GlassRow(title: settings.tr(.secondColor)) {
                            ColorPicker(
                                "",
                                selection: Binding(
                                    get: { settings.contourGradientSecondColor.color },
                                    set: { settings.contourGradientSecondColor = RGBAColor(color: $0) }
                                ),
                                supportsOpacity: false
                            )
                            .labelsHidden()
                        }
                    }

                    GlassDivider()

                    GlassRow(title: settings.tr(.lineStyle)) {
                        GlassSegmentedPicker(
                            options: ContourLineStyle.allCases,
                            selection: $settings.contourLineStyle,
                            title: { settings.tr($0.localizationKey) },
                            accentColor: settings.accentColor
                        )
                        .frame(width: 170)
                    }

                    GlassDivider()

                    toggleRow(settings.tr(.topFade), isOn: $settings.contourTopFade)

                    if settings.contourVisibilityMode != .collapsedOnly {
                        GlassDivider()

                        GlassSliderRow(
                            title: settings.tr(.thicknessExpanded),
                            value: $settings.glowWidth,
                            range: 0.5...3.5,
                            step: 0.1,
                            format: "%.1f pt",
                            tint: settings.accentColor
                        )

                        GlassDivider()

                        GlassSliderRow(
                            title: settings.tr(.brightnessExpanded),
                            value: $settings.glowIntensity,
                            range: 0.1...1.0,
                            step: 0.02,
                            format: "%.0f%%",
                            multiplier: 100,
                            tint: settings.accentColor
                        )
                    }

                    if settings.contourVisibilityMode != .expandedOnly {
                        GlassDivider()

                        toggleRow(settings.tr(.colorMatchesExpanded), isOn: $settings.collapsedContourMatchesExpanded)

                        if !settings.collapsedContourMatchesExpanded {
                            GlassDivider()
                            GlassRow(title: settings.tr(.colorCollapsed)) {
                                ColorPicker(
                                    "",
                                    selection: Binding(
                                        get: { settings.customCollapsedContourColor.color },
                                        set: { settings.customCollapsedContourColor = RGBAColor(color: $0) }
                                    ),
                                    supportsOpacity: false
                                )
                                .labelsHidden()
                            }
                        }

                        GlassDivider()

                        GlassSliderRow(
                            title: settings.tr(.thicknessCollapsed),
                            value: $settings.collapsedContourWidth,
                            range: 0.5...3.5,
                            step: 0.1,
                            format: "%.1f pt",
                            tint: settings.accentColor
                        )

                        GlassDivider()

                        GlassSliderRow(
                            title: settings.tr(.brightnessCollapsed),
                            value: $settings.collapsedContourIntensity,
                            range: 0.05...1.0,
                            step: 0.02,
                            format: "%.0f%%",
                            multiplier: 100,
                            tint: settings.accentColor
                        )

                        GlassDivider()

                        GlassSliderRow(
                            title: settings.tr(.notchOffset),
                            value: $settings.contourCornerOffset,
                            range: 0.0...4.0,
                            step: 0.5,
                            format: "%.1f pt",
                            tint: settings.accentColor
                        )
                    }
                }

                GlassDivider()

                toggleRow(settings.tr(.ambientTint), isOn: $settings.ambientTintEnabled)

                if settings.ambientTintEnabled {
                    GlassDivider()
                    GlassSliderRow(
                        title: settings.tr(.tintStrength),
                        value: $settings.ambientTintOpacity,
                        range: 0.02...0.38,
                        step: 0.01,
                        format: "%.0f%%",
                        multiplier: 100,
                        tint: settings.accentColor
                    )
                }
            }

            GlassCard(title: settings.tr(.sectionShadow)) {
                toggleRow(settings.tr(.softShadow), isOn: $settings.showShadow)

                if settings.showShadow {
                    GlassDivider()
                    GlassSliderRow(
                        title: settings.tr(.intensity),
                        value: $settings.shadowOpacity,
                        range: 0.08...0.75,
                        step: 0.02,
                        format: "%.0f%%",
                        multiplier: 100,
                        tint: settings.accentColor
                    )
                }
            }

            // Live mini preview
            HStack(spacing: 10) {
                Image(systemName: "doc.on.clipboard")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(settings.accentColor)
                Text(settings.tr(.previewSample))
                    .font(.system(size: 12))
                    .foregroundStyle(settings.primaryTextColor)
                Spacer()
                Text(settings.tr(.timeNow))
                    .font(.system(size: 10, design: .rounded))
                    .foregroundStyle(settings.mutedTextColor)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(settings.cardBackground, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(10)
            .background(
                LinearGradient(
                    colors: [settings.surfaceTopColor, settings.surfaceBottomColor],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                in: RoundedRectangle(cornerRadius: 15, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .strokeBorder(settings.subtleBorderColor, lineWidth: 0.8)
            )
        }
    }

    // MARK: - Behavior
    private var behaviorSection: some View {
        VStack(spacing: 16) {
            GlassCard(title: settings.tr(.sectionHoverAndHide)) {
                toggleRow(settings.tr(.hideWhenCollapsed), isOn: $settings.hideCompletelyWhenCollapsed)

                GlassDivider()

                toggleRow(settings.tr(.extendedHoverZone), isOn: $settings.extendedHoverZone)

                GlassDivider()

                toggleRow(settings.tr(.openOnHover), isOn: $settings.openOnHover)

                if settings.openOnHover {
                    GlassDivider()
                    GlassSliderRow(
                        title: settings.tr(.openDelay),
                        value: $settings.hoverOpenDelay,
                        range: 0.0...0.8,
                        step: 0.02,
                        format: secondsFormat,
                        tint: settings.accentColor
                    )
                }

                GlassDivider()

                GlassSliderRow(
                    title: settings.tr(.closeDelay),
                    value: $settings.hoverCloseDelay,
                    range: 0.05...0.8,
                    step: 0.02,
                    format: secondsFormat,
                    tint: settings.accentColor
                )
            }

            GlassCard(title: settings.tr(.sectionNavigation)) {
                GlassSliderRow(
                    title: settings.tr(.swipeSensitivity),
                    value: $settings.swipeSensitivity,
                    range: 0.35...2.5,
                    step: 0.05,
                    format: "%.2f×",
                    tint: settings.accentColor
                )
            }

            GlassCard(title: settings.tr(.sectionAfterCopy)) {
                toggleRow(settings.tr(.autoCollapse), isOn: $settings.collapseAfterCopy)

                if settings.collapseAfterCopy {
                    GlassDivider()
                    GlassSliderRow(
                        title: settings.tr(.delay),
                        value: $settings.copyCloseDelay,
                        range: 0.0...0.8,
                        step: 0.02,
                        format: secondsFormat,
                        tint: settings.accentColor
                    )
                }
            }
        }
    }

    // MARK: - Clipboard
    private var clipboardSection: some View {
        VStack(spacing: 16) {
            GlassCard(title: settings.tr(.sectionHistory)) {
                GlassRow(title: settings.tr(.maxItems)) {
                    Stepper(
                        "\(settings.maxHistoryItems)",
                        value: $settings.maxHistoryItems,
                        in: 10...200,
                        step: 5
                    )
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(Color.white.opacity(0.84))
                }

                GlassDivider()

                GlassSliderRow(
                    title: settings.tr(.pollInterval),
                    value: $settings.pollInterval,
                    range: 0.15...1.5,
                    step: 0.05,
                    format: secondsFormat,
                    tint: settings.accentColor
                )

                GlassDivider()

                toggleRow(settings.tr(.ignorePasswords), isOn: $settings.ignoreConcealed)
            }

            GlassCard(title: settings.tr(.sectionStorage)) {
                storageClearRow(
                    title: "\(settings.tr(.savedItemsPrefix)) \(clipboardMonitor.items.count)",
                    isEmpty: clipboardMonitor.items.isEmpty,
                    action: clipboardMonitor.clear
                )
            }
        }
    }

    // MARK: - Files
    private var filesSection: some View {
        VStack(spacing: 16) {
            GlassCard(title: settings.tr(.sectionDragAndDrop)) {
                toggleRow(settings.tr(.alwaysCopy), isOn: $settings.shelfCopyOnDragOut)

                GlassDivider()

                toggleRow(settings.tr(.removeAfterDrag), isOn: $settings.shelfAutoRemoveOnDragOut)
            }

            GlassCard(title: settings.tr(.sectionStorage)) {
                storageClearRow(
                    title: "\(settings.tr(.shelfFilesPrefix)) \(shelfService.items.count)",
                    isEmpty: shelfService.items.isEmpty,
                    action: shelfService.clear
                )
            }
        }
    }

    // MARK: - Bunny
    private var bunnySection: some View {
        VStack(spacing: 16) {
            GlassCard(title: settings.tr(.sectionAPIConnection)) {
                apiTextFieldRow(title: "Base URL", placeholder: "https://api.openai.com/v1", text: $settings.bunnyBaseURL)
                GlassDivider()
                apiTextFieldRow(title: "API Key", placeholder: "sk-…", text: $settings.bunnyAPIKey, isSecure: true)
                GlassDivider()
                apiTextFieldRow(title: settings.tr(.modelLabel), placeholder: "gpt-4o-mini", text: $settings.bunnyModel)
            }

            GlassCard(title: settings.tr(.sectionPrompt)) {
                TextField(settings.tr(.systemPromptPlaceholder), text: $settings.bunnySystemPrompt, axis: .vertical)
                    .textFieldStyle(.plain)
                    .font(.system(size: 11.5))
                    .foregroundStyle(Color.white.opacity(0.86))
                    .lineLimit(2...5)
                    .padding(.vertical, 6)
            }

            GlassCard(title: settings.tr(.sectionWorkMode)) {
                toggleRow(settings.tr(.thinkingMode), isOn: $settings.bunnyThinkingEnabled)

                GlassDivider()

                toggleRow(settings.tr(.terminalAccess), isOn: $settings.bunnyTerminalEnabled)

                if settings.bunnyTerminalEnabled {
                    GlassDivider()
                    toggleRow(settings.tr(.autoRunCommands), isOn: $settings.bunnyAutoRunCommands)
                }
            }
        }
    }

    private func exportBunnyConfig() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "bunny-config.json"
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let data = try settings.exportBunnyConfig(includeAPIKey: false).encodedJSON()
            try data.write(to: url, options: .atomic)
            navigation.configStatusMessage = settings.tr(.configSaved)
        } catch {
            navigation.configStatusMessage = settings.tr(.configSaveError)
        }
    }

    private func importBunnyConfig() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false

        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let data = try Data(contentsOf: url)
            let config = try BunnyConfig.decode(from: data)
            settings.applyBunnyConfig(config)
            navigation.configStatusMessage = settings.tr(.configImported)
        } catch {
            navigation.configStatusMessage = settings.tr(.configInvalidFile)
        }
    }

    private var secondsFormat: String {
        "%.2f \(settings.tr(.unitSecondShort))"
    }

    private func toggleRow(_ title: String, isOn: Binding<Bool>) -> some View {
        GlassRow(title: title) {
            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
                .tint(settings.accentColor)
        }
    }

    private func storageClearRow(title: String, isEmpty: Bool, action: @escaping () -> Void) -> some View {
        GlassRow(title: title) {
            Button(action: action) {
                Text(settings.tr(.clear))
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(isEmpty ? Color.white.opacity(0.28) : Color.white.opacity(0.82))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(
                        RoundedRectangle(cornerRadius: UITheme.controlRadius, style: .continuous)
                            .fill(Color.white.opacity(isEmpty ? 0.03 : 0.09))
                    )
                    .contentShape(RoundedRectangle(cornerRadius: UITheme.controlRadius, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(isEmpty)
        }
    }

    private func apiTextFieldRow(
        title: String,
        placeholder: String,
        text: Binding<String>,
        isSecure: Bool = false
    ) -> some View {
        GlassRow(title: title) {
            Group {
                if isSecure {
                    SecureField(placeholder, text: text)
                } else {
                    TextField(placeholder, text: text)
                }
            }
            .textFieldStyle(.plain)
            .font(.system(size: 11.5, design: .monospaced))
            .foregroundStyle(Color.white.opacity(0.88))
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(Color.black.opacity(0.30), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.6)
            )
            .frame(width: 230)
        }
    }

    private func colorPickerRow(
        _ title: String,
        keyPath: ReferenceWritableKeyPath<AppSettings, RGBAColor>,
        supportsOpacity: Bool
    ) -> some View {
        GlassRow(title: title) {
            ColorPicker(
                "",
                selection: Binding(
                    get: { settings[keyPath: keyPath].color },
                    set: { settings.updateCustomColor(keyPath, to: $0) }
                ),
                supportsOpacity: supportsOpacity
            )
            .labelsHidden()
        }
    }
}
