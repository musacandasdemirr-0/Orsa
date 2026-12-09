import SwiftUI

enum Ink {
    static let void = Color(red: 0.055, green: 0.051, blue: 0.043)
    static let well = Color(red: 0.078, green: 0.073, blue: 0.063)
    static let panel = Color(red: 0.102, green: 0.094, blue: 0.082)
    static let raised = Color(red: 0.129, green: 0.118, blue: 0.102)
    static let hair = Color(red: 0.22, green: 0.20, blue: 0.16)
    static let copper = Color(red: 0.722, green: 0.478, blue: 0.290)
    static let copperSoft = Color(red: 0.722, green: 0.478, blue: 0.290).opacity(0.16)
    static let cream = Color(red: 0.910, green: 0.886, blue: 0.839)
    static let paper = Color(red: 0.78, green: 0.74, blue: 0.66)
    static let mute = Color(red: 0.54, green: 0.50, blue: 0.44)
    static let faint = Color(red: 0.36, green: 0.33, blue: 0.28)
    static let up = Color(red: 0.47, green: 0.58, blue: 0.46)
    static let down = Color(red: 0.75, green: 0.38, blue: 0.31)
    static let warn = Color(red: 0.78, green: 0.58, blue: 0.28)
}

enum Typeface {
    static func display(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    static func sans(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func mono(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

extension View {
    func orsaScreen() -> some View {
        self
            .background(Ink.void.ignoresSafeArea())
            .toolbarBackground(Ink.void, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }

    func hairline(_ edges: Edge.Set = .bottom) -> some View {
        overlay(alignment: .bottom) {
            if edges.contains(.bottom) { Rectangle().fill(Ink.hair).frame(height: 0.5) }
        }
    }
}

struct CopperButton: View {
    let title: String
    var fill: Color = Ink.copper
    var ink: Color = Ink.void
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typeface.sans(16, weight: .semibold))
                .foregroundStyle(ink)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(fill)
        }
        .buttonStyle(.plain)
    }
}

struct GhostButton: View {
    let title: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typeface.sans(15, weight: .medium))
                .foregroundStyle(Ink.cream)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .overlay(Rectangle().stroke(Ink.hair, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

struct SectionLabel: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(Typeface.sans(11, weight: .semibold))
            .tracking(1.6)
            .foregroundStyle(Ink.mute)
    }
}

struct SignedNumber: View {
    let value: Double
    var prefix: String = ""
    var suffix: String = ""
    var digits: Int = 2
    var font: Font = Typeface.mono(14)

    var body: some View {
        Text(formatted)
            .font(font)
            .foregroundStyle(value > 0.0000001 ? Ink.up : value < -0.0000001 ? Ink.down : Ink.mute)
    }

    private var formatted: String {
        let sign = value > 0 ? "+" : ""
        return "\(prefix)\(sign)\(value.formatted(.number.precision(.fractionLength(digits))))\(suffix)"
    }
}

enum Haptics {
    static func light() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func medium() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func error() { UINotificationFeedbackGenerator().notificationOccurred(.error) }
    static func warn() { UINotificationFeedbackGenerator().notificationOccurred(.warning) }
}

extension Double {
    func money(code: String = "USD", digits: Int = 2) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.minimumFractionDigits = digits
        f.maximumFractionDigits = digits
        f.groupingSeparator = "."
        f.decimalSeparator = ","
        return "\(f.string(from: NSNumber(value: self)) ?? "0") \(code)"
    }

    func px(_ digits: Int) -> String {
        String(format: "%.\(digits)f", self)
    }
}

extension Date {
    var clock: String {
        formatted(date: .omitted, time: .shortened)
    }

    var deskDate: String {
        formatted(.dateTime.weekday(.wide).day().month(.wide))
    }
}
