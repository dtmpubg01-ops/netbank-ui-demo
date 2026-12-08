import SwiftUI
import Foundation

struct MainTabView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        TabView(selection: $store.tab) {
            NavigationStack { HomeView() }
                .tabItem { Label("ホーム", systemImage: "house") }
                .tag(0)

            NavigationStack { HelpView() }
                .tabItem { Label("使いかた", systemImage: "questionmark.circle") }
                .tag(1)

            NavigationStack { MenuView() }
                .tabItem { Label("メニュー", systemImage: "square.grid.2x2") }
                .tag(2)
        }
        .sheet(item: $store.sheet) { route in
            SheetRoot(route: route)
                .environmentObject(store)
        }
    }
}

struct SheetRoot: View {
    let route: SheetRoute
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            switch route {
            case .transfer:
                TransferFlow()
            case .atm:
                AtmFlow()
            case .loan:
                LoanView()
            case .debit:
                DebitCardView()
            case .openAccount:
                AccountOpenView()
            case .tsumitate:
                TsumitateView()
            case .authList:
                AuthListView()
            case .cotra:
                CotraView()
            }
        }
        .tint(Theme.blue)
    }
}

// MARK: - Home

struct HomeView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                topBar
                accountCard
                quickActions
                dAccountCard
                cardSection
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 20)
        }
        .background(Theme.bg)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var topBar: some View {
        HStack {
            NavigationLink {
                NotificationsView()
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "envelope")
                        .font(.system(size: 21, weight: .light))
                        .foregroundStyle(Theme.text)
                    if store.unreadCount > 0 {
                        Circle().fill(Theme.red).frame(width: 6, height: 6).offset(x: 2, y: -1)
                    }
                }
            }
            Spacer()
            NavigationLink {
                HelpView()
            } label: {
                Image(systemName: "questionmark.circle")
                    .font(.system(size: 21, weight: .light))
                    .foregroundStyle(Theme.text)
            }
        }
        .padding(.horizontal, 4)
        .padding(.top, 6)
        .padding(.bottom, 2)
    }

    private var accountCard: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 5) {
                Circle().fill(Color(red: 0.35, green: 0.85, blue: 0.45)).frame(width: 6, height: 6)
                Text("スマート認証NEO")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.95))
            }

            Text("\(store.account.branch) \(store.account.number)")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.95))

            HStack(spacing: 6) {
                HStack(spacing: 6) {
                    Text("代表口座 \(store.account.name)")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(Theme.text)
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.red)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(.white)
                .clipShape(Capsule())
            }

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(yen(store.account.balance))
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Image(systemName: "eye")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.8))
            }

            Rectangle()
                .fill(.white.opacity(0.28))
                .frame(height: 0.6)
                .padding(.top, 2)

            HStack(spacing: 0) {
                stat("ランク", store.rank)
                divider
                stat("ATM入出金", "\(store.atmFreeCount)回 無料")
                divider
                stat("他行宛振込", "\(store.transferFreeCount)回 無料")
                divider
                stat("dポイント", "\(store.dPoints)")
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [Theme.tealTop, Theme.tealBottom],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(spacing: 3) {
            Text(label)
                .font(.system(size: 9))
                .foregroundStyle(.white.opacity(0.75))
            Text(value)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity)
    }

    private var divider: some View {
        Rectangle().fill(.white.opacity(0.25)).frame(width: 0.6, height: 26)
    }

    private var quickActions: some View {
        VStack(spacing: 16) {
            HStack(spacing: 0) {
                quick("アプリでATM", "banknote", badge: "いつでも0円") { store.sheet = .atm }
                NavigationLink { StatementsView() } label: {
                    quickLabel("入出金明細", "list.bullet.rectangle")
                }
                .buttonStyle(.plain)
                quick("振込", "arrow.left.arrow.right") { store.sheet = .transfer }
                NavigationLink { StatementsView() } label: {
                    quickLabel("残高照会", "yensign.circle")
                }
                .buttonStyle(.plain)
            }
            HStack(spacing: 0) {
                NavigationLink { AccountsListView() } label: {
                    quickLabel("口座一覧", "rectangle.stack")
                }
                .buttonStyle(.plain)
                quick("振替", "arrow.triangle.2.circlepath") { store.sheet = .transfer }
                NavigationLink { CustomerInfoView() } label: {
                    quickLabel("お客さま情報", "person")
                }
                .buttonStyle(.plain)
                quick("もっと見る", "chevron.down.circle") { store.tab = 2 }
            }
        }
        .padding(.vertical, 16)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func quick(_ title: String, _ symbol: String, badge: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            quickLabel(title, symbol, badge: badge)
        }
        .buttonStyle(.plain)
    }

    private func quickLabel(_ title: String, _ symbol: String, badge: String? = nil) -> some View {
        VStack(spacing: 6) {
            ZStack(alignment: .top) {
                Circle()
                    .fill(Color(red: 0.960, green: 0.965, blue: 0.970))
                    .frame(width: 46, height: 46)
                Image(systemName: symbol)
                    .font(.system(size: 20, weight: .light))
                    .foregroundStyle(Theme.text)
                    .frame(width: 46, height: 46)
                if let badge {
                    Text(badge)
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(Theme.blue)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(.white)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Theme.blue.opacity(0.35), lineWidth: 0.6))
                        .offset(y: -7)
                }
            }
            Text(title)
                .font(.system(size: 10))
                .foregroundStyle(Theme.text)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
    }

    private var dAccountCard: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle().fill(Theme.red).frame(width: 26, height: 26)
                Text("d")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("dアカウント")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Theme.text)
                HStack(spacing: 6) {
                    Text("d POINT")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Theme.red)
                    Text("ドコモサービス利用特典についてはこちら")
                        .font(.system(size: 9))
                        .foregroundStyle(Theme.sub)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 11))
                .foregroundStyle(Theme.sub.opacity(0.5))
        }
        .padding(13)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var cardSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("カード")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.text)
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 10)

            Button { store.sheet = .debit } label: {
                cardRow(title: "デビットカード", detail: "VISA •••• \(store.debitCard.last4)", icon: "creditcard")
            }
            .buttonStyle(.plain)

            Rectangle().fill(Theme.line).frame(height: 0.6).padding(.leading, 52)

            Button { store.sheet = .loan } label: {
                cardRow(title: "カードローン", detail: "ご利用可能額 500万円", icon: "percent")
            }
            .buttonStyle(.plain)

            Rectangle().fill(Theme.line).frame(height: 0.6).padding(.leading, 52)

            NavigationLink {
                GoalAccountsView()
            } label: {
                cardRow(title: "目的別口座", detail: "\(store.goals.count)口座 · 最大10口座", icon: "flag")
            }
            .buttonStyle(.plain)
        }
        .padding(.bottom, 6)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func cardRow(title: String, detail: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .light))
                .foregroundStyle(Theme.text)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.text)
                Text(detail)
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.sub)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 11))
                .foregroundStyle(Theme.sub.opacity(0.5))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
    }
}

