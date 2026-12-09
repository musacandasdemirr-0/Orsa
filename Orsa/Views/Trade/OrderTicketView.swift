import SwiftUI

struct OrderTicketView: View {
    @EnvironmentObject private var desk: Desk
    @Environment(\.dismiss) private var dismiss
    let instrument: Instrument
    let side: TradeSide

    @State private var lots: Double = 0.10
    @State private var useSL = true
    @State private var useTP = false
    @State private var slPips: Double = 20
    @State private var tpPips: Double = 40
    @State private var note = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    head
                    lotBlock
                    risk
                    stops
                    TextField("Not — neden bu işlem?", text: $note)
                        .font(Typeface.sans(15))
                        .foregroundStyle(Ink.cream)
                        .padding(.vertical, 10)
                        .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 0.5) }
                    if let msg = desk.trading.lastMessage {
                        Text(msg)
                            .font(Typeface.sans(13))
                            .foregroundStyle(Ink.warn)
                    }
                    CopperButton(
                        title: "\(side.verb)  \(instrument.symbol)",
                        fill: side == .buy ? Ink.up : Ink.down,
                        ink: Ink.void
                    ) {
                        submit()
                    }
                    Text("Demo. Gerçek para hareket etmez. Yine de kuralı bozma.")
                        .font(Typeface.sans(12))
                        .foregroundStyle(Ink.mute)
                }
                .padding(22)
            }
            .orsaScreen()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Emir")
                        .font(Typeface.sans(15, weight: .semibold))
                        .foregroundStyle(Ink.cream)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Vazgeç") { dismiss() }.foregroundStyle(Ink.mute)
                }
            }
        }
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(side.longShort.uppercased())
                .font(Typeface.sans(12, weight: .semibold))
                .tracking(1.6)
                .foregroundStyle(side == .buy ? Ink.up : Ink.down)
            Text(instrument.pairLabel)
                .font(Typeface.display(30))
                .foregroundStyle(Ink.cream)
            if let q = desk.market.quote(instrument.symbol) {
                Text("Giriş  \(q.price(side).px(instrument.digits))")
                    .font(Typeface.mono(14))
                    .foregroundStyle(Ink.paper)
            }
        }
    }

    private var lotBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Lot")
            HStack {
                Text(lots.px(2))
                    .font(Typeface.mono(28))
                    .foregroundStyle(Ink.cream)
                Spacer()
                stepper
            }
            Slider(value: $lots, in: 0.01...2.0, step: 0.01)
                .tint(Ink.copper)
        }
    }

    private var stepper: some View {
        HStack(spacing: 8) {
            chip("0.01") { lots = 0.01 }
            chip("0.10") { lots = 0.10 }
            chip("0.50") { lots = 0.50 }
        }
    }

    private func chip(_ t: String, _ act: @escaping () -> Void) -> some View {
        Button(t, action: act)
            .font(Typeface.mono(11))
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .overlay(Rectangle().stroke(Ink.hair, lineWidth: 1))
            .foregroundStyle(Ink.cream)
            .buttonStyle(.plain)
    }

    private var risk: some View {
        let inst = instrument
        let q = desk.market.quote(inst.symbol)
        let px = q?.price(side) ?? 1
        let notion = desk.trading.notional(instrument: inst, lots: lots, price: px)
        let margin = notion / Double(max(desk.trading.leverage, 1))
        let pipUSD = inst.quote == "USD" ? inst.pipSize * inst.contract * lots : desk.trading.pipValueUSD(instrument: inst, lots: lots)
        let riskUSD = useSL ? pipUSD * slPips : 0
        let riskPct = desk.trading.equity == 0 ? 0 : (riskUSD / desk.trading.equity) * 100

        return VStack(alignment: .leading, spacing: 8) {
            SectionLabel(text: "Hesap")
            row("Nominal", notion.money())
            row("Teminat", margin.money())
            if useSL {
                row("Risk (SL)", riskUSD.money())
                row("Hesaba oranı", "\(riskPct.px(2))%")
            }
            if riskPct > 1.2 && useSL {
                Text("Risk %1’in üstünde. Lotu veya stop’u daralt.")
                    .font(Typeface.sans(13))
                    .foregroundStyle(Ink.warn)
            }
        }
    }

    private func row(_ k: String, _ v: String) -> some View {
        HStack {
            Text(k).font(Typeface.sans(14)).foregroundStyle(Ink.mute)
            Spacer()
            Text(v).font(Typeface.mono(14)).foregroundStyle(Ink.cream)
        }
    }

    private var stops: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle("Zarar kes", isOn: $useSL).tint(Ink.copper).foregroundStyle(Ink.cream)
            if useSL {
                HStack {
                    Text("\(Int(slPips)) pip")
                        .font(Typeface.mono(16))
                        .foregroundStyle(Ink.cream)
                    Slider(value: $slPips, in: 5...120, step: 1).tint(Ink.down)
                }
            }
            Toggle("Kâr al", isOn: $useTP).tint(Ink.copper).foregroundStyle(Ink.cream)
            if useTP {
                HStack {
                    Text("\(Int(tpPips)) pip")
                        .font(Typeface.mono(16))
                        .foregroundStyle(Ink.cream)
                    Slider(value: $tpPips, in: 5...240, step: 1).tint(Ink.up)
                }
            }
        }
        .font(Typeface.sans(15))
    }

    private func submit() {
        guard let q = desk.market.quote(instrument.symbol) else { return }
        let entry = q.price(side)
        var sl: Double?
        var tp: Double?
        let dir: Double = side == .buy ? 1 : -1
        if useSL { sl = entry - dir * slPips * instrument.pipSize }
        if useTP { tp = entry + dir * tpPips * instrument.pipSize }
        let ok = desk.trading.open(symbol: instrument.symbol, side: side, lots: lots, sl: sl, tp: tp, note: note)
        if ok { dismiss() }
    }
}
