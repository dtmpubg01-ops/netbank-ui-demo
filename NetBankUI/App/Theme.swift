import SwiftUI
import Foundation

enum Theme {
    static let red = Color(red: 0.80, green: 0.00, blue: 0.19)
    static let redDeep = Color(red: 0.63, green: 0.00, blue: 0.15)
    static let bg = Color(red: 0.956, green: 0.960, blue: 0.968)
    static let card = Color.white
    static let text = Color(red: 0.10, green: 0.11, blue: 0.13)
    static let sub = Color(red: 0.44, green: 0.46, blue: 0.50)
    static let line = Color(red: 0.90, green: 0.91, blue: 0.93)
    static let green = Color(red: 0.05, green: 0.55, blue: 0.34)
    static let blue = Color(red: 0.13, green: 0.42, blue: 0.78)
    static let gold = Color(red: 0.72, green: 0.56, blue: 0.15)
}

// MARK: - Helpers

func yen(_ value: Int) -> String {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    f.groupingSeparator = ","
    return "¥" + (f.string(from: NSNumber(value: value)) ?? "\(value)")
}

func yenShort(_ value: Int) -> String {
    if value >= 10_000 {
        let man = Double(value) / 10_000
        return String(format: "%.1f万円", man)
    }
    return yen(value)
}

extension Date {
    var mdLabel: String { Fmt.md.string(from: self) }
    var fullLabel: String { Fmt.full.string(from: self) }
}

enum Fmt {
    static let md: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M月d日"
        return f
    }()
    static let full: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "yyyy/MM/dd HH:mm"
        return f
    }()
}

extension Date {
    static func daysAgo(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
    }
}

// MARK: - Building blocks

struct SectionCard<Content: View>: View {
    var title: String?
    var padding: CGFloat
    let content: Content

    init(title: String? = nil, padding: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.title = title
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let title {
                Text(title)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Theme.sub)
            }
            content
        }
        .padding(padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Theme.line, lineWidth: 0.5)
        )
    }
}

struct PrimaryButton: View {
    let title: String
    var enabled: Bool = true
    var color: Color = Theme.red
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(enabled ? color : Theme.line)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .disabled(!enabled)
    }
}

struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.red)
                .frame(maxWidth: .infinity)
                .frame(height: 46)
                .background(Theme.red.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }
}

struct StepDots: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(i <= current ? Theme.red : Theme.line)
                    .frame(width: i == current ? 22 : 8, height: 8)
                    .animation(.easeInOut(duration: 0.2), value: current)
            }
        }
    }
}

struct Keypad: View {
    let onDigit: (String) -> Void
    let onDelete: () -> Void

    private let keys: [[String]] = [
        ["1", "2", "3"],
        ["4", "5", "6"],
        ["7", "8", "9"],
        ["00", "0", "⌫"],
    ]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(keys, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.self) { key in
                        Button {
                            if key == "⌫" { onDelete() } else { onDigit(key) }
                        } label: {
                            Text(key)
                                .font(.system(size: key == "⌫" ? 20 : 22, weight: .medium))
                                .foregroundStyle(Theme.text)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(Theme.bg)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

struct RowLine: View {
    let title: String
    let value: String
    var valueColor: Color = Theme.text
    var bold: Bool = false

    var body: some View {
        HStack(alignment: .top) {
            Text(title)
                .font(.system(size: 14))
                .foregroundStyle(Theme.sub)
                .frame(width: 96, alignment: .leading)
            Text(value)
                .font(.system(size: 14, weight: bold ? .semibold : .regular))
                .foregroundStyle(valueColor)
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
        }
    }
}

struct ServiceRow: View {
    let symbol: String
    let title: String
    var subtitle: String? = nil
    var color: Color = Theme.red
    var badge: String? = nil

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(color.opacity(0.12))
                    .frame(width: 38, height: 38)
                Image(systemName: symbol)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Theme.text)
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.sub)
                }
            }
            Spacer(minLength: 8)
            if let badge {
                Text(badge)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Theme.red)
                    .clipShape(Capsule())
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.line)
        }
        .contentShape(Rectangle())
    }
}

struct EmptyHint: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 13))
            .foregroundStyle(Theme.sub)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
    }
}

struct BadgeDot: View {
    var body: some View {
        Circle()
            .fill(Theme.red)
            .frame(width: 7, height: 7)
    }
}
