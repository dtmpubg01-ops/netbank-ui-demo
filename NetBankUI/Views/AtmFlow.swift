import SwiftUI
import Foundation

struct AtmFlow: View {
    enum Kind: String, CaseIterable {
        case withdraw = "お引き出し"
        case deposit = "お預け入れ"
        case balance = "残高照会"

        var symbol: String {
            switch self {
            case .withdraw: return "arrow.down.circle"
            case .deposit: return "arrow.up.circle"
            case .balance: return "yensign.circle"
            }
        }
    }

    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var step = 0
    @State private var kind: Kind = .withdraw
    @State private var pin = ""
    @State private var amountText = ""
    @State private var finished = false
    @State private var pinError = false

    private var amount: Int { Int(amountText) ?? 0 }

    var body: some View {
        VStack(spacing: 0) {
            if step < 3 {
                StepDots(count: 3, current: step)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
            }

            ScrollView {
                VStack(spacing: 16) {
                    switch step {
                    case 0: kindStep
                    case 1: pinStep
                    case 2: amountStep
                    default: resultStep
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
            }

            if step == 2 {
                PrimaryButton(title: "確認へ", enabled: amount > 0 && (kind == .deposit || amount <= store.account.balance)) {
                    if kind == .withdraw && amount > store.account.balance {
                        pinError = true
                    } else {
                        step = 3
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle(step == 3 ? "お取引完了" : "アプリでATM")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("閉じる") { dismiss() }
            }
        }
        .alert("残高が不足しています", isPresented: $pinError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("出金可能額は \(yen(store.account.balance)) です。")
        }
    }

    // MARK: Step 0

    private var kindStep: some View {
        VStack(spacing: 14) {
            SectionCard(title: "セブン銀行ATM") {
                VStack(alignment: .leading, spacing: 6) {
                    Text("アプリでATM")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Theme.text)
                    Text("スマートフォンだけでATMでの入出金ができます。")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.sub)
                }
            }

            SectionCard(title: "お取引を選択") {
                VStack(spacing: 0) {
                    ForEach(Kind.allCases, id: \.self) { k in
                        Button {
                            kind = k
                            if k == .balance {
                                step = 3
                            } else {
                                step = 1
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: k.symbol)
                                    .font(.system(size: 20))
                                    .foregroundStyle(Theme.red)
                                    .frame(width: 28)
                                Text(k.rawValue)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(Theme.text)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(Theme.line)
                            }
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        if k != Kind.allCases.last {
                            Divider().background(Theme.line)
                        }
                    }
                }
            }
        }
    }

    // MARK: Step 1 - PIN

    private var pinStep: some View {
        VStack(spacing: 20) {
            VStack(spacing: 6) {
                Text("キャッシュカード暗証番号")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Theme.text)
                Text("半角数字4桁で入力してください")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.sub)
            }
            .padding(.top, 10)

            HStack(spacing: 14) {
                ForEach(0..<4, id: \.self) { i in
                    Circle()
                        .fill(i < pin.count ? Theme.red : Theme.line)
                        .frame(width: 14, height: 14)
                }
            }

            Keypad { key in
                if pin.count < 4 {
                    pin += key == "00" ? "0" : key
                }
                if pin.count == 4 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        pin = String(pin.prefix(4))
                        step = 2
                    }
                }
            } onDelete: {
                if !pin.isEmpty { pin.removeLast() }
            }
            .padding(.horizontal, 24)
        }
    }

    // MARK: Step 2 - amount

    private var amountStep: some View {
        VStack(spacing: 16) {
            SectionCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text(kind.rawValue + "金額")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.sub)
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("¥")
                            .font(.system(size: 24, weight: .semibold))
                        Text(amountText.isEmpty ? "0" : amountText)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(Theme.text)
                    }
                    if kind == .withdraw {
                        Text("出金可能額 \(yen(store.account.balance))")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.sub)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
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

            Keypad { key in
                let next = amountText + (key == "00" ? "00" : key)
                if next.count <= 7 { amountText = next }
            } onDelete: {
                if !amountText.isEmpty { amountText.removeLast() }
            }
            .padding(.horizontal, 24)
        }
    }

    // MARK: Step 3 - result

    private var resultStep: some View {
        VStack(spacing: 18) {
            if kind == .balance {
                ZStack {
                    Circle().fill(Theme.red.opacity(0.10)).frame(width: 92, height: 92)
                    Image(systemName: "yensign.circle")
                        .font(.system(size: 40, weight: .semibold))
                        .foregroundStyle(Theme.red)
                }
                .padding(.top, 24)

                Text("残高照会")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Theme.text)

                Text(yen(store.account.balance))
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.text)

                SectionCard {
                    VStack(spacing: 10) {
                        RowLine(title: "口座", value: store.account.name)
                        RowLine(title: "支店", value: store.account.branch)
                        RowLine(title: "口座番号", value: store.account.number)
                    }
                }
            } else {
                ZStack {
                    Circle().fill(Theme.green.opacity(0.12)).frame(width: 92, height: 92)
                    Image(systemName: "checkmark")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(Theme.green)
                }
                .padding(.top, 24)

                Text("お取引が完了しました")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Theme.text)

                Text("\(kind.rawValue) \(yen(amount))")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.red)

                SectionCard {
                    VStack(spacing: 10) {
                        RowLine(title: "取引種別", value: kind.rawValue)
                        RowLine(title: "取引金額", value: yen(amount), bold: true)
                        RowLine(title: "取引日時", value: Date().fullLabel)
                        RowLine(title: "お取引後残高", value: yen(store.account.balance), bold: true)
                    }
                }
            }

            PrimaryButton(title: "閉じる") { dismiss() }
        }
        .onAppear {
            if !finished {
                finished = true
                if kind == .withdraw { store.withdraw(amount: amount) }
                if kind == .deposit { store.deposit(amount: amount) }
            }
        }
    }
}
