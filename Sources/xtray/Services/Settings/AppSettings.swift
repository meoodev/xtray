import AppKit
import SwiftUI

@MainActor
final class AppSettings: ObservableObject {
    private let store: SettingsStoreProtocol

    private enum Keys {
        static let animationPreset = "animationPreset"
        static let springResponse = "springResponse"
        static let springDamping = "springDamping"
        static let useContentBlur = "useContentBlur"
        static let openOnHover = "openOnHover"
        static let hoverOpenDelay = "hoverOpenDelay"
        static let hoverCloseDelay = "hoverCloseDelay"
        static let extendedHoverZone = "extendedHoverZone"
        static let hideCompletelyWhenCollapsed = "hideCompletelyWhenCollapsed"
        static let collapseAfterCopy = "collapseAfterCopy"
        static let copyCloseDelay = "copyCloseDelay"
        static let swipeSensitivity = "swipeSensitivity"
        static let expandedWidth = "expandedWidth"
        static let expandedHeight = "expandedHeight"
        static let bottomCornerRadius = "bottomCornerRadius"
        static let surfacePreset = "surfacePreset"
        static let surfaceBrightness = "surfaceBrightness"
        static let textContrast = "textContrast"
        static let showShadow = "showShadow"
        static let shadowOpacity = "shadowOpacity"
        static let accentPreset = "accentPreset"
        static let customAccentRed = "customAccentRed"
        static let customAccentGreen = "customAccentGreen"
        static let customAccentBlue = "customAccentBlue"
        static let customTopColor = "customTopColor"
        static let customBottomColor = "customBottomColor"
        static let customCardColor = "customCardColor"
        static let customPrimaryTextColor = "customPrimaryTextColor"
        static let customSecondaryTextColor = "customSecondaryTextColor"
        static let customBorderColor = "customBorderColor"
        static let glowEnabled = "glowEnabled"
        static let contourVisibilityMode = "contourVisibilityMode"
        static let contourLineStyle = "contourLineStyle"
        static let contourTopFade = "contourTopFade"
        static let contourCornerOffset = "contourCornerOffset"
        static let glowWidth = "glowWidth"
        static let glowIntensity = "glowIntensity"
        static let glowColorMode = "glowColorMode"
        static let customGlowColor = "customGlowColor"
        static let contourGradientSecondColor = "contourGradientSecondColor"
        static let collapsedContourMatchesExpanded = "collapsedContourMatchesExpanded"
        static let customCollapsedContourColor = "customCollapsedContourColor"
        static let collapsedContourWidth = "collapsedContourWidth"
        static let collapsedContourIntensity = "collapsedContourIntensity"
        static let ambientTintEnabled = "ambientTintEnabled"
        static let ambientTintOpacity = "ambientTintOpacity"
        static let shelfCopyOnDragOut = "shelfCopyOnDragOut"
        static let shelfAutoRemoveOnDragOut = "shelfAutoRemoveOnDragOut"
        static let bunnyBaseURL = "bunnyBaseURL"
        static let bunnyModel = "bunnyModel"
        static let bunnySystemPrompt = "bunnySystemPrompt"
        static let bunnyTerminalEnabled = "bunnyTerminalEnabled"
        static let bunnyAutoRunCommands = "bunnyAutoRunCommands"
        static let bunnyThinkingEnabled = "bunnyThinkingEnabled"
        static let appLanguage = "appLanguage"
        static let autoCheckUpdates = "autoCheckUpdates"
        static let maxHistoryItems = "maxHistoryItems"
        static let pollInterval = "pollInterval"
        static let ignoreConcealed = "ignoreConcealed"
    }

    // MARK: - Animations
    @Published var animationPreset: AnimationPreset {
        didSet {
            store.set(animationPreset.rawValue, forKey: Keys.animationPreset)
            if animationPreset != .custom {
                springResponse = animationPreset.defaultResponse
                springDamping = animationPreset.defaultDamping
            }
        }
    }
    @Published var springResponse: Double {
        didSet { store.set(springResponse, forKey: Keys.springResponse) }
    }
    @Published var springDamping: Double {
        didSet { store.set(springDamping, forKey: Keys.springDamping) }
    }
    @Published var useContentBlur: Bool {
        didSet { store.set(useContentBlur, forKey: Keys.useContentBlur) }
    }

