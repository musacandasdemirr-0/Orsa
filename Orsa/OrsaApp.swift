import SwiftUI
import Combine

@main
struct OrsaApp: App {
    @StateObject private var desk = Desk()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(desk)
                .preferredColorScheme(.dark)
        }
    }
}

@MainActor
final class Desk: ObservableObject {
    let market: MarketService
    let news: NewsService
    let trading: TradingStore
    let school: EducationStore
    let profile: ProfileStore
    let alerts: AlertService
    private var bag = Set<AnyCancellable>()

    init() {
        let market = MarketService()
        let trading = TradingStore(market: market)
        self.market = market
        self.trading = trading
        self.news = NewsService()
        self.school = EducationStore()
        self.profile = ProfileStore()
        self.alerts = AlertService(market: market, news: news)
        bind(market)
        bind(news)
        bind(trading)
        bind(school)
        bind(profile)
        bind(alerts)
    }

    private func bind(_ child: some ObservableObject) {
        child.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &bag)
    }

    func boot() {
        market.start()
        news.refresh()
        trading.attach()
        school.markCalendar()
        alerts.configure()
    }
}
