import Foundation

@MainActor
final class EducationStore: ObservableObject {
    @Published var xp: Int
    @Published var hearts: Int
    @Published var streak: Int
    @Published var lastStudyDay: String
    @Published var done: Set<String>
    @Published var wrongToday: Int

    private let key = "orsa.school.v1"
    private let calendar = Calendar.current

    init() {
        if let saved = try? JSONDecoder().decode(Snap.self, from: UserDefaults.standard.data(forKey: "orsa.school.v1") ?? Data()) {
            xp = saved.xp
            hearts = saved.hearts
            streak = saved.streak
            lastStudyDay = saved.lastStudyDay
            done = Set(saved.done)
            wrongToday = saved.wrongToday
        } else {
            xp = 0
            hearts = 5
            streak = 0
            lastStudyDay = ""
            done = []
            wrongToday = 0
        }
    }

    var level: Int { max(1, xp / 140 + 1) }
    var levelProgress: Double {
        let into = xp % 140
        return Double(into) / 140.0
    }

    var rank: String {
        switch level {
        case 1...2: return "Çaylak"
        case 3...4: return "Gözlemci"
        case 5...7: return "Kalfa"
        case 8...11: return "Masacı"
        default: return "Kıdemli"
        }
    }

    func markCalendar() {
        let today = dayString(Date())
        let yesterday = dayString(calendar.date(byAdding: .day, value: -1, to: Date()) ?? Date())
        if lastStudyDay != today {
            hearts = min(5, hearts + 1)
            wrongToday = 0
            if lastStudyDay != yesterday && lastStudyDay != today && !lastStudyDay.isEmpty {
                // broken streak is applied when a new study day happens, not at launch
            }
        }
        persist()
    }

    func canStart() -> Bool { hearts > 0 }

    func complete(lesson: Lesson, mistakes: Int) -> Int {
        let today = dayString(Date())
        if lastStudyDay != today {
            let yesterday = dayString(calendar.date(byAdding: .day, value: -1, to: Date()) ?? Date())
            streak = lastStudyDay == yesterday || lastStudyDay.isEmpty ? streak + 1 : 1
            lastStudyDay = today
        }
        let first = !done.contains(lesson.id)
        if first { done.insert(lesson.id) }
        let bonus = max(0, 4 - mistakes) * 4
        let gained = (first ? lesson.xp : max(6, lesson.xp / 3)) + bonus + (streak >= 3 ? 5 : 0)
        xp += gained
        persist()
        return gained
    }

    func miss() {
        hearts = max(0, hearts - 1)
        wrongToday += 1
        persist()
        Haptics.error()
    }

    func refill() {
        hearts = 5
        persist()
    }

    func isDone(_ id: String) -> Bool { done.contains(id) }

    func unitUnlocked(_ unit: UnitPath) -> Bool {
        guard let idx = Curriculum.units.firstIndex(where: { $0.id == unit.id }) else { return true }
        if idx == 0 { return true }
        let prev = Curriculum.units[idx - 1]
        return prev.lessons.allSatisfy { done.contains($0.id) }
    }

    func unitComplete(_ unit: UnitPath) -> Bool {
        unit.lessons.allSatisfy { done.contains($0.id) }
    }

    private func dayString(_ date: Date) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    private struct Snap: Codable {
        var xp: Int
        var hearts: Int
        var streak: Int
        var lastStudyDay: String
        var done: [String]
        var wrongToday: Int
    }

    private func persist() {
        let snap = Snap(xp: xp, hearts: hearts, streak: streak, lastStudyDay: lastStudyDay, done: Array(done), wrongToday: wrongToday)
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
