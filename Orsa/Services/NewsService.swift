import Foundation

@MainActor
final class NewsService: ObservableObject {
    @Published private(set) var items: [NewsItem] = []
    @Published private(set) var lastSync: Date?
    @Published private(set) var loading = false
    @Published private(set) var fault: String?

    var breaking: [NewsItem] { items.filter(\.isBreaking) }

    func filtered(_ category: NewsItem.Category?) -> [NewsItem] {
        guard let category else { return items }
        return items.filter { $0.category == category }
    }

    func refresh() {
        Task { await pull() }
    }

    private struct Feed: Sendable {
        let source: String
        let url: String
        let category: NewsItem.Category
    }

    private let feeds: [Feed] = [
        .init(source: "BBC Türkçe", url: "https://feeds.bbci.co.uk/turkce/rss.xml", category: .genel),
        .init(source: "BBC Dünya", url: "https://feeds.bbci.co.uk/news/world/rss.xml", category: .jeopolitik),
        .init(source: "Al Jazeera", url: "https://www.aljazeera.com/xml/rss/all.xml", category: .jeopolitik),
        .init(source: "Investing FX", url: "https://www.investing.com/rss/news_25.rss", category: .piyasa),
        .init(source: "Investing Ekonomi", url: "https://www.investing.com/rss/news.rss", category: .piyasa),
        .init(source: "ForexLive", url: "https://www.forexlive.com/feed/news", category: .piyasa),
        .init(source: "TRT Haber", url: "https://www.trthaber.com/xml_external_includes/rss.xml", category: .turkiye)
    ]

    private func pull() async {
        loading = true
        fault = nil
        var collected: [NewsItem] = []
        await withTaskGroup(of: [NewsItem].self) { group in
            for feed in feeds {
                group.addTask { await Self.fetch(feed: feed) }
            }
            for await batch in group { collected.append(contentsOf: batch) }
        }
        let unique = Dictionary(collected.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        items = unique.values.sorted { $0.published > $1.published }
        if items.isEmpty {
            fault = "Ajanslar şu an yanıt vermedi. Birazdan yeniden deneriz."
        } else {
            lastSync = Date()
        }
        loading = false
    }

    nonisolated private static func fetch(feed: Feed) async -> [NewsItem] {
        guard let url = URL(string: feed.url) else { return [] }
        var request = URLRequest(url: url, timeoutInterval: 12)
        request.setValue("Orsa/1.0 (desk; news)", forHTTPHeaderField: "User-Agent")
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { return [] }
            return RSSParser.parse(data: data, source: feed.source, fallback: feed.category)
        } catch {
            return []
        }
    }
}

final class RSSParser: NSObject, XMLParserDelegate {
    private var source: String = ""
    private var fallback: NewsItem.Category = .genel
    private var items: [NewsItem] = []
    private var buffer = ""
    private var title = ""
    private var link = ""
    private var summary = ""
    private var dateRaw = ""
    private var inItem = false

    static func parse(data: Data, source: String, fallback: NewsItem.Category) -> [NewsItem] {
        let parser = RSSParser()
        parser.source = source
        parser.fallback = fallback
        let xml = XMLParser(data: data)
        xml.delegate = parser
        xml.parse()
        return parser.items
    }

    func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?, attributes: [String: String] = [:]) {
        let tag = name.lowercased()
        if tag == "item" || tag == "entry" {
            inItem = true
            title = ""; link = ""; summary = ""; dateRaw = ""
        }
        if tag == "link", let href = attributes["href"], inItem, link.isEmpty { link = href }
        buffer = ""
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) { buffer += string }

    func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
        let tag = name.lowercased()
        let text = buffer.trimmingCharacters(in: .whitespacesAndNewlines)
        if inItem {
            switch tag {
            case "title": title = text
            case "link": if link.isEmpty { link = text }
            case "description", "summary", "content", "content:encoded": if summary.isEmpty { summary = text.strippingTags }
            case "pubdate", "published", "updated", "dc:date": dateRaw = text
            default: break
            }
        }
        if tag == "item" || tag == "entry" {
            inItem = false
            guard !title.isEmpty else { return }
            let published = Self.date(from: dateRaw) ?? Date()
            let url = URL(string: link)
            let id = (url?.absoluteString ?? title) + source
            items.append(NewsItem(
                id: id,
                title: title.decodingEntities,
                summary: String(summary.decodingEntities.prefix(280)),
                source: source,
                url: url,
                published: published,
                category: Self.classify(title: title, summary: summary, fallback: fallback)
            ))
        }
        buffer = ""
    }

    private static func date(from raw: String) -> Date? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = iso.date(from: trimmed) { return d }
        iso.formatOptions = [.withInternetDateTime]
        if let d = iso.date(from: trimmed) { return d }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        for format in ["EEE, dd MMM yyyy HH:mm:ss Z", "EEE, dd MMM yyyy HH:mm:ss zzz", "yyyy-MM-dd'T'HH:mm:ssZ"] {
            f.dateFormat = format
            if let d = f.date(from: trimmed) { return d }
        }
        return nil
    }

    private static func classify(title: String, summary: String, fallback: NewsItem.Category) -> NewsItem.Category {
        let h = (title + " " + summary).lowercased()
        let geo = ["savaş", "war", "gaza", "ukraine", "ukrayna", "israil", "israel", "iran", "china", "çin", "taiwan", "nato", "yaptırım", "sanction", "ceasefire", "ateşkes", "askeri", "missile"]
        let bank = ["fed", "tcmb", "ecb", "boj", "boe", "faiz", "interest rate", "powell", "lagarde", "fomc", "enflasyon", "inflation", "cpi", "ppi"]
        let tr = ["türkiye", "turkiye", "ankara", "istanbul", "tcmb", "erdoğan", "erdogan", "meclis", "lira"]
        if geo.contains(where: { h.contains($0) }) { return .jeopolitik }
        if bank.contains(where: { h.contains($0) }) { return .merkez }
        if tr.contains(where: { h.contains($0) }) { return .turkiye }
        return fallback
    }
}

private extension String {
    var strippingTags: String {
        replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var decodingEntities: String {
        var s = self
        let map = [
            "&amp;": "&", "&lt;": "<", "&gt;": ">", "&quot;": "\"",
            "&#39;": "'", "&apos;": "'", "&nbsp;": " ", "&#x27;": "'",
            "&#8217;": "’", "&#8211;": "–", "&#8212;": "—", "&rsquo;": "’"
        ]
        for (k, v) in map { s = s.replacingOccurrences(of: k, with: v) }
        return s
    }
}
