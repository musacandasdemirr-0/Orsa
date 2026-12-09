import SwiftUI

enum DeskTab: CaseIterable {
    case piyasa, egitim, demo, haber, hesap

    var title: String {
        switch self {
        case .piyasa: return "Piyasa"
        case .egitim: return "Birim"
        case .demo: return "Demo"
        case .haber: return "Ajans"
        case .hesap: return "Masa"
        }
    }

    var mark: String {
        switch self {
        case .piyasa: return "Ⅰ"
        case .egitim: return "Ⅱ"
        case .demo: return "Ⅲ"
        case .haber: return "Ⅳ"
        case .hesap: return "Ⅴ"
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var desk: Desk
    @State private var tab: DeskTab = .piyasa

    var body: some View {
        Group {
            if desk.profile.finishedOnboarding {
                ZStack(alignment: .bottom) {
                    Ink.void.ignoresSafeArea()
                    tabBody
                        .padding(.bottom, 64)
                    tabBar
                }
                .ignoresSafeArea(.keyboard)
            } else {
                OnboardingView()
            }
        }
        .tint(Ink.copper)
        .onAppear { desk.boot() }
    }

    @ViewBuilder
    private var tabBody: some View {
        switch tab {
        case .piyasa: MarketHomeView()
        case .egitim: LearnHomeView()
        case .demo: TradeHomeView()
        case .haber: NewsHomeView()
        case .hesap: ProfileView()
        }
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(DeskTab.allCases, id: \.self) { item in
                Button {
                    Haptics.light()
                    tab = item
                } label: {
                    VStack(spacing: 4) {
                        Text(item.mark)
                            .font(Typeface.display(13))
                            .foregroundStyle(tab == item ? Ink.copper : Ink.faint)
                        Text(item.title)
                            .font(Typeface.sans(10, weight: tab == item ? .semibold : .regular))
                            .foregroundStyle(tab == item ? Ink.cream : Ink.mute)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                    .padding(.bottom, 8)
                }
                .buttonStyle(.plain)
            }
        }
        .background(
            Rectangle()
                .fill(Ink.well)
                .overlay(alignment: .top) { Rectangle().fill(Ink.hair).frame(height: 0.5) }
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
