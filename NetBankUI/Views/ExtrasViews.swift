import SwiftUI
import Foundation
import UIKit

// MARK: - Card loan

struct LoanView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var amount: Double = 500_000
    @State private var term = 24
    @State private var applied = false

    private let limit = 5_000_000
    private let rate = 0.145

    private var monthly: Int {
        let r = rate / 12
        let n = Double(term)
        let p = amount
        let payment = p * r / (1 - pow(1 + r, -n))
        return Int(payment.rounded())
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                SectionCard {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("ご利用可能額")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.sub)
                        Text(yen(limit))
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                        Text("年率 \(String(format: "%.1f", rate * 100))%（固定）")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.sub)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                SectionCard(title: "お借入金額") {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(yen(Int(amount)))
                                .font(.system(size: 24, weight: .bold))
                                .foregroundStyle(Theme.red)
                            Spacer()
                            Text("10万円単位")
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.sub)
                        }
                        Slider(value: $amount, in: 100_000...Double(limit), step: 100_000)
                            .tint(Theme.red)
                        HStack {
                            Text("10万円").font(.system(size: 10)).foregroundStyle(Theme.sub)
                            Spacer()
                            Text("500万円").font(.system(size: 10)).foregroundStyle(Theme.sub)
                        }
                    }
                }

                SectionCard(title: "返済期間") {
                    Picker("返済期間", selection: $term) {
                        Text("12回").tag(12)
                        Text("24回").tag(24)
                        Text("36回").tag(36)
                        Text("60回").tag(60)
                    }
                    .pickerStyle(.segmented)
                }

                SectionCard(title: "お支払いシミュレーション") {
                    VStack(spacing: 10) {
                        RowLine(title: "毎月返済額", value: yen(monthly) + " 程度", bold: true)
                        RowLine(title: "総返済額", value: yen(monthly * term) + " 程度")
                        RowLine(title: "利息合計", value: yen(max(0, monthly * term - Int(amount))))
                    }
                }

                PrimaryButton(title: applied ? "申込受付済み" : "この内容で申し込む", enabled: !applied) {
                    applied = true
                }

                Text("※ 実際の審査・融資は行われません（デモ）。")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.sub)
            }
            .padding(16)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("カードローン")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("閉じる") { dismiss() } }
        }
        .alert("お申し込みを受け付けました", isPresented: $applied) {
            Button("OK") { dismiss() }
        } message: {
            Text("審査結果は1週間以内にご連絡します。")
        }
    }
}

// MARK: - Debit card

struct DebitCardView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    private var debitRows: [Txn] {
        Array(store.txns.filter {
            $0.memo == "デビット" || $0.title == "コンビニ" || $0.title == "スーパー"
        }.prefix(4))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ZStack(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(LinearGradient(colors: [Color(red: 0.16, green: 0.17, blue: 0.22), Color(red: 0.30, green: 0.10, blue: 0.16)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(height: 200)
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("ドコモの銀行")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.9))
                            Spacer()
                            Text(store.debitCard.brand)
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                        }
                        Spacer()
                        Text("••••  ••••  ••••  \(store.debitCard.last4)")
                            .font(.system(size: 20, weight: .medium, design: .monospaced))
                            .foregroundStyle(.white)
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("VALID THRU").font(.system(size: 8)).foregroundStyle(.white.opacity(0.6))
                                Text(store.debitCard.expiry).font(.system(size: 13, weight: .medium))
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("CARD HOLDER").font(.system(size: 8)).foregroundStyle(.white.opacity(0.6))
                                Text("TARO YAMADA").font(.system(size: 13, weight: .medium))
                            }
                        }
                        .foregroundStyle(.white)
                    }
                    .padding(20)
                }
                .opacity(store.debitCard.frozen ? 0.45 : 1)

                SectionCard {
                    Toggle(isOn: Binding(
                        get: { store.debitCard.frozen },
                        set: { store.debitCard.frozen = $0 }
                    )) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("カードの利用停止")
                                .font(.system(size: 15, weight: .medium))
                            Text(store.debitCard.frozen ? "現在停止中です" : "利用可能です")
                                .font(.system(size: 12))
                                .foregroundStyle(store.debitCard.frozen ? Theme.red : Theme.sub)
                        }
                    }
                    .tint(Theme.red)
                }

                SectionCard(title: "最近の利用") {
                    VStack(spacing: 10) {
                        if debitRows.isEmpty {
                            EmptyHint(text: "利用履歴はありません")
                        } else {
                            ForEach(debitRows) { t in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(t.title).font(.system(size: 14, weight: .medium))
                                        Text(t.date.mdLabel).font(.system(size: 11)).foregroundStyle(Theme.sub)
                                    }
                                    Spacer()
                                    Text(yen(t.amount)).font(.system(size: 14, weight: .semibold))
                                }
                            }
                        }
                    }
                }

                PrimaryButton(title: "閉じる") { dismiss() }
            }
            .padding(16)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("デビットカード")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("閉じる") { dismiss() } }
        }
    }
}

