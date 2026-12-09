import SwiftUI

struct InstrumentDetailView: View {
    @EnvironmentObject private var desk: Desk
    let instrument: Instrument
    @State private var showTicket = false
    @State private var side: TradeSide = .buy

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                if let q = desk.market.quote(instrument.symbol) {
                    priceHead(q)
                    book(q)
                }
                TradingViewChart(symbol: instrument.tvSymbol)
                    .frame(height: 360)
                    .clipShape(Rectangle())

                HStack(spacing: 10) {
                    Button {
                        side = .sell
                        showTicket = true
                    } label: {
                        Text("SAT")
                            .font(Typeface.sans(15, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Ink.down.opacity(0.18))
                            .foregroundStyle(Ink.down)
                    }
                    Button {
                        side = .buy
                        showTicket = true
                    } label: {
                        Text("AL")
                            .font(Typeface.sans(15, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Ink.up.opacity(0.18))
                            .foregroundStyle(Ink.up)
                    }
                }
                .buttonStyle(.plain)

                NavigationLink {
                    ExternalDeskView(kind: .investing, path: instrument.investingPath, title: instrument.pairLabel)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Investing sayfası")
                                .font(Typeface.sans(15, weight: .medium))
                                .foregroundStyle(Ink.cream)
                            Text("Takvim, teknik özet, ilgili haber.")
                                .font(Typeface.sans(12))
                                .foregroundStyle(Ink.mute)
                        }
                        Spacer()
                        Text("→")
                            .foregroundStyle(Ink.copper)
                    }
                    .padding(.vertical, 8)
                }

                relatedIndicators
            }
            .padding(20)
            .padding(.bottom, 24)
        }
        .orsaScreen()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(instrument.pairLabel)
                    .font(Typeface.sans(15, weight: .semibold))
                    .foregroundStyle(Ink.cream)
            }
        }
        .sheet(isPresented: $showTicket) {
            OrderTicketView(instrument: instrument, side: side)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private func priceHead(_ q: Quote) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(instrument.title)
                .font(Typeface.sans(13))
                .foregroundStyle(Ink.mute)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(q.mid.px(instrument.digits))
                    .font(Typeface.mono(36, weight: .medium))
                    .foregroundStyle(Ink.cream)
                    .monospacedDigit()
                SignedNumber(value: q.changePct, suffix: "%", digits: 2, font: Typeface.mono(16))
            }
        }
    }

    private func book(_ q: Quote) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("SATIŞ")
                    .font(Typeface.sans(10, weight: .semibold))
                    .tracking(1.2)
                    .foregroundStyle(Ink.mute)
                Text(q.bid.px(instrument.digits))
                    .font(Typeface.mono(18))
                    .foregroundStyle(Ink.down)
            }
            Spacer()
            VStack(spacing: 4) {
                Text("SPREAD")
                    .font(Typeface.sans(10, weight: .semibold))
                    .tracking(1.2)
                    .foregroundStyle(Ink.mute)
                Text((q.spread / instrument.pipSize).px(1) + " pip")
                    .font(Typeface.mono(14))
                    .foregroundStyle(Ink.paper)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("ALIŞ")
                    .font(Typeface.sans(10, weight: .semibold))
                    .tracking(1.2)
                    .foregroundStyle(Ink.mute)
                Text(q.ask.px(instrument.digits))
                    .font(Typeface.mono(18))
                    .foregroundStyle(Ink.up)
            }
        }
        .padding(.vertical, 12)
        .overlay(alignment: .top) { Rectangle().fill(Ink.hair).frame(height: 0.5) }
        .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 0.5) }
    }

    private var relatedIndicators: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Bu grafikte bakılacaklar")
            Text("TradingView üst çubuğundan RSI, ortalama ve ATR’yi aç. Ezberleme, o anki rejime göre birini seç.")
                .font(Typeface.sans(14))
                .foregroundStyle(Ink.paper)
        }
    }
}

import WebKit

struct TradingViewChart: UIViewRepresentable {
    let symbol: String

    func makeCoordinator() -> Coord { Coord() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        let view = WKWebView(frame: .zero, configuration: config)
        view.isOpaque = false
        view.backgroundColor = .clear
        view.scrollView.backgroundColor = .clear
        view.scrollView.isScrollEnabled = false
        view.navigationDelegate = context.coordinator
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {
        guard context.coordinator.loaded != symbol else { return }
        context.coordinator.loaded = symbol
        view.loadHTMLString(Self.html(symbol: symbol), baseURL: URL(string: "https://s.tradingview.com"))
    }

    final class Coord: NSObject, WKNavigationDelegate {
        var loaded: String?
    }

    private static func html(symbol: String) -> String {
        """
        <!doctype html><html><head>
        <meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1">
        <style>html,body,#tv{margin:0;padding:0;height:100%;background:#0E0D0B;}</style>
        </head><body><div id="tv"></div>
        <script src="https://s3.tradingview.com/tv.js"></script>
        <script>
        new TradingView.widget({
          autosize: true,
          symbol: "\(symbol)",
          interval: "60",
          timezone: "Europe/Istanbul",
          theme: "dark",
          style: "1",
          locale: "tr",
          toolbar_bg: "#0E0D0B",
          hide_top_toolbar: false,
          hide_legend: false,
          allow_symbol_change: true,
          enable_publishing: false,
          save_image: false,
          container_id: "tv",
          studies: ["RSI@tv-basicstudies","MASimple@tv-basicstudies"]
        });
        </script></body></html>
        """
    }
}

enum ExternalKind { case tradingView, investing }

struct ExternalDeskView: View {
    let kind: ExternalKind
    var symbol: String = "FX:EURUSD"
    var path: String = "currencies"
    let title: String

    var body: some View {
        WebPane(url: url)
            .orsaScreen()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
    }

    private var url: URL {
        switch kind {
        case .tradingView:
            return URL(string: "https://www.tradingview.com/chart/?symbol=\(symbol)")!
        case .investing:
            return URL(string: "https://tr.investing.com/\(path)")!
        }
    }
}

struct WebPane: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView()
        view.isOpaque = false
        view.backgroundColor = UIColor(Ink.void)
        view.load(URLRequest(url: url))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {}
}
