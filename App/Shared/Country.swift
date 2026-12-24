import Foundation

enum Country {
    static func name(_ code: String) -> String {
        guard !code.isEmpty else { return "Unknown" }
        return Locale.current.localizedString(forRegionCode: code) ?? code
    }

    static func flag(_ code: String) -> String {
        let letters = code.uppercased().unicodeScalars
        guard letters.count == 2, letters.allSatisfy({ ("A"..."Z").contains($0) }) else { return "🌐" }
        return String(String.UnicodeScalarView(letters.compactMap { Unicode.Scalar(127_397 + $0.value) }))
    }

    static func label(_ code: String) -> String {
        "\(flag(code)) \(name(code))"
    }

    static func place(code: String, region: String) -> String {
        region.isEmpty ? name(code) : "\(region), \(name(code))"
    }
}
