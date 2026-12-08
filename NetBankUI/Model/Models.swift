import Foundation
import SwiftUI

// MARK: - Models

struct BankAccount {
    var name: String
    var branch: String
    var number: String
    var balance: Int
}

struct Txn: Identifiable {
    enum Kind { case income, expense }
    let id = UUID()
    var date: Date
    var title: String
    var memo: String
    var amount: Int
    var kind: Kind

    var signedText: String {
        (kind == .income ? "+" : "-") + yen(amount)
    }
    var color: Color { kind == .income ? Theme.green : Theme.text }
}

struct Notice: Identifiable {
    let id = UUID()
    var title: String
    var body: String
    var date: Date
    var category: String
    var unread: Bool
}

struct Campaign: Identifiable {
    let id = UUID()
    var title: String
    var subtitle: String
    var color: Color
    var symbol: String
}

struct Recipient: Identifiable {
    let id = UUID()
    var bank: String
    var branch: String
    var number: String
    var name: String

    var summary: String { "\(bank) \(branch) \(number)" }
}

struct PendingAuth: Identifiable {
    let id = UUID()
    var title: String
    var detail: String
    var amount: Int
    var date: Date
}

struct DebitCard {
    var brand: String
    var last4: String
    var expiry: String
    var frozen: Bool
}

struct GoalAccount: Identifiable {
    let id = UUID()
    var title: String
    var icon: String
    var saved: Int
    var goal: Int
    var evaluation: String
    var monthOverMonth: Int

    var rate: Double { goal > 0 ? Double(saved) / Double(goal) : 0 }
    var percentText: String { String(format: "%.1f%%", rate * 100) }
}

enum ServiceRoute {
    case transfer, atm, statement, loan, debit, openAccount, tsumitate, authList, customerInfo
    case goal, cotra, securities
    case settings, about, none
}

struct ServiceItem: Identifiable {
    let id = UUID()
    var title: String
    var subtitle: String
    var symbol: String
    var route: ServiceRoute
    var badge: String? = nil
}

// MARK: - Phase / sheets

enum AppPhase {
    case splash, onboarding, login, main
}

enum SheetRoute: String, Identifiable {
    case transfer, atm, loan, debit, openAccount, tsumitate, authList, cotra
    var id: String { rawValue }
}

// MARK: - Mock data

enum Mock {
    static let themeIconCount = 74

    static let recipients: [Recipient] = [
        Recipient(bank: "ドコモSMTBネット銀行", branch: "ドーナツ支店", number: "1234567", name: "ヤマダ タロウ"),
        Recipient(bank: "住信SBIネット銀行", branch: "マカロン支店", number: "7654321", name: "スズキ ハナコ"),
        Recipient(bank: "三菱UFJ銀行", branch: "渋谷支店", number: "0123456", name: "サトウ ケンタ"),
    ]

    static let txns: [Txn] = [
        Txn(date: .daysAgo(1), title: "振込（*カ）エヌティティドコモ", memo: "振込", amount: 250_000, kind: .income),
        Txn(date: .daysAgo(2), title: "ことら送金 ヤマダ ハナコ", memo: "ことら送金", amount: 2_000, kind: .expense),
        Txn(date: .daysAgo(4), title: "ATM セブン銀行", memo: "ATM", amount: 10_000, kind: .expense),
        Txn(date: .daysAgo(7), title: "給与振込", memo: "口座振込", amount: 320_000, kind: .income),
        Txn(date: .daysAgo(2), title: "コンビニ", memo: "デビット", amount: 1_280, kind: .expense),
        Txn(date: .daysAgo(3), title: "ATM 出金", memo: "セブン銀行", amount: 20_000, kind: .expense),
        Txn(date: .daysAgo(4), title: "電気料金", memo: "口座振替", amount: 8_420, kind: .expense),
        Txn(date: .daysAgo(6), title: "振込 スズキ ハナコ", memo: "住信SBIネット銀行", amount: 12_000, kind: .expense),
        Txn(date: .daysAgo(8), title: "カード利用", memo: "ネット通販", amount: 4_980, kind: .expense),
        Txn(date: .daysAgo(10), title: "ATM 入金", memo: "セブン銀行", amount: 50_000, kind: .income),
        Txn(date: .daysAgo(12), title: "家賃", memo: "口座振替", amount: 78_000, kind: .expense),
        Txn(date: .daysAgo(15), title: "給与振込", memo: "口座振込", amount: 320_000, kind: .income),
        Txn(date: .daysAgo(18), title: "スーパー", memo: "デビット", amount: 3_260, kind: .expense),
        Txn(date: .daysAgo(21), title: "携帯電話料金", memo: "口座振替", amount: 7_150, kind: .expense),
        Txn(date: .daysAgo(25), title: "振込 サトウ ケンタ", memo: "三菱UFJ銀行", amount: 5_000, kind: .expense),
        Txn(date: .daysAgo(28), title: "ATM 出金", memo: "セブン銀行", amount: 10_000, kind: .expense),
        Txn(date: .daysAgo(30), title: "給与振込", memo: "口座振込", amount: 312_000, kind: .income),
        Txn(date: .daysAgo(33), title: "定期預金 預入", memo: "積立", amount: 30_000, kind: .expense),
    ]