// MARK: - Menu

struct MenuView: View {
    @EnvironmentObject private var store: AppStore

    private var txnItems: [ServiceItem] { Mock.services.filter { [.transfer, .statement, .atm, .cotra].contains($0.route) } }
    private var cardItems: [ServiceItem] { Mock.services.filter { [.debit, .loan, .tsumitate, .goal, .openAccount].contains($0.route) } }
    private var otherItems: [ServiceItem] { Mock.services.filter { [.authList, .customerInfo, .securities, .settings, .about].contains($0.route) } }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                SectionCard(title: "お取引") {
                    VStack(spacing: 0) {
                        ForEach(txnItems) { item in
                            row(item).padding(.vertical, 10)
                            if item.id != txnItems.last?.id {
                                Rectangle().fill(Theme.line).frame(height: 0.6).padding(.leading, 40)
                            }
                        }
                    }
                }

                SectionCard(title: "カード・貯蓄") {
                    VStack(spacing: 0) {
                        ForEach(cardItems) { item in
                            row(item).padding(.vertical, 10)
                            if item.id != cardItems.last?.id {
                                Rectangle().fill(Theme.line).frame(height: 0.6).padding(.leading, 40)
                            }
                        }
                    }
                }

                SectionCard(title: "その他") {
                    VStack(spacing: 0) {
                        ForEach(otherItems) { item in
                            row(item).padding(.vertical, 10)
                            if item.id != otherItems.last?.id {
                                Rectangle().fill(Theme.line).frame(height: 0.6).padding(.leading, 40)
                            }
                        }
                    }
                }

