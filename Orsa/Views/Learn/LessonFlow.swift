import SwiftUI

struct LessonFlow: View {
    @EnvironmentObject private var desk: Desk
    @Environment(\.dismiss) private var dismiss
    let lesson: Lesson

    @State private var step = 0
    @State private var picked: Int?
    @State private var locked = false
    @State private var mistakes = 0
    @State private var gained: Int?
    @State private var qIndex = 0

    private var teaching: Bool { step < lesson.pages.count }
    private var done: Bool { gained != nil }

    var body: some View {
        VStack(spacing: 0) {
            top
            if done {
                complete
            } else if teaching {
                pageView(lesson.pages[step])
            } else {
                quiz
            }
        }
        .orsaScreen()
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Çık") { dismiss() }.foregroundStyle(Ink.mute)
            }
        }
    }

    private var progress: Double {
        let total = Double(lesson.pages.count + lesson.questions.count)
        let current = Double(min(step, lesson.pages.count + qIndex))
        return total == 0 ? 0 : current / total
    }

    private var top: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle().fill(Ink.hair)
                Rectangle().fill(Ink.copper).frame(width: geo.size.width * (done ? 1 : progress))
            }
        }
        .frame(height: 3)
    }

    private func pageView(_ page: TeachPage) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    Text(page.heading)
                        .font(Typeface.display(30))
                        .foregroundStyle(Ink.cream)
                    Text(page.body)
                        .font(Typeface.sans(17))
                        .foregroundStyle(Ink.paper)
                        .lineSpacing(5)
                    Text(page.aside)
                        .font(Typeface.display(18))
                        .foregroundStyle(Ink.copper)
                        .padding(.top, 8)
                }
                .padding(22)
            }
            CopperButton(title: step == lesson.pages.count - 1 ? "Sorulara geç" : "İleri") {
                Haptics.light()
                step += 1
            }
            .padding(20)
        }
    }

    private var currentQ: Question { lesson.questions[qIndex] }

    private var quiz: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    Text("\(qIndex + 1) / \(lesson.questions.count)")
                        .font(Typeface.mono(12))
                        .foregroundStyle(Ink.mute)
                    Text(currentQ.prompt)
                        .font(Typeface.display(26))
                        .foregroundStyle(Ink.cream)
                    VStack(spacing: 10) {
                        ForEach(currentQ.choices.indices, id: \.self) { i in
                            choice(i)
                        }
                    }
                    .padding(.top, 8)
                    if locked {
                        Text(currentQ.explain)
                            .font(Typeface.sans(15))
                            .foregroundStyle(Ink.paper)
                            .padding(.top, 8)
                    }
                }
                .padding(22)
            }
            CopperButton(title: locked ? (qIndex == lesson.questions.count - 1 ? "Bitir" : "Sıradaki") : "Kilitle") {
                if !locked {
                    guard picked != nil else { Haptics.error(); return }
                    lockIn()
                } else {
                    advance()
                }
            }
            .padding(20)
        }
    }

    private func choice(_ i: Int) -> some View {
        let selected = picked == i
        let correct = i == currentQ.answer
        let tone: Color = {
            if !locked { return selected ? Ink.copper : Ink.hair }
            if correct { return Ink.up }
            if selected { return Ink.down }
            return Ink.hair
        }()
        return Button {
            guard !locked else { return }
            picked = i
            Haptics.light()
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Text(["A", "B", "C", "D"][i])
                    .font(Typeface.mono(13))
                    .foregroundStyle(tone)
                    .frame(width: 18)
                Text(currentQ.choices[i])
                    .font(Typeface.sans(16))
                    .foregroundStyle(Ink.cream)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(14)
            .overlay(Rectangle().stroke(tone, lineWidth: selected || (locked && correct) ? 1.2 : 0.6))
        }
        .buttonStyle(.plain)
    }

    private func lockIn() {
        locked = true
        if picked != currentQ.answer {
            mistakes += 1
            desk.school.miss()
        } else {
            Haptics.success()
        }
    }

    private func advance() {
        if qIndex < lesson.questions.count - 1 {
            qIndex += 1
            step += 1
            picked = nil
            locked = false
        } else {
            gained = desk.school.complete(lesson: lesson, mistakes: mistakes)
            Haptics.success()
        }
    }

    private var complete: some View {
        VStack(alignment: .leading, spacing: 18) {
            Spacer()
            Text("Birim bitti.")
                .font(Typeface.display(36))
                .foregroundStyle(Ink.cream)
            Text("+\(gained ?? 0) XP. \(mistakes == 0 ? "Tek yanlış yok." : "\(mistakes) yanlış — kalp gitti, ders kaldı.")")
                .font(Typeface.sans(17))
                .foregroundStyle(Ink.paper)
            Text("Şimdi grafiğe bakma. Yarın bak. Bugün yazılan kalsın.")
                .font(Typeface.display(20))
                .foregroundStyle(Ink.copper)
            Spacer()
            CopperButton(title: "Yola dön") { dismiss() }
        }
        .padding(24)
    }
}
