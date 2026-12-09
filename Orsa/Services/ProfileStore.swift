import Foundation

@MainActor
final class ProfileStore: ObservableObject {
    @Published var name: String
    @Published var finishedOnboarding: Bool
    @Published var acceptedRisk: Bool
    @Published var notifyLessons: Bool
    @Published var notifyNews: Bool
    @Published var notifyPrices: Bool
    @Published var city: String

    private let key = "orsa.profile.v1"

    init() {
        if let saved = try? JSONDecoder().decode(Snap.self, from: UserDefaults.standard.data(forKey: "orsa.profile.v1") ?? Data()) {
            name = saved.name
            finishedOnboarding = saved.finishedOnboarding
            acceptedRisk = saved.acceptedRisk
            notifyLessons = saved.notifyLessons
            notifyNews = saved.notifyNews
            notifyPrices = saved.notifyPrices
            city = saved.city
        } else {
            name = ""
            finishedOnboarding = false
            acceptedRisk = false
            notifyLessons = true
            notifyNews = true
            notifyPrices = true
            city = "İstanbul"
        }
    }

    var initials: String {
        let parts = name.split(separator: " ")
        let letters = parts.prefix(2).compactMap { $0.first }
        if letters.isEmpty { return "OR" }
        return String(letters).uppercased()
    }

    func persist() {
        let snap = Snap(
            name: name,
            finishedOnboarding: finishedOnboarding,
            acceptedRisk: acceptedRisk,
            notifyLessons: notifyLessons,
            notifyNews: notifyNews,
            notifyPrices: notifyPrices,
            city: city
        )
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private struct Snap: Codable {
        var name: String
        var finishedOnboarding: Bool
        var acceptedRisk: Bool
        var notifyLessons: Bool
        var notifyNews: Bool
        var notifyPrices: Bool
        var city: String
    }
}
