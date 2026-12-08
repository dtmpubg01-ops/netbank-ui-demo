import SwiftUI
import Foundation

enum Theme {
    // brand
    static let red = Color(red: 0.902, green: 0.000, blue: 0.200)      // #E60033 docomo
    static let redDeep = Color(red: 0.780, green: 0.000, blue: 0.170)

    // surfaces
    static let bg = Color(red: 0.949, green: 0.953, blue: 0.961)        // #F2F3F5
    static let card = Color.white
    static let line = Color(red: 0.898, green: 0.906, blue: 0.918)      // #E5E7EA

    // text
    static let text = Color(red: 0.102, green: 0.102, blue: 0.110)
    static let sub = Color(red: 0.427, green: 0.435, blue: 0.451)       // #6D6F73

    // accents
    static let blue = Color(red: 0.122, green: 0.435, blue: 0.698)      // #1F6FB2
    static let blueDeep = Color(red: 0.090, green: 0.345, blue: 0.561)
    static let tealTop = Color(red: 0.180, green: 0.482, blue: 0.635)   // #2E7BA2
    static let tealBottom = Color(red: 0.243, green: 0.588, blue: 0.769)// #3E96C4
    static let green = Color(red: 0.180, green: 0.635, blue: 0.400)
    static let gold = Color(red: 0.788, green: 0.635, blue: 0.153)
    static let yellow = Color(red: 0.949, green: 0.804, blue: 0.286)    // #F2CD49
    static let redSoft = Color(red: 0.984, green: 0.898, blue: 0.910)
}

// MARK: - Formatting

func yen(_ value: Int) -> String {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    f.groupingSeparator = ","
    return (f.string(from: NSNumber(value: value)) ?? "\(value)") + "円"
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

// MARK: - Components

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
        VStack(alignment: .leading, spacing: 10) {
            if let title {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.text)
                    .padding(.horizontal, padding)
                    .padding(.top, padding)
            }
            content
                .padding(.horizontal, padding)
                .padding(.bottom, padding)
                .padding(.top, title == nil ? padding : 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

struct PrimaryButton: View {
    let title: String
    var enabled: Bool = true
    var color: Color = Theme.blue
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 46)
                .background(enabled ? color : Theme.line)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .disabled(!enabled)
    }
}

struct SecondaryButton: View {
    let title: String
    var color: Color = Theme.blue
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(color.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }
}

struct StepDots: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<count, id: \.self) { i in
                Circle()
                    .fill(i <= current ? Theme.blue : Theme.line)
                    .frame(width: 7, height: 7)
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
                                .font(.system(size: key == "⌫" ? 19 : 21, weight: .regular))
                                .foregroundStyle(Theme.text)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color(red: 0.965, green: 0.968, blue: 0.973))
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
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
                .font(.system(size: 13))
                .foregroundStyle(Theme.sub)
                .frame(width: 92, alignment: .leading)
            Text(value)
                .font(.system(size: 13, weight: bold ? .semibold : .regular))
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
    var color: Color = Theme.text
    var badge: String? = nil

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .light))
                .foregroundStyle(color)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(Theme.text)
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.sub)
                }
            }
            Spacer(minLength: 8)
            if let badge {
                Text(badge)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Theme.red)
                    .clipShape(Capsule())
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(Theme.sub.opacity(0.5))
        }
        .contentShape(Rectangle())
    }
}

struct EmptyHint: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundStyle(Theme.sub)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
    }
}

struct BadgeDot: View {
    var body: some View {
        Circle()
            .fill(Theme.red)
            .frame(width: 6, height: 6)
    }
}

struct RequiredChip: View {
    var body: some View {
        Text("必須")
            .font(.system(size: 9, weight: .bold))
            .foregroundStyle(Theme.red)
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .background(Theme.redSoft)
            .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
    }
}
