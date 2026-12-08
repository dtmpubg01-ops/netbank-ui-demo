import SwiftUI
import Foundation

struct MainTabView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        TabView(selection: $store.tab) {
            NavigationStack { HomeView() }
                .tabItem { Label("ホーム", systemImage: "house.fill") }
                .tag(0)

            NavigationStack { TransferHubView() }
                .tabItem { Label("送金・支払", systemImage: "yensign.circle") }
                .tag(1)

            NavigationStack { CampaignListView() }
                .tabItem { Label("キャンペーン", systemImage: "gift") }
                .tag(2)

            NavigationStack { HelpView() }
                .tabItem { Label("使いかた", systemImage: "book") }
                .tag(3)

            NavigationStack { MenuView() }
                .tabItem { Label("メニュー", systemImage: "square.grid.2x2") }
                .tag(4)
        }
        .tint(Theme.red)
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
            VStack(spacing: 0) {
                header
                noticeBar

                VStack(spacing: 16) {
                    balanceCard
                    quickGrid
                    dAccountCard
                    debitSection
                    securitiesSection
                    goalSection
                    productSection
                    recentSection
                }
                .padding(.horizontal, 12)
                .padding(.top, 12)
                .padding(.bottom, 20)
            }
        }
        .background(Theme.bg)
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: header / notice

    private var header: some View {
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
        .padding(.horizontal, 16)
        .frame(height: 48)
        .background(Theme.card)
    }

    private var noticeBar: some View {
        NavigationLink {
            NotificationsView()
        } label: {
            HStack(spacing: 8) {
                Text("銀行からのお知らせ")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color(red: 0.35, green: 0.72, blue: 0.33))
                    .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
                Text("ただいま一部のサービスがご利用いただけません。")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.text)
                    .lineLimit(1)
                Text("詳細はこちら")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.blue)
                    .underline()
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Theme.card)
            .overlay(alignment: .bottom) {
                Rectangle().fill(Theme.line).frame(height: 0.6)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: balance

    private var balanceCard: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 5) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(Color(red: 0.35, green: 0.85, blue: 0.45))
                Text("スマート認証NEO")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.95))
                Spacer()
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

            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(formatted(store.account.balance))
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("円")
                    .font(.system(size: 14, weight: .medium))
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
                vline
                stat("ATM入出金", "\(store.atmFreeCount)回 無料")
                vline
                stat("他行宛振込", "\(store.transferFreeCount)回 無料")
                vline
                stat("ポイント", "\(store.dPoints)")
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

    private var vline: some View {
        Rectangle().fill(.white.opacity(0.25)).frame(width: 0.6, height: 26)
    }

    private func formatted(_ value: Int) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        return f.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    // MARK: quick grid

    private var quickGrid: some View {
        VStack(spacing: 14) {
            HStack(spacing: 0) {
                quick("アプリでATM", "banknote", badge: "いつでも0円") { store.sheet = .atm }
                NavigationLink { StatementsView() } label: {
                    quickLabel("入出金明細", "list.bullet.rectangle")
                }.buttonStyle(.plain)
                quick("振込", "arrow.left.arrow.right") { store.sheet = .transfer }
                NavigationLink { StatementsView() } label: {
                    quickLabel("残高照会", "yensign.circle")
                }.buttonStyle(.plain)
            }
            HStack(spacing: 0) {
                quick("振替", "arrow.triangle.2.circlepath") { store.sheet = .transfer }
                NavigationLink { SecuritiesView() } label: {
                    quickLabel("SBIハイブリッド\n預金", "h.square")
                }.buttonStyle(.plain)
                quick("円定期預金", "yensign.square", badge: "1年もの金利UP") { store.sheet = .tsumitate }
                quick("デビット", "creditcard") { store.sheet = .debit }
            }
            HStack(spacing: 0) {
                quick("住宅ローン", "house") { store.sheet = .loan }
                NavigationLink { CustomerInfoView() } label: {
                    quickLabel("お客さま情報", "person")
                }.buttonStyle(.plain)
                NavigationLink { TransferHubView() } label: {
                    quickLabel("税金等支払", "doc.text")
                }.buttonStyle(.plain)
                quick("サービスをさがす", "magnifyingglass") { store.tab = 4 }
            }

            Button {
                store.tab = 4
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10))
                    Text("すべてのサービス")
                        .font(.system(size: 12))
                }
                .foregroundStyle(Theme.text)
            }
            .padding(.top, 2)
        }
        .padding(.vertical, 14)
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
        VStack(spacing: 5) {
            ZStack(alignment: .top) {
                Circle()
                    .fill(Color(red: 0.960, green: 0.965, blue: 0.970))
                    .frame(width: 44, height: 44)
                Image(systemName: symbol)
                    .font(.system(size: 19, weight: .light))
                    .foregroundStyle(Theme.text)
                    .frame(width: 44, height: 44)
                if let badge {
                    Text(badge)
                        .font(.system(size: 7.5, weight: .bold))
                        .foregroundStyle(Theme.blue)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(.white)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Theme.blue.opacity(0.4), lineWidth: 0.6))
                        .offset(y: -7)
                }
            }
            Text(title)
                .font(.system(size: 9.5))
                .foregroundStyle(Theme.text)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .frame(height: 26, alignment: .top)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: sections

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(Theme.text)
            .frame(maxWidth: .infinity, alignment: .leading)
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
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.text)
                HStack(spacing: 4) {
                    Text("d POINT")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(Theme.red)
                    Text(store.dAccountLinked ? "連携済み" : "いますぐアカウント連携をする")
                        .font(.system(size: 9))
                        .foregroundStyle(Theme.sub)
                }
            }
            Spacer(minLength: 0)
            HStack(spacing: 2) {
                Text(store.dAccountLinked ? "連携済み" : "未連携")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.sub)
                Image(systemName: "chevron.right")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.sub.opacity(0.6))
            }
        }
        .padding(13)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var debitSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("デビット")
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(red: 0.13, green: 0.17, blue: 0.28))
                            .frame(width: 44, height: 28)
                        Image(systemName: "creditcard.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(.white)
                    }
                    Text("11月のご利用")
                        .font(.system(size: 13))
                    Spacer()
                    Text("140")
                        .font(.system(size: 16, weight: .semibold))
                    Text("円")
                        .font(.system(size: 11))
                }
                .padding(13)

                HStack {
                    Text("今月の還元率")
                        .font(.system(size: 12, weight: .medium))
                    Spacer()
                    Text("0.8%")
                        .font(.system(size: 15, weight: .semibold))
                }
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(Color(red: 0.91, green: 0.94, blue: 0.98))

                HStack(spacing: 8) {
                    HStack(spacing: 3) {
                        Image(systemName: "apple.logo")
                            .font(.system(size: 13))
                        Text("Pay")
                            .font(.system(size: 13, weight: .medium))
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .overlay(RoundedRectangle(cornerRadius: 3).stroke(Theme.text, lineWidth: 0.8))
                    Text("Apple Pay 設定")
                        .font(.system(size: 13))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.blue)
                }
                .padding(13)
            }
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }

    private var securitiesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("証券連携サービス")
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color(red: 0.90, green: 0.95, blue: 0.99))
                            .frame(width: 56, height: 56)
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 24, weight: .light))
                            .foregroundStyle(Theme.blue)
                    }
                    Text("証券口座を開設して、\n資産運用を始めませんか？")
                        .font(.system(size: 12))
                        .lineSpacing(3)
                        .foregroundStyle(Theme.text)
                    Spacer(minLength: 0)
                }
                Button {
                } label: {
                    Text("証券口座を開設（仲介業）")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .background(Theme.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                }
            }
            .padding(14)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }

    private var goalSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("目的別口座")
            NavigationLink {
                GoalAccountsView()
            } label: {
                VStack(spacing: 8) {
                    ZStack {
                        Circle().fill(.white).frame(width: 44, height: 44)
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(Theme.blue)
                    }
                    Text("新しい目的別口座を\n作成")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.text)
                        .multilineTextAlignment(.center)
                }
                .frame(width: 112, height: 112)
                .background(Color(red: 0.88, green: 0.93, blue: 0.99))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    private var productSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("ご利用中の商品")
            Button {
                store.sheet = .debit
            } label: {
                VStack(spacing: 8) {
                    Image(systemName: "creditcard")
                        .font(.system(size: 22, weight: .light))
                        .foregroundStyle(Theme.red)
                    Text("デビット管理")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.text)
                }
                .frame(width: 112, height: 112)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("最近の入出金")
            VStack(spacing: 0) {
                ForEach(store.txns.prefix(3)) { t in
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(t.date.mdLabel)
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.sub)
                            Text(t.title)
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.text)
                        }
                        Spacer()
                        HStack(alignment: .firstTextBaseline, spacing: 2) {
                            Text((t.kind == .income ? "+" : "−") + formatted(t.amount))
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(t.kind == .income ? Theme.green : Theme.text)
                            Text("円")
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.sub)
                        }
                    }
                    .padding(.horizontal, 13)
                    .padding(.vertical, 11)
                    Rectangle().fill(Theme.line).frame(height: 0.6).padding(.leading, 13)
                }
                NavigationLink {
                    StatementsView()
                } label: {
                    Text("入出金明細を見る")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.blue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                }
            }
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }
}

