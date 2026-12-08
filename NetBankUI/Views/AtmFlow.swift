import SwiftUI
import Foundation

struct AtmFlow: View {
    enum Kind: String, CaseIterable {
        case withdraw = "出金"
        case deposit = "入金"
        case balance = "残高照会"

        var symbol: String {
            switch self {
            case .withdraw: return "arrow.down"
            case .deposit: return "arrow.up"
            case .balance: return "yensign"
            }
        }
    }

    private enum Stage: Int {
        case select, pin, amount, scan, company, done
    }

    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var stage: Stage = .select
    @State private var kind: Kind = .withdraw
    @State private var pin = ""
    @State private var amountText = ""
    @State private var companyNumber = ""
    @State private var finished = false
    @State private var amountError = false

    private var amount: Int { Int(amountText) ?? 0 }

    var body: some View {
        VStack(spacing: 0) {
            switch stage {
            case .select: selectView
            case .pin: pinView
            case .amount: amountView
            case .scan: scanView
            case .company: companyView
            case .done: doneView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.card)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if stage != .scan {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: stage == .select ? "xmark" : "chevron.left")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.blue)
                    }
                }
            }
            if stage != .scan {
                ToolbarItem(placement: .principal) {
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                }
            }
        }
        .alert("残高が不足しています", isPresented: $amountError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("出金可能額は \(yen(store.account.balance)) です。")
        }
    }

    private var title: String {
        switch stage {
        case .select: return "アプリでATM"
        case .pin: return "暗証番号"
        case .amount: return kind.rawValue
        case .company: return "企業番号"
        default: return "お取引完了"
        }
    }

    // MARK: select

    private var selectView: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("セブン銀行・ローソン銀行のATMで、スマホだけで入出金できます。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.sub)
                .padding(16)

            ForEach(Kind.allCases, id: \.self) { k in
                Button {
                    kind = k
                    if k == .balance {
                        stage = .done
                    } else {
                        stage = .pin
                    }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: k.symbol + ".circle")
                            .font(.system(size: 24, weight: .light))
                            .foregroundStyle(Theme.blue)
                            .frame(width: 32)
                        Text(k.rawValue)
                            .font(.system(size: 15))
                            .foregroundStyle(Theme.text)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.sub.opacity(0.5))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Rectangle().fill(Theme.line).frame(height: 0.6).padding(.leading, 60)
            }
            Spacer()
        }
    }

    // MARK: pin

    private var pinView: some View {
        VStack(spacing: 18) {
            VStack(spacing: 4) {
                Text("キャッシュカード暗証番号を入力してください。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.sub)
                PinDots(filled: pin.count)
                    .padding(.top, 10)
            }
            .padding(.top, 24)

            Keypad { key in
                if pin.count < 4 {
                    pin.append(key == "00" ? "0" : key)
                }
                if pin.count == 4 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        pin = String(pin.prefix(4))
                        stage = .amount
                    }
                }
            } onDelete: {
                if !pin.isEmpty { pin.removeLast() }
            }
            .padding(.horizontal, 30)

            Spacer()
        }
    }

    // MARK: amount

    private var amountView: some View {
        VStack(spacing: 14) {
            HStack {
                Text("口座残高：")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.sub)
                Text(yen(store.account.balance))
                    .font(.system(size: 11, weight: .semibold))
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)

            Text(kind == .deposit ? "入金額を入力してください" : "出金額を入力してください")
                .font(.system(size: 13))
                .foregroundStyle(Theme.text)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(amountText.isEmpty ? "0" : amountText)
                    .font(.system(size: 40, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.text)
                Text("円")
                    .font(.system(size: 16))
                    .foregroundStyle(Theme.text)
                Spacer()
            }
            .padding(.horizontal, 16)

            HStack(spacing: 8) {
                ForEach([1_000, 5_000, 10_000], id: \.self) { v in
                    Button {
                        amountText = "\(v)"
                    } label: {
                        Text("+\(v / 1_000),000")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Theme.blue)
                            .frame(maxWidth: .infinity)
                            .frame(height: 34)
                            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.blue.opacity(0.4)))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)

            Keypad { key in
                let next = amountText + (key == "00" ? "00" : key)
                if next.count <= 7 { amountText = next }
            } onDelete: {
                if !amountText.isEmpty { amountText.removeLast() }
            }
            .padding(.horizontal, 30)

            PrimaryButton(title: "確定", enabled: amount > 0, color: Theme.blue) {
                if kind == .withdraw && amount > store.account.balance {
                    amountError = true
                } else {
                    stage = .scan
                }
            }
            .padding(.horizontal, 16)

            Button("使い方ガイドはこちら") {}
                .font(.system(size: 11))
                .foregroundStyle(Theme.blue)

            Spacer()
        }
    }

    // MARK: scan (QR)

    private var scanView: some View {
        VStack(spacing: 0) {
            HStack {
                Button { stage = .amount } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.blue)
                }
                Spacer()
                Text("QR コード読取")
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                Image(systemName: "xmark")
                    .font(.system(size: 15))
                    .opacity(0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            HStack(spacing: 8) {
                Text("金額訂正")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.text)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Theme.yellow)
                Spacer()
                Text(yen(amount))
                    .font(.system(size: 26, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.green)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)

            Text("コンビニATMに表示されている QR コードを\nスマホで読み取ってください。")
                .font(.system(size: 13))
                .foregroundStyle(Theme.text)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.bottom, 14)

            ZStack {
                Color(red: 0.16, green: 0.17, blue: 0.19)
                RoundedRectangle(cornerRadius: 2)
                    .fill(.white)
                    .frame(width: 200, height: 200)
                    .overlay(
                        Image(systemName: "qrcode")
                            .resizable()
                            .scaledToFit()
                            .padding(12)
                            .foregroundStyle(Theme.text)
                    )
                    .overlay(
                        Rectangle()
                            .fill(Color(red: 0.30, green: 0.78, blue: 0.35))
                            .frame(height: 2)
                    )
                    .overlay(scanCorners)
            }
            .frame(maxHeight: .infinity)

            PrimaryButton(title: "読み取る", color: Theme.blue) {
                companyNumber = String((0..<6).map { _ in String(Int.random(in: 0...9)) }.joined())
                stage = .company
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
    }

    private var scanCorners: some View {
        ZStack {
            ForEach(0..<4, id: \.self) { i in
                Rectangle()
                    .stroke(Color.white.opacity(0.9), lineWidth: 2)
                    .frame(width: 26, height: 26)
                    .rotationEffect(.degrees(Double(i) * 90))
                    .offset(x: i == 0 || i == 3 ? -100 : 100,
                            y: i == 0 || i == 1 ? -100 : 100)
            }
        }
        .frame(width: 226, height: 226)
    }

    // MARK: company number

    private var companyView: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 20)
            Text("以下の企業番号をATMに\n入力してください")
                .font(.system(size: 15, weight: .semibold))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.text)

            Text("企業番号")
                .font(.system(size: 12))
                .foregroundStyle(Theme.sub)

            Text(companyNumber)
                .font(.system(size: 40, weight: .medium, design: .monospaced))
                .foregroundStyle(Theme.blue)
                .tracking(4)

            Text("取引が終わりましたら\n終了ボタンを押してください")
                .font(.system(size: 13))
                .foregroundStyle(Theme.sub)
                .multilineTextAlignment(.center)

            Spacer()

            PrimaryButton(title: "終了", color: Theme.blue) {
                stage = .done
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
    }

    // MARK: done

    private var doneView: some View {
        VStack(spacing: 16) {
            Spacer()
            ZStack {
                Circle().fill(Theme.green.opacity(0.12)).frame(width: 88, height: 88)
                Image(systemName: "checkmark")
                    .font(.system(size: 38, weight: .bold))
                    .foregroundStyle(Theme.green)
            }

            if kind == .balance {
                Text("残高照会")
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.sub)
                Text(yen(store.account.balance))
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                Text("\(store.account.branch) \(store.account.number)")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.sub)
            } else {
                Text("お取引が完了しました")
                    .font(.system(size: 17, weight: .bold))
                Text("\(kind.rawValue)　\(yen(amount))")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.text)
                Text("お取引後残高　\(yen(store.account.balance))")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.sub)
            }

            Spacer()
            PrimaryButton(title: "閉じる", color: Theme.blue) { dismiss() }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
        }
        .onAppear {
            guard !finished else { return }
            finished = true
            if kind == .withdraw { store.withdraw(amount: amount) }
            if kind == .deposit { store.deposit(amount: amount) }
        }
    }
}
