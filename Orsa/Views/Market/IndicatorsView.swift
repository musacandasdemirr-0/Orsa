import SwiftUI

struct IndicatorsView: View {
    @State private var picked: IndicatorCard?

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Alet kutusu.")
                    .font(Typeface.display(32))
                    .foregroundStyle(Ink.cream)
                    .padding(.bottom, 8)
                Text("On kart. Hepsi yalan söyleyebilir. İşleri, ne zaman susacaklarını da söylemek.")
                    .font(Typeface.sans(15))
                    .foregroundStyle(Ink.paper)
                    .padding(.bottom, 18)

                ForEach(Catalog.indicators) { card in
                    Button {
                        picked = card
                    } label: {
                        HStack(alignment: .firstTextBaseline) {
                            Text(card.short)
                                .font(Typeface.mono(13))
                                .foregroundStyle(Ink.copper)
                                .frame(width: 52, alignment: .leading)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(card.name)
                                    .font(Typeface.sans(16, weight: .medium))
                                    .foregroundStyle(Ink.cream)
                                Text(card.family)
                                    .font(Typeface.sans(12))
                                    .foregroundStyle(Ink.mute)
                            }
                            Spacer()
                            Text("→")
                                .foregroundStyle(Ink.faint)
                        }
                        .padding(.vertical, 14)
                        .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 0.5) }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
        }
        .orsaScreen()
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $picked) { card in
            IndicatorSheet(card: card)
                .presentationDetents([.medium, .large])
        }
    }
}

struct IndicatorSheet: View {
    let card: IndicatorCard
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(card.family.uppercased())
                        .font(Typeface.sans(11, weight: .semibold))
                        .tracking(1.6)
                        .foregroundStyle(Ink.copper)
                    Text(card.name)
                        .font(Typeface.display(30))
                        .foregroundStyle(Ink.cream)
                    block("Ne işe yarar", card.gist)
                    block("Nasıl bakılır", card.how)
                    block("Tuzak", card.trap)
                    if !card.tvStudy.isEmpty {
                        NavigationLink {
                            ExternalDeskView(kind: .tradingView, symbol: "FX:EURUSD", title: "TradingView")
                        } label: {
                            Text("Grafikte aç  →")
                                .font(Typeface.sans(15, weight: .medium))
                                .foregroundStyle(Ink.copper)
                        }
                    }
                }
                .padding(24)
            }
            .orsaScreen()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Kapat") { dismiss() }.foregroundStyle(Ink.copper)
                }
            }
        }
    }

    private func block(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionLabel(text: title)
            Text(body)
                .font(Typeface.sans(16))
                .foregroundStyle(Ink.paper)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
