import SwiftUI

enum AnimationPreset: String, CaseIterable, Identifiable, Sendable {
    case smooth
    case snappy
    case bouncy
    case custom

    var id: String { rawValue }

    var localizationKey: L10nKey {
        switch self {
        case .smooth: return .presetSmooth
        case .snappy: return .presetSnappy
        case .bouncy: return .presetBouncy
        case .custom: return .presetCustomFem
        }
    }

    var defaultResponse: Double {
        switch self {
        case .smooth: return 0.45
        case .snappy: return 0.22
        case .bouncy: return 0.40
        case .custom: return 0.36
        }
    }

    var defaultDamping: Double {
        switch self {
        case .smooth: return 0.92
        case .snappy: return 0.84
        case .bouncy: return 0.56
        case .custom: return 0.76
        }
    }
}

enum SurfacePreset: String, CaseIterable, Identifiable, Sendable {
    case softNotch
    case graphite
    case pureBlack
    case light
    case custom

    var id: String { rawValue }

    var localizationKey: L10nKey {
        switch self {
        case .softNotch: return .surfaceSoftNotch
        case .graphite: return .surfaceGraphite
        case .pureBlack: return .surfacePureBlack
        case .light: return .surfaceLight
        case .custom: return .presetCustomFem
        }
    }

    var isLight: Bool {
        self == .light
    }

    var brightness: Double {
        switch self {
        case .softNotch: return 0.045
        case .graphite: return 0.09
        case .pureBlack: return 0.0
        case .light: return 0.92
        case .custom: return 0.05
        }
    }

    var cardOpacity: Double {
        switch self {
        case .softNotch: return 0.055
        case .graphite: return 0.075
        case .pureBlack: return 0.06
        case .light: return 0.055
        case .custom: return 0.06
        }
    }

    var defaultTopColor: RGBAColor {
        switch self {
        case .softNotch: return RGBAColor(red: 0.025, green: 0.025, blue: 0.030, alpha: 1)
        case .graphite: return RGBAColor(red: 0.060, green: 0.060, blue: 0.068, alpha: 1)
        case .pureBlack: return RGBAColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 1)
        case .light: return RGBAColor(red: 0.94, green: 0.94, blue: 0.96, alpha: 0.98)
        case .custom: return RGBAColor(red: 0.04, green: 0.04, blue: 0.05, alpha: 1)
        }
    }

    var defaultBottomColor: RGBAColor {
        switch self {
        case .softNotch: return RGBAColor(red: 0.045, green: 0.045, blue: 0.055, alpha: 1)
        case .graphite: return RGBAColor(red: 0.090, green: 0.090, blue: 0.102, alpha: 1)
        case .pureBlack: return RGBAColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 1)
        case .light: return RGBAColor(red: 0.89, green: 0.89, blue: 0.92, alpha: 0.98)
        case .custom: return RGBAColor(red: 0.07, green: 0.07, blue: 0.085, alpha: 1)
        }
    }

    var defaultCardColor: RGBAColor {
        switch self {
        case .light: return RGBAColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.055)
        default: return RGBAColor(red: 1.0, green: 1.0, blue: 1.0, alpha: cardOpacity)
        }
    }

    var defaultPrimaryTextColor: RGBAColor {
        switch self {
        case .light: return RGBAColor(red: 0.11, green: 0.11, blue: 0.13, alpha: 0.90)
        default: return RGBAColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.78)
        }
    }

    var defaultSecondaryTextColor: RGBAColor {
        switch self {
        case .light: return RGBAColor(red: 0.18, green: 0.18, blue: 0.22, alpha: 0.56)
        default: return RGBAColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.42)
        }
    }

    var defaultBorderColor: RGBAColor {
        switch self {
        case .light: return RGBAColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.10)
        default: return RGBAColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.065)
        }
    }
}

enum AccentPreset: String, CaseIterable, Identifiable, Sendable {
    case neutral
    case blue
    case mint
    case amber
    case lavender
    case custom

    var id: String { rawValue }

    var localizationKey: L10nKey {
        switch self {
        case .neutral: return .accentNeutral
        case .blue: return .accentBlue
        case .mint: return .accentMint
        case .amber: return .accentAmber
        case .lavender: return .accentLavender
        case .custom: return .presetCustomMasc
        }
    }

    var color: Color {
        switch self {
        case .neutral: return Color(white: 0.72)
        case .blue: return Color(red: 0.48, green: 0.67, blue: 0.90)
        case .mint: return Color(red: 0.47, green: 0.78, blue: 0.68)
        case .amber: return Color(red: 0.86, green: 0.72, blue: 0.48)
        case .lavender: return Color(red: 0.69, green: 0.62, blue: 0.88)
        case .custom: return Color(red: 0.56, green: 0.71, blue: 0.94)
        }
    }

    static let quickPalette: [Color] = [
        Color(red: 0.90, green: 0.48, blue: 0.48),
        Color(red: 0.92, green: 0.65, blue: 0.42),
        Color(red: 0.86, green: 0.78, blue: 0.44),
        Color(red: 0.50, green: 0.80, blue: 0.62),
        Color(red: 0.45, green: 0.76, blue: 0.82),
        Color(red: 0.48, green: 0.67, blue: 0.90),
        Color(red: 0.69, green: 0.62, blue: 0.88),
        Color(red: 0.86, green: 0.55, blue: 0.74)
    ]
}

enum GlowColorMode: String, CaseIterable, Identifiable, Sendable {
    case accent
    case custom
    case gradient

    var id: String { rawValue }

    var localizationKey: L10nKey {
        switch self {
        case .accent: return .glowAccent
        case .custom: return .presetCustomMasc
        case .gradient: return .glowGradient
        }
    }
}

enum ContourVisibilityMode: String, CaseIterable, Identifiable, Sendable {
    case both
    case expandedOnly
    case collapsedOnly

    var id: String { rawValue }

    var localizationKey: L10nKey {
        switch self {
        case .both: return .contourBoth
        case .expandedOnly: return .contourExpanded
        case .collapsedOnly: return .contourCollapsed
        }
    }
}

enum ContourLineStyle: String, CaseIterable, Identifiable, Sendable {
    case solid
    case dashed

    var id: String { rawValue }

    var localizationKey: L10nKey {
        switch self {
        case .solid: return .lineSolid
        case .dashed: return .lineDashed
        }
    }
}
