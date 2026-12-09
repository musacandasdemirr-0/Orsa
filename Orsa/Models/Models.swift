import Foundation

struct Instrument: Identifiable, Hashable, Codable {
    var id: String { symbol }
    let symbol: String
    let base: String
    let quote: String
    let title: String
    let kind: Kind
    let digits: Int
    let pipSize: Double
    let contract: Double
    let typicalSpread: Double
    let tvSymbol: String
    let investingPath: String

    enum Kind: String, Codable { case fx, metal, index }

    var pairLabel: String { "\(base)/\(quote)" }

    static let desk: [Instrument] = [
        .init(symbol: "EURUSD", base: "EUR", quote: "USD", title: "Euro", kind: .fx, digits: 5, pipSize: 0.0001, contract: 100_000, typicalSpread: 0.00010, tvSymbol: "FX:EURUSD", investingPath: "currencies/eur-usd"),
        .init(symbol: "GBPUSD", base: "GBP", quote: "USD", title: "Sterlin", kind: .fx, digits: 5, pipSize: 0.0001, contract: 100_000, typicalSpread: 0.00012, tvSymbol: "FX:GBPUSD", investingPath: "currencies/gbp-usd"),
        .init(symbol: "USDJPY", base: "USD", quote: "JPY", title: "Yen", kind: .fx, digits: 3, pipSize: 0.01, contract: 100_000, typicalSpread: 0.012, tvSymbol: "FX:USDJPY", investingPath: "currencies/usd-jpy"),
        .init(symbol: "USDTRY", base: "USD", quote: "TRY", title: "Dolar / Lira", kind: .fx, digits: 4, pipSize: 0.0001, contract: 100_000, typicalSpread: 0.0040, tvSymbol: "FX:USDTRY", investingPath: "currencies/usd-try"),
        .init(symbol: "EURTRY", base: "EUR", quote: "TRY", title: "Euro / Lira", kind: .fx, digits: 4, pipSize: 0.0001, contract: 100_000, typicalSpread: 0.0060, tvSymbol: "FX:EURTRY", investingPath: "currencies/eur-try"),
        .init(symbol: "GBPTRY", base: "GBP", quote: "TRY", title: "Sterlin / Lira", kind: .fx, digits: 4, pipSize: 0.0001, contract: 100_000, typicalSpread: 0.0080, tvSymbol: "FX:GBPTRY", investingPath: "currencies/gbp-try"),
        .init(symbol: "USDCHF", base: "USD", quote: "CHF", title: "Frank", kind: .fx, digits: 5, pipSize: 0.0001, contract: 100_000, typicalSpread: 0.00012, tvSymbol: "FX:USDCHF", investingPath: "currencies/usd-chf"),
        .init(symbol: "AUDUSD", base: "AUD", quote: "USD", title: "Avustralya", kind: .fx, digits: 5, pipSize: 0.0001, contract: 100_000, typicalSpread: 0.00014, tvSymbol: "FX:AUDUSD", investingPath: "currencies/aud-usd"),
        .init(symbol: "USDCAD", base: "USD", quote: "CAD", title: "Kanada", kind: .fx, digits: 5, pipSize: 0.0001, contract: 100_000, typicalSpread: 0.00014, tvSymbol: "FX:USDCAD", investingPath: "currencies/usd-cad"),
        .init(symbol: "NZDUSD", base: "NZD", quote: "USD", title: "Yeni Zelanda", kind: .fx, digits: 5, pipSize: 0.0001, contract: 100_000, typicalSpread: 0.00016, tvSymbol: "FX:NZDUSD", investingPath: "currencies/nzd-usd"),
        .init(symbol: "XAUUSD", base: "XAU", quote: "USD", title: "Ons Altın", kind: .metal, digits: 2, pipSize: 0.01, contract: 100, typicalSpread: 0.30, tvSymbol: "TVC:GOLD", investingPath: "currencies/xau-usd"),
        .init(symbol: "XAGUSD", base: "XAG", quote: "USD", title: "Ons Gümüş", kind: .metal, digits: 3, pipSize: 0.001, contract: 5_000, typicalSpread: 0.020, tvSymbol: "TVC:SILVER", investingPath: "currencies/xag-usd")
    ]

    static func named(_ symbol: String) -> Instrument {
        desk.first { $0.symbol == symbol } ?? desk[0]
    }
}

struct Quote: Identifiable, Hashable {
    var id: String { symbol }
    let symbol: String
    var bid: Double
    var ask: Double
    var prev: Double
    var updated: Date

    var mid: Double { (bid + ask) / 2 }
    var change: Double { mid - prev }
    var changePct: Double { prev == 0 ? 0 : (change / prev) * 100 }
    var spread: Double { ask - bid }

