import SwiftUI
import Foundation
import UIKit

struct SplashView: View {
    @EnvironmentObject private var store: AppStore
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 8) {
            Spacer()
            Text("ドコモの銀行")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(Theme.red)
            Text("ドコモSMTBネット銀行")
                .font(.system(size: 12))
                .foregroundStyle(Theme.text)
            Spacer().frame(height: 40)
            ProgressView()
                .tint(Theme.red)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.card)
        .onAppear {
            withAnimation(.easeOut(duration: 0.35)) { appeared = true }
        }
        .task {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            store.finishSplash()
        }
    }
}

// MARK: - Onboarding

struct OnboardingView: View {
    @EnvironmentObject private var store: AppStore
    @State private var page = 0

    private let pages: [(String, String, String, Color)] = [
        ("building.columns", "はじめての方へ", "口座開設は最短5分。\nスマホだけで完結します。", Theme.blue),
        ("hand.raised", "安心のセキュリティ", "生体認証とスマート認証NEOで\n大切な資産を守ります。", Theme.tealTop),
        ("creditcard", "毎日のお金をひとつに", "残高・振込・ATM・デビットを\nこのアプリでまとめて管理。", Theme.red),
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("ドコモの銀行")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Theme.red)
                Spacer()
                Button("スキップ") { store.finishOnboarding() }
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.sub)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            TabView(selection: $page) {
                ForEach(pages.indices, id: \.self) { i in
                    VStack(spacing: 24) {
                        Spacer()
                        ZStack {
                            Circle().fill(pages[i].3.opacity(0.08)).frame(width: 170, height: 170)
                            Image(systemName: pages[i].0)
                                .font(.system(size: 54, weight: .light))
                                .foregroundStyle(pages[i].3)
                        }
                        VStack(spacing: 10) {
                            Text(pages[i].1)
                                .font(.system(size: 21, weight: .bold))
                                .foregroundStyle(Theme.text)
                            Text(pages[i].2)
                                .font(.system(size: 13))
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

            HStack(spacing: 5) {
                ForEach(pages.indices, id: \.self) { i in
                    Circle()
                        .fill(i == page ? Theme.blue : Theme.line)
                        .frame(width: 6, height: 6)
                }
            }
            .padding(.bottom, 18)

            PrimaryButton(title: page == pages.count - 1 ? "はじめる" : "次へ") {
                if page == pages.count - 1 {
                    store.finishOnboarding()
                } else {
                    withAnimation { page += 1 }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Theme.card)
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
                    .frame(width: 13, height: 13)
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

// MARK: - Login (biometric screen, like the real app)

struct PinLoginView: View {
    private enum Stage { case login, pin }

    @EnvironmentObject private var store: AppStore

    @State private var stage: Stage = .login
    @State private var digits = ""
    @State private var error: String?
    @State private var attempts = 0
    @State private var locked = false
    @State private var shakes: CGFloat = 0
    @State private var showHelp = false
    @State private var showFace = false
    @State private var authing = false

    private let maxAttempts = 5

    var body: some View {
        ZStack {
            if authing {
                VStack(spacing: 18) {
                    Text("スマート認証NEOシステムと\n通信しています。")
                        .font(.system(size: 13))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Theme.text)
                    ProgressView()
                        .tint(Theme.sub)
                }
                .transition(.opacity)
            } else {
                mainContent
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.card)
        .alert("生体認証", isPresented: $showFace) {
            Button("認証する") { beginAuth() }
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text(store.biometricEnabled ? "Face ID / Touch ID でログインします。" : "この端末では生体認証が利用できません。")
        }
        .alert("認証ができない場合", isPresented: $showHelp) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("カスタマーセンター 0120-000-000（平日 9:00〜17:00）\n\nWEBログインパスワードでのログインは、このデモではご利用いただけません。")
        }
    }

    private var mainContent: some View {
        VStack(spacing: 0) {
            Spacer()

            if stage == .login {
                loginContent
                    .transition(.opacity)
            } else {
                pinContent
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }

            Spacer()

            VStack(spacing: 8) {
                if stage == .login {
                    Button("PINコードでログイン") {
                        withAnimation(.easeInOut(duration: 0.22)) { stage = .pin }
                    }
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.blue)
                }
                Button("認証ができない場合") { showHelp = true }
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.sub)
            }
            .padding(.bottom, 26)
        }
    }

    private func beginAuth() {
        withAnimation(.easeInOut(duration: 0.25)) { authing = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            store.login()
        }
    }

    // MARK: biometric screen

    private var loginContent: some View {
        VStack(spacing: 0) {
            VStack(spacing: 6) {
                Text("ドコモの銀行")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(Theme.red)
                Text("ドコモSMTBネット銀行")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.text)
            }

            Spacer().frame(height: 96)

            Button {
                showFace = true
            } label: {
                VStack(spacing: 7) {
                    Image(systemName: "touchid")
                        .font(.system(size: 40, weight: .light))
                        .foregroundStyle(Theme.red)
                    Text("Touch ID")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.text)
                }
                .frame(width: 100, height: 100)
                .background(Color(red: 0.949, green: 0.949, blue: 0.957))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)
            .opacity(store.biometricEnabled ? 1 : 0.45)
            .disabled(!store.biometricEnabled)
        }
    }

    // MARK: pin screen

    private var pinContent: some View {
        VStack(spacing: 16) {
            VStack(spacing: 6) {
                Text("暗証番号を入力してください")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.text)
                Text("半角数字4桁")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.sub)
            }

            PinDots(filled: digits.count, error: locked)
                .modifier(ShakeEffect(shakes: shakes))

            Text(error ?? " ")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Theme.red)
                .frame(height: 16)

            Keypad { key in
                append(key)
            } onDelete: {
                if !digits.isEmpty { digits.removeLast() }
            }
            .opacity(locked ? 0.35 : 1)
            .disabled(locked)
            .padding(.horizontal, 34)

            Button("生体認証を使用する") { showFace = true }
                .font(.system(size: 12))
                .foregroundStyle(Theme.blue)
                .opacity(store.biometricEnabled ? 1 : 0.4)
                .disabled(!store.biometricEnabled)

            Button {
                withAnimation(.easeInOut(duration: 0.22)) {
                    stage = .login
                    digits = ""
                    error = nil
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left").font(.system(size: 10))
                    Text("戻る").font(.system(size: 11))
                }
                .foregroundStyle(Theme.sub)
            }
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
            beginAuth()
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
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.text)
                    Text("半角数字4桁")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.sub)

                    PinDots(filled: digits.count, error: error != nil)
                        .padding(.top, 6)
                        .modifier(ShakeEffect(shakes: shakes))

                    Text(error ?? " ")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.red)
                        .frame(height: 16)
                }
                .padding(.top, 24)

                Keypad { key in
                    append(key)
                } onDelete: {
                    if !digits.isEmpty { digits.removeLast() }
                }
                .padding(.horizontal, 34)
                .padding(.top, 6)

                Spacer()
            } else {
                Spacer()
                ZStack {
                    Circle().fill(Theme.green.opacity(0.12)).frame(width: 86, height: 86)
                    Image(systemName: "checkmark")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(Theme.green)
                }
                Text("暗証番号を変更しました")
                    .font(.system(size: 17, weight: .bold))
                    .padding(.top, 14)
                Text("次回から新しい暗証番号でログインできます。")
                    .font(.system(size: 12))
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
        .background(Theme.card.ignoresSafeArea())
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
