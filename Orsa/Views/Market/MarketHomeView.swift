import SwiftUI
import Charts

struct MarketHomeView: View {
    @EnvironmentObject private var desk: Desk
    @State private var now = Date()

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    header
                    sessions
                    tape
                    pairList
                    tools
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 36)
            }
            .orsaScreen()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text("ORSA")
                    .font(Typeface.sans(12, weight: .semibold))
                    .tracking(2.4)
                    .foregroundStyle(Ink.copper)
                Spacer()
                HStack(spacing: 6) {
                    Circle()
                        .fill(desk.market.status == .live ? Ink.up : Ink.mute)
                        .frame(width: 6, height: 6)
                    Text(statusText)
                        .font(Typeface.sans(11, weight: .medium))
                        .foregroundStyle(Ink.mute)
                }
            }
            Text(now.deskDate)
                .font(Typeface.display(28))
                .foregroundStyle(Ink.cream)
            if let q = desk.market.quote("EURUSD") {
                Text("EUR/USD  \(q.mid.px(5))")
                    .font(Typeface.mono(13))
                    .foregroundStyle(Ink.paper)
            }
        }
    }

    private var statusText: String {
        switch desk.market.status {
        case .live: return "CANLI"
        case .stale: return "GECİKMELİ"
        case .offline: return "ÇEVRİMDIŞI"
        case .idle: return "BAĞLANIYOR"
        }
    }

    private var sessions: some View {
        let active = SessionDesk.active(at: desk.market.clock)
        return VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Seans")
            HStack(spacing: 8) {
                ForEach(SessionDesk.allCases, id: \.label) { s in
                    let on = active.contains(s)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(s.label)
                            .font(Typeface.sans(11, weight: .medium))
                        Capsule()
                            .fill(on ? Ink.copper : Ink.hair)
                            .frame(height: 3)
                    }
                    .foregroundStyle(on ? Ink.cream : Ink.mute)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            if active.count >= 2 {
                Text("Örtüşme. Derinlik var, iğne daha pahalı.")
                    .font(Typeface.sans(12))
                    .foregroundStyle(Ink.mute)
            }
        }
    }

    private var tape: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                ForEach(desk.market.tape.prefix(8)) { q in
                    let inst = Instrument.named(q.symbol)
                    HStack(spacing: 8) {
                        Text(inst.pairLabel)
                            .font(Typeface.sans(11, weight: .medium))
                            .foregroundStyle(Ink.mute)
                        Text(q.mid.px(inst.digits))
                            .font(Typeface.mono(11))
                            .foregroundStyle(Ink.cream)
                        SignedNumber(value: q.changePct, suffix: "%", digits: 2, font: Typeface.mono(11))
                    }
                    .padding(.trailing, 18)
                }
            }
        }
        .padding(.vertical, 10)
        .overlay(Rectangle().fill(Ink.hair).frame(height: 0.5), alignment: .top)
        .overlay(Rectangle().fill(Ink.hair).frame(height: 0.5), alignment: .bottom)
    }

    private var pairList: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(text: "Masa")
            VStack(spacing: 0) {
                ForEach(Instrument.desk) { inst in
                    if let q = desk.market.quote(inst.symbol) {
                        NavigationLink {
                            InstrumentDetailView(instrument: inst)
                        } label: {
                            pairRow(inst, q)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func pairRow(_ inst: Instrument, _ q: Quote) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(inst.pairLabel)
                    .font(Typeface.sans(16, weight: .medium))
                    .foregroundStyle(Ink.cream)
                Text(inst.title)
                    .font(Typeface.sans(12))
                    .foregroundStyle(Ink.mute)
            }
            Spacer()
            Sparkline(values: desk.market.spark[inst.symbol] ?? [], up: q.change >= 0)
                .frame(width: 64, height: 28)
            VStack(alignment: .trailing, spacing: 3) {
                Text(q.mid.px(inst.digits))
                    .font(Typeface.mono(16, weight: .medium))
                    .foregroundStyle(Ink.cream)
                    .monospacedDigit()
                SignedNumber(value: q.changePct, suffix: "%", digits: 2, font: Typeface.mono(11))
            }
        }
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 0.5) }
    }

    private var tools: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(text: "Terminaller")
            NavigationLink {
                IndicatorsView()
            } label: {
                toolRow("İndikatör defteri", "On kart. Ne işe yarar, nerede yalan söyler.")
            }
            NavigationLink {
                ExternalDeskView(kind: .tradingView, symbol: "FX:EURUSD", title: "TradingView")
            } label: {
                toolRow("TradingView", "Mum, indikatör, çizim. Onların grafiği, bizim çerçeve.")
            }
            NavigationLink {
                ExternalDeskView(kind: .investing, path: "currencies", title: "Investing")
            } label: {
                toolRow("Investing", "Takvim, parite sayfası, haber masası.")
            }
        }
    }

    private func toolRow(_ title: String, _ sub: String) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(Typeface.sans(16, weight: .medium))
                    .foregroundStyle(Ink.cream)
                Text(sub)
                    .font(Typeface.sans(13))
                    .foregroundStyle(Ink.mute)
            }
            Spacer()
            Text("→")
                .foregroundStyle(Ink.copper)
        }
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 0.5) }
    }
}

struct Sparkline: View {
    let values: [Double]
    let up: Bool

    var body: some View {
        Chart {
            ForEach(Array(values.enumerated()), id: \.offset) { i, v in
                LineMark(x: .value("i", i), y: .value("v", v))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(up ? Ink.up : Ink.down)
                    .lineStyle(StrokeStyle(lineWidth: 1.2))
            }
        }
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .chartYScale(domain: .automatic(includesZero: false))
    }
}
