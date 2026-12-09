import SwiftUI

struct LearnHomeView: View {
    @EnvironmentObject private var desk: Desk

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    header
                    daily
                    path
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
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("BİRİM")
                    .font(Typeface.sans(12, weight: .semibold))
                    .tracking(2.4)
                    .foregroundStyle(Ink.copper)
                Spacer()
                HStack(spacing: 14) {
                    Label("\(desk.school.hearts)", systemImage: "heart.fill")
                    Label("\(desk.school.streak)", systemImage: "flame.fill")
                }
                .font(Typeface.sans(13, weight: .medium))
                .foregroundStyle(Ink.cream)
                .labelStyle(.titleAndIcon)
                .symbolRenderingMode(.monochrome)
            }
            Text("Önce kural,\nsonra grafik.")
                .font(Typeface.display(32))
                .foregroundStyle(Ink.cream)
            HStack(spacing: 16) {
                stat("Seviye", "\(desk.school.level)")
                stat("Rütbe", desk.school.rank)
                stat("XP", "\(desk.school.xp)")
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(Ink.hair).frame(height: 3)
                    Rectangle().fill(Ink.copper).frame(width: geo.size.width * desk.school.levelProgress, height: 3)
                }
            }
            .frame(height: 3)
        }
    }

    private func stat(_ k: String, _ v: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(k.uppercased())
                .font(Typeface.sans(10, weight: .semibold))
                .tracking(1.1)
                .foregroundStyle(Ink.mute)
            Text(v)
                .font(Typeface.sans(16, weight: .medium))
                .foregroundStyle(Ink.cream)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var daily: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Bugünün brifingi")
            let q = desk.market.quote("EURUSD")
            let headline = desk.news.items.first?.title
            VStack(alignment: .leading, spacing: 10) {
                if let q {
                    Text("EUR/USD \(q.mid.px(5)). Günlük sapma \(q.changePct.formatted(.number.precision(.fractionLength(2))))%.")
                        .font(Typeface.sans(16))
                        .foregroundStyle(Ink.cream)
                }
                if let headline {
                    Text(headline)
                        .font(Typeface.display(20))
                        .foregroundStyle(Ink.paper)
                } else {
                    Text("Ajans henüz sessiz. Birimi yine de aç — haber bekleyen masada oturulmaz.")
                        .font(Typeface.display(20))
                        .foregroundStyle(Ink.paper)
                }
                if let next = nextLesson {
                    NavigationLink {
                        LessonGate(lesson: next)
                    } label: {
                        Text("Sıradaki birim  →  \(next.title)")
                            .font(Typeface.sans(14, weight: .medium))
                            .foregroundStyle(Ink.copper)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var nextLesson: Lesson? {
        Curriculum.units.flatMap(\.lessons).first { !desk.school.isDone($0.id) }
    }

    private var path: some View {
        VStack(alignment: .leading, spacing: 22) {
            SectionLabel(text: "Yol")
            ForEach(Curriculum.units) { unit in
                unitBlock(unit)
            }
        }
    }

    private func unitBlock(_ unit: UnitPath) -> some View {
        let open = desk.school.unitUnlocked(unit)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(String(format: "%02d", unit.index))
                    .font(Typeface.mono(12))
                    .foregroundStyle(Ink.copper)
                Text(unit.title)
                    .font(Typeface.display(22))
                    .foregroundStyle(open ? Ink.cream : Ink.faint)
            }
            Text(unit.kicker)
                .font(Typeface.sans(13))
                .foregroundStyle(Ink.mute)
            if !open {
                Text("Önceki birim bitsin.")
                    .font(Typeface.sans(12))
                    .foregroundStyle(Ink.faint)
            }
            ForEach(unit.lessons) { lesson in
                NavigationLink {
                    LessonGate(lesson: lesson)
                } label: {
                    HStack {
                        Circle()
                            .fill(desk.school.isDone(lesson.id) ? Ink.copper : Ink.hair)
                            .frame(width: 7, height: 7)
                        Text(lesson.title)
                            .font(Typeface.sans(16, weight: open ? .regular : .regular))
                            .foregroundStyle(open ? Ink.cream : Ink.faint)
                        Spacer()
                        Text("\(lesson.minutes) dk")
                            .font(Typeface.mono(11))
                            .foregroundStyle(Ink.mute)
                    }
                    .padding(.vertical, 8)
                }
                .disabled(!open)
            }
        }
        .padding(.bottom, 6)
        .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 0.5) }
    }
}

struct LessonGate: View {
    @EnvironmentObject private var desk: Desk
    let lesson: Lesson

    var body: some View {
        Group {
            if desk.school.canStart() || desk.school.isDone(lesson.id) {
                LessonFlow(lesson: lesson)
            } else {
                VStack(spacing: 16) {
                    Text("Kalp bitti.")
                        .font(Typeface.display(32))
                        .foregroundStyle(Ink.cream)
                    Text("Yanlış cevap kalp yer. Akşam masasına kadar bekle, ya da yarın gel. Acele, ders değildir.")
                        .font(Typeface.sans(16))
                        .foregroundStyle(Ink.paper)
                        .multilineTextAlignment(.center)
                    CopperButton(title: "Kalpleri doldur (demo)") {
                        desk.school.refill()
                    }
                }
                .padding(28)
                .orsaScreen()
            }
        }
    }
}