// MARK: - Tsumitate

struct TsumitateView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var message: String?
    @State private var showDone = false

    private struct Plan: Identifiable {
        let id = UUID()
        let title: String
        let caption: String
        let saved: Int
        let goal: Int
        let color: Color
    }

    private let plans: [Plan] = [
        Plan(title: "旅行ファンド", caption: "2027年の旅行に向けて", saved: 120_000, goal: 300_000, color: Theme.blue),
        Plan(title: "もしもの備え", caption: "生活防衛資金", saved: 480_000, goal: 1_000_000, color: Theme.green),
        Plan(title: "はじめての運用", caption: "積立定期預金", saved: 60_000, goal: 500_000, color: Theme.gold),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                SectionCard(title: "積立合計") {
                    HStack {
                        Text(yen(660_000))
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                        Spacer()
                        Text("3つの目的")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.sub)
                    }
                }

                ForEach(plans) { p in
                    SectionCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(p.title)
                                    .font(.system(size: 16, weight: .bold))
                                Spacer()
                                Text("月3万円")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(p.color)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(p.color.opacity(0.12))
                                    .clipShape(Capsule())
                            }
                            Text(p.caption)
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.sub)
                            ProgressView(value: Double(p.saved), total: Double(p.goal))
                                .tint(p.color)
                            HStack {
                                Text(yen(p.saved))
                                    .font(.system(size: 13, weight: .semibold))
                                Text("/ \(yen(p.goal))")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.sub)
                                Spacer()
                                Text("\(Int(Double(p.saved) / Double(p.goal) * 100))%")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(p.color)
                            }
                            SecondaryButton(title: "積立金額を変更") {
                                message = p.title
                                showDone = true
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("積立・定期預金")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("閉じる") { dismiss() } }
        }
        .alert("積立設定", isPresented: $showDone) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("「\(message ?? "")」の積立金額を変更しました（デモ）。")
        }
    }
}

// MARK: - Account open

struct AccountOpenView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0
    @State private var name = "山田 太郎"
    @State private var birth = "1990/01/01"
    @State private var zip = "150-0001"
    @State private var address = "東京都渋谷区神宮前1-1-1"
    @State private var phone = "090-0000-0000"
    @State private var showFace = false
    @State private var opened = false

    var body: some View {
        VStack(spacing: 0) {
            StepDots(count: 3, current: step)
                .padding(.top, 8)
                .padding(.bottom, 16)

            ScrollView {
                VStack(spacing: 16) {
                    switch step {
                    case 0: formStep
                    case 1: verifyStep
                    default: doneStep
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }

            if step < 2 {
                PrimaryButton(title: step == 0 ? "本人確認へ" : "口座を開設する", enabled: step == 0 ? !name.isEmpty && !address.isEmpty : true) {
                    step += 1
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("口座開設")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("閉じる") { dismiss() } }
        }
        .alert("本人確認", isPresented: $showFace) {
            Button("認証する") {
                opened = true
            }
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text("Face ID で本人確認を行います。")
        }
    }

    private var formStep: some View {
        VStack(spacing: 14) {
            SectionCard(title: "お客さま情報") {
                VStack(spacing: 12) {
                    field("氏名", text: $name)
                    field("生年月日", text: $birth)
                    field("郵便番号", text: $zip)
                    field("ご住所", text: $address)
                    field("電話番号", text: $phone)
                }
            }
            SectionCard {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "info.circle")
                        .foregroundStyle(Theme.sub)
                    Text("本人確認書類（マイナンバーカード）と顔写真の撮影が必要です。")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.sub)
                }
            }
        }
    }

    private var verifyStep: some View {
        VStack(spacing: 16) {
            SectionCard(title: "本人確認") {
                VStack(spacing: 14) {
                    HStack(spacing: 12) {
                        Image(systemName: "person.text.rectangle")
                            .font(.system(size: 24))
                            .foregroundStyle(Theme.red)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("本人確認書類の撮影")
                                .font(.system(size: 14, weight: .medium))
                            Text("マイナンバーカード / 運転免許証")
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.sub)
                        }
                        Spacer()
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Theme.green)
                    }
                    Divider()
                    HStack(spacing: 12) {
                        Image(systemName: "faceid")
                            .font(.system(size: 24))
                            .foregroundStyle(Theme.red)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("顔写真の撮影")
                                .font(.system(size: 14, weight: .medium))
                            Text("画面の指示に従って撮影してください")
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.sub)
                        }
                        Spacer()
                        Button("撮影") { showFace = true }
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.red)
                    }
                }
            }

            if opened {
                SectionCard {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.green)
                        Text("本人確認が完了しました")
                            .font(.system(size: 14, weight: .medium))
                    }
                }
            }
        }
    }

    private var doneStep: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle().fill(Theme.green.opacity(0.12)).frame(width: 92, height: 92)
                Image(systemName: "checkmark").font(.system(size: 40, weight: .bold)).foregroundStyle(Theme.green)
            }
            .padding(.top, 24)

            Text("口座開設が完了しました")
                .font(.system(size: 20, weight: .bold))

            Text("普通預金口座を開設しました。\nキャッシュカードは1週間程度でお届けします。")
                .font(.system(size: 13))
                .foregroundStyle(Theme.sub)
                .multilineTextAlignment(.center)

            SectionCard {
                VStack(spacing: 10) {
                    RowLine(title: "支店", value: "マカロン支店")
                    RowLine(title: "口座番号", value: "7654321")
                    RowLine(title: "口座種別", value: "普通預金")
                }
            }

            PrimaryButton(title: "閉じる") { dismiss() }
        }
    }

    private func field(_ title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.sub)
            TextField(title, text: text)
                .padding(12)
                .background(Theme.bg)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }
}

