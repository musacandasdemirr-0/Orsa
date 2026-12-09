import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var desk: Desk
    @State private var showRisk = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    header
                    numbers
                    settings
                    danger
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 36)
            }
            .orsaScreen()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showRisk) { DisclaimerView() }
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 16) {
            ZStack {
                Circle().stroke(Ink.copper, lineWidth: 1).frame(width: 64, height: 64)
                Text(desk.profile.initials)
                    .font(Typeface.display(22))
                    .foregroundStyle(Ink.cream)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(desk.profile.name.isEmpty ? "Masacı" : desk.profile.name)
                    .font(Typeface.display(26))
                    .foregroundStyle(Ink.cream)
                Text("\(desk.school.rank)  ·  seviye \(desk.school.level)")
                    .font(Typeface.sans(13))
                    .foregroundStyle(Ink.mute)
            }
            Spacer()
        }
    }

    private var nameBind: Binding<String> {
        Binding(get: { desk.profile.name }, set: { desk.profile.name = $0; desk.profile.persist() })
    }
    private var leverageBind: Binding<Int> {
        Binding(get: { desk.trading.leverage }, set: { desk.trading.leverage = $0; desk.trading.save() })
    }
    private var lessonBind: Binding<Bool> {
        Binding(get: { desk.profile.notifyLessons }, set: { desk.profile.notifyLessons = $0; desk.profile.persist() })
    }
    private var newsBind: Binding<Bool> {
        Binding(get: { desk.profile.notifyNews }, set: { desk.profile.notifyNews = $0; desk.profile.persist() })
    }
    private var priceBind: Binding<Bool> {
        Binding(get: { desk.profile.notifyPrices }, set: { desk.profile.notifyPrices = $0; desk.profile.persist() })
    }

    private var numbers: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(text: "Defter")
            HStack {
                cell("XP", "\(desk.school.xp)")
                cell("Seri", "\(desk.school.streak) gün")
                cell("Birim", "\(desk.school.done.count)")
            }
            HStack {
                cell("İşlem", "\(desk.trading.history.count)")
                cell("İsabet", "\(Int(desk.trading.winRate * 100))%")
                cell("Realize", desk.trading.realized.money())
            }
        }
    }

    private func cell(_ k: String, _ v: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(k.uppercased())
                .font(Typeface.sans(10, weight: .semibold))
                .tracking(1)
                .foregroundStyle(Ink.mute)
            Text(v)
                .font(Typeface.sans(16, weight: .medium))
                .foregroundStyle(Ink.cream)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionLabel(text: "Masa")
            field
            HStack {
                Text("Kaldıraç")
                    .foregroundStyle(Ink.cream)
                Spacer()
                Picker("", selection: leverageBind) {
                    Text("1:10").tag(10)
                    Text("1:30").tag(30)
                    Text("1:50").tag(50)
                    Text("1:100").tag(100)
                }
                .tint(Ink.copper)
            }
            .font(Typeface.sans(16))

            Toggle("Akşam birimi", isOn: lessonBind)
            Toggle("Kırılma haberi", isOn: newsBind)
            Toggle("Fiyat uyarısı", isOn: priceBind)
                .tint(Ink.copper)
                .foregroundStyle(Ink.cream)
                .font(Typeface.sans(16))

            NavigationLink {
                ExternalDeskView(kind: .investing, path: "economic-calendar", title: "Takvim")
            } label: {
                rowLink("Ekonomik takvim", "Investing")
            }
            NavigationLink {
                ExternalDeskView(kind: .tradingView, symbol: "FX:EURUSD", title: "TradingView")
            } label: {
                rowLink("Grafik masası", "TradingView")
            }
            Button { showRisk = true } label: {
                rowLink("Risk notu", "Okunması gereken")
            }
            .buttonStyle(.plain)
        }
    }

    private var field: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("İSİM")
                .font(Typeface.sans(10, weight: .semibold))
                .tracking(1.2)
                .foregroundStyle(Ink.mute)
            TextField("Adın", text: nameBind)
                .font(Typeface.display(22))
                .foregroundStyle(Ink.cream)
                .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 0.5) }
        }
    }

    private func rowLink(_ t: String, _ s: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(t).font(Typeface.sans(16)).foregroundStyle(Ink.cream)
                Text(s).font(Typeface.sans(12)).foregroundStyle(Ink.mute)
            }
            Spacer()
            Text("→").foregroundStyle(Ink.copper)
        }
        .padding(.vertical, 6)
    }

    private var danger: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(text: "Sıfırla")
            GhostButton(title: "Demo masasını 10.000’e çek") {
                desk.trading.resetDesk()
            }
            Text("Orsa bir aracı kurum değildir. Sermaye kaybı gerçektir. Burada kaybettiğin sadece zamandır — o da kıymetlidir.")
                .font(Typeface.sans(12))
                .foregroundStyle(Ink.mute)
                .padding(.top, 8)
        }
    }
}

struct DisclaimerView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Bu bir vaat değil.")
                        .font(Typeface.display(28))
                        .foregroundStyle(Ink.cream)
                    Text("Kaldıraçlı döviz işlemleri çoğu bireysel hesapta zarar ile biter. Geçmiş fiyat, gelecek kâr değildir. Orsa eğitim ve kâğıt masasıdır; emirlerin gerçek piyasaya iletilmez, yatırım tavsiyesi değildir, aracı kurum değildir.")
                        .font(Typeface.sans(16))
                        .foregroundStyle(Ink.paper)
                    Text("TradingView ve Investing üçüncü taraf sitelerdir. İçerikleri onlara aittir. Haberler ajans RSS’lerinden çekilir, gecikebilir, eksik kalabilir.")
                        .font(Typeface.sans(16))
                        .foregroundStyle(Ink.paper)
                    Text("Para yatıracağın gün, lisanslı kurumu sen seçersin. Getiri vaat eden her masa, karşı tarafın masasıdır.")
                        .font(Typeface.display(18))
                        .foregroundStyle(Ink.copper)
                }
                .padding(24)
            }
            .orsaScreen()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Kapandı") { dismiss() }.foregroundStyle(Ink.copper)
                }
            }
        }
    }
}
