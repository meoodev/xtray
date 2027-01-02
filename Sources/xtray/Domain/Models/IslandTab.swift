import Foundation

enum IslandTab: String, CaseIterable, Identifiable, Sendable {
    case clipboard
    case files
    case converter
    case focus
    case bunny
    case text

    var id: String { rawValue }

    var localizationKey: L10nKey {
        switch self {
        case .clipboard: return .tabClipboard
        case .files: return .tabFiles
        case .converter: return .tabConverter
        case .focus: return .tabFocus
        case .bunny: return .tabBunny
        case .text: return .tabText
        }
    }

    var systemImage: String {
        switch self {
        case .clipboard: return "doc.on.clipboard"
        case .files: return "folder"
        case .converter: return "arrow.left.arrow.right"
        case .focus: return "timer"
        case .bunny: return "hare"
        case .text: return "waveform.and.mic"
        }
    }
}
