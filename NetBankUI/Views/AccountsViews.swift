import SwiftUI
import Foundation
import UIKit

// MARK: - Accounts

struct AccountsListView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                SectionCard(title: "代表口座") {
                    VStack(spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(store.account.name)")
                                    .font(.system(size: 14, weight: .medium))
                                Text("\(store.account.branch) \(store.account.number)")
                                    .font(.system(size: 11))
                                    .foregroundStyle(Theme.sub)
                            }
                            Spacer()
                            Text(yen(store.account.balance))
                                .font(.system(size: 17, weight: .semibold))
                        }
                        Divider()
                        HStack {
                            Text("普通預金")
                                .font(.system(size: 13))
                            Spacer()
                            Text(yen(320_000))
                                .font(.system(size: 14))
                        }
                        HStack {
                            Text("定期預金")
                                .font(.system(size: 13))
                            Spacer()
                            Text(yen(1_000_000))
                                .font(.system(size: 14))
                        }
                    }
                }

                SectionCard(title: "目的別口座") {
                    VStack(spacing: 0) {
                        ForEach(store.goals) { g in
                            HStack(spacing: 10) {
                                Image(systemName: g.icon)
                                    .font(.system(size: 16, weight: .light))
                                    .foregroundStyle(Theme.blue)
                                    .frame(width: 24)
                                Text(g.title)
                                    .font(.system(size: 13))
                                Spacer()
                                Text(yen(g.saved))
                                    .font(.system(size: 13, weight: .medium))
                            }
                            .padding(.vertical, 9)
                        }
                        NavigationLink {
                            GoalAccountsView()
                        } label: {
                            Text("目的別口座を管理する")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Theme.blue)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 8)
                        }
                    }
                }
            }
            .padding(12)
        }
        .background(Theme.bg)
        .navigationTitle("口座一覧")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Goal accounts (目的別口座)

struct GoalAccountsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var index = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                TabView(selection: $index) {
                    ForEach(store.goals.indices, id: \.self) { i in
                        goalHeader(store.goals[i], position: i)
                            .tag(i)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 196)

                pager

                HStack(spacing: 8) {
                    Button {
                    } label: {
                        Text("振替")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 40)
                            .background(Theme.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    }
                    Button {
                    } label: {
                        Text("定額自動振替")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 40)
                            .background(Theme.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)

                NavigationLink {
                    AccountsListView()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "rectangle.stack")
                            .font(.system(size: 13))
                        Text("口座一覧")
                            .font(.system(size: 12))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10))
                    }
                    .foregroundStyle(Theme.blue)
                    .padding(.vertical, 14)
                }

                Rectangle().fill(Theme.line).frame(height: 0.6)

                detail
                    .padding(16)

                Text("※ 目的別口座は最大10口座まで作成できます。")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.sub)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
            }
        }
        .background(Theme.card)
        .navigationTitle("目的別口座")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func goalHeader(_ goal: GoalAccount, position: Int) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: goal.icon)
                    .font(.system(size: 14, weight: .light))
                Text(goal.title)
                    .font(.system(size: 14, weight: .medium))
            }
            .foregroundStyle(.white)

            Text("TOTAL")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.75))
                .padding(.top, 4)

            Text(yen(goal.saved))
                .font(.system(size: 30, weight: .medium, design: .rounded))
                .foregroundStyle(.white)

            HStack {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .light))
                    .foregroundStyle(.white.opacity(0.85))
                    .opacity(position > 0 ? 1 : 0.35)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .light))
                    .foregroundStyle(.white.opacity(0.85))
                    .opacity(position < store.goals.count - 1 ? 1 : 0.35)
            }
            .padding(.horizontal, 18)
            .padding(.top, 2)
        }
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(colors: [Theme.tealTop, Theme.tealBottom],
                           startPoint: .top, endPoint: .bottom)
        )
    }

    private var pager: some View {
        HStack(spacing: 7) {
            ForEach(store.goals.indices, id: \.self) { i in
                Circle()
                    .fill(i == index ? Color(red: 0.35, green: 0.36, blue: 0.38) : Theme.line)
                    .frame(width: 6, height: 6)
            }
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(Theme.card)
    }

    private var detail: some View {
        let goal = store.goals[min(index, store.goals.count - 1)]
        let remaining = max(0, goal.goal - goal.saved)
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("残高")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.sub)
                    Text(yen(goal.saved))
                        .font(.system(size: 18, weight: .semibold))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("目標まで")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.sub)
                    Text(yen(remaining))
                        .font(.system(size: 18, weight: .semibold))
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(red: 0.78, green: 0.78, blue: 0.78))
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(red: 0.55, green: 0.82, blue: 0.29))
                        .frame(width: geo.size.width * min(1, goal.rate))
                }
            }
            .frame(height: 22)

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 4) {
                    Text("目標額")
                        .font(.system(size: 13, weight: .semibold))
                    Text("：")
                        .foregroundStyle(Theme.sub)
                    Text(yen(goal.goal))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.red)
                }
                HStack(spacing: 4) {
                    Text("達成率")
                        .font(.system(size: 13, weight: .semibold))
                    Text("：")
                        .foregroundStyle(Theme.sub)
                    Text(goal.percentText)
                        .font(.system(size: 13, weight: .semibold))
                }
                HStack(spacing: 4) {
                    Text("評価")
                        .font(.system(size: 13, weight: .semibold))
                    Text("：")
                        .foregroundStyle(Theme.sub)
                    Text("\(goal.evaluation)　目標以上のペースです。")
                        .font(.system(size: 13))
                }
                HStack(spacing: 4) {
                    Text("前月末比")
                        .font(.system(size: 13, weight: .semibold))
                    Text("：")
                        .foregroundStyle(Theme.sub)
                    Text("+\(yen(goal.monthOverMonth))")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.red)
                }
            }
        }
    }
}

