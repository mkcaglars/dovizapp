import AppKit
import Foundation
import ServiceManagement
import SwiftUI

@MainActor
final class ConverterModel: ObservableObject {
    // MARK: Kalıcı kullanıcı seçimleri

    @Published var amountText: String {
        didSet { defaults.set(amountText, forKey: Keys.amount) }
    }
    @Published var from: String {
        didSet { defaults.set(from, forKey: Keys.from) }
    }
    @Published var to: String {
        didSet { defaults.set(to, forKey: Keys.to) }
    }
    @Published var showRateInMenuBar: Bool {
        didSet { defaults.set(showRateInMenuBar, forKey: Keys.showInMenuBar) }
    }

    // MARK: Kur durumu

    @Published private(set) var snapshot: RateSnapshot?
    @Published private(set) var lastFetch: Date?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    // MARK: Arayüz durumu

    @Published private(set) var justCopied = false
    @Published private(set) var launchAtLogin = SMAppService.mainApp.status == .enabled
    @Published private(set) var launchAtLoginError: String?

    /// Kurlar bu aralıkla otomatik yenilenir.
    private let refreshInterval: TimeInterval = 30 * 60
    private let defaults = UserDefaults.standard
    private var refreshTask: Task<Void, Never>?

    private enum Keys {
        static let amount = "amount"
        static let from = "from"
        static let to = "to"
        static let showInMenuBar = "showRateInMenuBar"
        static let cache = "cachedSnapshot"
        static let lastFetch = "lastFetch"
    }

    init() {
        amountText = defaults.string(forKey: Keys.amount) ?? "1"
        from = defaults.string(forKey: Keys.from) ?? "USD"
        to = defaults.string(forKey: Keys.to) ?? "TRY"
        showRateInMenuBar = defaults.object(forKey: Keys.showInMenuBar) as? Bool ?? true

        // Çevrimdışı açılışlar için son kurları önbellekten yükle.
        if let data = defaults.data(forKey: Keys.cache),
           let cached = try? JSONDecoder().decode(RateSnapshot.self, from: data) {
            snapshot = cached
            lastFetch = defaults.object(forKey: Keys.lastFetch) as? Date
        }

        startAutoRefresh()
    }

    // MARK: Hesaplananlar

    var currencies: [String] {
        guard let rates = snapshot?.rates else { return Currency.favorites }
        return rates.keys.sorted()
    }

    var otherCurrencies: [String] {
        let favs = Set(Currency.favorites)
        return currencies.filter { !favs.contains($0) }
    }

    var amount: Double? { Currency.parse(amountText) }

    /// 1 `source` biriminin `target` cinsinden değeri.
    func rate(from source: String, to target: String) -> Double? {
        guard let rates = snapshot?.rates,
              let s = rates[source], let t = rates[target], s > 0 else { return nil }
        return t / s
    }

    var currentRate: Double? { rate(from: from, to: to) }

    var result: Double? {
        guard let amount, let currentRate else { return nil }
        return amount * currentRate
    }

    func convert(_ amount: Double, to target: String) -> Double? {
        rate(from: from, to: target).map { amount * $0 }
    }

    /// Hızlı bakış listesinde gösterilecek hedefler.
    var quickTargets: [String] {
        let available = Set(currencies)
        return ["TRY", "USD", "EUR", "GBP", "CHF"]
            .filter { $0 != from && $0 != to && available.contains($0) }
    }

    var menuBarText: String? {
        guard let r = currentRate else { return nil }
        return "\(Currency.symbol(for: from))1 = \(Currency.formatRate(r)) \(Currency.symbol(for: to))"
    }

    // MARK: Eylemler

    func swap() {
        let oldFrom = from
        from = to
        to = oldFrom
    }

    func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let fresh = try await RateService.fetch()
            snapshot = fresh
            lastFetch = Date()
            errorMessage = nil
            if let data = try? JSONEncoder().encode(fresh) {
                defaults.set(data, forKey: Keys.cache)
            }
            defaults.set(lastFetch, forKey: Keys.lastFetch)
        } catch {
            errorMessage = snapshot == nil
                ? "Kurlar alınamadı: \(error.localizedDescription)"
                : "Güncellenemedi, kayıtlı kurlar gösteriliyor."
        }
    }

    func copyToClipboard(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        justCopied = true
        Task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            justCopied = false
        }
    }

    /// Oturum açılışında başlatma (yalnızca .app paketi olarak çalışırken etkili).
    func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            launchAtLoginError = nil
        } catch {
            launchAtLoginError = "Ayarlanamadı: \(error.localizedDescription)"
        }
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }

    private func startAutoRefresh() {
        refreshTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                let stale = self.lastFetch.map { Date().timeIntervalSince($0) > self.refreshInterval } ?? true
                if stale || self.snapshot == nil {
                    await self.refresh()
                }
                try? await Task.sleep(nanoseconds: 60 * 1_000_000_000)
            }
        }
    }
}
