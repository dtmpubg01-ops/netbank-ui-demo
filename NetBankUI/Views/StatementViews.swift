import SwiftUI
import Foundation

struct StatementsView: View {
    enum Filter: String, CaseIterable {
        case all = "すべて", income = "入金", expense = "出金"
    }

    @EnvironmentObject private var store: AppStore
    @State private var filter: Filter = .all

    private var filtered: [Txn] {
        switch filter {
        case .all: return store.txns
        case .income: return store.txns.filter { $0.kind == .income }
        case .expense: return store.txns.filter { $0.kind == .expense }
        }
    }

    private var incomeTotal: Int {
        store.txns.filter { $0.kind == .income }.reduce(0) { $0 + $1.amount }
    }
    private var expenseTotal: Int {
        store.txns.filter { $0.kind == .expense }.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                SectionCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("普通預金  \(store.account.number)")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.sub)
                        Text(yen(store.account.balance))
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(Theme.text)
                        HStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("入金合計")
                                    .font(.system(size: 11))
                                    .foregroundStyle(Theme.sub)
                                Text(yen(incomeTotal))
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(Theme.green)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text("出金合計")
                                    .font(.system(size: 11))
                                    .foregroundStyle(Theme.sub)
                                Text(yen(expenseTotal))
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(Theme.text)
                            }
                            Spacer()
                        }
                        .padding(.top, 4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                Picker("絞り込み", selection: $filter) {
                    ForEach(Filter.allCases, id: \.self) { f in
                        Text(f.rawValue).tag(f)
                    }
                }
                .pickerStyle(.segmented)

                SectionCard {
                    VStack(spacing: 0) {
                        ForEach(filtered) { t in
                            HStack(alignment: .center, spacing: 12) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(t.title)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(Theme.text)
                                    Text("\(t.date.mdLabel)  ·  \(t.memo)")
                                        .font(.system(size: 11))
                                        .foregroundStyle(Theme.sub)
                                }
                                Spacer()
                                Text(t.signedText)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(t.color)
                            }
                            .padding(.vertical, 11)
                            if t.id != filtered.last?.id {
                                Divider().background(Theme.line)
                            }
                        }
                        if filtered.isEmpty {
                            EmptyHint(text: "該当する明細がありません")
                        }
                    }
                }

                Text("明細はデモ用のサンプルデータです。")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.sub)
            }
            .padding(16)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("入出金明細")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Notifications

struct NotificationsView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                HStack {
                    Text("未読 \(store.unreadCount) 件")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.sub)
                    Spacer()
                    Button("すべて既読にする") { store.markAllRead() }
                        .font(.system(size: 12, weight: .medium))
                        .disabled(store.unreadCount == 0)
                }

                ForEach(store.notices) { notice in
                    NavigationLink {
                        NoticeDetailView(notice: notice)
                    } label: {
                        HStack(alignment: .top, spacing: 10) {
                            Text(notice.category)
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(notice.category == "重要" ? Theme.red : Theme.sub)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background((notice.category == "重要" ? Theme.red : Theme.sub).opacity(0.10))
                                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(notice.title)
                                    .font(.system(size: 14, weight: notice.unread ? .semibold : .regular))
                                    .foregroundStyle(Theme.text)
                                    .multilineTextAlignment(.leading)
                                Text(notice.date.mdLabel)
                                    .font(.system(size: 11))
                                    .foregroundStyle(Theme.sub)
                            }
                            Spacer(minLength: 0)
                            if notice.unread { BadgeDot().padding(.top, 6) }
                        }
                        .padding(14)
                        .background(Theme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("お知らせ")
    }
}

struct NoticeDetailView: View {
    let notice: Notice

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    Text(notice.category)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(notice.category == "重要" ? Theme.red : Theme.sub)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background((notice.category == "重要" ? Theme.red : Theme.sub).opacity(0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    Text(notice.date.mdLabel)
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.sub)
                }

                Text(notice.title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Theme.text)

                Divider().background(Theme.line)

                Text(notice.body)
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.text)
                    .lineSpacing(6)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .padding(16)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("お知らせ詳細")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Search

struct SearchView: View {
    @EnvironmentObject private var store: AppStore
    @State private var query = ""

    private var serviceResults: [ServiceItem] {
        guard !query.isEmpty else { return Mock.services }
        return Mock.services.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.subtitle.localizedCaseInsensitiveContains(query)
        }
    }

    private var noticeResults: [Notice] {
        guard !query.isEmpty else { return [] }
        return store.notices.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        List {
            Section("サービス") {
                ForEach(serviceResults) { item in
                    Button {
                        route(item.route)
                    } label: {
                        ServiceRow(symbol: item.symbol, title: item.title, subtitle: item.subtitle)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)
                }
            }

            if !noticeResults.isEmpty {
                Section("お知らせ") {
                    ForEach(noticeResults) { n in
                        NavigationLink {
                            NoticeDetailView(notice: n)
                        } label: {
                            Text(n.title)
                                .font(.system(size: 14))
                        }
                    }
                }
            }

            Section("よくあるご質問") {
                ForEach(["振込の上限額は？", "ATM の利用手数料は？", "生体認証の設定方法は？", "口座開設に必要なものは？"], id: \.self) { q in
                    Text(q)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.text)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.bg)
        .searchable(text: $query, prompt: "サービス・お知らせを検索")
        .navigationTitle("検索")
    }

    private func route(_ r: ServiceRoute) {
        switch r {
        case .transfer: store.sheet = .transfer
        case .atm: store.sheet = .atm
        case .debit: store.sheet = .debit
        case .loan: store.sheet = .loan
        case .tsumitate: store.sheet = .tsumitate
        case .openAccount: store.sheet = .openAccount
        case .authList: store.sheet = .authList
        default: break
        }
    }
}