    static let notices: [Notice] = [
        Notice(title: "システムメンテナンスのお知らせ", body: "平素よりドコモの銀行をご利用いただき、誠にありがとうございます。\n\n下記の時間帯にシステムメンテナンスを実施いたします。\n\n2026年12月12日（土）2:00〜5:00\n\nメンテナンス中は、残高照会・振込・ATM のお取引がご利用いただけません。ご不便をおかけしますが、何卒よろしくお願いいたします。", date: .daysAgo(0), category: "重要", unread: true),
        Notice(title: "冬のキャンペーンを開始しました", body: "対象の定期預金にお預け入れいただくと、金利を上乗せいたします。\n\n期間：2026年12月1日〜2027年1月31日\n対象：1年もの定期預金（100万円以上）\n\n詳しくはキャンペーンページをご確認ください。", date: .daysAgo(2), category: "キャンペーン", unread: true),
        Notice(title: "セキュリティ強化のお知らせ", body: "スマート認証NEOのご登録が必須となりました。\n\n生体認証またはPINコードによる認証設定をお願いいたします。", date: .daysAgo(3), category: "重要", unread: false),
        Notice(title: "アプリのバージョンアップについて", body: "最新版 21.15.1 を公開しました。\n\n・表示速度の改善\n・軽微な不具合の修正", date: .daysAgo(6), category: "お知らせ", unread: false),
        Notice(title: "ATM 利用手数料の変更について", body: "2027年1月より、一部のATMにおける利用手数料を改定いたします。", date: .daysAgo(9), category: "お知らせ", unread: false),
        Notice(title: "電子交付サービス開始のお知らせ", body: "各種通知書をアプリ内でご確認いただけるようになりました。", date: .daysAgo(14), category: "お知らせ", unread: false),
        Notice(title: "ゴールデンウィーク期間の振込について", body: "休業期間中の振込は翌営業日の処理となります。", date: .daysAgo(20), category: "お知らせ", unread: false),
        Notice(title: "アプリ規約改定のお知らせ", body: "2026年11月1日付でアプリ利用規約を改定いたします。", date: .daysAgo(27), category: "重要", unread: false),
    ]

    static let campaigns: [Campaign] = [
        Campaign(title: "冬の定期預金", subtitle: "金利最大 0.45%", color: Theme.red, symbol: "snowflake"),
        Campaign(title: "デビット還元", subtitle: "利用額の 2% キャッシュバック", color: Theme.blue, symbol: "creditcard.fill"),
        Campaign(title: "口座開設", subtitle: "最短5分で完了", color: Theme.green, symbol: "person.crop.circle.badge.plus"),
    ]

    static let pending: [PendingAuth] = [
        PendingAuth(title: "振込の承認", detail: "ヤマダ タロウ 様 / ドコモSMTBネット銀行", amount: 30_000, date: .daysAgo(0)),
        PendingAuth(title: "ログイン承認", detail: "新しい端末からのログイン", amount: 0, date: .daysAgo(1)),
    ]

    static let goals: [GoalAccount] = [
        GoalAccount(title: "マイカー貯金", icon: "car.fill", saved: 650_000, goal: 2_000_000, evaluation: "A", monthOverMonth: 86_000),
        GoalAccount(title: "ごほうび貯金", icon: "heart.fill", saved: 120_000, goal: 300_000, evaluation: "B", monthOverMonth: 15_000),
        GoalAccount(title: "海外旅行貯金", icon: "airplane", saved: 280_000, goal: 800_000, evaluation: "A", monthOverMonth: 40_000),
        GoalAccount(title: "マイホーム貯金", icon: "house.fill", saved: 1_050_000, goal: 5_000_000, evaluation: "B", monthOverMonth: 100_000),
    ]

