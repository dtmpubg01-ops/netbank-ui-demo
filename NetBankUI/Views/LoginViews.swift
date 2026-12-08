import SwiftUI
import Foundation

struct SplashView: View {
    @EnvironmentObject private var store: AppStore
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(LinearGradient(colors: [Theme.red, Theme.redDeep], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 104, height: 104)
                    .shadow(color: Theme.red.opacity(0.35), radius: 18, y: 10)
                Text("d")
                    .font(.system(size: 62, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .offset(y: -2)
            }
            .scaleEffect(appeared ? 1 : 0.85)
            .opacity(appeared ? 1 : 0)

            VStack(spacing: 6) {
                Text("ドコモの銀行")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Theme.text)
                Text("ドコモSMTBネット銀行")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.sub)
            }

            Spacer()

            ProgressView()
                .tint(Theme.red)
                .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.bg.ignoresSafeArea())
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { appeared = true }
        }
        .task {
            try? await Task.sleep(nanoseconds: 1_300_000_000)
            store.finishSplash()
        }
    }
}

// MARK: - Onboarding

struct OnboardingView: View {
    @EnvironmentObject private var store: AppStore
    @State private var page = 0

    private let pages: [(String, String, String, Color)] = [
        ("building.columns.fill", "はじめての方へ", "口座開設は最短5分。\nスマホだけで完結します。", Theme.red),
        ("hand.raised.fill", "安心のセキュリティ", "生体認証とスマート認証NEOで\n大切な資産を守ります。", Theme.blue),
        ("creditcard.fill", "毎日のお金をひとつに", "残高・振込・ATM・デビットを\nこのアプリでまとめて管理。", Theme.green),
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("ドコモの銀行")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.red)
                Spacer()
                Button("スキップ") { store.finishOnboarding() }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Theme.sub)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            TabView(selection: $page) {
                ForEach(pages.indices, id: \.self) { i in
                    VStack(spacing: 28) {
                        Spacer()
                        ZStack {
                            Circle()
                                .fill(pages[i].3.opacity(0.10))
                                .frame(width: 190, height: 190)
                            Circle()
                                .fill(pages[i].3.opacity(0.16))
                                .frame(width: 130, height: 130)
                            Image(systemName: pages[i].0)
                                .font(.system(size: 62, weight: .regular))
                                .foregroundStyle(pages[i].3)
                        }
                        VStack(spacing: 12) {
                            Text(pages[i].1)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundStyle(Theme.text)
                            Text(pages[i].2)
                                .font(.system(size: 15))
                                .foregroundStyle(Theme.sub)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                        }
                        Spacer()
                        Spacer()
                    }
                    .tag(i)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            HStack(spacing: 6) {
                ForEach(pages.indices, id: \.self) { i in
                    Capsule()
                        .fill(i == page ? Theme.red : Theme.line)
                        .frame(width: i == page ? 22 : 8, height: 8)
                        .animation(.easeInOut(duration: 0.2), value: page)
                }
            }
            .padding(.bottom, 20)

            PrimaryButton(title: page == pages.count - 1 ? "はじめる" : "次へ") {
                if page == pages.count - 1 {
                    store.finishOnboarding()
                } else {
                    withAnimation { page += 1 }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
        }
        .background(Theme.bg.ignoresSafeArea())
    }
}

// MARK: - PIN pieces

struct PinDots: View {
    let filled: Int
    var count: Int = 4
    var error: Bool = false

    var body: some View {
        HStack(spacing: 16) {
            ForEach(0..<count, id: \.self) { i in
                Circle()
                    .fill(i < filled ? (error ? Theme.red : Theme.text) : Theme.line)
                    .frame(width: 14, height: 14)
                    .overlay(
                        Circle().stroke(error ? Theme.red : Color.clear, lineWidth: 1)
                    )
            }
        }
    }
}

struct ShakeEffect: GeometryEffect {
    var travel: CGFloat = 9
    var shakes: CGFloat

    var animatableData: CGFloat {
        get { shakes }
        set { shakes = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: travel * sin(shakes * .pi * 2), y: 0))
    }
}

