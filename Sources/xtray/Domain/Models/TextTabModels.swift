import Foundation

/// Supported language codes for local ASR (tinyasr) and translation (tinytranslate).
enum TextLanguage: String, CaseIterable, Identifiable, Sendable {
    case auto
    case en
    case ru
    case de
    case fr
    case es
    case it
    case pt
    case uk
    case zh
    case ja
    case ko

    var id: String { rawValue }

    var shortCode: String {
        switch self {
        case .auto: return "AUTO"
        default: return rawValue.uppercased()
        }
    }

    var displayName: String {
        switch self {
        case .auto: return "Auto"
        case .en: return "English"
        case .ru: return "Русский"
        case .de: return "Deutsch"
        case .fr: return "Français"
        case .es: return "Español"
        case .it: return "Italiano"
        case .pt: return "Português"
        case .uk: return "Українська"
        case .zh: return "中文"
        case .ja: return "日本語"
        case .ko: return "한국어"
        }
    }

    /// Languages valid as a translation target (excludes `.auto`).
    static var targetCases: [TextLanguage] {
        allCases.filter { $0 != .auto }
    }
}

enum TextModelKind: String, CaseIterable, Identifiable, Sendable {
    case tinyasr
    case tinytranslate

    var id: String { rawValue }

    var repositoryURL: URL {
        switch self {
        case .tinyasr:
            return URL(string: "https://github.com/dkaraush/tinyasr")!
        case .tinytranslate:
            return URL(string: "https://github.com/dkaraush/tinytranslate")!
        }
    }

    var folderName: String { rawValue }
}

enum TextModelStatus: Equatable, Sendable {
    case notInstalled
    case downloading(progress: Double)
    case ready
    case failed(String)

    var isReady: Bool {
        if case .ready = self { return true }
        return false
    }
}

enum TextTabError: LocalizedError, Equatable, Sendable {
    case microphonePermissionDenied
    case modelNotInstalled(TextModelKind)
    case runtimeUnavailable(TextModelKind)
    case emptyAudio
    case emptyText
    case processFailed(String)

    var errorDescription: String? {
        switch self {
        case .microphonePermissionDenied:
            return "Microphone permission denied."
        case .modelNotInstalled(let kind):
            return "\(kind.rawValue) model is not installed yet."
        case .runtimeUnavailable(let kind):
            return "\(kind.rawValue) local runtime is not installed."
        case .emptyAudio:
            return "No audio captured."
        case .emptyText:
            return "Nothing to translate."
        case .processFailed(let message):
            return message
        }
    }
}