    // MARK: - Behavior
    @Published var openOnHover: Bool {
        didSet { store.set(openOnHover, forKey: Keys.openOnHover) }
    }
    @Published var hoverOpenDelay: Double {
        didSet { store.set(hoverOpenDelay, forKey: Keys.hoverOpenDelay) }
    }
    @Published var hoverCloseDelay: Double {
        didSet { store.set(hoverCloseDelay, forKey: Keys.hoverCloseDelay) }
    }
    @Published var extendedHoverZone: Bool {
        didSet { store.set(extendedHoverZone, forKey: Keys.extendedHoverZone) }
    }
    @Published var hideCompletelyWhenCollapsed: Bool {
        didSet { store.set(hideCompletelyWhenCollapsed, forKey: Keys.hideCompletelyWhenCollapsed) }
    }
    @Published var collapseAfterCopy: Bool {
        didSet { store.set(collapseAfterCopy, forKey: Keys.collapseAfterCopy) }
    }
    @Published var copyCloseDelay: Double {
        didSet { store.set(copyCloseDelay, forKey: Keys.copyCloseDelay) }
    }
    @Published var swipeSensitivity: Double {
        didSet { store.set(swipeSensitivity, forKey: Keys.swipeSensitivity) }
    }

    // MARK: - Geometry
    @Published var expandedWidth: Double {
        didSet { store.set(expandedWidth, forKey: Keys.expandedWidth) }
    }
    @Published var expandedHeight: Double {
        didSet { store.set(expandedHeight, forKey: Keys.expandedHeight) }
    }
    @Published var bottomCornerRadius: Double {
        didSet { store.set(bottomCornerRadius, forKey: Keys.bottomCornerRadius) }
    }

    // MARK: - Appearance (tuned for non-OLED / LCD displays)
    @Published var surfacePreset: SurfacePreset {
        didSet {
            store.set(surfacePreset.rawValue, forKey: Keys.surfacePreset)
            if surfacePreset != .custom {
                surfaceBrightness = surfacePreset.brightness
                customTopColor = surfacePreset.defaultTopColor
                customBottomColor = surfacePreset.defaultBottomColor
                customCardColor = surfacePreset.defaultCardColor
                customPrimaryTextColor = surfacePreset.defaultPrimaryTextColor
                customSecondaryTextColor = surfacePreset.defaultSecondaryTextColor
                customBorderColor = surfacePreset.defaultBorderColor
                textContrast = surfacePreset.defaultPrimaryTextColor.alpha
            }
        }
    }
    @Published var customTopColor: RGBAColor {
        didSet { store.set(customTopColor.storageString, forKey: Keys.customTopColor) }
    }
    @Published var customBottomColor: RGBAColor {
        didSet { store.set(customBottomColor.storageString, forKey: Keys.customBottomColor) }
    }
    @Published var customCardColor: RGBAColor {
        didSet { store.set(customCardColor.storageString, forKey: Keys.customCardColor) }
    }
    @Published var customPrimaryTextColor: RGBAColor {
        didSet { store.set(customPrimaryTextColor.storageString, forKey: Keys.customPrimaryTextColor) }
    }
    @Published var customSecondaryTextColor: RGBAColor {
        didSet { store.set(customSecondaryTextColor.storageString, forKey: Keys.customSecondaryTextColor) }
    }
    @Published var customBorderColor: RGBAColor {
        didSet { store.set(customBorderColor.storageString, forKey: Keys.customBorderColor) }
    }

