import SwiftUI
import Foundation
import UIKit

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showLogout = false

    var body: some View {
        List {
            Section {
                HStack(spacing: 12) {
                    ZStack {
                        Circle().fill(Theme.red.opacity(0.10)).frame(width: 48, height: 48)
                        Text(String(store.userName.prefix(1)))
                            .font(.system(size: 19, weight: .bold))
                            .foregroundStyle(Theme.red)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(store.userName)
                            .font(.system(size: 16, weight: .semibold))
                        Text("お客さま番号 NB-88231")
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.sub)
                    }
                }
                .padding(.vertical, 4)
            }

            Section("セキュリティ") {
                NavigationLink {
                    AuthSettingsView()
                } label: {
                    ServiceRow(symbol: "faceid", title: "生体認証・スマート認証NEO")
                }
                NavigationLink {
                    PinChangeView()
                } label: {
                    ServiceRow(symbol: "lock.rotation", title: "暗証番号の変更", subtitle: "ログイン用PINコード（4桁）")
                }
                Toggle(isOn: $store.biometricEnabled) {
                    Text("生体認証でログイン")
                        .font(.system(size: 15))
                }
                .tint(Theme.red)
            }

            Section("通知") {
                Toggle(isOn: $store.pushEnabled) {
                    Text("プッシュ通知")
                        .font(.system(size: 15))
                }
                .tint(Theme.red)
                NavigationLink {
                    NotificationSettingsView()
                } label: {
                    Text("通知の種類")
                        .font(.system(size: 15))
                }
            }

            Section("表示") {
                NavigationLink {
                    IconSettingView()
                } label: {
                    ServiceRow(symbol: "app.badge", title: "アイコン設定", subtitle: "お好みのアイコンに変更")
                }
            }

            Section("サポート") {
                NavigationLink {
                    AboutView()
                } label: {
                    Text("アプリについて")
                        .font(.system(size: 15))
                }
                NavigationLink {
                    TermsView()
                } label: {
                    Text("利用規約・プライバシーポリシー")
                        .font(.system(size: 15))
                }
                NavigationLink {
                    ContactView()
                } label: {
                    Text("お問い合わせ")
                        .font(.system(size: 15))
                }
            }

            Section {
                Button(role: .destructive) {
                    showLogout = true
                } label: {
                    Text("ログアウト")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.bg)
        .navigationTitle("設定")
        .confirmationDialog("ログアウトしますか？", isPresented: $showLogout, titleVisibility: .visible) {
            Button("ログアウト", role: .destructive) { store.logout() }
            Button("キャンセル", role: .cancel) {}
        }
    }
}

// MARK: - Auth settings

struct AuthSettingsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var smartAuth = true
    @State private var pinAuth = false

    var body: some View {
        List {
            Section {
                Toggle("生体認証（Face ID）", isOn: $store.biometricEnabled)
                    .tint(Theme.red)
                Toggle("PINコード認証", isOn: $pinAuth)
                    .tint(Theme.red)
            } header: {
                Text("ログイン認証")
            } footer: {
                Text("スマート認証NEOのご登録には、本人確認書類と顔写真の撮影が必要です。")
            }

            Section("スマート認証NEO") {
                Toggle("取引承認に使用する", isOn: $smartAuth)
                    .tint(Theme.red)
                NavigationLink("登録状況") {
                    VStack(spacing: 14) {
                        Image(systemName: "checkmark.shield.fill")
                            .font(.system(size: 46))
                            .foregroundStyle(Theme.green)
                        Text("登録済み")
                            .font(.system(size: 18, weight: .bold))
                        Text("この端末はスマート認証NEOに登録されています。")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.sub)
                            .multilineTextAlignment(.center)
                    }
                    .padding(30)
                    .navigationTitle("登録状況")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.bg)
        .navigationTitle("セキュリティ")
    }
}

// MARK: - Notification settings

struct NotificationSettingsView: View {
    @State private var push = true
    @State private var mail = false
    @State private var campaign = true
    @State private var balance = true

    var body: some View {
        List {
            Section {
                Toggle("プッシュ通知", isOn: $push).tint(Theme.red)
                Toggle("メール通知", isOn: $mail).tint(Theme.red)
            } header: {
                Text("通知方法")
            }

            Section {
                Toggle("入出金のお知らせ", isOn: $balance).tint(Theme.red)
                Toggle("キャンペーン・おすすめ", isOn: $campaign).tint(Theme.red)
            } header: {
                Text("通知する内容")
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.bg)
        .navigationTitle("通知設定")
    }
}

// MARK: - Icon setting

struct IconSettingView: View {
    @EnvironmentObject private var store: AppStore

    private let columns = [GridItem(.adaptive(minimum: 88), spacing: 14)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("アプリのアイコンを変更できます。お好みのテーマを選択してください。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.sub)

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(0..<Mock.themeIconCount, id: \.self) { i in
                        Button {
                            store.selectedIcon = i
                        } label: {
                            ZStack(alignment: .topTrailing) {
                                Image(uiImage: Self.icon(i))
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 78, height: 78)
                                    .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 17, style: .continuous)
                                            .stroke(store.selectedIcon == i ? Theme.red : Theme.line, lineWidth: store.selectedIcon == i ? 2.5 : 1)
                                    )
                                if store.selectedIcon == i {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 18))
                                        .foregroundStyle(Theme.red)
                                        .background(Circle().fill(.white))
                                        .offset(x: 4, y: -4)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text("※ デモ版ではアイコンの選択のみ反映されます（ホーム画面のアイコンは変更されません）。")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.sub)
                    .padding(.top, 6)
            }
            .padding(16)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("アイコン設定")
        .navigationBarTitleDisplayMode(.inline)
    }

    static func icon(_ index: Int) -> UIImage {
        UIImage(named: String(format: "icon_%02d", index)) ?? UIImage()
    }
}

