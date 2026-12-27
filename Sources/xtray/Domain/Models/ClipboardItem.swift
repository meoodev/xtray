import AppKit
import Foundation

enum ClipboardItemKind: Equatable, Sendable {
    case text
    case color(RGBAColor)
    case image(Data)
}

struct ClipboardItem: Identifiable, Equatable, Sendable {
    let id: UUID
    let text: String
    let kind: ClipboardItemKind
    let copiedAt: Date
    var isPinned: Bool

    init(
        id: UUID = UUID(),
        text: String,
        kind: ClipboardItemKind = .text,
        copiedAt: Date = .now,
        isPinned: Bool = false
    ) {
        self.id = id
        self.text = text
        self.kind = kind
        self.copiedAt = copiedAt
        self.isPinned = isPinned
    }

    var preview: String {
        preview(language: .ru)
    }

    func preview(language: AppLanguage) -> String {
        switch kind {
        case .image:
            return text.isEmpty ? L10n.string(for: .clipboardImage, language: language) : text
        case .color:
            return text.trimmingCharacters(in: .whitespacesAndNewlines)
        case .text:
            return text
                .replacingOccurrences(of: "\r\n", with: " ")
                .replacingOccurrences(of: "\n", with: " ")
                .replacingOccurrences(of: "\t", with: " ")
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
    }

    var relativeTime: String {
        relativeTime(language: .ru)
    }

    func relativeTime(language: AppLanguage) -> String {
        let seconds = Int(Date.now.timeIntervalSince(copiedAt))
        if seconds < 10 { return L10n.string(for: .timeNow, language: language) }
        if seconds < 60 { return "\(seconds) \(L10n.string(for: .unitSecondShort, language: language))" }
        let minutes = seconds / 60
        if minutes < 60 { return "\(minutes) \(L10n.string(for: .unitMinuteShort, language: language))" }
        let hours = minutes / 60
        if hours < 24 { return "\(hours) \(L10n.string(for: .unitHourShort, language: language))" }
        return "\(hours / 24) \(L10n.string(for: .unitDayShort, language: language))"
    }

    func matches(query: String) -> Bool {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if trimmed.isEmpty { return true }
        switch kind {
        case .image:
            return "изображение image png".contains(trimmed) || preview.lowercased().contains(trimmed)
        case .color:
            return "цвет color".contains(trimmed) || text.lowercased().contains(trimmed)
        case .text:
            return text.lowercased().contains(trimmed)
        }
    }

    /// Parses `#RGB`, `#RRGGBB`, `#RRGGBBAA`, `rgb(r, g, b)`, or `rgba(r, g, b, a)`.
    static func detectColor(in raw: String) -> RGBAColor? {
        let s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") {
            let hex = String(s.dropFirst())
            guard hex.count == 3 || hex.count == 6 || hex.count == 8,
                  let value = UInt64(hex, radix: 16) else {
                return nil
            }
            if hex.count == 3 {
                let r = Double((value >> 8) & 0xF) / 15.0
                let g = Double((value >> 4) & 0xF) / 15.0
                let b = Double(value & 0xF) / 15.0
                return RGBAColor(red: r, green: g, blue: b, alpha: 1.0)
            } else if hex.count == 6 {
                let r = Double((value >> 16) & 0xFF) / 255.0
                let g = Double((value >> 8) & 0xFF) / 255.0
                let b = Double(value & 0xFF) / 255.0
                return RGBAColor(red: r, green: g, blue: b, alpha: 1.0)
            } else {
                let r = Double((value >> 24) & 0xFF) / 255.0
                let g = Double((value >> 16) & 0xFF) / 255.0
                let b = Double((value >> 8) & 0xFF) / 255.0
                let a = Double(value & 0xFF) / 255.0
                return RGBAColor(red: r, green: g, blue: b, alpha: a)
            }
        }

        let lower = s.lowercased()
        if lower.hasPrefix("rgb(") || lower.hasPrefix("rgba("), lower.hasSuffix(")") {
            guard let openIdx = lower.firstIndex(of: "("),
                  let closeIdx = lower.lastIndex(of: ")") else { return nil }
            let inner = lower[lower.index(after: openIdx)..<closeIdx]
            let parts = inner.split(separator: ",").compactMap {
                Double($0.trimmingCharacters(in: .whitespaces))
            }
            guard parts.count == 3 || parts.count == 4 else { return nil }
            let r = min(1, max(0, parts[0] / 255.0))
            let g = min(1, max(0, parts[1] / 255.0))
            let b = min(1, max(0, parts[2] / 255.0))
            let a = parts.count == 4 ? min(1, max(0, parts[3])) : 1.0
            return RGBAColor(red: r, green: g, blue: b, alpha: a)
        }

        return nil
    }
}