// MARK: - Transfer hub (送金・支払)

struct TransferHubView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                SectionCard(title: "送金・振込") {
                    VStack(spacing: 0) {
                        hubRow("振込（他行宛）", "登録済み・新しい振込先へ", "arrow.left.arrow.right") {
                            store.sheet = .transfer
                        }
                        divider
                        hubRow("振替（口座間）", "同一店内・目的別口座へ", "arrow.triangle.2.circlepath") {
                            store.sheet = .transfer
                        }
                        divider
                        hubRow("ことら送金", "電話番号・メールアドレスで送金", "paperplane") {
                            store.sheet = .cotra
                        }
                    }
                }

                SectionCard(title: "お支払い") {
                    VStack(spacing: 0) {
                        hubRow("税金等支払（Pay-easy）", "納付書の番号でお支払い", "doc.text") {}
                        divider
                        hubRow("アプリでATM", "セブン銀行・ローソン銀行", "banknote") {
                            store.sheet = .atm
                        }
                        divider
                        hubRow("デビットカード", "利用状況・設定", "creditcard") {
                            store.sheet = .debit
                        }
                    }
                }

                SectionCard(title: "履歴") {
                    NavigationLink { StatementsView() } label: {
                        ServiceRow(symbol: "list.bullet.rectangle", title: "入出金明細", subtitle: "過去の入出金を確認")
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(12)
        }
        .background(Theme.bg)
        .navigationTitle("送金・支払")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var divider: some View {
        Rectangle().fill(Theme.line).frame(height: 0.6).padding(.leading, 40)
    }

    private func hubRow(_ title: String, _ subtitle: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ServiceRow(symbol: symbol, title: title, subtitle: subtitle)
                .padding(.vertical, 10)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Campaigns

struct CampaignListView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(Mock.campaigns) { c in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 10) {
                            Image(systemName: c.symbol)
                                .font(.system(size: 20, weight: .light))
                                .foregroundStyle(.white)
                                .frame(width: 42, height: 42)
                                .background(c.color)
                                .clipShape(Circle())
                            VStack(alignment: .leading, spacing: 2) {
                                Text(c.title)
                                    .font(.system(size: 15, weight: .semibold))
                                Text(c.subtitle)
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.sub)
                            }
                            Spacer()
                        }
                        Text("期間：2026年12月1日〜2027年1月31日")
                            .font(.system(size: 10))
                            .foregroundStyle(Theme.sub)
                        Button {
                        } label: {
                            Text("詳細を見る")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Theme.blue)
                                .frame(maxWidth: .infinity)
                                .frame(height: 36)
                                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.blue.opacity(0.5)))
                        }
                    }
                    .padding(14)
                    .background(Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .padding(12)
        }
        .background(Theme.bg)
        .navigationTitle("キャンペーン")
        .navigationBarTitleDisplayMode(.inline)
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
                        .font(.system(size: 14))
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
                    .padding(.top, 2)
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
