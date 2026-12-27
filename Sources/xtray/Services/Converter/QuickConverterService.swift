import AppKit
import Foundation

enum ConverterCategory: String, CaseIterable, Identifiable, Sendable {
    case currency
    case length
    case weight
    case temperature
    case data
    case css

    var id: String { rawValue }

    var localizationKey: L10nKey {
        switch self {
        case .currency: return .converterCurrency
        case .length: return .converterLength
        case .weight: return .converterWeight
        case .temperature: return .converterTemperature
        case .data: return .converterData
        case .css: return .converterCSS
        }
    }

    var defaultUnit: String {
        switch self {
        case .currency: return "USD"
        case .length: return "m"
        case .weight: return "kg"
        case .temperature: return "C"
        case .data: return "MB"
        case .css: return "px"
        }
    }

    var units: [String] {
        switch self {
        case .currency: return ["USD", "EUR", "RUB", "GBP", "CNY", "KZT"]
        case .length: return ["mm", "cm", "m", "km", "in", "ft"]
        case .weight: return ["g", "kg", "oz", "lb"]
        case .temperature: return ["C", "F", "K"]
        case .data: return ["B", "KB", "MB", "GB", "TB"]
        case .css: return ["px", "rem", "em", "pt"]
        }
    }
}

struct ConversionResult: Identifiable, Equatable, Sendable {
    let id: String
    let unit: String
    let valueString: String
}

@MainActor
final class QuickConverterService: ObservableObject {
    @Published var category: ConverterCategory = .currency {
        didSet {
            if !category.units.contains(fromUnit) {
                fromUnit = category.defaultUnit
            }
        }
    }
    @Published var inputText: String = "100"
    @Published var fromUnit: String = "USD"
    @Published var baseFontSize: Double = 16
    @Published private(set) var usdRates: [String: Double] = [
        "USD": 1.0,
        "EUR": 0.92,
        "RUB": 92.0,
        "GBP": 0.79,
        "CNY": 7.25,
        "KZT": 495.0
    ]
    @Published private(set) var usingLiveRates = false

    private var didFetchRates = false

    func refreshRatesIfNeeded() {
        guard !didFetchRates else { return }
        didFetchRates = true

        Task.detached(priority: .utility) { [weak self] in
            guard let url = URL(string: "https://open.er-api.com/v6/latest/USD") else { return }
            let request = URLRequest(url: url, timeoutInterval: 5)
            guard let (data, _) = try? await URLSession.shared.data(for: request),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let rates = json["rates"] as? [String: Double] else {
                return
            }

            let subset = ["USD", "EUR", "RUB", "GBP", "CNY", "KZT"].reduce(into: [String: Double]()) { acc, code in
                if let val = rates[code] { acc[code] = val }
            }
            guard !subset.isEmpty else { return }

            await MainActor.run { [weak self] in
                guard let self else { return }
                for (k, v) in subset { self.usdRates[k] = v }
                self.usingLiveRates = true
            }
        }
    }

    var results: [ConversionResult] {
        let normalized = inputText
            .replacingOccurrences(of: ",", with: ".")
            .replacingOccurrences(of: " ", with: "")
        guard let value = Double(normalized) else { return [] }

        return category.units
            .filter { $0 != fromUnit }
            .map { target in
                let converted = convert(value, from: fromUnit, to: target, in: category)
                let formatted = formatNumber(converted, unit: target)
                return ConversionResult(id: "\(category.rawValue)-\(target)", unit: target, valueString: formatted)
            }
    }

    func copy(_ result: ConversionResult) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(result.valueString, forType: .string)
    }

    private func convert(_ value: Double, from: String, to: String, in category: ConverterCategory) -> Double {
        switch category {
        case .currency:
            let fromRate = usdRates[from] ?? 1
            let toRate = usdRates[to] ?? 1
            return (value / fromRate) * toRate

        case .length:
            let meters: [String: Double] = [
                "mm": 0.001, "cm": 0.01, "m": 1, "km": 1000, "in": 0.0254, "ft": 0.3048
            ]
            return value * (meters[from] ?? 1) / (meters[to] ?? 1)

        case .weight:
            let grams: [String: Double] = [
                "g": 1, "kg": 1000, "oz": 28.349523125, "lb": 453.59237
            ]
            return value * (grams[from] ?? 1) / (grams[to] ?? 1)

        case .temperature:
            let celsius: Double
            switch from {
            case "F": celsius = (value - 32) * 5 / 9
            case "K": celsius = value - 273.15
            default: celsius = value
            }
            switch to {
            case "F": return celsius * 9 / 5 + 32
            case "K": return celsius + 273.15
            default: return celsius
            }

        case .data:
            let bytes: [String: Double] = [
                "B": 1,
                "KB": 1024,
                "MB": pow(1024, 2),
                "GB": pow(1024, 3),
                "TB": pow(1024, 4)
            ]
            return value * (bytes[from] ?? 1) / (bytes[to] ?? 1)

        case .css:
            let px: Double
            switch from {
            case "rem", "em": px = value * baseFontSize
            case "pt": px = value * (96.0 / 72.0)
            default: px = value
            }
            switch to {
            case "rem", "em": return px / baseFontSize
            case "pt": return px * (72.0 / 96.0)
            default: return px
            }
        }
    }

    private func formatNumber(_ value: Double, unit: String) -> String {
        let absVal = abs(value)
        if absVal == 0 { return "0" }
        if category == .currency {
            return String(format: "%.2f", value)
        }
        if absVal >= 1000 {
            return trimTrailingZeros(String(format: "%.2f", value))
        }
        if absVal >= 1 {
            let s = String(format: "%.3f", value)
            return trimTrailingZeros(s)
        }
        let s = String(format: "%.4f", value)
        return trimTrailingZeros(s)
    }

    private func trimTrailingZeros(_ str: String) -> String {
        var result = str
        while result.contains(".") && (result.hasSuffix("0") || result.hasSuffix(".")) {
            result.removeLast()
        }
        return result
    }
}
