import Foundation
import Combine

@MainActor
final class TradingStore: ObservableObject {
    @Published var balance: Double
    @Published var positions: [Position]
    @Published var history: [ClosedTrade]
    @Published var leverage: Int
    @Published var lastMessage: String?

    private let market: MarketService
    private var bag = Set<AnyCancellable>()
    private let key = "orsa.ledger.v1"

    init(market: MarketService) {
        self.market = market
        if let saved = try? JSONDecoder().decode(Snapshot.self, from: UserDefaults.standard.data(forKey: "orsa.ledger.v1") ?? Data()) {
            balance = saved.balance
            positions = saved.positions
            history = saved.history
            leverage = saved.leverage
        } else {
            balance = 10_000
            positions = []
            history = []
            leverage = 30
        }
    }

    func attach() {
        market.$quotes
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.checkStops() }
            .store(in: &bag)
    }

    var equity: Double {
        balance + floating
    }

    var floating: Double {
        positions.reduce(0) { acc, pos in
            let inst = Instrument.named(pos.symbol)
            let px = closePrice(for: pos)
            return acc + pos.pnl(at: px, instrument: inst)
        }
    }

    var usedMargin: Double {
        positions.reduce(0) { $0 + margin(for: $1) }
    }

    var freeMargin: Double { equity - usedMargin }

    func margin(for pos: Position) -> Double {
        let inst = Instrument.named(pos.symbol)
        let px = market.quote(pos.symbol)?.mid ?? pos.openPrice
        let notionalUSD = notional(instrument: inst, lots: pos.lots, price: px)
        return notionalUSD / Double(max(pos.leverage, 1))
    }

    func notional(instrument: Instrument, lots: Double, price: Double) -> Double {
        let raw = instrument.contract * lots * price
        if instrument.quote == "USD" { return raw }
        if instrument.base == "USD" { return instrument.contract * lots }
        if instrument.quote == "TRY", let usdtry = market.quote("USDTRY")?.mid, usdtry > 0 {
            return raw / usdtry
        }
        if instrument.quote == "JPY", let usdjpy = market.quote("USDJPY")?.mid, usdjpy > 0 {
            return raw / usdjpy
        }
        if instrument.quote == "CHF", let usdchf = market.quote("USDCHF")?.mid, usdchf > 0 {
            return raw / usdchf
        }
        if instrument.quote == "CAD", let usdcad = market.quote("USDCAD")?.mid, usdcad > 0 {
            return raw / usdcad
        }
        return raw
    }

    func pipValueUSD(instrument: Instrument, lots: Double) -> Double {
        let move = instrument.pipSize * instrument.contract * lots
        if instrument.quote == "USD" { return move }
        return notional(instrument: instrument, lots: lots, price: instrument.pipSize)
    }

    func canOpen(symbol: String, lots: Double) -> String? {
        guard lots > 0 else { return "Lot sıfır olamaz." }
        guard lots <= 5 else { return "Demo masasında tek emir 5 lotu geçmesin." }
        guard let q = market.quote(symbol) else { return "Fiyat yok, bekleyin." }
        let inst = Instrument.named(symbol)
        let need = notional(instrument: inst, lots: lots, price: q.mid) / Double(max(leverage, 1))
        if need > freeMargin { return "Serbest teminat yetmiyor. Lotu küçült veya kaldırmayı düşür." }
        if positions.count >= 12 { return "Açık 12 pozisyon yeter. Önce evini topla." }
        return nil
    }

    @discardableResult
    func open(symbol: String, side: TradeSide, lots: Double, sl: Double?, tp: Double?, note: String) -> Bool {
        if let reason = canOpen(symbol: symbol, lots: lots) {
            lastMessage = reason
            Haptics.error()
            return false
        }
        guard let q = market.quote(symbol) else { return false }
        let pos = Position(
            id: UUID(),
            symbol: symbol,
            side: side,
            lots: lots,
            openPrice: q.price(side),
            openedAt: .now,
            stopLoss: sl,
            takeProfit: tp,
            leverage: leverage,
            note: note
        )
        positions.insert(pos, at: 0)
        persist()
        lastMessage = "\(side.longShort) \(symbol) · \(lots.px(2)) lot"
        Haptics.medium()
        return true
    }

    func close(_ id: UUID) {
        guard let idx = positions.firstIndex(where: { $0.id == id }) else { return }
        let pos = positions.remove(at: idx)
        settle(pos, reason: "manuel")
    }

    func save() { persist() }

    func resetDesk() {
        positions.removeAll()
        history.removeAll()
        balance = 10_000
        leverage = 30
        persist()
        lastMessage = "Masa sıfırlandı. 10.000 USD."
    }

    private func closePrice(for pos: Position) -> Double {
        let q = market.quote(pos.symbol)
        if pos.side == .buy { return q?.bid ?? pos.openPrice }
        return q?.ask ?? pos.openPrice
    }

    private func checkStops() {
        var keep: [Position] = []
        for pos in positions {
            let px = closePrice(for: pos)
            if let sl = pos.stopLoss, sl > 0 {
                if pos.side == .buy, px <= sl { settle(pos, reason: "stop"); continue }
                if pos.side == .sell, px >= sl { settle(pos, reason: "stop"); continue }
            }
            if let tp = pos.takeProfit, tp > 0 {
                if pos.side == .buy, px >= tp { settle(pos, reason: "hedef"); continue }
                if pos.side == .sell, px <= tp { settle(pos, reason: "hedef"); continue }
            }
            keep.append(pos)
        }
        if keep.count != positions.count {
            positions = keep
            persist()
        }
    }

    private func settle(_ pos: Position, reason: String) {
        let inst = Instrument.named(pos.symbol)
        let px = closePrice(for: pos)
        let pnl = pos.pnl(at: px, instrument: inst)
        balance += pnl
        let trade = ClosedTrade(
            id: pos.id,
            symbol: pos.symbol,
            side: pos.side,
            lots: pos.lots,
            openPrice: pos.openPrice,
            closePrice: px,
            openedAt: pos.openedAt,
            closedAt: .now,
            pnl: pnl,
            pips: pos.pips(at: px, pipSize: inst.pipSize)
        )
        history.insert(trade, at: 0)
        lastMessage = reason == "manuel" ? "Pozisyon kapatıldı." : "Pozisyon \(reason) ile kapandı."
        persist()
        if pnl >= 0 { Haptics.success() } else { Haptics.warn() }
    }

    var winRate: Double {
        guard !history.isEmpty else { return 0 }
        let wins = history.filter { $0.pnl > 0 }.count
        return Double(wins) / Double(history.count)
    }

    var realized: Double { history.reduce(0) { $0 + $1.pnl } }

    private struct Snapshot: Codable {
        var balance: Double
        var positions: [Position]
        var history: [ClosedTrade]
        var leverage: Int
    }

    private func persist() {
        let snap = Snapshot(balance: balance, positions: positions, history: history, leverage: leverage)
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
