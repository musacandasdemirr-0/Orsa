import Foundation
import Combine

@MainActor
final class MarketService: ObservableObject {
    @Published private(set) var quotes: [String: Quote] = [:]
    @Published private(set) var spark: [String: [Double]] = [:]
    @Published private(set) var lastSync: Date?
    @Published private(set) var status: Status = .idle
    @Published var clock = Date()

    enum Status: Equatable {
        case idle, live, stale, offline
    }

    private var timer: Timer?
    private var tick: Timer?
    private var clockTimer: Timer?
    private var anchors: [String: Double] = [:]
    private let session = URLSession(configuration: {
        let c = URLSessionConfiguration.ephemeral
        c.timeoutIntervalForRequest = 12
        c.waitsForConnectivity = true
        return c
    }())

    var tape: [Quote] {
        Instrument.desk.compactMap { quotes[$0.symbol] }
    }

    func quote(_ symbol: String) -> Quote? { quotes[symbol] }

    func start() {
        seed()
        Task { await pull() }
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 25, repeats: true) { [weak self] _ in
            Task { @MainActor in await self?.pull() }
        }
        tick?.invalidate()
        tick = Timer.scheduledTimer(withTimeInterval: 1.15, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.jitter() }
        }
        clockTimer?.invalidate()
        clockTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.clock = Date() }
        }
    }

    func stop() {
        timer?.invalidate()
        tick?.invalidate()
        clockTimer?.invalidate()
    }

    private func seed() {
        let fallback: [String: Double] = [
            "EURUSD": 1.0864, "GBPUSD": 1.2748, "USDJPY": 154.62,
            "USDTRY": 33.84, "EURTRY": 36.77, "GBPTRY": 43.14,
            "USDCHF": 0.8792, "AUDUSD": 0.6541, "USDCAD": 1.3842,
            "NZDUSD": 0.5968, "XAUUSD": 2386.40, "XAGUSD": 28.14
        ]
        for item in Instrument.desk {
            let mid = fallback[item.symbol] ?? 1
            anchors[item.symbol] = mid
            quotes[item.symbol] = Quote(symbol: item.symbol, bid: mid - item.typicalSpread / 2, ask: mid + item.typicalSpread / 2, prev: mid, updated: .now)
            spark[item.symbol] = (0..<28).map { _ in mid * Double.random(in: 0.997...1.003) }
        }
    }

    private func pull() async {
        do {
            async let fx = fetchFX()
            async let metal = fetchMetals()
            let (fxRates, metalRates) = try await (fx, metal)
            apply(fxRates.merging(metalRates) { _, b in b })
            lastSync = Date()
            status = .live
        } catch {
            status = lastSync == nil ? .offline : .stale
        }
    }

    private struct ER: Decodable {
        let rates: [String: Double]
    }

    private func fetchFX() async throws -> [String: Double] {
        let url = URL(string: "https://open.er-api.com/v6/latest/USD")!
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { throw URLError(.badServerResponse) }
        let decoded = try JSONDecoder().decode(ER.self, from: data)
        let r = decoded.rates
        func inv(_ code: String) -> Double? { r[code].map { 1 / $0 } }
        var out: [String: Double] = [:]
        if let v = inv("EUR") { out["EURUSD"] = v }
        if let v = inv("GBP") { out["GBPUSD"] = v }
        if let v = r["JPY"] { out["USDJPY"] = v }
        if let v = r["TRY"] { out["USDTRY"] = v }
        if let e = r["EUR"], let t = r["TRY"] { out["EURTRY"] = t / e }
        if let g = r["GBP"], let t = r["TRY"] { out["GBPTRY"] = t / g }
        if let v = r["CHF"] { out["USDCHF"] = v }
        if let v = inv("AUD") { out["AUDUSD"] = v }
        if let v = r["CAD"] { out["USDCAD"] = v }
        if let v = inv("NZD") { out["NZDUSD"] = v }
        return out
    }

    private struct MetalPrice: Decodable { let price: Double }

    private func fetchMetals() async throws -> [String: Double] {
        var out: [String: Double] = [:]
        if let gold = try? await price(url: "https://api.gold-api.com/price/XAU") { out["XAUUSD"] = gold }
        if let silver = try? await price(url: "https://api.gold-api.com/price/XAG") { out["XAGUSD"] = silver }
        return out
    }

    private func price(url: String) async throws -> Double {
        let (data, response) = try await session.data(from: URL(string: url)!)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { throw URLError(.badServerResponse) }
        return try JSONDecoder().decode(MetalPrice.self, from: data).price
    }

    private func apply(_ mids: [String: Double]) {
        for (symbol, mid) in mids {
            let item = Instrument.named(symbol)
            var q = quotes[symbol] ?? Quote(symbol: symbol, bid: mid, ask: mid, prev: mid, updated: .now)
            if q.prev == 0 { q.prev = mid }
            // keep prev as session-ish reference: first mid of the day stored in anchors if empty
            if anchors[symbol] == nil { anchors[symbol] = mid }
            q = Quote(symbol: symbol, bid: mid - item.typicalSpread / 2, ask: mid + item.typicalSpread / 2, prev: anchors[symbol] ?? mid, updated: .now)
            quotes[symbol] = q
            var series = spark[symbol] ?? []
            series.append(mid)
            if series.count > 36 { series.removeFirst(series.count - 36) }
            spark[symbol] = series
        }
    }

    private func jitter() {
        for item in Instrument.desk {
            guard var q = quotes[item.symbol] else { continue }
            let breath = max(item.pipSize * 0.35, q.mid * 0.000012)
            let step = Double.random(in: -breath...breath)
            let mid = max(item.pipSize, q.mid + step)
            q = Quote(symbol: q.symbol, bid: mid - item.typicalSpread / 2, ask: mid + item.typicalSpread / 2, prev: q.prev, updated: .now)
            quotes[item.symbol] = q
        }
    }
}