// MARK: - Securities

struct SecuritiesView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("証券連携サービス")
                    .font(.system(size: 15, weight: .semibold))
                    .padding(.horizontal, 4)

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        HStack(spacing: 6) {
                            Image(systemName: "person.crop.circle")
                                .font(.system(size: 18))
                            Text("マネックス証券")
                                .font(.system(size: 14, weight: .medium))
                        }
                        Spacer()
                        Button {
                        } label: {
                            Text("取引")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 64, height: 30)
                                .background(Theme.blue)
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                        }
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("SBIハイブリッド預金")
                            .font(.system(size: 13, weight: .semibold))
                        Spacer()
                        Text(yen(6_000))
                            .font(.system(size: 17, weight: .semibold))
                    }
                    HStack {
                        Spacer()
                        smallButton("入金")
                        smallButton("出金")
                    }
                    Rectangle().fill(Theme.line).frame(height: 0.6)
                    HStack {
                        Text("SBI証券保有資産")
                            .font(.system(size: 13, weight: .semibold))
                        Spacer()
                        Text(yen(12_345_678))
                            .font(.system(size: 17, weight: .semibold))
                    }
                    HStack {
                        Spacer()
                        smallButton("取引")
                        smallButton("詳細")
                    }
                }
                .padding(14)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 10))

                Text("※ マネックス証券口座連携、SBIハイブリッド預金のお申込みが必要です。")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.sub)
                    .padding(.horizontal, 4)
            }
            .padding(12)
        }
        .background(Theme.bg)
        .navigationTitle("証券口座連携")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func smallButton(_ title: String) -> some View {
        Button {
        } label: {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 64, height: 30)
                .background(Theme.blue)
                .clipShape(RoundedRectangle(cornerRadius: 4))
        }
    }
}

// MARK: - Cotra transfer (ことら送金)