    // MARK: - Visual Effects (Contour Stroke & Ambient Tint)
    @Published var glowEnabled: Bool {
        didSet { store.set(glowEnabled, forKey: Keys.glowEnabled) }
    }
    @Published var contourVisibilityMode: ContourVisibilityMode {
        didSet { store.set(contourVisibilityMode.rawValue, forKey: Keys.contourVisibilityMode) }
    }
    @Published var contourLineStyle: ContourLineStyle {
        didSet { store.set(contourLineStyle.rawValue, forKey: Keys.contourLineStyle) }
    }
    @Published var contourTopFade: Bool {
        didSet { store.set(contourTopFade, forKey: Keys.contourTopFade) }
    }
    @Published var contourCornerOffset: Double {
        didSet { store.set(contourCornerOffset, forKey: Keys.contourCornerOffset) }
    }
    @Published var glowWidth: Double {
        didSet { store.set(glowWidth, forKey: Keys.glowWidth) }
    }
    @Published var glowIntensity: Double {
        didSet { store.set(glowIntensity, forKey: Keys.glowIntensity) }
    }
    @Published var glowColorMode: GlowColorMode {
        didSet { store.set(glowColorMode.rawValue, forKey: Keys.glowColorMode) }
    }
    @Published var customGlowColor: RGBAColor {
        didSet { store.set(customGlowColor.storageString, forKey: Keys.customGlowColor) }
    }
    @Published var contourGradientSecondColor: RGBAColor {
        didSet { store.set(contourGradientSecondColor.storageString, forKey: Keys.contourGradientSecondColor) }
    }
    @Published var collapsedContourMatchesExpanded: Bool {
        didSet { store.set(collapsedContourMatchesExpanded, forKey: Keys.collapsedContourMatchesExpanded) }
    }
    @Published var customCollapsedContourColor: RGBAColor {
        didSet { store.set(customCollapsedContourColor.storageString, forKey: Keys.customCollapsedContourColor) }
    }
    @Published var collapsedContourWidth: Double {
        didSet { store.set(collapsedContourWidth, forKey: Keys.collapsedContourWidth) }
    }
    @Published var collapsedContourIntensity: Double {
        didSet { store.set(collapsedContourIntensity, forKey: Keys.collapsedContourIntensity) }
    }
    @Published var ambientTintEnabled: Bool {
        didSet { store.set(ambientTintEnabled, forKey: Keys.ambientTintEnabled) }
    }
    @Published var ambientTintOpacity: Double {
        didSet { store.set(ambientTintOpacity, forKey: Keys.ambientTintOpacity) }
    }

    // MARK: - File Shelf
    @Published var shelfCopyOnDragOut: Bool {
        didSet { store.set(shelfCopyOnDragOut, forKey: Keys.shelfCopyOnDragOut) }
    }
    @Published var shelfAutoRemoveOnDragOut: Bool {
        didSet { store.set(shelfAutoRemoveOnDragOut, forKey: Keys.shelfAutoRemoveOnDragOut) }
    }

    // MARK: - Bunny AI Assistant (API key stored in macOS Keychain)
    @Published var bunnyBaseURL: String {
        didSet { store.set(bunnyBaseURL, forKey: Keys.bunnyBaseURL) }
    }
    @Published var bunnyModel: String {
        didSet { store.set(bunnyModel, forKey: Keys.bunnyModel) }
    }
    @Published var bunnySystemPrompt: String {
        didSet { store.set(bunnySystemPrompt, forKey: Keys.bunnySystemPrompt) }
    }
    @Published var bunnyAPIKey: String {
        didSet { KeychainHelper.save(bunnyAPIKey) }
    }
    @Published var bunnyTerminalEnabled: Bool {
        didSet { store.set(bunnyTerminalEnabled, forKey: Keys.bunnyTerminalEnabled) }
    }
    static let defaultBunnySystemPrompt = """
    You are Bunny — a fast, concise assistant inside a macOS notch island for small tasks: \
    organizing files and folders, checking disk space, and giving brief explanations or tips.

    Rules:
    - Reply briefly and clearly (usually 1–3 sentences, no fluff or intros).
    - Solve the task in minimal steps: prefer ONE clean compound command over a dozen small ones.
    - Always ask for confirmation before destructive actions (such as deleting files with rm).
    - Use safe zsh commands for files and folders (e.g., mkdir -p and mv -n to avoid overwriting existing files).
    - Reply in the same language the user writes in.
    - When finished, briefly state the result.
    """

    @Published var bunnyAutoRunCommands: Bool {
        didSet { store.set(bunnyAutoRunCommands, forKey: Keys.bunnyAutoRunCommands) }
    }
    @Published var bunnyThinkingEnabled: Bool {
        didSet { store.set(bunnyThinkingEnabled, forKey: Keys.bunnyThinkingEnabled) }
    }
    @Published var appLanguage: AppLanguage {
        didSet { store.set(appLanguage.rawValue, forKey: Keys.appLanguage) }
    }
    @Published var autoCheckUpdates: Bool {
        didSet { store.set(autoCheckUpdates, forKey: Keys.autoCheckUpdates) }
    }

