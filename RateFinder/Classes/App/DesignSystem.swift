import SwiftUI
import UIKit

enum RFColor {
    static let darkBlue = Color(red: 35 / 255, green: 38 / 255, blue: 47 / 255)
    static let echoBlue = Color(red: 166 / 255, green: 178 / 255, blue: 209 / 255)
    static let ghostWhite = Color(red: 246 / 255, green: 247 / 255, blue: 1)
    static let cornflowerBlue = Color(red: 93 / 255, green: 138 / 255, blue: 1)
    static let blackRussian = Color(red: 35 / 255, green: 38 / 255, blue: 47 / 255)
    static let white = Color.white
    static let tuna = Color(red: 72 / 255, green: 77 / 255, blue: 90 / 255)
    static let hawkesBlue = Color(red: 209 / 255, green: 223 / 255, blue: 245 / 255)
    static let pastelGreen = Color(red: 108 / 255, green: 228 / 255, blue: 113 / 255)
    static let lightCoral = Color(red: 1, green: 128 / 255, blue: 128 / 255)
    static let menuBackground = Color(red: 50 / 255, green: 55 / 255, blue: 72 / 255)
}

enum RFFont {
    static func regular(_ size: CGFloat) -> Font { .custom("Ubuntu-Regular", size: size) }
    static func medium(_ size: CGFloat) -> Font { .custom("Ubuntu-Medium", size: size) }
    static func bold(_ size: CGFloat) -> Font { .custom("Ubuntu-Bold", size: size) }
}

extension View {
    func dismissKeyboardOnTap() -> some View {
        simultaneousGesture(
            TapGesture().onEnded {
                UIApplication.shared.sendAction(
                    #selector(UIResponder.resignFirstResponder),
                    to: nil,
                    from: nil,
                    for: nil
                )
            }
        )
    }
}

extension String {
    var normalizedSpaces: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
            .split(whereSeparator: { $0.isWhitespace })
            .joined(separator: " ")
    }

    var containsLetter: Bool {
        unicodeScalars.contains(where: CharacterSet.letters.contains)
    }
}

enum RFFormat {
    static func money(_ value: Int64) -> String { "$\(value)" }
    static func money(_ value: Double) -> String { String(format: "$%.2f", value) }
    static func rate(_ value: Float) -> String { String(format: "%.2f%%", value) }

    static func date(_ date: Date?) -> String {
        guard let date else { return "" }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter.string(from: date)
    }
}