// MARK: - Login (auth method select -> PIN / Face ID)

struct PinLoginView: View {
    private enum Stage { case select, pin }

    @EnvironmentObject private var store: AppStore

    @State private var stage: Stage = .select
    @State private var digits = ""
    @State private var error: String?
    @State private var attempts = 0
    @State private var locked = false
    @State private var shakes: CGFloat = 0
    @State private var showHelp = false
    @State private var showFace = false

    private let maxAttempts = 5

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                ZStack {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(LinearGradient(colors: [Theme.red, Theme.redDeep], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 74, height: 74)
                    Text("d")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
                .padding(.top, 36)

                VStack(spacing: 4) {
                    Text("ドコモの銀行")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundStyle(Theme.text)
                    Text(stage == .select ? "ログイン" : (locked ? "ロック中" : "暗証番号を入力してください"))
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.sub)
                }

                if stage == .select {
                    selectContent
                        .transition(.opacity)
                } else {
                    pinContent
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                }
            }
            .padding(.bottom, 30)
        }
        .background(Theme.bg.ignoresSafeArea())
        .alert("生体認証", isPresented: $showFace) {
            Button("認証する") {
                locked = false
                attempts = 0
                error = nil
                digits = ""
                store.login()
            }
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text("Face ID でログインします。")
        }
        .alert("認証ができない場合", isPresented: $showHelp) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("カスタマーセンター 0120-000-000（平日 9:00〜17:00）\n\nWEBログインパスワードでのログインは、このデモではご利用いただけません。")
        }
    }

    // MARK: 認証方式選択

    private var selectContent: some View {
        VStack(spacing: 14) {
            Text("認証方法を選択してください")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Theme.text)
                .padding(.top, 10)

            authButton(
                icon: "lock.fill",
                title: "PINコードのみを使用する",
                subtitle: "暗証番号（4桁）でログイン",
                enabled: true
            ) {
                withAnimation(.easeInOut(duration: 0.25)) { stage = .pin }
            }

            authButton(
                icon: "faceid",
                title: "生体認証を使用する",
                subtitle: store.biometricEnabled ? "Face ID でログイン" : "設定で生体認証が無効です",
                enabled: store.biometricEnabled
            ) {
                showFace = true
            }

            Button("認証ができない場合") { showHelp = true }
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Theme.sub)
                .padding(.top, 6)

            VStack(spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.green)
                    Text("スマート認証NEO")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.text)
                }
                Text("初期PINは 1234 です（設定 → セキュリティ から変更できます）")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.sub.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            .padding(.top, 10)
        }
    }

    private func authButton(icon: String, title: String, subtitle: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Theme.red.opacity(enabled ? 0.10 : 0.05))
                        .frame(width: 46, height: 46)
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(enabled ? Theme.red : Theme.sub.opacity(0.5))
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(enabled ? Theme.text : Theme.sub.opacity(0.6))
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.sub)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.line)
            }
            .padding(14)
            .frame(maxWidth: .infinity)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Theme.line, lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.6)
        .padding(.horizontal, 20)
    }

    // MARK: PIN入力

    private var pinContent: some View {
        VStack(spacing: 14) {
            HStack {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        stage = .select
                        digits = ""
                        error = nil
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("戻る")
                    }
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.sub)
                }
                Spacer()
                Text("半角数字4桁")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.sub)
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)

            PinDots(filled: digits.count, error: locked)
                .padding(.top, 6)
                .modifier(ShakeEffect(shakes: shakes))

            Text(error ?? " ")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.red)
                .frame(height: 18)

            Keypad { key in
                append(key)
            } onDelete: {
                if !digits.isEmpty { digits.removeLast() }
            }
            .opacity(locked ? 0.35 : 1)
            .disabled(locked)
            .padding(.horizontal, 26)

            if store.biometricEnabled {
                Button {
                    showFace = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "faceid")
                        Text(locked ? "生体認証でロック解除" : "生体認証でログイン")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.red)
                }
                .padding(.top, 2)
            }

            Button("暗証番号を忘れた方") { showHelp = true }
                .font(.system(size: 12))
                .foregroundStyle(Theme.sub)
                .padding(.bottom, 18)
        }
    }

    private func append(_ key: String) {
        guard !locked, digits.count < 4 else { return }
        error = nil
        digits.append(key == "00" ? "0" : key)
        if digits.count == 4 {
            let value = digits
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                verify(value)
            }
        }
    }

    private func verify(_ value: String) {
        if value == store.pin {
            store.login()
            return
        }
        attempts += 1
        digits = ""
        withAnimation(.linear(duration: 0.4)) { shakes += 1 }
        if attempts >= maxAttempts {
            locked = true
            error = "一定回数入力間違いが続いたため、ロックされました。"
        } else {
            error = "暗証番号が違います（あと \(maxAttempts - attempts) 回）"
        }
    }
}