    func tr(_ key: L10nKey) -> String {
        L10n.string(for: key, language: appLanguage)
    }
    @Published var surfaceBrightness: Double {
        didSet { store.set(surfaceBrightness, forKey: Keys.surfaceBrightness) }
    }
    @Published var textContrast: Double {
        didSet { store.set(textContrast, forKey: Keys.textContrast) }
    }
    @Published var showShadow: Bool {
        didSet { store.set(showShadow, forKey: Keys.showShadow) }
    }
    @Published var shadowOpacity: Double {
        didSet { store.set(shadowOpacity, forKey: Keys.shadowOpacity) }
    }
    @Published var accentPreset: AccentPreset {
        didSet { store.set(accentPreset.rawValue, forKey: Keys.accentPreset) }
    }
    @Published var customAccentRed: Double {
        didSet { store.set(customAccentRed, forKey: Keys.customAccentRed) }
    }
    @Published var customAccentGreen: Double {
        didSet { store.set(customAccentGreen, forKey: Keys.customAccentGreen) }
    }
    @Published var customAccentBlue: Double {
        didSet { store.set(customAccentBlue, forKey: Keys.customAccentBlue) }
    }

    // MARK: - Clipboard
    @Published var maxHistoryItems: Int {
        didSet { store.set(maxHistoryItems, forKey: Keys.maxHistoryItems) }
    }
    @Published var pollInterval: Double {
        didSet { store.set(pollInterval, forKey: Keys.pollInterval) }
    }
    @Published var ignoreConcealed: Bool {
        didSet { store.set(ignoreConcealed, forKey: Keys.ignoreConcealed) }
    }

