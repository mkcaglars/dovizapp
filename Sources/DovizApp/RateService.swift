import Foundation

/// Belirli bir anda alınmış kurlar. Tüm kurlar `base` para birimine göredir.
struct RateSnapshot: Codable, Equatable {
    let base: String
    let rates: [String: Double]
    let date: Date
    let source: String
}

enum RateServiceError: LocalizedError {
    case badResponse
    case emptyRates

    var errorDescription: String? {
        switch self {
        case .badResponse: return "Sunucudan geçersiz yanıt alındı."
        case .emptyRates: return "Kur verisi boş geldi."
        }
    }
}

/// Anahtar gerektirmeyen ücretsiz kaynaklardan kur çeker.
/// Önce open.er-api.com (160+ para birimi), başarısız olursa Frankfurter (ECB) denenir.
enum RateService {
    static func fetch() async throws -> RateSnapshot {
        do {
            return try await fetchOpenERAPI()
        } catch {
            return try await fetchFrankfurter()
        }
    }

    private static let session: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 15
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        return URLSession(configuration: config)
    }()

    private static func getJSON<T: Decodable>(_ url: URL, as type: T.Type) async throws -> T {
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw RateServiceError.badResponse
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: open.er-api.com

    private struct OpenERResponse: Decodable {
        let result: String
        let base_code: String
        let time_last_update_unix: TimeInterval
        let rates: [String: Double]
    }

    private static func fetchOpenERAPI() async throws -> RateSnapshot {
        let url = URL(string: "https://open.er-api.com/v6/latest/USD")!
        let r = try await getJSON(url, as: OpenERResponse.self)
        guard r.result == "success" else { throw RateServiceError.badResponse }
        guard !r.rates.isEmpty else { throw RateServiceError.emptyRates }
        return RateSnapshot(
            base: r.base_code,
            rates: r.rates,
            date: Date(timeIntervalSince1970: r.time_last_update_unix),
            source: "ExchangeRate-API"
        )
    }

    // MARK: Frankfurter (Avrupa Merkez Bankası)

    private struct FrankfurterResponse: Decodable {
        let base: String
        let date: String
        let rates: [String: Double]
    }

    private static func fetchFrankfurter() async throws -> RateSnapshot {
        let url = URL(string: "https://api.frankfurter.app/latest?from=USD")!
        let r = try await getJSON(url, as: FrankfurterResponse.self)
        guard !r.rates.isEmpty else { throw RateServiceError.emptyRates }
        var rates = r.rates
        rates[r.base] = 1.0

        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.timeZone = TimeZone(identifier: "Europe/Berlin")
        df.dateFormat = "yyyy-MM-dd"

        return RateSnapshot(
            base: r.base,
            rates: rates,
            date: df.date(from: r.date) ?? Date(),
            source: "Frankfurter (ECB)"
        )
    }
}