struct CotraView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    private enum Method: String, CaseIterable {
        case phone = "電話番号"
        case mail = "メールアドレス"
        case account = "口座番号"
    }

    @State private var step = 0
    @State private var amountText = ""
    @State private var method: Method = .phone
    @State private var contact = ""
    @State private var receipt = ""

    private var amount: Int { Int(amountText) ?? 0 }
    private var canNext: Bool { amount > 0 && amount <= 100_000 && !contact.isEmpty }

    var body: some View {
        VStack(spacing: 0) {
            StepDots(count: 3, current: step)
                .padding(.vertical, 12)

            ScrollView {
                VStack(spacing: 12) {
                    if step == 0 {
                        formStep
                    } else if step == 1 {
                        confirmStep
                    } else {
                        doneStep
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 20)
            }

            if step < 2 {
                PrimaryButton(title: step == 0 ? "次へ" : "送金する", enabled: step == 0 ? canNext : true) {
                    if step == 0 {
                        step = 1
                    } else {
                        receipt = String((0..<12).map { _ in String(Int.random(in: 0...9)) }.joined())
                        store.account.balance -= amount
                        step = 2
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 14)
            }
        }
        .background(Theme.bg)
        .navigationTitle(step == 2 ? "送金完了" : "ことら送金")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.blue)
                }
            }
        }
    }

    private var formStep: some View {
        VStack(spacing: 12) {
            SectionCard {
                VStack(spacing: 9) {
                    HStack {
                        Text("現在残高").font(.system(size: 12, weight: .semibold))
                        Spacer()
                        Text(yen(store.account.balance)).font(.system(size: 12, weight: .semibold))
                    }
                    HStack {
                        Text("出金可能額").font(.system(size: 12, weight: .semibold))
                        Spacer()
                        Text(yen(store.account.balance)).font(.system(size: 12, weight: .semibold))
                    }
                    Rectangle().fill(Theme.line).frame(height: 0.6)
                    HStack {
                        Text("送金限度額").font(.system(size: 12, weight: .semibold))
                        Spacer()
                        Text("50万円/日").font(.system(size: 12, weight: .semibold))
                    }
                }
            }

            SectionCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("送金内容を入力してください。")
                        .font(.system(size: 13, weight: .semibold))

                    HStack(spacing: 6) {
                        Text("送金額").font(.system(size: 12, weight: .semibold))
                        RequiredChip()
                        Spacer()
                    }
                    HStack(spacing: 6) {
                        TextField("10,000", text: $amountText)
                            .keyboardType(.numberPad)
                            .font(.system(size: 16))
                            .padding(10)
                            .background(.white)
                            .overlay(RoundedRectangle(cornerRadius: 3).stroke(Theme.line))
                        Text("円").font(.system(size: 13))
                    }
                    Text("ことら送金は1回あたり10万円まで送金可能です。")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.sub)

                    HStack(spacing: 6) {
                        Text("送金方法").font(.system(size: 12, weight: .semibold))
                        RequiredChip()
                        Spacer()
                    }
                    VStack(spacing: 8) {
                        ForEach(Method.allCases, id: \.self) { m in
                            Button {
                                method = m
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: method == m ? "largecircle.fill.circle" : "circle")
                                        .font(.system(size: 16))
                                        .foregroundStyle(method == m ? Theme.blue : Theme.line)
                                    Text(m.rawValue)
                                        .font(.system(size: 12))
                                        .foregroundStyle(Theme.text)
                                    Spacer()
                                }
                                .padding(.horizontal, 10)
                                .frame(height: 38)
                                .background(.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 3)
                                        .stroke(method == m ? Theme.blue : Theme.line, lineWidth: method == m ? 1.2 : 0.8)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    HStack(spacing: 6) {
                        Text(method.rawValue).font(.system(size: 12, weight: .semibold))
                        RequiredChip()
                        Spacer()
                    }
                    TextField(method == .mail ? "example@mail.jp" : "09012345678", text: $contact)
                        .keyboardType(method == .mail ? .emailAddress : .numberPad)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.system(size: 15))
                        .padding(10)
                        .background(.white)
                        .overlay(RoundedRectangle(cornerRadius: 3).stroke(Theme.line))
                }
            }
        }
    }

    private var confirmStep: some View {
        VStack(spacing: 12) {
            SectionCard(title: "送金内容の確認") {
                VStack(spacing: 10) {
                    RowLine(title: "送金額", value: yen(amount), bold: true)
                    RowLine(title: "送金方法", value: method.rawValue)
                    RowLine(title: "送金先", value: contact)
                    Divider()
                    RowLine(title: "手数料", value: "0円")
                    RowLine(title: "送金後残高", value: yen(store.account.balance - amount), bold: true)
                }
            }
            Text("暗証番号の入力後、送金が実行されます（デモ）。")
                .font(.system(size: 11))
                .foregroundStyle(Theme.sub)
        }
    }

    private var doneStep: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle().fill(Theme.green.opacity(0.12)).frame(width: 86, height: 86)
                Image(systemName: "checkmark")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(Theme.green)
            }
            .padding(.top, 18)

            Text("送金が完了しました")
                .font(.system(size: 18, weight: .bold))

            SectionCard {
                VStack(spacing: 10) {
                    RowLine(title: "受付番号", value: receipt)
                    RowLine(title: "送金額", value: yen(amount), bold: true)
                    RowLine(title: "送金先", value: contact)
                    RowLine(title: "日時", value: Date().fullLabel)
                }
            }

            PrimaryButton(title: "閉じる") { dismiss() }
        }
    }
}