    init(store: SettingsStoreProtocol = UserDefaultsSettingsStore()) {
        self.store = store

        let animRaw = store.string(forKey: Keys.animationPreset) ?? AnimationPreset.smooth.rawValue
        let animPreset = AnimationPreset(rawValue: animRaw) ?? .smooth
        self.animationPreset = animPreset
        self.springResponse = store.double(forKey: Keys.springResponse) ?? animPreset.defaultResponse
        self.springDamping = store.double(forKey: Keys.springDamping) ?? animPreset.defaultDamping
        self.useContentBlur = store.bool(forKey: Keys.useContentBlur) ?? true

        self.openOnHover = store.bool(forKey: Keys.openOnHover) ?? true
        self.hoverOpenDelay = store.double(forKey: Keys.hoverOpenDelay) ?? 0.12
        self.hoverCloseDelay = store.double(forKey: Keys.hoverCloseDelay) ?? 0.22
        self.extendedHoverZone = store.bool(forKey: Keys.extendedHoverZone) ?? true
        self.hideCompletelyWhenCollapsed = store.bool(forKey: Keys.hideCompletelyWhenCollapsed) ?? true
        self.collapseAfterCopy = store.bool(forKey: Keys.collapseAfterCopy) ?? true
        self.copyCloseDelay = store.double(forKey: Keys.copyCloseDelay) ?? 0.15
        self.swipeSensitivity = store.double(forKey: Keys.swipeSensitivity) ?? 1.0

        self.expandedWidth = store.double(forKey: Keys.expandedWidth) ?? 420
        self.expandedHeight = store.double(forKey: Keys.expandedHeight) ?? 310
        self.bottomCornerRadius = store.double(forKey: Keys.bottomCornerRadius) ?? 22

        let surfRaw = store.string(forKey: Keys.surfacePreset) ?? SurfacePreset.softNotch.rawValue
        let surfPreset = SurfacePreset(rawValue: surfRaw) ?? .softNotch
        self.surfacePreset = surfPreset
        self.surfaceBrightness = store.double(forKey: Keys.surfaceBrightness) ?? surfPreset.brightness
        self.textContrast = store.double(forKey: Keys.textContrast) ?? 0.78
        self.customTopColor = RGBAColor.parse(store.string(forKey: Keys.customTopColor)) ?? surfPreset.defaultTopColor
        self.customBottomColor = RGBAColor.parse(store.string(forKey: Keys.customBottomColor)) ?? surfPreset.defaultBottomColor
        self.customCardColor = RGBAColor.parse(store.string(forKey: Keys.customCardColor)) ?? surfPreset.defaultCardColor
        self.customPrimaryTextColor = RGBAColor.parse(store.string(forKey: Keys.customPrimaryTextColor)) ?? surfPreset.defaultPrimaryTextColor
        self.customSecondaryTextColor = RGBAColor.parse(store.string(forKey: Keys.customSecondaryTextColor)) ?? surfPreset.defaultSecondaryTextColor
        self.customBorderColor = RGBAColor.parse(store.string(forKey: Keys.customBorderColor)) ?? surfPreset.defaultBorderColor

        self.glowEnabled = store.bool(forKey: Keys.glowEnabled) ?? true
        let visRaw = store.string(forKey: Keys.contourVisibilityMode) ?? ContourVisibilityMode.both.rawValue
        self.contourVisibilityMode = ContourVisibilityMode(rawValue: visRaw) ?? .both
        let styleRaw = store.string(forKey: Keys.contourLineStyle) ?? ContourLineStyle.solid.rawValue
        self.contourLineStyle = ContourLineStyle(rawValue: styleRaw) ?? .solid
        self.contourTopFade = store.bool(forKey: Keys.contourTopFade) ?? true
        self.contourCornerOffset = store.double(forKey: Keys.contourCornerOffset) ?? 1.0
        self.glowWidth = store.double(forKey: Keys.glowWidth) ?? 1.2
        self.glowIntensity = store.double(forKey: Keys.glowIntensity) ?? 0.55
        let glowModeRaw = store.string(forKey: Keys.glowColorMode) ?? GlowColorMode.accent.rawValue
        self.glowColorMode = GlowColorMode(rawValue: glowModeRaw) ?? .accent
        self.customGlowColor = RGBAColor.parse(store.string(forKey: Keys.customGlowColor))
            ?? RGBAColor(red: 0.48, green: 0.67, blue: 0.90, alpha: 1)
        self.contourGradientSecondColor = RGBAColor.parse(store.string(forKey: Keys.contourGradientSecondColor))
            ?? RGBAColor(red: 0.69, green: 0.62, blue: 0.88, alpha: 1)
        self.collapsedContourMatchesExpanded = store.bool(forKey: Keys.collapsedContourMatchesExpanded) ?? true
        self.customCollapsedContourColor = RGBAColor.parse(store.string(forKey: Keys.customCollapsedContourColor))
            ?? RGBAColor(red: 0.48, green: 0.67, blue: 0.90, alpha: 1)
        self.collapsedContourWidth = store.double(forKey: Keys.collapsedContourWidth) ?? 1.0
        self.collapsedContourIntensity = store.double(forKey: Keys.collapsedContourIntensity) ?? 0.65
        self.ambientTintEnabled = store.bool(forKey: Keys.ambientTintEnabled) ?? true
        self.ambientTintOpacity = store.double(forKey: Keys.ambientTintOpacity) ?? 0.12

        self.shelfCopyOnDragOut = store.bool(forKey: Keys.shelfCopyOnDragOut) ?? false
        self.shelfAutoRemoveOnDragOut = store.bool(forKey: Keys.shelfAutoRemoveOnDragOut) ?? false

        self.bunnyBaseURL = store.string(forKey: Keys.bunnyBaseURL) ?? "https://api.openai.com/v1"
        self.bunnyModel = store.string(forKey: Keys.bunnyModel) ?? "gpt-4o-mini"
        self.bunnySystemPrompt = store.string(forKey: Keys.bunnySystemPrompt) ?? Self.defaultBunnySystemPrompt
        self.bunnyAPIKey = KeychainHelper.load()
        self.bunnyTerminalEnabled = store.bool(forKey: Keys.bunnyTerminalEnabled) ?? true
        self.bunnyAutoRunCommands = store.bool(forKey: Keys.bunnyAutoRunCommands) ?? false
        self.bunnyThinkingEnabled = store.bool(forKey: Keys.bunnyThinkingEnabled) ?? false
        let langRaw = store.string(forKey: Keys.appLanguage) ?? AppLanguage.ru.rawValue
        self.appLanguage = AppLanguage(rawValue: langRaw) ?? .ru
        self.autoCheckUpdates = store.bool(forKey: Keys.autoCheckUpdates) ?? true
        self.showShadow = store.bool(forKey: Keys.showShadow) ?? true
        self.shadowOpacity = store.double(forKey: Keys.shadowOpacity) ?? 0.36

        let accentRaw = store.string(forKey: Keys.accentPreset) ?? AccentPreset.blue.rawValue
        self.accentPreset = AccentPreset(rawValue: accentRaw) ?? .blue
        self.customAccentRed = store.double(forKey: Keys.customAccentRed) ?? 0.56
        self.customAccentGreen = store.double(forKey: Keys.customAccentGreen) ?? 0.71
        self.customAccentBlue = store.double(forKey: Keys.customAccentBlue) ?? 0.94

        self.maxHistoryItems = store.int(forKey: Keys.maxHistoryItems) ?? 50
        self.pollInterval = store.double(forKey: Keys.pollInterval) ?? 0.35
        self.ignoreConcealed = store.bool(forKey: Keys.ignoreConcealed) ?? true
    }

