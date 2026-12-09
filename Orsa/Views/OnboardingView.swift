import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var desk: Desk
    @State private var page = 0
    @State private var draft = ""
    @State private var accepted = false

    var body: some View {
        ZStack {
            Ink.void.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("ORSA")
                        .font(Typeface.sans(13, weight: .semibold))
                        .tracking(3)
                        .foregroundStyle(Ink.copper)
                    Spacer()
                    Text("0\(page + 1) / 03")
                        .font(Typeface.mono(12))
                        .foregroundStyle(Ink.mute)
                }
                .padding(.horizontal, 24)
                .padding(.top, 18)

                TabView(selection: $page) {
                    first.tag(0)
                    second.tag(1)
                    third.tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                bottom
                    .padding(.horizontal, 24)
                    .padding(.bottom, 28)
            }
        }
        .orsaScreen()
    }

    private var first: some View {
        VStack(alignment: .leading, spacing: 22) {
            Spacer()
            Text("Piyasa\nkimseyi\nbeklemez.")
                .font(Typeface.display(44))
                .foregroundStyle(Ink.cream)
                .lineSpacing(-2)
            Text("Sen de acele etme. Orsa bir aracı kurum değil. Burası masa: birim, kâğıt işlem, ajans.")
                .font(Typeface.sans(17))
                .foregroundStyle(Ink.paper)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private var second: some View {
        VStack(alignment: .leading, spacing: 18) {
            Spacer()
            Text("On bin\ndolarlık\nkâğıt.")
                .font(Typeface.display(40))
                .foregroundStyle(Ink.cream)
            Text("Demo hesap 10.000 USD ile açılır. Emirler piyasaya gitmez. Kaybedersen uyursun, kazanırsan öğreneceğin şey kâr değil, kuraldır.")
                .font(Typeface.sans(17))
                .foregroundStyle(Ink.paper)
            VStack(alignment: .leading, spacing: 10) {
                bullet("On birimlik müfredat, ezber değil.")
                bullet("TradingView grafiği ve Investing masası, yerinde.")
                bullet("Ajans: piyasa, jeopolitik, merkez bankası.")
            }
            .padding(.top, 8)
            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private var third: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Masaya\nisim.")
                .font(Typeface.display(40))
                .foregroundStyle(Ink.cream)
                .padding(.top, 28)
            TextField("Adın", text: $draft)
                .textInputAutocapitalization(.words)
                .font(Typeface.display(28))
                .foregroundStyle(Ink.cream)
                .padding(.bottom, 8)
                .overlay(alignment: .bottom) { Rectangle().fill(Ink.copper).frame(height: 1) }
            Toggle(isOn: $accepted) {
                Text("Kaldıraçlı işlemlerin çoğunun bireyselde eksiyle bittiğini, buradaki her şeyin eğitim olduğunu ve yatırım tavsiyesi sayılmadığını okudum.")
                    .font(Typeface.sans(13))
                    .foregroundStyle(Ink.paper)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .tint(Ink.copper)
            .padding(.top, 12)
            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private var bottom: some View {
        Group {
            if page < 2 {
                CopperButton(title: page == 0 ? "Devam" : "Anlaşıldı") {
                    Haptics.light()
                    withAnimation { page += 1 }
                }
            } else {
                CopperButton(title: "Masayı aç") {
                    guard accepted, !draft.trimmingCharacters(in: .whitespaces).isEmpty else {
                        Haptics.error()
                        return
                    }
                    desk.profile.name = draft.trimmingCharacters(in: .whitespaces)
                    desk.profile.acceptedRisk = true
                    desk.profile.finishedOnboarding = true
                    desk.profile.persist()
                    Task { await desk.alerts.request() }
                    Haptics.success()
                }
                .opacity(accepted && !draft.trimmingCharacters(in: .whitespaces).isEmpty ? 1 : 0.4)
            }
        }
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("—")
                .foregroundStyle(Ink.copper)
            Text(text)
                .font(Typeface.sans(15))
                .foregroundStyle(Ink.cream)
        }
    }
}