struct CustomerInfoView: View {
    @State private var name = "山田 太郎"
    @State private var birthday = "1990年1月1日"
    @State private var address = "東京都渋谷区神宮前1-1-1"
    @State private var phone = "090-0000-0000"
    @State private var email = "taro.yamada@example.jp"
    @State private var saved = false

    var body: some View {
        List {
            Section("お客さま情報") {
                LabeledContent("お客さま番号", value: "NB-88231")
                HStack {
                    Text("氏名")
                    Spacer()
                    TextField("氏名", text: $name)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(Theme.sub)
                }
                LabeledContent("生年月日", value: birthday)
            }

            Section("ご連絡先") {
                HStack(alignment: .top) {
                    Text("ご住所")
                    Spacer()
                    TextField("ご住所", text: $address, axis: .vertical)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(Theme.sub)
                }
                HStack {
                    Text("電話番号")
                    Spacer()
                    TextField("電話番号", text: $phone)
                        .keyboardType(.phonePad)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(Theme.sub)
                }
                HStack {
                    Text("メールアドレス")
                    Spacer()
                    TextField("メールアドレス", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(Theme.sub)
                }
            }

            Section {
                Button {
                    saved = true
                } label: {
                    Text("変更を保存する")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(maxWidth: .infinity)
                }
                .disabled(name.isEmpty || address.isEmpty)
            } footer: {
                Text("ご住所・電話番号の変更は即時反映されます（デモ）。")
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.bg)
        .navigationTitle("お客さま情報照会・変更")
        .navigationBarTitleDisplayMode(.inline)
        .alert("保存しました", isPresented: $saved) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("お客さま情報を更新しました。")
        }
    }
}

// MARK: - About / terms / contact

struct AboutView: View {
    var body: some View {
        List {
            Section {
                HStack {
                    Spacer()
                    VStack(spacing: 10) {
                        Image(uiImage: UIImage(named: "icon_00") ?? UIImage())
                            .resizable()
                            .scaledToFit()
                            .frame(width: 84, height: 84)
                            .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                        Text("ドコモの銀行")
                            .font(.system(size: 16, weight: .bold))
                        Text("バージョン 21.15.1")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.sub)
                    }
                    Spacer()
                }
                .padding(.vertical, 12)
            }

            Section("アプリ情報") {
                LabeledContent("アプリ名", value: "ドコモの銀行")
                LabeledContent("バージョン", value: "21.15.1")
                LabeledContent("ビルド", value: "1")
                LabeledContent("提供", value: "ドコモSMTBネット銀行")
            }

            Section("ライセンス") {
                ForEach(["Alamofire", "Firebase", "Realm", "RxSwift", "Lottie", "Kingfisher"], id: \.self) { lib in
                    NavigationLink(lib) {
                        ScrollView {
                            Text("\(lib)\n\nMIT License\n\nPermission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the \"Software\"), to deal in the Software without restriction.")
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.text)
                                .padding(16)
                        }
                        .navigationTitle(lib)
                        .navigationBarTitleDisplayMode(.inline)
                    }
                }
            }

            Section {
                Text("本アプリはUI再現のためのデモです。実際の入出金・振込・口座情報は一切発生しません。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.sub)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.bg)
        .navigationTitle("アプリについて")
    }
}

struct TermsView: View {
    private let body1 = """
    第1条（適用）
    本規約は、当社が提供する「ドコモの銀行」アプリ（以下「本アプリ」）の利用に関する条件を、本アプリを利用するお客さまと当社との間で定めるものです。

    第2条（利用登録）
    お客さまは、本規約に同意のうえ、所定の登録手続きを行うことで本アプリを利用できます。

    第3条（暗証番号・パスワードの管理）
    お客さまは、ログインパスワード、キャッシュカード暗証番号その他の認証情報を自己の責任において厳重に管理するものとします。

    第4条（禁止事項）
    お客さまは、本アプリの利用にあたり、法令または公序良俗に違反する行為、当社または第三者の権利を侵害する行為を行ってはなりません。

    第5条（免責）
    本アプリはデモンストレーション目的で提供されており、実際の金融取引は行われません。
    """

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("利用規約")
                    .font(.system(size: 22, weight: .bold))
                Text("最終改定日：2026年11月1日")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.sub)
                Text(body1)
                    .font(.system(size: 13))
                    .lineSpacing(6)
            }
            .padding(16)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("利用規約")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ContactView: View {
    var body: some View {
        List {
            Section("お問い合わせ窓口") {
                LabeledContent("電話", value: "0120-000-000")
                LabeledContent("受付時間", value: "平日 9:00〜17:00")
                LabeledContent("メール", value: "support@example.jp")
            }
            Section {
                Text("デモ版のため、お問い合わせは受け付けておりません。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.sub)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.bg)
        .navigationTitle("お問い合わせ")
    }
}
