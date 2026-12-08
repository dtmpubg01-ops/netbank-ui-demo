import SwiftUI
import Foundation

struct MainTabView: View {
    @EnvironmentObject private var store: AppStore
    @State private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack { HomeView() }
                .tabItem { Label("ホーム", systemImage: "house.fill") }
                .tag(0)

            NavigationStack { MenuView() }
                .tabItem { Label("メニュー", systemImage: "square.grid.2x2.fill") }
                .tag(1)

            NavigationStack { NotificationsView() }
                .tabItem { Label("お知らせ", systemImage: "bell.fill") }
                .badge(store.unreadCount)
                .tag(2)

            NavigationStack { SearchView() }
                .tabItem { Label("検索", systemImage: "magnifyingglass") }
                .tag(3)

            NavigationStack { SettingsView() }
                .tabItem { Label("設定", systemImage: "gearshape.fill") }
                .tag(4)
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
            }
        }
        .tint(Theme.red)
    }
}

// MARK: - Home

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    @State private var pickTab = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                header
                balanceCard
                quickGrid

                pickupSection

                if !store.pending.isEmpty {
                    pendingBanner
                }

                noticeSection
                campaignSection
                accountCard
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(Theme.bg.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Theme.red.opacity(0.10))
                    .frame(width: 42, height: 42)
                Text(String(store.userName.prefix(1)))
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Theme.red)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text("こんにちは")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.sub)
                Text("\(store.userName) さま")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.text)
            }
            Spacer()
            NavigationLink {
                NotificationsView()
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(Theme.text)
                        .frame(width: 40, height: 40)
                        .background(Theme.card)
                        .clipShape(Circle())
                    if store.unreadCount > 0 {
                        Text("\(store.unreadCount)")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(Theme.red)
                            .clipShape(Capsule())
                            .offset(x: 2, y: -2)
                    }
                }
            }
        }
        .padding(.top, 8)
    }

    private var balanceCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("\(store.account.name)  \(store.account.number)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
                Spacer()
                Image(systemName: "eye")
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.7))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("残高")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.75))
                Text(yen(store.account.balance))
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
            }

            HStack(spacing: 10) {
                Button {
                    store.sheet = .transfer
                } label: {
                    Label("振込", systemImage: "arrow.left.arrow.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.red)
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }

                NavigationLink {
                    StatementsView()
                } label: {
                    Label("明細", systemImage: "list.bullet")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background(.white.opacity(0.18))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
        }
        .padding(18)
        .background(
            LinearGradient(colors: [Theme.red, Theme.redDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Theme.red.opacity(0.25), radius: 14, y: 8)
    }

    private var quickGrid: some View {
        HStack(spacing: 10) {
            quickButton(title: "振込", symbol: "arrow.left.arrow.right") { store.sheet = .transfer }
            quickButton(title: "ATM", symbol: "banknote") { store.sheet = .atm }

            NavigationLink {
                StatementsView()
            } label: {
                quickLabel(title: "明細", symbol: "list.bullet.rectangle")
            }
            .buttonStyle(.plain)

            quickButton(title: "カード", symbol: "creditcard") { store.sheet = .debit }
        }
        .padding(.vertical, 14)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func quickButton(title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            quickLabel(title: title, symbol: symbol)
        }
        .buttonStyle(.plain)
    }

    private func quickLabel(title: String, symbol: String) -> some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(Theme.red.opacity(0.08))
                    .frame(width: 44, height: 44)
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Theme.red)
            }
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Theme.text)
        }
        .frame(maxWidth: .infinity)
    }

    private var pickupSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("", selection: $pickTab) {
                Text("ピックアップ1").tag(0)
                Text("ピックアップ2").tag(1)
                Text("提携先").tag(2)
            }
            .pickerStyle(.segmented)

            SectionCard {
                VStack(spacing: 0) {
                    switch pickTab {
                    case 0:
                        pickRow(icon: "snowflake", title: "冬の定期預金キャンペーン", subtitle: "金利最大 0.45%")
                        Divider().background(Theme.line)
                        pickRow(icon: "creditcard.fill", title: "デビットカード 2%還元", subtitle: "対象のご利用でキャッシュバック")
                    case 1:
                        pickRow(icon: "faceid", title: "スマート認証NEOのご登録", subtitle: "生体認証でかんたんログイン")
                        Divider().background(Theme.line)
                        pickRow(icon: "banknote", title: "アプリでATM", subtitle: "スマホだけで入出金")
                    default:
                        pickRow(icon: "chart.line.uptrend.xyaxis", title: "SBI証券", subtitle: "ネット銀行から簡単に入金")
                        Divider().background(Theme.line)
                        pickRow(icon: "shield.lefthalf.filled", title: "SBI損害保険", subtitle: "保険料を口座振替で")
                        Divider().background(Theme.line)
                        pickRow(icon: "arrow.left.arrow.right", title: "SBI FXトレード", subtitle: "外貨で資産を運用")
                    }
                }
            }
        }
    }

    private func pickRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Theme.red.opacity(0.08))
                    .frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.red)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Theme.text)
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.sub)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.line)
        }
        .padding(.vertical, 10)
    }

    private var pendingBanner: some View {        Button {
            store.sheet = .authList
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(Theme.gold)
                VStack(alignment: .leading, spacing: 2) {
                    Text("承認待ちのお取引があります")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.text)
                    Text("\(store.pending.count)件の承認をお願いします")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.sub)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.line)
            }
            .padding(14)
            .background(Theme.gold.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var noticeSection: some View {
        SectionCard(title: "お知らせ") {
            VStack(spacing: 0) {
                ForEach(store.notices.prefix(3)) { notice in
                    NavigationLink {
                        NoticeDetailView(notice: notice)
                    } label: {
                        HStack(alignment: .top, spacing: 10) {
                            Text(notice.category)
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(notice.category == "重要" ? Theme.red : Theme.sub)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background((notice.category == "重要" ? Theme.red : Theme.sub).opacity(0.10))
                                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(notice.title)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(Theme.text)
                                    .lineLimit(1)
                                    .multilineTextAlignment(.leading)
                                Text(notice.date.mdLabel)
                                    .font(.system(size: 11))
                                    .foregroundStyle(Theme.sub)
                            }
                            Spacer(minLength: 0)
                            if notice.unread { BadgeDot().padding(.top, 6) }
                        }
                        .padding(.vertical, 10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if notice.id != store.notices.prefix(3).last?.id {
                        Divider().background(Theme.line)
                    }
                }
                NavigationLink {
                    NotificationsView()
                } label: {
                    Text("お知らせ一覧を見る")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.red)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 10)
                }
            }
        }
    }

    private var campaignSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("キャンペーン")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Theme.sub)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Mock.campaigns) { c in
                        VStack(alignment: .leading, spacing: 8) {
                            Image(systemName: c.symbol)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(.white)
                            Spacer()
                            Text(c.title)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white)
                            Text(c.subtitle)
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.85))
                        }
                        .padding(14)
                        .frame(width: 170, height: 118, alignment: .leading)
                        .background(
                            LinearGradient(colors: [c.color, c.color.opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
            }
        }
    }

    private var accountCard: some View {
        SectionCard(title: "口座情報") {
            VStack(spacing: 10) {
                RowLine(title: "支店", value: store.account.branch)
                RowLine(title: "口座番号", value: store.account.number)
                RowLine(title: "口座種別", value: store.account.name)
                RowLine(title: "お客さま番号", value: "NB-88231")
            }
        }
    }
}