// MARK: - Transaction approval

struct AuthListView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var deciding: PendingAuth?
    @State private var approveMode = true

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                if store.pending.isEmpty {
                    SectionCard {
                        VStack(spacing: 10) {
                            Image(systemName: "checkmark.shield")
                                .font(.system(size: 40))
                                .foregroundStyle(Theme.green)
                            Text("承認待ちのお取引はありません")
                                .font(.system(size: 14, weight: .medium))
                            Text("新しいお取引があると、ここに表示されます。")
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.sub)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                    }
                } else {
                    ForEach(store.pending) { item in
                        SectionCard {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text(item.title)
                                        .font(.system(size: 15, weight: .bold))
                                    Spacer()
                                    Text(item.date.mdLabel)
                                        .font(.system(size: 11))
                                        .foregroundStyle(Theme.sub)
                                }
                                Text(item.detail)
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.sub)
                                if item.amount > 0 {
                                    Text(yen(item.amount))
                                        .font(.system(size: 24, weight: .bold, design: .rounded))
                                        .foregroundStyle(Theme.text)
                                }
                                HStack(spacing: 10) {
                                    Button {
                                        approveMode = true
                                        deciding = item
                                    } label: {
                                        Text("承認")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundStyle(.white)
                                            .frame(maxWidth: .infinity)
                                            .frame(height: 42)
                                            .background(Theme.red)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                    Button {
                                        approveMode = false
                                        deciding = item
                                    } label: {
                                        Text("否認")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundStyle(Theme.text)
                                            .frame(maxWidth: .infinity)
                                            .frame(height: 42)
                                            .background(Theme.bg)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                }
                            }
                        }
                    }
                }

                SectionCard(title: "最近の承認履歴") {
                    VStack(spacing: 10) {
                        RowLine(title: "12/07", value: "振込の承認  ¥12,000")
                        RowLine(title: "12/05", value: "ログイン承認")
                    }
                }
            }
            .padding(16)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("取引承認")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("閉じる") { dismiss() } }
        }
        .alert(approveMode ? "承認しますか？" : "否認しますか？", isPresented: Binding(
            get: { deciding != nil },
            set: { if !$0 { deciding = nil } }
        )) {
            Button(approveMode ? "承認" : "否認", role: approveMode ? nil : .destructive) {
                if let item = deciding {
                    if approveMode { store.approve(item) } else { store.reject(item) }
                }
                deciding = nil
            }
            Button("キャンセル", role: .cancel) { deciding = nil }
        } message: {
            Text("スマート認証NEO で本人確認を行います（デモ）。")
        }
    }
}
