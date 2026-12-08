import SwiftUI
import Foundation
import UIKit

struct TransferFlow: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var step = 0
    @State private var selected: Recipient?
    @State private var useNew = false
    @State private var bank = "ドコモSMTBネット銀行"
    @State private var branch = ""
    @State private var number = ""
    @State private var holder = ""
    @State private var amountText = ""
    @State private var receipt = ""
    @State private var showError = false

    private var amount: Int { Int(amountText) ?? 0 }

    private var target: Recipient? {
        if useNew {
            guard !branch.isEmpty, !number.isEmpty, !holder.isEmpty else { return nil }
            return Recipient(bank: bank, branch: branch, number: number, name: holder)
        }
        return selected
    }

    var body: some View {
        VStack(spacing: 0) {
            StepDots(count: 4, current: step)
                .padding(.top, 8)
                .padding(.bottom, 16)

            ScrollView {
                VStack(spacing: 16) {
                    switch step {
                    case 0: stepRecipient
                    case 1: stepAmount
                    case 2: stepConfirm
                    default: stepDone
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
            }

            if step < 3 {
                PrimaryButton(title: step == 2 ? "振込を実行する" : "次へ", enabled: canAdvance) {
                    advance()
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle(step == 3 ? "振込完了" : "振込")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("閉じる") { dismiss() }
            }
        }
        .alert("入力内容をご確認ください", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("振込先と金額を正しく入力してください。残高を超える金額は指定できません。")
        }
    }

    private var canAdvance: Bool {
        switch step {
        case 0: return target != nil
        case 1: return amount > 0 && amount <= store.account.balance
        default: return true
        }
    }

    private func advance() {
        if step == 2 {
            guard let target else { return }
            receipt = store.transfer(to: target, amount: amount, name: target.name)
            step = 3
        } else {
            step += 1
        }
    }

    // MARK: Steps

    private var stepRecipient: some View {
        VStack(spacing: 14) {
            SectionCard(title: "振込先を選択") {
                VStack(spacing: 0) {
                    ForEach(store.recipients) { r in
                        Button {
                            selected = r
                            useNew = false
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: selected?.id == r.id && !useNew ? "largecircle.fill.circle" : "circle")
                                    .foregroundStyle(selected?.id == r.id && !useNew ? Theme.red : Theme.line)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(r.name)
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundStyle(Theme.text)
                                    Text(r.summary)
                                        .font(.system(size: 12))
                                        .foregroundStyle(Theme.sub)
                                }
                                Spacer()
                            }
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        Divider().background(Theme.line)
                    }

                    Button {
                        useNew = true
                        selected = nil
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: useNew ? "largecircle.fill.circle" : "plus.circle")
                                .foregroundStyle(useNew ? Theme.red : Theme.sub)
                            Text("新しい振込先を入力")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Theme.text)
                            Spacer()
                        }
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)
                }
            }

            if useNew {
                SectionCard(title: "振込先情報") {
                    VStack(spacing: 12) {
                        field("金融機関", text: $bank)
                        field("支店名", text: $branch)
                        field("口座番号", text: $number, keyboard: .numberPad)
                        field("受取人名（カタカナ）", text: $holder)
                    }
                }
            }

            SectionCard {
                HStack {
                    Text("振込手数料")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.sub)
                    Spacer()
                    Text("¥0")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.green)
                }
            }
        }
    }

    private var stepAmount: some View {
        VStack(spacing: 14) {
            SectionCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("振込金額")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.sub)
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("¥")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(Theme.text)
                        TextField("0", text: $amountText)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .keyboardType(.numberPad)
                            .foregroundStyle(Theme.text)
                    }
                    Text("出金可能額 \(yen(store.account.balance))")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.sub)
                }
            }

            HStack(spacing: 8) {
                ForEach([10_000, 30_000, 50_000, 100_000], id: \.self) { v in
                    Button {
                        amountText = "\(v)"
                    } label: {
                        Text(yenShort(v))
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.red)
                            .frame(maxWidth: .infinity)
                            .frame(height: 38)
                            .background(Theme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }

            if let target {
                SectionCard(title: "振込先") {
                    VStack(spacing: 8) {
                        RowLine(title: "金融機関", value: target.bank)
                        RowLine(title: "支店", value: target.branch)
                        RowLine(title: "口座番号", value: target.number)
                        RowLine(title: "受取人名", value: target.name)
                    }
                }
            }
        }
    }

    private var stepConfirm: some View {
        VStack(spacing: 14) {
            if let target {
                SectionCard(title: "この内容で振込します") {
                    VStack(spacing: 10) {
                        RowLine(title: "振込先", value: target.bank)
                        RowLine(title: "支店", value: target.branch)
                        RowLine(title: "口座番号", value: target.number)
                        RowLine(title: "受取人名", value: target.name)
                        Divider().background(Theme.line)
                        HStack {
                            Text("振込金額")
                                .font(.system(size: 14))
                                .foregroundStyle(Theme.sub)
                            Spacer()
                            Text(yen(amount))
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(Theme.red)
                        }
                        RowLine(title: "手数料", value: "¥0")
                        RowLine(title: "振込後残高", value: yen(store.account.balance - amount), bold: true)
                    }
                }
            }

            HStack(spacing: 8) {
                Image(systemName: "lock.shield")
                    .foregroundStyle(Theme.sub)
                Text("スマート認証NEO で承認されます（デモ）")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.sub)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var stepDone: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(Theme.green.opacity(0.12))
                    .frame(width: 92, height: 92)
                Image(systemName: "checkmark")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(Theme.green)
            }
            .padding(.top, 24)

            Text("振込が完了しました")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Theme.text)

            Text("\(yen(amount)) を \(target?.name ?? "") さまへ振り込みました。")
                .font(.system(size: 13))
                .foregroundStyle(Theme.sub)
                .multilineTextAlignment(.center)

            SectionCard {
                VStack(spacing: 10) {
                    RowLine(title: "受付番号", value: receipt)
                    RowLine(title: "振込日時", value: Date().fullLabel)
                    RowLine(title: "振込先", value: target?.summary ?? "")
                    RowLine(title: "振込金額", value: yen(amount), bold: true)
                }
            }

            PrimaryButton(title: "閉じる") { dismiss() }
            SecondaryButton(title: "ホームに戻る") { dismiss() }
        }
    }

    private func field(_ title: String, text: Binding<String>, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.sub)
            TextField(title, text: text)
                .keyboardType(keyboard)
                .padding(12)
                .background(Theme.bg)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }
}
