import SwiftUI

struct TradeHomeView: View {
    @EnvironmentObject private var desk: Desk
    @State private var picked: Instrument = Instrument.desk[0]
    @State private var showTicket = false
    @State private var side: TradeSide = .buy

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 26) {
                    header
                    book
                    positions
                    closed
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 36)
            }
            .orsaScreen()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showTicket) {
                OrderTicketView(instrument: picked, side: side)
                    .presentationDetents([.large])
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("DEMO")
                    .font(Typeface.sans(12, weight: .semibold))
                    .tracking(2.4)
                    .foregroundStyle(Ink.copper)
                Spacer()
                Text("1:\(desk.trading.leverage)")
                    .font(Typeface.mono(12))
                    .foregroundStyle(Ink.mute)
            }
            Text(desk.trading.equity.money())
                .font(Typeface.display(36))
                .foregroundStyle(Ink.cream)
            HStack(spacing: 18) {
                mini("Bakiye", desk.trading.balance.money(digits: 2))
                mini("Askıda", desk.trading.floating.money(digits: 2), signed: desk.trading.floating)
                mini("Serbest", desk.trading.freeMargin.money(digits: 2))
            }
            Text("Kâğıt para. Piyasaya gitmez. Burada kahramanlık yapılmaz.")
                .font(Typeface.sans(12))
                .foregroundStyle(Ink.mute)
        }
    }

    private func mini(_ k: String, _ v: String, signed: Double? = nil) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(k.uppercased())
                .font(Typeface.sans(10, weight: .semibold))
                .tracking(1)
                .foregroundStyle(Ink.mute)
            if let signed {
                SignedNumber(value: signed, digits: 2, font: Typeface.mono(13))
            } else {
                Text(v)
                    .font(Typeface.mono(13))
                    .foregroundStyle(Ink.cream)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var book: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(text: "Emir")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Instrument.desk) { inst in
                        Button {
                            picked = inst
                        } label: {
                            Text(inst.symbol)
                                .font(Typeface.mono(12, weight: .medium))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(picked.symbol == inst.symbol ? Ink.copper : Ink.raised)
                                .foregroundStyle(picked.symbol == inst.symbol ? Ink.void : Ink.cream)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            if let q = desk.market.quote(picked.symbol) {
                HStack {
                    Text(q.bid.px(picked.digits))
                        .font(Typeface.mono(18))
                        .foregroundStyle(Ink.down)
                    Spacer()
                    Text(picked.pairLabel)
                        .font(Typeface.sans(13))
                        .foregroundStyle(Ink.mute)
                    Spacer()
                    Text(q.ask.px(picked.digits))
                        .font(Typeface.mono(18))
                        .foregroundStyle(Ink.up)
                }
            }
            HStack(spacing: 10) {
                Button {
                    side = .sell
                    showTicket = true
                } label: {
                    Text("SAT")
                        .font(Typeface.sans(15, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Ink.down)
                        .foregroundStyle(Ink.void)
                }
                Button {
                    side = .buy
                    showTicket = true
                } label: {
                    Text("AL")
                        .font(Typeface.sans(15, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Ink.up)
                        .foregroundStyle(Ink.void)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var positions: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Açık")
            if desk.trading.positions.isEmpty {
                Text("Pozisyon yok. İyi haber olabilir.")
                    .font(Typeface.sans(15))
                    .foregroundStyle(Ink.mute)
                    .padding(.vertical, 8)
            } else {
                ForEach(desk.trading.positions) { pos in
                    PositionRow(position: pos)
                }
            }
        }
    }

    private var closed: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                SectionLabel(text: "Defter")
                Spacer()
                if !desk.trading.history.isEmpty {
                    Text("isabet \(Int(desk.trading.winRate * 100))%")
                        .font(Typeface.mono(11))
                        .foregroundStyle(Ink.mute)
                }
            }
            if desk.trading.history.isEmpty {
                Text("Henüz kapanmış işlem yok.")
                    .font(Typeface.sans(15))
                    .foregroundStyle(Ink.mute)
            } else {
                ForEach(desk.trading.history.prefix(12)) { trade in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(trade.side.longShort) \(trade.symbol)")
                                .font(Typeface.sans(15))
                                .foregroundStyle(Ink.cream)
                            Text(trade.closedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(Typeface.sans(11))
                                .foregroundStyle(Ink.mute)
                        }
                        Spacer()
                        SignedNumber(value: trade.pnl, digits: 2, font: Typeface.mono(14))
                    }
                    .padding(.vertical, 8)
                    .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 0.5) }
                }
            }
        }
    }
}

struct PositionRow: View {
    @EnvironmentObject private var desk: Desk
    let position: Position

    var body: some View {
        let inst = Instrument.named(position.symbol)
        let px = desk.market.quote(position.symbol).map { position.side == .buy ? $0.bid : $0.ask } ?? position.openPrice
        let pnl = position.pnl(at: px, instrument: inst)
        let pips = position.pips(at: px, pipSize: inst.pipSize)

        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(position.side.longShort.uppercased())  \(position.symbol)")
                    .font(Typeface.sans(14, weight: .semibold))
                    .foregroundStyle(position.side == .buy ? Ink.up : Ink.down)
                Spacer()
                SignedNumber(value: pnl, digits: 2, font: Typeface.mono(15))
            }
            HStack {
                Text("\(position.lots.px(2)) lot  ·  \(position.openPrice.px(inst.digits)) → \(px.px(inst.digits))")
                    .font(Typeface.mono(11))
                    .foregroundStyle(Ink.mute)
                Spacer()
                SignedNumber(value: pips, suffix: " pip", digits: 1, font: Typeface.mono(11))
            }
            Button("Kapat") {
                desk.trading.close(position.id)
            }
            .font(Typeface.sans(13, weight: .medium))
            .foregroundStyle(Ink.cream)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 0.5) }
    }
}