    func price(_ side: TradeSide) -> Double { side == .buy ? ask : bid }
}

enum TradeSide: String, Codable, CaseIterable {
    case buy, sell

    var label: String { self == .buy ? "ALIŞ" : "SATIŞ" }
    var verb: String { self == .buy ? "Al" : "Sat" }
    var longShort: String { self == .buy ? "Uzun" : "Kısa" }
}

struct Position: Identifiable, Codable, Hashable {
    let id: UUID
    let symbol: String
    let side: TradeSide
    let lots: Double
    let openPrice: Double
    let openedAt: Date
    var stopLoss: Double?
    var takeProfit: Double?
    let leverage: Int
    let note: String

    func pips(at price: Double, pipSize: Double) -> Double {
        let raw = side == .buy ? (price - openPrice) : (openPrice - price)
        return raw / pipSize
    }

    func pnl(at price: Double, instrument: Instrument) -> Double {
        let direction: Double = side == .buy ? 1 : -1
        return (price - openPrice) * direction * instrument.contract * lots
    }
}

struct ClosedTrade: Identifiable, Codable, Hashable {
    let id: UUID
    let symbol: String
    let side: TradeSide
    let lots: Double
    let openPrice: Double
    let closePrice: Double
    let openedAt: Date
    let closedAt: Date
    let pnl: Double
    let pips: Double
}

struct PriceAlert: Identifiable, Codable, Hashable {
    let id: UUID
    let symbol: String
    let target: Double
    let whenAbove: Bool
    var fired: Bool
}

struct NewsItem: Identifiable, Hashable {
    let id: String
    let title: String
    let summary: String
    let source: String
    let url: URL?
    let published: Date
    let category: Category

    enum Category: String, Hashable, CaseIterable {
        case piyasa = "Piyasa"
        case jeopolitik = "Jeopolitik"
        case merkez = "Merkez bankası"
        case turkiye = "Türkiye"
        case genel = "Ajans"
    }

    var isBreaking: Bool {
        let keys = ["savaş", "war", "saldırı", "faiz", "rate", "tcmb", "fed ", "ecb", "amb", "yaptırım", "petrol", "ceasefire", "ateşkes", "darbe", "seçim", "enflasyon", "inflation"]
        let hay = (title + " " + summary).lowercased()
        return keys.contains { hay.contains($0) }
    }
}

enum SessionDesk {
    case sydney, tokyo, london, newYork

    var label: String {
        switch self {
        case .sydney: return "Sidney"
        case .tokyo: return "Tokyo"
        case .london: return "Londra"
        case .newYork: return "New York"
        }
    }

    static func active(at date: Date = .now) -> [SessionDesk] {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        let hour = cal.component(.hour, from: date)
        return allCases.filter { $0.contains(hour) }
    }

    func contains(_ hour: Int) -> Bool {
        switch self {
        case .sydney: return hour >= 21 || hour < 6
        case .tokyo: return hour >= 0 && hour < 9
        case .london: return hour >= 7 && hour < 16
        case .newYork: return hour >= 12 && hour < 21
        }
    }

    static var allCases: [SessionDesk] { [.sydney, .tokyo, .london, .newYork] }
}

struct IndicatorCard: Identifiable, Hashable {
    let id: String
    let name: String
    let short: String
    let family: String
    let gist: String
    let how: String
    let trap: String
    let tvStudy: String
}

