import Foundation
import UserNotifications
import Combine

@MainActor
final class AlertService: ObservableObject {
    @Published var priceAlerts: [PriceAlert] = []
    @Published var authorized = false

    private let market: MarketService
    private let news: NewsService
    private var bag = Set<AnyCancellable>()
    private let key = "orsa.alerts.v1"
    private var seenNews: Set<String> = []

    init(market: MarketService, news: NewsService) {
        self.market = market
        self.news = news
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([PriceAlert].self, from: data) {
            priceAlerts = saved
        }
        seenNews = Set(UserDefaults.standard.stringArray(forKey: "orsa.seen.news") ?? [])
    }

    func configure() {
        Task { await refreshAuth() }
        scheduleEveningDesk()
        market.$quotes
            .debounce(for: .seconds(2), scheduler: RunLoop.main)
            .sink { [weak self] _ in self?.scanPrices() }
            .store(in: &bag)
        news.$items
            .sink { [weak self] items in self?.scanNews(items) }
            .store(in: &bag)
    }

    func request() async {
        do {
            authorized = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            authorized = false
        }
        if authorized { scheduleEveningDesk() }
    }

    func refreshAuth() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        authorized = settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
    }

    func addPrice(symbol: String, target: Double, whenAbove: Bool) {
        priceAlerts.append(PriceAlert(id: UUID(), symbol: symbol, target: target, whenAbove: whenAbove, fired: false))
        persist()
    }

    func remove(_ id: UUID) {
        priceAlerts.removeAll { $0.id == id }
        persist()
    }

    private func scanPrices() {
        var changed = false
        for i in priceAlerts.indices {
            guard !priceAlerts[i].fired, let q = market.quote(priceAlerts[i].symbol) else { continue }
            let hit = priceAlerts[i].whenAbove ? q.mid >= priceAlerts[i].target : q.mid <= priceAlerts[i].target
            if hit {
                priceAlerts[i].fired = true
                changed = true
                push(
                    id: priceAlerts[i].id.uuidString,
                    title: "\(priceAlerts[i].symbol) hedefe geldi",
                    body: "Fiyat \(q.mid.px(Instrument.named(priceAlerts[i].symbol).digits)). Masaya bak."
                )
            }
        }
        if changed { persist() }
    }

    private func scanNews(_ items: [NewsItem]) {
        for item in items.prefix(12) where item.isBreaking && !seenNews.contains(item.id) {
            seenNews.insert(item.id)
            push(id: item.id, title: item.category == .jeopolitik ? "Jeopolitik" : "Kırılma haberi", body: item.title)
        }
        UserDefaults.standard.set(Array(seenNews.suffix(200)), forKey: "orsa.seen.news")
    }

    private func push(id: String, title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let req = UNNotificationRequest(identifier: id, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(req)
    }

    private func scheduleEveningDesk() {
        let content = UNMutableNotificationContent()
        content.title = "Akşam masası"
        content.body = "Sekiz dakikalık bir birim. Grafiğe bakmadan önce ders."
        content.sound = .default
        var date = DateComponents()
        date.hour = 20
        date.minute = 30
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        let req = UNNotificationRequest(identifier: "orsa.evening", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(priceAlerts) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
