import AppKit
import SwiftUI

struct RGBAColor: Equatable, Sendable {
    let red: Double
    let green: Double
    let blue: Double
    let alpha: Double

    init(red: Double, green: Double, blue: Double, alpha: Double = 1.0) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    init(color: Color) {
        guard let ns = NSColor(color).usingColorSpace(.sRGB) else {
            self.red = 0.5
            self.green = 0.5
            self.blue = 0.5
            self.alpha = 1.0
            return
        }
        self.red = Double(ns.redComponent)
        self.green = Double(ns.greenComponent)
        self.blue = Double(ns.blueComponent)
        self.alpha = Double(ns.alphaComponent)
    }

    var color: Color {
        Color(red: red, green: green, blue: blue, opacity: alpha)
    }

    var luminance: Double {
        0.2126 * red + 0.7152 * green + 0.0722 * blue
    }

    var storageString: String {
        "\(red),\(green),\(blue),\(alpha)"
    }

    static func parse(_ string: String?) -> RGBAColor? {
        guard let string else { return nil }
        let parts = string.split(separator: ",").compactMap { Double($0) }
        guard parts.count == 4 else { return nil }
        return RGBAColor(red: parts[0], green: parts[1], blue: parts[2], alpha: parts[3])
    }
}