// MARK: - Menu

struct MenuView: View {
    @EnvironmentObject private var store: AppStore

    private var txnItems: [ServiceItem] { Mock.services.filter { [.transfer, .statement, .atm].contains($0.route) } }
    private var cardItems: [ServiceItem] { Mock.services.filter { [.debit, .loan, .tsumitate, .openAccount].contains($0.route) } }
    private var otherItems: [ServiceItem] { Mock.services.filter { [.authList, .customerInfo, .settings, .about].contains($0.route) } }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                SectionCard(title: "お取引") {
                    VStack(spacing: 0) {
                        ForEach(txnItems) { item in
                            row(item)
                            if item.id != txnItems.last?.id { Divider().background(Theme.line) }
                        }
                    }
                }

                SectionCard(title: "カード・ローン") {
                    VStack(spacing: 0) {
                        ForEach(cardItems) { item in
                            row(item)
                            if item.id != cardItems.last?.id { Divider().background(Theme.line) }
                        }
                    }
                }

                SectionCard(title: "その他") {
                    VStack(spacing: 0) {
                        ForEach(otherItems) { item in
                            row(item)
                            if item.id != otherItems.last?.id { Divider().background(Theme.line) }
                        }
                    }
                }

                Text("ドコモの銀行（デモ）21.15.1")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.sub)
                    .padding(.top, 4)
            }
            .padding(16)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("メニュー")
        .navigationBarTitleDisplayMode(.large)
    }

    @ViewBuilder
    private func row(_ item: ServiceItem) -> some View {
        switch item.route {
        case .statement:
            NavigationLink {
                StatementsView()
            } label: {
                ServiceRow(symbol: item.symbol, title: item.title, subtitle: item.subtitle, badge: item.badge)
                    .padding(.vertical, 11)
            }
            .buttonStyle(.plain)
        case .settings:
            NavigationLink {
                SettingsView()
            } label: {
                ServiceRow(symbol: item.symbol, title: item.title, subtitle: item.subtitle, badge: item.badge)
                    .padding(.vertical, 11)
            }
            .buttonStyle(.plain)
        case .customerInfo:
            NavigationLink {
                CustomerInfoView()
            } label: {
                ServiceRow(symbol: item.symbol, title: item.title, subtitle: item.subtitle, badge: item.badge)
                    .padding(.vertical, 11)
            }
            .buttonStyle(.plain)
        case .about:
            NavigationLink {
                AboutView()
            } label: {
                ServiceRow(symbol: item.symbol, title: item.title, subtitle: item.subtitle, badge: item.badge)
                    .padding(.vertical, 11)
            }
            .buttonStyle(.plain)
        case .transfer:
            Button { store.sheet = .transfer } label: {
                ServiceRow(symbol: item.symbol, title: item.title, subtitle: item.subtitle, badge: item.badge)
                    .padding(.vertical, 11)
            }
            .buttonStyle(.plain)
        case .atm:
            Button { store.sheet = .atm } label: {
                ServiceRow(symbol: item.symbol, title: item.title, subtitle: item.subtitle, badge: item.badge)
                    .padding(.vertical, 11)
            }
            .buttonStyle(.plain)
        case .debit:
            Button { store.sheet = .debit } label: {
                ServiceRow(symbol: item.symbol, title: item.title, subtitle: item.subtitle, badge: item.badge)
                    .padding(.vertical, 11)
            }
            .buttonStyle(.plain)
        case .loan:
            Button { store.sheet = .loan } label: {
                ServiceRow(symbol: item.symbol, title: item.title, subtitle: item.subtitle, badge: item.badge)
                    .padding(.vertical, 11)
            }
            .buttonStyle(.plain)
        case .tsumitate:
            Button { store.sheet = .tsumitate } label: {
                ServiceRow(symbol: item.symbol, title: item.title, subtitle: item.subtitle, badge: item.badge)
                    .padding(.vertical, 11)
            }
            .buttonStyle(.plain)
        case .openAccount:
            Button { store.sheet = .openAccount } label: {
                ServiceRow(symbol: item.symbol, title: item.title, subtitle: item.subtitle, badge: item.badge)
                    .padding(.vertical, 11)
            }
            .buttonStyle(.plain)
        case .authList:
            Button { store.sheet = .authList } label: {
                ServiceRow(symbol: item.symbol, title: item.title, subtitle: item.subtitle, badge: item.badge)
                    .padding(.vertical, 11)
            }
            .buttonStyle(.plain)
        case .none:
            EmptyView()
        }
    }
}