    static let services: [ServiceItem] = [
        ServiceItem(title: "振込・振替・支払", subtitle: "振込・口座振替", symbol: "arrow.left.arrow.right", route: .transfer),
        ServiceItem(title: "残高照会", subtitle: "普通預金・定期預金", symbol: "yensign.circle", route: .statement),
        ServiceItem(title: "入出金明細", subtitle: "明細の確認・CSV出力", symbol: "list.bullet.rectangle", route: .statement),
        ServiceItem(title: "アプリでATM", subtitle: "セブン銀行ATM 入出金", symbol: "banknote", route: .atm),
        ServiceItem(title: "デビットカード", subtitle: "カード情報・利用停止", symbol: "creditcard", route: .debit),
        ServiceItem(title: "カードローン", subtitle: "お借入・返済", symbol: "percent", route: .loan),
        ServiceItem(title: "積立・定期預金", subtitle: "目的別に貯める", symbol: "chart.line.uptrend.xyaxis", route: .tsumitate),
        ServiceItem(title: "口座開設", subtitle: "新規口座の開設", symbol: "person.badge.plus", route: .openAccount),
        ServiceItem(title: "ことら送金", subtitle: "電話番号・メールで送金", symbol: "paperplane", route: .cotra),
        ServiceItem(title: "目的別口座", subtitle: "目的ごとに貯める（最大10口座）", symbol: "flag", route: .goal),
        ServiceItem(title: "証券口座連携", subtitle: "SBI証券・マネックス証券", symbol: "chart.line.uptrend.xyaxis", route: .securities),
        ServiceItem(title: "取引承認", subtitle: "承認待ちの確認", symbol: "checkmark.shield", route: .authList, badge: "2"),
        ServiceItem(title: "お客さま情報照会・変更", subtitle: "ご住所・電話番号の変更", symbol: "person.text.rectangle", route: .customerInfo),
        ServiceItem(title: "各種設定", subtitle: "生体認証・通知", symbol: "gearshape", route: .settings),
        ServiceItem(title: "アプリについて", subtitle: "バージョン情報", symbol: "info.circle", route: .about),
    ]
}

// MARK: - Store

final class AppStore: ObservableObject {
    @Published var phase: AppPhase = .splash
    @Published var sheet: SheetRoute?
    @Published var tab: Int = 0

    @Published var userName: String = "山田 太郎"
    @Published var account = BankAccount(name: "円普通", branch: "メロン支店（108）", number: "9472690", balance: 3_000_854)
    @Published var txns: [Txn] = Mock.txns
    @Published var notices: [Notice] = Mock.notices
    @Published var pending: [PendingAuth] = Mock.pending
    @Published var goals: [GoalAccount] = Mock.goals

    @Published var rank = "シルバー"
    @Published var atmFreeCount = 4
    @Published var transferFreeCount = 4
    @Published var dPoints = 18
    @Published var dAccountLinked = false

    @Published var recipients: [Recipient] = Mock.recipients
    @Published var debitCard = DebitCard(brand: "VISA", last4: "4821", expiry: "09/29", frozen: false)

    @Published var biometricEnabled = true
    @Published var pushEnabled = true
    @Published var selectedIcon = 0
    @Published var onboardingDone = false

    /// Demo login PIN (4 digits). Default 1234, changeable in Settings.
    @Published var pin: String = UserDefaults.standard.string(forKey: "demo.pin") ?? "1234"

    func setPin(_ newPin: String) {
        pin = newPin
        UserDefaults.standard.set(newPin, forKey: "demo.pin")
    }

    var unreadCount: Int { notices.filter(\.unread).count }

    func finishSplash() {
        phase = onboardingDone ? .login : .onboarding
    }

    func finishOnboarding() {
        onboardingDone = true
        phase = .login
    }

    func login() {
        phase = .main
    }

    func logout() {
        phase = .login
        sheet = nil
    }

    func markAllRead() {
        for i in notices.indices { notices[i].unread = false }
    }

    @discardableResult
    func transfer(to recipient: Recipient, amount: Int, name: String) -> String {
        guard amount <= account.balance else { return "-" }
        account.balance -= amount
        let txn = Txn(date: Date(), title: "振込 \(recipient.name)", memo: recipient.bank, amount: amount, kind: .expense)
        txns.insert(txn, at: 0)
        return receiptNumber()
    }

    func withdraw(amount: Int) {
        account.balance -= amount
        txns.insert(Txn(date: Date(), title: "ATM 出金", memo: "セブン銀行", amount: amount, kind: .expense), at: 0)
    }

    func deposit(amount: Int) {
        account.balance += amount
        txns.insert(Txn(date: Date(), title: "ATM 入金", memo: "セブン銀行", amount: amount, kind: .income), at: 0)
    }

    func approve(_ item: PendingAuth) {
        pending.removeAll { $0.id == item.id }
        if item.amount > 0 {
            account.balance -= item.amount
            txns.insert(Txn(date: Date(), title: "振込 \(item.title)", memo: item.detail, amount: item.amount, kind: .expense), at: 0)
        }
    }

    func reject(_ item: PendingAuth) {
        pending.removeAll { $0.id == item.id }
    }

    private func receiptNumber() -> String {
        let digits = (0..<12).map { _ in String(Int.random(in: 0...9)) }.joined()
        return digits
    }
}