                Button {
                    store.logout()
                } label: {
                    Text("ログアウト")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Theme.sub)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Theme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)

                Text("ドコモの銀行 21.15.1")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.sub.opacity(0.7))
                    .padding(.top, 4)
            }
            .padding(12)
        }
        .background(Theme.bg)
        .navigationTitle("メニュー")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func row(_ item: ServiceItem) -> some View {
        switch item.route {
        case .statement:
            NavigationLink { StatementsView() } label: { rowLabel(item) }.buttonStyle(.plain)
        case .goal:
            NavigationLink { GoalAccountsView() } label: { rowLabel(item) }.buttonStyle(.plain)
        case .securities:
            NavigationLink { SecuritiesView() } label: { rowLabel(item) }.buttonStyle(.plain)
        case .settings:
            NavigationLink { SettingsView() } label: { rowLabel(item) }.buttonStyle(.plain)
        case .about:
            NavigationLink { AboutView() } label: { rowLabel(item) }.buttonStyle(.plain)
        case .customerInfo:
            NavigationLink { CustomerInfoView() } label: { rowLabel(item) }.buttonStyle(.plain)
        case .transfer:
            Button { store.sheet = .transfer } label: { rowLabel(item) }.buttonStyle(.plain)
        case .atm:
            Button { store.sheet = .atm } label: { rowLabel(item) }.buttonStyle(.plain)
        case .debit:
            Button { store.sheet = .debit } label: { rowLabel(item) }.buttonStyle(.plain)
        case .loan:
            Button { store.sheet = .loan } label: { rowLabel(item) }.buttonStyle(.plain)
        case .tsumitate:
            Button { store.sheet = .tsumitate } label: { rowLabel(item) }.buttonStyle(.plain)
        case .openAccount:
            Button { store.sheet = .openAccount } label: { rowLabel(item) }.buttonStyle(.plain)
        case .authList:
            Button { store.sheet = .authList } label: { rowLabel(item) }.buttonStyle(.plain)
        case .cotra:
            Button { store.sheet = .cotra } label: { rowLabel(item) }.buttonStyle(.plain)
        case .none:
            EmptyView()
        }
    }

    private func rowLabel(_ item: ServiceItem) -> some View {
        ServiceRow(symbol: item.symbol, title: item.title, subtitle: item.subtitle, badge: item.badge)
    }
}

// MARK: - Help (使いかた)

struct HelpView: View {
    private struct HelpItem: Identifiable {
        let id = UUID()
        let title: String
        let detail: String
        let icon: String
    }

    private let items: [HelpItem] = [
        HelpItem(title: "アプリでATM", detail: "スマホだけでATMの入出金。カード不要でご利用いただけます。", icon: "banknote"),
        HelpItem(title: "振込・振替", detail: "登録済みの振込先へ、24時間いつでもお振込みいただけます。", icon: "arrow.left.arrow.right"),
        HelpItem(title: "スマート認証NEO", detail: "生体認証とPINコードで、安全にログイン・取引承認ができます。", icon: "faceid"),
        HelpItem(title: "目的別口座", detail: "旅行・マイカーなど目的ごとに、最大10口座まで作成できます。", icon: "flag"),
        HelpItem(title: "ことら送金", detail: "電話番号やメールアドレス宛に、10万円まで送金できます。", icon: "paperplane"),
        HelpItem(title: "入出金明細", detail: "過去の入出金を確認・CSVでダウンロードできます。", icon: "list.bullet.rectangle"),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                SectionCard {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("使いかたガイド")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Theme.text)
                        Text("よくあるご質問と機能のご案内")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.sub)
                    }
                }

                SectionCard {
                    VStack(spacing: 0) {
                        ForEach(items) { item in
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: item.icon)
                                    .font(.system(size: 18, weight: .light))
                                    .foregroundStyle(Theme.blue)
                                    .frame(width: 26)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(item.title)
                                        .font(.system(size: 14, weight: .medium))
                                    Text(item.detail)
                                        .font(.system(size: 11))
                                        .foregroundStyle(Theme.sub)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 11)
                            if item.id != items.last?.id {
                                Rectangle().fill(Theme.line).frame(height: 0.6).padding(.leading, 38)
                            }
                        }
                    }
                }

                SectionCard(title: "お問い合わせ") {
                    VStack(spacing: 8) {
                        RowLine(title: "電話", value: "0120-000-000")
                        RowLine(title: "受付時間", value: "平日 9:00〜17:00")
                        RowLine(title: "メール", value: "support@example.jp")
                    }
                }
            }
            .padding(12)
        }
        .background(Theme.bg)
        .navigationTitle("使いかた")
        .navigationBarTitleDisplayMode(.inline)
    }
}
