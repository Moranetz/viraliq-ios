import SwiftUI

enum VTheme {
    static let field = Color(hex: "4B14C4")
    static let fieldLow = Color(hex: "9A22D6")
    static let orange = Color(hex: "FF8A1F")
    static let label = Color(hex: "FFF6E8")
    static let cap = Color(hex: "F6EEE0")
    static let red = Color(hex: "E8141C")
    static let ink = Color(hex: "1B0A14")
    static let green = Color(hex: "0E8A3A")
    static let dull = Color(hex: "B9A9DC")

    /// Rockwell comes with iOS. It's the closest to the lettering on the bottle.
    static func slab(_ size: CGFloat, _ style: Font.TextStyle = .title2) -> Font {
        .custom("Rockwell-Bold", size: size, relativeTo: style)
    }
}

struct FieldBackground: View {
    var body: some View {
        LinearGradient(colors: [VTheme.field, VTheme.fieldLow], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}

/// A pill bottle with whatever you like printed on the label.
struct Bottle<Content: View>: View {
    var capHeight: CGFloat = 46
    var empty = false
    /// Pills showing under the label: how many of five are filled in.
    var pills: Int? = nil
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            BottleCap(dull: empty).frame(height: capHeight)
            VStack(spacing: 0) {
                content()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(empty ? Color(hex: "E6DDF6") : VTheme.label)
                    .overlay(alignment: .top) { band }
                    .overlay(alignment: .bottom) { band }
                    .overlay {
                        LinearGradient(stops: [.init(color: .clear, location: 0.8), .init(color: Color(hex: "8A4A10").opacity(0.22), location: 1)],
                                       startPoint: .leading, endPoint: .trailing)
                            .allowsHitTesting(false)
                    }
                    .padding(.top, capHeight * 0.42)
                if let pills {
                    PillRow(done: pills).padding(.horizontal, 14).frame(height: capHeight * 0.62)
                } else {
                    Color.clear.frame(height: capHeight * 0.42)
                }
            }
            .background {
                let shape = UnevenRoundedRectangle(topLeadingRadius: 12, bottomLeadingRadius: capHeight * 0.62,
                                                   bottomTrailingRadius: capHeight * 0.62, topTrailingRadius: 12)
                shape.fill(LinearGradient(colors: empty ? [Color(hex: "B39BE6"), Color(hex: "C9B6F0"), Color(hex: "9C82D6")]
                                                        : [Color(hex: "FF9A35"), VTheme.orange, Color(hex: "F0620C")],
                                          startPoint: .leading, endPoint: .trailing))
                    .overlay(alignment: .topLeading) {
                        Capsule().fill(.white.opacity(0.45)).frame(width: capHeight * 0.24).padding(.leading, capHeight * 0.6).padding(.vertical, 4)
                    }
                    .clipShape(shape)
            }
            .padding(.horizontal, capHeight * 0.14)
        }
    }

    private var band: some View {
        (empty ? VTheme.dull : VTheme.red).frame(height: max(4, capHeight * 0.13))
    }
}

struct BottleCap: View {
    var dull = false
    var body: some View {
        GeometryReader { g in
            let ribs = Int(g.size.width / 15)
            VStack(spacing: 0) {
                UnevenRoundedRectangle(topLeadingRadius: g.size.height * 0.36, topTrailingRadius: g.size.height * 0.36)
                    .fill(dull ? Color(hex: "DCD2EE") : .white)
                    .frame(height: g.size.height * 0.3)
                    .padding(.horizontal, 5)
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(colors: dull ? [Color(hex: "D6CBEB"), Color(hex: "BBAADB")] : [VTheme.cap, Color(hex: "D9C9AE")],
                                         startPoint: .leading, endPoint: .trailing))
                    .overlay {
                        HStack(spacing: 0) {
                            ForEach(0..<max(ribs, 1), id: \.self) { _ in
                                Capsule().fill(.white.opacity(0.75)).frame(width: 4)
                                    .shadow(color: .black.opacity(0.25), radius: 0.5, x: 1)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .padding(.vertical, g.size.height * 0.09)
                    }
            }
        }
        .accessibilityHidden(true)
    }
}

/// Five pills, one for each lesson in a skill.
struct PillRow: View {
    let done: Int
    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<5, id: \.self) { i in
                HStack(spacing: 0) {
                    (i < done ? VTheme.red : .white.opacity(0.35))
                    (i < done ? Color.white : .white.opacity(0.35))
                }
                .clipShape(Capsule())
                .frame(maxWidth: 34)
                .frame(height: 11)
            }
        }
        .accessibilityHidden(true)
    }
}

/// The loud line and the small print under it.
struct LoudLabel: View {
    let loud: String
    let small: String
    var size: CGFloat = 38
    var body: some View {
        VStack(spacing: size * 0.28) {
            Text(loud.uppercased())
                .font(VTheme.slab(size, .largeTitle))
                .foregroundStyle(VTheme.red)
                .minimumScaleFactor(0.6)
            Text("(\(small))")
                .font(VTheme.slab(max(15, size * 0.45), .headline))
                .foregroundStyle(VTheme.ink)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 12)
    }
}

/// A big pill you press: red on the left, white on the right.
struct PillButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(VTheme.slab(21))
            .offset(y: 3)   // Rockwell sits high in its line
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background {
                Capsule().fill(isEnabled ? VTheme.red : Color(hex: "8C79B8"))
                Capsule().fill(LinearGradient(colors: [.white.opacity(0.38), .clear], startPoint: .top, endPoint: .bottom))
                    .frame(height: 24).padding(.horizontal, 12).offset(y: -14)
            }
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

enum Mark { case none, right, wrong, faded }

/// An answer, as a white pill.
struct AnswerStyle: ButtonStyle {
    var mark: Mark = .none
    var badge: String? = nil
    var centered = false
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 10) {
            if let badge {
                Text(badge).font(VTheme.slab(20)).offset(y: 2).foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(RoundedRectangle(cornerRadius: 12).fill(badge == " " ? VTheme.dull : VTheme.red))
            }
            configuration.label
                .font(.body.weight(.semibold))
                .multilineTextAlignment(centered ? .center : .leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
            if mark == .right { Image(systemName: "checkmark").font(.headline.weight(.heavy)) }
            if mark == .wrong { Image(systemName: "xmark").font(.headline.weight(.heavy)) }
        }
        .foregroundStyle(mark == .right || mark == .wrong ? .white : VTheme.ink)
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .frame(minHeight: 54)
        .background(RoundedRectangle(cornerRadius: 27)
            .fill(mark == .right ? VTheme.green : mark == .wrong ? VTheme.red : mark == .faded ? Color(hex: "D9CCF2") : VTheme.label))
        .contentShape(Rectangle())
        .scaleEffect(configuration.isPressed ? 0.97 : 1)
        .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// Presses in, and doesn't fade when it's turned off.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}
