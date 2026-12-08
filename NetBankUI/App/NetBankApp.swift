import SwiftUI

@main
struct NetBankDemoApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(Theme.red)
                .preferredColorScheme(.light)
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            switch store.phase {
            case .splash:
                SplashView()
            case .onboarding:
                OnboardingView()
            case .login:
                PinLoginView()
            case .main:
                MainTabView()
            }
        }
    }
}
