import SwiftUI

struct NewsHomeView: View {
    @EnvironmentObject private var desk: Desk
    @State private var filter: NewsItem.Category?
    @State private var showAlerts = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    chips
                    if let first = desk.news.breaking.first {
                        lead(first)
                    }
                    list
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 36)
            }
            .orsaScreen()
            .toolbar(.hidden, for: .navigationBar)
            .refreshable { desk.news.refresh() }
            .sheet(isPresented: $showAlerts) {
                AlertsView()
                    .presentationDetents([.medium, .large])
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("AJANS")
                    .font(Typeface.sans(12, weight: .semibold))
                    .tracking(2.4)
                    .foregroundStyle(Ink.copper)
                Spacer()
                Button {
                    showAlerts = true
                } label: {
                    Text("Uyarılar")
                        .font(Typeface.sans(13, weight: .medium))
                        .foregroundStyle(Ink.cream)
                }
            }
            Text("Dünya\nkapanmaz.")
                .font(Typeface.display(32))
                .foregroundStyle(Ink.cream)
            HStack {
                if desk.news.loading {
                    Text("Ajanslar çekiliyor…")
                } else if let t = desk.news.lastSync {
                    Text("Son çekim  \(t.clock)")
                } else if let f = desk.news.fault {
                    Text(f)
                }
                Spacer()
                Button("Yenile") { desk.news.refresh() }
                    .foregroundStyle(Ink.copper)
            }
            .font(Typeface.sans(12))
            .foregroundStyle(Ink.mute)
        }
    }

    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip("Hepsi", filter == nil) { filter = nil }
                ForEach(NewsItem.Category.allCases, id: \.self) { cat in
                    chip(cat.rawValue, filter == cat) { filter = cat }
                }
            }
        }
    }

    private func chip(_ title: String, _ on: Bool, _ act: @escaping () -> Void) -> some View {
        Button(action: act) {
            Text(title)
                .font(Typeface.sans(12, weight: .medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(on ? Ink.copper : Ink.raised)
                .foregroundStyle(on ? Ink.void : Ink.cream)
        }
        .buttonStyle(.plain)
    }

    private func lead(_ item: NewsItem) -> some View {
        NavigationLink {
            NewsDetailView(item: item)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                Text("KIRILMA  ·  \(item.category.rawValue.uppercased())")
                    .font(Typeface.sans(11, weight: .semibold))
                    .tracking(1.4)
                    .foregroundStyle(Ink.copper)
                Text(item.title)
                    .font(Typeface.display(26))
                    .foregroundStyle(Ink.cream)
                    .multilineTextAlignment(.leading)
                Text(item.source + "  ·  " + item.published.formatted(.relative(presentation: .named)))
                    .font(Typeface.sans(12))
                    .foregroundStyle(Ink.mute)
            }
            .padding(.vertical, 8)
            .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 0.5) }
        }
        .buttonStyle(.plain)
    }

    private var list: some View {
        let rows = desk.news.filtered(filter)
        return VStack(spacing: 0) {
            if rows.isEmpty && !desk.news.loading {
                Text("Bu rafta henüz kâğıt yok.")
                    .font(Typeface.sans(15))
                    .foregroundStyle(Ink.mute)
                    .padding(.top, 20)
            }
            ForEach(rows) { item in
                NavigationLink {
                    NewsDetailView(item: item)
                } label: {
                    HStack(alignment: .top, spacing: 14) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 8) {
                                Text(item.category.rawValue.uppercased())
                                    .font(Typeface.sans(10, weight: .semibold))
                                    .tracking(1)
                                    .foregroundStyle(Ink.copper)
                                if item.isBreaking {
                                    Text("·")
                                    Text("KIRILMA")
                                        .font(Typeface.sans(10, weight: .semibold))
                                        .foregroundStyle(Ink.down)
                                }
                            }
                            Text(item.title)
                                .font(Typeface.sans(16, weight: .medium))
                                .foregroundStyle(Ink.cream)
                                .multilineTextAlignment(.leading)
                            Text("\(item.source)  ·  \(item.published.formatted(date: .omitted, time: .shortened))")
                                .font(Typeface.sans(12))
                                .foregroundStyle(Ink.mute)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 14)
                    .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 0.5) }
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct NewsDetailView: View {
    let item: NewsItem

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(item.category.rawValue.uppercased())
                    .font(Typeface.sans(11, weight: .semibold))
                    .tracking(1.5)
                    .foregroundStyle(Ink.copper)
                Text(item.title)
                    .font(Typeface.display(30))
                    .foregroundStyle(Ink.cream)
                Text("\(item.source)  ·  \(item.published.formatted(date: .long, time: .shortened))")
                    .font(Typeface.sans(13))
                    .foregroundStyle(Ink.mute)
                if !item.summary.isEmpty {
                    Text(item.summary)
                        .font(Typeface.sans(17))
                        .foregroundStyle(Ink.paper)
                        .lineSpacing(5)
                }
                Text("Tam metin ajansın kendi sayfasında. Orsa özetler, uydurmaz.")
                    .font(Typeface.display(17))
                    .foregroundStyle(Ink.copper)
                if let url = item.url {
                    Link(destination: url) {
                        Text("Kaynağı aç  →")
                            .font(Typeface.sans(15, weight: .medium))
                            .foregroundStyle(Ink.cream)
                            .padding(.vertical, 14)
                            .frame(maxWidth: .infinity)
                            .overlay(Rectangle().stroke(Ink.hair, lineWidth: 1))
                    }
                }
            }
            .padding(22)
        }
        .orsaScreen()
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AlertsView: View {
    @EnvironmentObject private var desk: Desk
    @Environment(\.dismiss) private var dismiss
    @State private var symbol = "EURUSD"
    @State private var target = "1.0900"
    @State private var above = true

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Fiyat düşünce ya da aşınca masaya çağırırız. Jeopolitik ve merkez bankası başlıkları da kırılma sayılır.")
                        .font(Typeface.sans(15))
                        .foregroundStyle(Ink.paper)

                    Picker("Parite", selection: $symbol) {
                        ForEach(Instrument.desk) { Text($0.symbol).tag($0.symbol) }
                    }
                    .pickerStyle(.menu)
                    .tint(Ink.copper)

                    TextField("Hedef fiyat", text: $target)
                        .keyboardType(.decimalPad)
                        .font(Typeface.mono(22))
                        .foregroundStyle(Ink.cream)
                        .padding(.vertical, 8)
                        .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 0.5) }

                    Picker("Yön", selection: $above) {
                        Text("Üstüne çıkınca").tag(true)
                        Text("Altına inince").tag(false)
                    }
                    .pickerStyle(.segmented)

                    CopperButton(title: "Uyarı bırak") {
                        let normalized = target.replacingOccurrences(of: ",", with: ".")
                        guard let v = Double(normalized) else { Haptics.error(); return }
                        desk.alerts.addPrice(symbol: symbol, target: v, whenAbove: above)
                        Haptics.success()
                    }

                    SectionLabel(text: "Askıda")
                    if desk.alerts.priceAlerts.isEmpty {
                        Text("Uyarı yok.")
                            .foregroundStyle(Ink.mute)
                    }
                    ForEach(desk.alerts.priceAlerts) { alert in
                        HStack {
                            VStack(alignment: .leading) {
                                Text("\(alert.symbol)  \(alert.whenAbove ? "≥" : "≤")  \(alert.target.px(Instrument.named(alert.symbol).digits))")
                                    .font(Typeface.mono(14))
                                    .foregroundStyle(alert.fired ? Ink.mute : Ink.cream)
                                if alert.fired { Text("çalıştı").font(Typeface.sans(11)).foregroundStyle(Ink.copper) }
                            }
                            Spacer()
                            Button("Sil") { desk.alerts.remove(alert.id) }
                                .font(Typeface.sans(13))
                                .foregroundStyle(Ink.down)
                        }
                        .padding(.vertical, 8)
                    }
                }
                .padding(22)
            }
            .orsaScreen()
            .navigationTitle("Uyarılar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Tamam") { dismiss() }.foregroundStyle(Ink.copper)
                }
            }
        }
    }
}