enum Catalog {
    static let indicators: [IndicatorCard] = [
        .init(id: "sma", name: "Basit Hareketli Ortalama", short: "SMA", family: "Trend",
              gist: "Son N kapanışın aritmetik ortalaması. Fiyatın gürültüsünü törpüler, yönü geç gösterir.",
              how: "20 periyot kısa vade, 50 orta, 200 uzun. Fiyat 200’ün üstündeyse büyük resim genelde yukarı kabul edilir — tek başına emir değildir.",
              trap: "Yatay piyasada SMA sürekli kesişir. Her kesişime giren hesap erir.",
              tvStudy: "MASimple@tv-basicstudies"),
        .init(id: "ema", name: "Üstel Hareketli Ortalama", short: "EMA", family: "Trend",
              gist: "Son fiyatlara daha çok ağırlık verir. SMA’dan çabuk döner, yalancı sinyale de daha açıktır.",
              how: "9 ve 21 EMA kısa vadeli ritim için yaygın. 9, 21’i yukarı keserse momentum taze kabul edilir.",
              trap: "Haber mumunda EMA bir anda sapar. Haberden sonraki ilk kesişmeyi beklet.",
              tvStudy: "MAExp@tv-basicstudies"),
        .init(id: "rsi", name: "Göreceli Güç Endeksi", short: "RSI", family: "Momentum",
              gist: "0–100 arası; ortalama kazancı kayba oranlar. 70 üzeri ‘aşırı alım’, 30 altı ‘aşırı satım’ diye ezberlenir — ezber yanlıştır.",
              how: "Trendli piyasada RSI 70’in üstünde uzun süre kalabilir. Asıl iş: uyumsuzluk. Fiyat yeni dip, RSI daha yüksek dip yapıyorsa satış baskısı zayıflıyor olabilir.",
              trap: "RSI 28 diye körleme alma. Düşen bıçaktır, el keser.",
              tvStudy: "RSI@tv-basicstudies"),
        .init(id: "macd", name: "MACD", short: "MACD", family: "Momentum",
              gist: "12 ve 26 EMA farkı, üzerine 9’luk sinyal. Histogram o farkın farkıdır.",
              how: "Histogramın sıfırın üstüne geçmesi momentumun döndüğüne dair ipucu. Mum kapanışıyla teyit et.",
              trap: "Düşük volatilitede MACD titrer. Londra açılışı öncesi sessizlikte kullanma.",
              tvStudy: "MACD@tv-basicstudies"),
        .init(id: "bb", name: "Bollinger Bantları", short: "BB", family: "Volatilite",
              gist: "Orta SMA, üst ve alt bant standart sapma kadar uzak. Bant daralırsa sıkışma, açılırsa hareket gelir.",
              how: "Sıkışmadan sonraki ilk güçlü kapanış yönü, bir sonraki seansın hikâyesi olur çoğu zaman.",
              trap: "Banta değdi diye tersine çevirme. Trend piyasasında fiyat banda yapışır yürür.",
              tvStudy: "BB@tv-basicstudies"),
        .init(id: "atr", name: "Ortalama Gerçek Aralık", short: "ATR", family: "Volatilite",
              gist: "Piyasanın günlük nefes genişliği. Yön söylemez, mesafe söyler.",
              how: "Stop’u 1.5–2 ATR uzağa koymak, rastgele 20 pip stop’tan daha az rastgeledir.",
              trap: "ATR yükseldiğinde lotu küçült. Aynı lot, iki kat risk demektir.",
              tvStudy: "ATR@tv-basicstudies"),
        .init(id: "sr", name: "Destek ve Direnç", short: "S/R", family: "Fiyat",
              gist: "Alıcıların daha önce toplandığı yer destek, satıcıların direnç. Çizgi değil, bölgedir.",
              how: "En az iki dokunuş ara. Üçüncü testte bölge ya kırılır ya tutulur — ikisine de planın olsun.",
              trap: "Her tepeye çizgi çekme. Grafik tarla gibi olur, sen de karar veremezsin.",
              tvStudy: ""),
        .init(id: "fib", name: "Fibonacci Düzeltme", short: "Fib", family: "Fiyat",
              gist: "Hareketin %38.2, %50, %61.8 geri çekilmeleri. Kendini gerçekleştiren kehanet tarafı ağır basar; herkes oraya bakınca orası kalabalıklaşır.",
              how: "Net bir salınımın dip ve tepesini işaretle. 61.8 tek başına yeterli değil, mum teyidi şart.",
              trap: "Fib’i istediğin yere çekip ‘burası altın oran’ demek analiz değil, uydurmadır.",
              tvStudy: ""),
        .init(id: "vwap", name: "VWAP", short: "VWAP", family: "Hacim",
              gist: "Hacim ağırlıklı ortalama fiyat. Kurumsal masanın ‘bugün pahalı mı ucuz mu’ cetveli.",
              how: "Gün içi: VWAP altından alış aramak, üstünden satış — sadece yatay günde. Trend günde VWAP manyetik değil, rüzgârdır.",
              trap: "Forex’te gerçek hacim yoktur, tick hacmi vardır. VWAP’ı borsadaki gibi put etme.",
              tvStudy: "VWAP@tv-basicstudies"),
        .init(id: "ichimoku", name: "Ichimoku", short: "Ichi", family: "Rejim",
              gist: "Tek bakışta trend, denge ve bulut. Kalabalık durur; öğrenince sadeleşir.",
              how: "Fiyat bulutun üstündeyse büyük resim yukarı. Tenkan-Kijun kesişmesi zamanlama içindir, yön için değil.",
              trap: "Bütün çizgileri aynı anda okumaya çalışma. Önce bulut, sonra kesişme.",
              tvStudy: "IchimokuCloud@tv-basicstudies")
    ]
}