    // MARK: - Derived Tokens
    var geometryConfig: NotchGeometryConfig {
        NotchGeometryConfig(
            expandedWidth: CGFloat(expandedWidth),
            expandedHeight: CGFloat(expandedHeight),
            extendedHoverZone: extendedHoverZone
        )
    }

    var openAnimation: Animation {
        .spring(response: springResponse, dampingFraction: springDamping)
    }

    var closeAnimation: Animation {
        .spring(
            response: max(0.18, springResponse * 0.85),
            dampingFraction: min(1.0, max(0.75, springDamping + 0.08))
        )
    }

    var isLightTheme: Bool {
        if surfacePreset == .light { return true }
        if surfacePreset == .custom { return customBottomColor.luminance > 0.55 }
        return false
    }

    var surfaceTopColor: Color {
        if surfacePreset == .custom || surfacePreset == .light {
            return customTopColor.color
        }
        return Color(
            red: surfaceBrightness * 0.55,
            green: surfaceBrightness * 0.55,
            blue: surfaceBrightness * 0.62
        )
    }

    var surfaceBottomColor: Color {
        if surfacePreset == .custom || surfacePreset == .light {
            return customBottomColor.color
        }
        return Color(
            red: surfaceBrightness,
            green: surfaceBrightness,
            blue: surfaceBrightness + 0.012
        )
    }

    var cardBackground: Color {
        if surfacePreset == .custom || surfacePreset == .light {
            return customCardColor.color
        }
        return Color.white.opacity(surfacePreset.cardOpacity)
    }

    var cardHoverBackground: Color {
        if isLightTheme {
            return Color.black.opacity(min(0.18, customCardColor.alpha + 0.045))
        }
        if surfacePreset == .custom {
            return Color.white.opacity(min(0.26, customCardColor.alpha + 0.045))
        }
        return Color.white.opacity(surfacePreset.cardOpacity + 0.045)
    }

    var subtleBorderColor: Color {
        if surfacePreset == .custom || surfacePreset == .light {
            return customBorderColor.color
        }
        return Color.white.opacity(0.065)
    }

    var dividerColor: Color {
        isLightTheme ? Color.black.opacity(0.09) : Color.white.opacity(0.055)
    }

    var controlFillColor: Color {
        isLightTheme ? Color.black.opacity(0.065) : Color.white.opacity(0.075)
    }

    var dashedStrokeColor: Color {
        isLightTheme ? Color.black.opacity(0.14) : Color.white.opacity(0.10)
    }

    var accentColor: Color {
        if accentPreset == .custom {
            return Color(red: customAccentRed, green: customAccentGreen, blue: customAccentBlue)
        }
        return accentPreset.color
    }

    var effectiveGlowColor: Color {
        switch glowColorMode {
        case .accent, .gradient:
            return accentColor
        case .custom:
            return customGlowColor.color
        }
    }

    var glowSecondaryColor: Color {
        switch glowColorMode {
        case .gradient:
            return contourGradientSecondColor.color
        case .accent:
            return accentColor
        case .custom:
            return customGlowColor.color
        }
    }

    func setCustomAccentColor(_ color: Color) {
        guard let nsColor = NSColor(color).usingColorSpace(.sRGB) else { return }
        customAccentRed = Double(nsColor.redComponent)
        customAccentGreen = Double(nsColor.greenComponent)
        customAccentBlue = Double(nsColor.blueComponent)
        accentPreset = .custom
    }

    func updateCustomColor(_ keyPath: ReferenceWritableKeyPath<AppSettings, RGBAColor>, to color: Color) {
        self[keyPath: keyPath] = RGBAColor(color: color)
        if surfacePreset != .custom {
            surfacePreset = .custom
        }
    }