// MARK: - PIN change

struct PinChangeView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    private enum Step {
        case current, new, confirm, done

        var title: String {
            switch self {
            case .current: return "現在の暗証番号"
            case .new: return "新しい暗証番号"
            case .confirm: return "新しい暗証番号（確認）"
            case .done: return "変更完了"
            }
        }
    }

    @State private var step: Step = .current
    @State private var digits = ""
    @State private var newPin = ""
    @State private var error: String?
    @State private var shakes: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            if step != .done {
                VStack(spacing: 10) {
                    Text(step.title)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Theme.text)
                    Text("半角数字4桁")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.sub)

                    PinDots(filled: digits.count, error: error != nil)
                        .padding(.top, 6)
                        .modifier(ShakeEffect(shakes: shakes))

                    Text(error ?? " ")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.red)
                        .frame(height: 18)
                }
                .padding(.top, 24)

                Keypad { key in
                    append(key)
                } onDelete: {
                    if !digits.isEmpty { digits.removeLast() }
                }
                .padding(.horizontal, 26)
                .padding(.top, 8)

                Spacer()
            } else {
                Spacer()
                ZStack {
                    Circle().fill(Theme.green.opacity(0.12)).frame(width: 92, height: 92)
                    Image(systemName: "checkmark")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(Theme.green)
                }
                Text("暗証番号を変更しました")
                    .font(.system(size: 18, weight: .bold))
                    .padding(.top, 16)
                Text("次回から新しい暗証番号でログインできます。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.sub)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
                Spacer()
                PrimaryButton(title: "閉じる") { dismiss() }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
            }
        }
        .navigationTitle("暗証番号の変更")
        .navigationBarTitleDisplayMode(.inline)
        .background(Theme.bg.ignoresSafeArea())
    }

    private func append(_ key: String) {
        guard digits.count < 4 else { return }
        error = nil
        digits.append(key == "00" ? "0" : key)
        if digits.count == 4 {
            let value = digits
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                advance(value)
            }
        }
    }

    private func advance(_ value: String) {
        switch step {
        case .current:
            if value == store.pin {
                digits = ""
                step = .new
            } else {
                fail("現在の暗証番号が違います")
            }
        case .new:
            if value == store.pin {
                fail("現在と同じ暗証番号は使用できません")
            } else {
                newPin = value
                digits = ""
                step = .confirm
            }
        case .confirm:
            if value == newPin {
                store.setPin(value)
                digits = ""
                step = .done
            } else {
                newPin = ""
                fail("暗証番号が一致しません。もう一度入力してください")
                step = .new
            }
        case .done:
            break
        }
    }

    private func fail(_ message: String) {
        digits = ""
        error = message
        withAnimation(.linear(duration: 0.4)) { shakes += 1 }
    }
}
