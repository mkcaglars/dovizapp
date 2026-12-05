import Foundation

/// Para birimi adları, bayrakları ve sayı biçimlendirme yardımcıları.
enum Currency {
    static let locale = Locale(identifier: "tr_TR")

    /// Listede en üstte gösterilen sık kullanılan para birimleri.
    static let favorites = ["TRY", "USD", "EUR", "GBP", "CHF", "JPY", "SAR", "AED", "RUB", "CNY"]

    static func name(for code: String) -> String {
        locale.localizedString(forCurrencyCode: code) ?? code
    }

    static func flag(for code: String) -> String {
        if code == "EUR" { return "🇪🇺" }
        // X ile başlayanlar (XAU, XDR, XOF...) bir ülkeye ait değil.
        if code.hasPrefix("X") { return "🌐" }
        var flag = ""
        for scalar in code.prefix(2).unicodeScalars {
            guard let regional = UnicodeScalar(127_397 + scalar.value) else { return "🌐" }
            flag.unicodeScalars.append(regional)
        }
        return flag
    }

    static func symbol(for code: String) -> String {
        switch code {
        case "TRY": return "₺"
        case "USD": return "$"
        case "EUR": return "€"
        case "GBP": return "£"
        case "JPY", "CNY": return "¥"
        default: return code
        }
    }

    // MARK: Biçimlendirme

    private static let standardFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.locale = locale
        f.numberStyle = .decimal
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        return f
    }()

    private static let preciseFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.locale = locale
        f.numberStyle = .decimal
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 4
        return f
    }()

    private static let smallFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.locale = locale
        f.numberStyle = .decimal
        f.usesSignificantDigits = true
        f.maximumSignificantDigits = 4
        return f
    }()

    /// Tutar için: büyük sayılarda 2, küçüklerde anlamlı basamak.
    static func format(_ value: Double) -> String {
        let a = abs(value)
        if a == 0 { return "0" }
        if a < 0.01 { return smallFormatter.string(from: value as NSNumber) ?? "\(value)" }
        return standardFormatter.string(from: value as NSNumber) ?? "\(value)"
    }

    /// Kur için: 4 haneye kadar hassasiyet.
    static func formatRate(_ value: Double) -> String {
        if abs(value) < 0.01 { return smallFormatter.string(from: value as NSNumber) ?? "\(value)" }
        return preciseFormatter.string(from: value as NSNumber) ?? "\(value)"
    }

    /// "1.234,56", "1234.56", "1.000" ve "1 000" gibi girdileri kabul eder.
    static func parse(_ text: String) -> Double? {
        var t = text.filter { !$0.isWhitespace }
        if t.isEmpty { return nil }
        if t.contains(",") {
            // Türkçe biçim: nokta binlik, virgül ondalık.
            t = t.replacingOccurrences(of: ".", with: "")
                 .replacingOccurrences(of: ",", with: ".")
        } else if t.range(of: #"^\d{1,3}(\.\d{3})+$"#, options: .regularExpression) != nil {
            // "1.000" veya "12.500.000" → binlik ayraç.
            t = t.replacingOccurrences(of: ".", with: "")
        }
        return Double(t)
    }
}