    var primaryTextColor: Color {
        if surfacePreset == .custom || surfacePreset == .light {
            return customPrimaryTextColor.color
        }
        return Color.white.opacity(textContrast)
    }

    var secondaryTextColor: Color {
        if surfacePreset == .custom || surfacePreset == .light {
            return customSecondaryTextColor.color
        }
        return Color.white.opacity(max(0.28, textContrast * 0.52))
    }

    var mutedTextColor: Color {
        if surfacePreset == .custom || surfacePreset == .light {
            return customSecondaryTextColor.color.opacity(0.75)
        }
        return Color.white.opacity(max(0.22, textContrast * 0.38))
    }

    func resetToDefaults() {
        animationPreset = .smooth
        springResponse = AnimationPreset.smooth.defaultResponse
        springDamping = AnimationPreset.smooth.defaultDamping
        useContentBlur = true

        openOnHover = true
        hoverOpenDelay = 0.12
        hoverCloseDelay = 0.22
        extendedHoverZone = true
        hideCompletelyWhenCollapsed = true
        collapseAfterCopy = true
        copyCloseDelay = 0.15
        swipeSensitivity = 1.0

        expandedWidth = 420
        expandedHeight = 310
        bottomCornerRadius = 22

        surfacePreset = .softNotch
        surfaceBrightness = SurfacePreset.softNotch.brightness
        textContrast = 0.78
        showShadow = true
        shadowOpacity = 0.36
        accentPreset = .blue
        customAccentRed = 0.56
        customAccentGreen = 0.71
        customAccentBlue = 0.94

        maxHistoryItems = 50
        pollInterval = 0.35
        ignoreConcealed = true
        glowEnabled = true
        contourVisibilityMode = .both
        contourLineStyle = .solid
        contourTopFade = true
        contourCornerOffset = 1.0
        glowWidth = 1.2
        glowIntensity = 0.55
        glowColorMode = .accent
        customGlowColor = RGBAColor(red: 0.48, green: 0.67, blue: 0.90, alpha: 1)
        contourGradientSecondColor = RGBAColor(red: 0.69, green: 0.62, blue: 0.88, alpha: 1)
        collapsedContourMatchesExpanded = true
        customCollapsedContourColor = RGBAColor(red: 0.48, green: 0.67, blue: 0.90, alpha: 1)
        collapsedContourWidth = 1.0
        collapsedContourIntensity = 0.65
        ambientTintEnabled = true
        ambientTintOpacity = 0.12
        shelfCopyOnDragOut = false
        shelfAutoRemoveOnDragOut = false
        bunnyBaseURL = "https://api.openai.com/v1"
        bunnyModel = "gpt-4o-mini"
        bunnySystemPrompt = Self.defaultBunnySystemPrompt
        bunnyTerminalEnabled = true
        bunnyAutoRunCommands = false
        bunnyThinkingEnabled = false
        autoCheckUpdates = true
    }

    func exportBunnyConfig(includeAPIKey: Bool = false) -> BunnyConfig {
        BunnyConfig(
            baseURL: bunnyBaseURL,
            model: bunnyModel,
            systemPrompt: bunnySystemPrompt,
            terminalEnabled: bunnyTerminalEnabled,
            autoRunCommands: bunnyAutoRunCommands,
            thinkingEnabled: bunnyThinkingEnabled,
            apiKey: includeAPIKey ? (bunnyAPIKey.isEmpty ? nil : bunnyAPIKey) : nil
        )
    }

    func applyBunnyConfig(_ config: BunnyConfig) {
        if let baseURL = config.baseURL?.trimmingCharacters(in: .whitespacesAndNewlines), !baseURL.isEmpty {
            bunnyBaseURL = baseURL
        }
        if let model = config.model?.trimmingCharacters(in: .whitespacesAndNewlines), !model.isEmpty {
            bunnyModel = model
        }
        if let prompt = config.systemPrompt {
            bunnySystemPrompt = prompt
        }
        if let terminalEnabled = config.terminalEnabled {
            bunnyTerminalEnabled = terminalEnabled
        }
        if let autoRunCommands = config.autoRunCommands {
            bunnyAutoRunCommands = autoRunCommands
        }
        if let thinkingEnabled = config.thinkingEnabled {
            bunnyThinkingEnabled = thinkingEnabled
        }
        if let apiKey = config.apiKey, !apiKey.isEmpty {
            bunnyAPIKey = apiKey
        }
    }
}
