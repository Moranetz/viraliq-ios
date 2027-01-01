import SwiftUI

struct QuestionView: View {
    let question: Question
    let answered: Bool
    let onAnswer: (Bool) -> Void

    var body: some View {
        VStack(spacing: 14) {
            switch question {
            case .assemble(let topic, let fragments, let order, _):
                QAssemble(topic: topic, fragments: fragments, correctOrder: order, answered: answered, onAnswer: onAnswer)
            case .swipe(let hook, let isViral, _):
                QSwipe(hook: hook, isViral: isViral, answered: answered, onAnswer: onAnswer)
            case .surgery(let words, let kill, _):
                QSurgery(words: words, killIndex: kill, answered: answered, onAnswer: onAnswer)
            case .rank(let hooks, let order, _):
                QRank(hooks: hooks, correctOrder: order, answered: answered, onAnswer: onAnswer)
            case .ab(let versions, let winner, _):
                QAB(versions: versions, winnerIndex: winner, answered: answered, onAnswer: onAnswer)
            case .roast(let content, let score, let context, _):
                QRoast(content: content, expertScore: score, context: context, answered: answered, onAnswer: onAnswer)
            case .fix(let phrases, let weak, let fixes, let best, _):
                QFix(phrases: phrases, weakIndex: weak, fixOptions: fixes, fixCorrectIndex: best, answered: answered, onAnswer: onAnswer)
            }
        }
    }
}

/// What to do, above the bottle.
private struct Ask: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(VTheme.slab(22))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A hook printed on a bottle.
private struct HookBottle: View {
    let hook: String
    var small: String? = nil
    var body: some View {
        Bottle {
            VStack(spacing: 10) {
                Text(hook).font(VTheme.slab(24)).foregroundStyle(VTheme.red)
                if let small { Text("(\(small))").font(VTheme.slab(16, .headline)).foregroundStyle(VTheme.ink) }
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 14)
            .padding(.vertical, 24)
            .frame(minHeight: 150)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Hook Assembly

struct QAssemble: View {
    let topic: String
    let fragments: [String]
    let correctOrder: [Int]
    let answered: Bool
    let onAnswer: (Bool) -> Void
    @State private var placed: [Int] = []
    /// One puzzle was written already in order, so the pieces are shown in a new order each time.
    @State private var tray: [Int]

    init(topic: String, fragments: [String], correctOrder: [Int], answered: Bool, onAnswer: @escaping (Bool) -> Void) {
        self.topic = topic; self.fragments = fragments; self.correctOrder = correctOrder
        self.answered = answered; self.onAnswer = onAnswer
        _tray = State(initialValue: Array(fragments.indices).shuffled())
    }

    var body: some View {
        Ask("Put the hook in order")
        Bottle {
            VStack(spacing: 8) {
                if placed.isEmpty {
                    Text("(\(topic.lowercased()))").font(VTheme.slab(18, .headline)).foregroundStyle(VTheme.ink)
                }
                ForEach(placed, id: \.self) { i in
                    Button { move { placed.removeAll { $0 == i } } } label: {
                        Text(fragments[i]).font(VTheme.slab(24)).foregroundStyle(VTheme.red)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, minHeight: 34)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                    .allowsHitTesting(!answered)
                    .accessibilityHint("Takes this piece back out")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 22)
            .frame(minHeight: 176)
        }
        ForEach(tray.filter { !placed.contains($0) }, id: \.self) { i in
            Button(fragments[i]) { move { placed.append(i) } }
                .buttonStyle(AnswerStyle(centered: true))
                .allowsHitTesting(!answered)
        }
        if !answered, placed.count == fragments.count {
            Button("Check") { onAnswer(placed == correctOrder) }.buttonStyle(PillButtonStyle())
        }
    }

    private func move(_ change: () -> Void) {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) { change() }
    }
}

// MARK: - Swipe Instinct

struct QSwipe: View {
    let hook: String
    let isViral: Bool
    let answered: Bool
    let onAnswer: (Bool) -> Void
    @State private var stopped: Bool? = nil

    var body: some View {
        Ask("Would you stop for it?")
        HookBottle(hook: hook)
        HStack(spacing: 10) {
            choice("Scroll past", stops: false)
            choice("Stop", stops: true)
        }
    }

    private func choice(_ name: String, stops: Bool) -> some View {
        Button(name) { stopped = stops; onAnswer(stops == isViral) }
            .buttonStyle(AnswerStyle(mark: !answered ? .none : stops == isViral ? .right : stopped == stops ? .wrong : .faded, centered: true))
            .allowsHitTesting(!answered)
    }
}

// MARK: - Script Surgery

struct QSurgery: View {
    let words: [String]
    let killIndex: Int
    let answered: Bool
    let onAnswer: (Bool) -> Void
    @State private var tapped: Int? = nil

    var body: some View {
        Ask("Tap the word that weakens it")
        Bottle {
            FlowLayout(spacing: 4) {
                ForEach(Array(words.enumerated()), id: \.offset) { i, word in
                    Button { tapped = i; onAnswer(i == killIndex) } label: {
                        Text(word)
                            .font(VTheme.slab(25))
                            .strikethrough(answered && i == killIndex, color: VTheme.ink)
                            .foregroundStyle(answered && i == killIndex ? VTheme.ink.opacity(0.6) : VTheme.red)
                            .padding(.horizontal, 5)
                            .frame(minWidth: 32, minHeight: 44)
                            .background(RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(answered && tapped == i && i != killIndex ? VTheme.ink : .clear, lineWidth: 2))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                    .allowsHitTesting(!answered)
                    .accessibilityValue(!answered ? "" : i == killIndex ? "The weak word" : tapped == i ? "Your answer, not right" : "")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 22)
            .frame(minHeight: 170)
        }
    }
}

// MARK: - Rank & Stack

struct QRank: View {
    let hooks: [String]
    let correctOrder: [Int]
    let answered: Bool
    let onAnswer: (Bool) -> Void
    @State private var picked: [Int] = []
    /// Mixed each time, so you can't learn the places instead of the hooks.
    @State private var order: [Int]

    init(hooks: [String], correctOrder: [Int], answered: Bool, onAnswer: @escaping (Bool) -> Void) {
        self.hooks = hooks; self.correctOrder = correctOrder; self.answered = answered; self.onAnswer = onAnswer
        _order = State(initialValue: Array(hooks.indices).shuffled())
    }

    var body: some View {
        Ask("Tap them strongest first")
        Bottle {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(order, id: \.self) { i in
                    let place = picked.firstIndex(of: i).map { $0 + 1 }
                    Button {
                        if let at = picked.firstIndex(of: i) { picked.remove(at: at) } else { picked.append(i) }
                    } label: {
                        HStack(spacing: 12) {
                            Text(place.map(String.init) ?? " ")
                                .font(VTheme.slab(21)).offset(y: 2)
                                .foregroundStyle(.white)
                                .frame(width: 38, height: 38)
                                .background(RoundedRectangle(cornerRadius: 12).fill(place == nil ? VTheme.dull : VTheme.red))
                            Text(hooks[i])
                                .font(.body.weight(.bold))
                                .foregroundStyle(VTheme.ink)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(minHeight: 52)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                    .allowsHitTesting(!answered)
                    .accessibilityLabel(hooks[i])
                    .accessibilityValue(place.map { "Number \($0)" } ?? "Not ranked")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 18)
        }
        if !answered {
            Button("Check") { onAnswer(picked == correctOrder) }
                .buttonStyle(PillButtonStyle())
                .disabled(picked.count != hooks.count)
        }
    }
}

// MARK: - A/B Instinct

struct QAB: View {
    let versions: [String]
    let winnerIndex: Int
    let answered: Bool
    let onAnswer: (Bool) -> Void
    @State private var picked: Int? = nil
    @State private var order: [Int]

    init(versions: [String], winnerIndex: Int, answered: Bool, onAnswer: @escaping (Bool) -> Void) {
        self.versions = versions; self.winnerIndex = winnerIndex; self.answered = answered; self.onAnswer = onAnswer
        _order = State(initialValue: Array(versions.indices).shuffled())
    }

    var body: some View {
        Ask("Tap the stronger one")
        HStack(alignment: .top, spacing: 12) {
            ForEach(order, id: \.self) { i in
                let won = answered && i == winnerIndex
                let lost = answered && i != winnerIndex
                Button { picked = i; onAnswer(i == winnerIndex) } label: {
                    Bottle(capHeight: 34, empty: lost) {
                        VStack(spacing: 10) {
                            Text(versions[i])
                                .font(VTheme.slab(19, .headline))
                                .foregroundStyle(lost ? VTheme.ink : VTheme.red)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                            if won || (lost && picked == i) {
                                Image(systemName: won ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .font(.title2).foregroundStyle(won ? VTheme.green : VTheme.red)
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 18)
                        .frame(minHeight: 230)
                    }
                }
                .buttonStyle(PressStyle())
                .allowsHitTesting(!answered)
                .accessibilityLabel(versions[i])
                .accessibilityValue(won ? "The stronger one" : lost && picked == i ? "Your answer, not right" : "")
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Roast Lab

struct QRoast: View {
    let content: String
    let expertScore: Int
    let context: String
    let answered: Bool
    let onAnswer: (Bool) -> Void
    @State private var picked: Int? = nil

    private var right: Int { expertScore <= 3 ? 0 : expertScore <= 6 ? 1 : 2 }

    var body: some View {
        Ask("How good is it?")
        HookBottle(hook: content, small: answered ? "my score: \(expertScore) out of 10" : context)
        HStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { b in
                Button { picked = b; onAnswer(b == right) } label: {
                    VStack(spacing: 2) {
                        Text(["Flop", "Fine", "Fire"][b]).font(VTheme.slab(19, .headline))
                        Text(["1 to 3", "4 to 6", "7 to 10"][b]).font(.footnote.weight(.semibold))
                    }
                }
                .buttonStyle(RateStyle(mark: !answered ? .none : b == right ? .right : picked == b ? .wrong : .faded))
                .allowsHitTesting(!answered)
            }
        }
    }
}

private struct RateStyle: ButtonStyle {
    let mark: Mark
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(mark == .right || mark == .wrong ? .white : VTheme.ink)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(Capsule().fill(mark == .right ? VTheme.green : mark == .wrong ? VTheme.red : mark == .faded ? Color(hex: "D9CCF2") : VTheme.label))
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
    }
}

// MARK: - Fix It

struct QFix: View {
    let phrases: [String]
    let weakIndex: Int
    let fixOptions: [String]
    let fixCorrectIndex: Int
    let answered: Bool
    let onAnswer: (Bool) -> Void

    @State private var found = false
    @State private var tapped: Int? = nil
    @State private var picked: Int? = nil
    /// The strongest replacement is usually written first, so they are shown in a new order each time.
    @State private var order: [Int]

    init(phrases: [String], weakIndex: Int, fixOptions: [String], fixCorrectIndex: Int, answered: Bool, onAnswer: @escaping (Bool) -> Void) {
        self.phrases = phrases; self.weakIndex = weakIndex; self.fixOptions = fixOptions
        self.fixCorrectIndex = fixCorrectIndex; self.answered = answered; self.onAnswer = onAnswer
        _order = State(initialValue: Array(fixOptions.indices).shuffled())
    }

    var body: some View {
        Ask(answered ? "The stronger line" : found ? "Swap it for something stronger" : "Tap the weak part")
        Bottle {
            VStack(spacing: 6) {
                ForEach(Array(phrases.enumerated()), id: \.offset) { i, phrase in
                    let weak = i == weakIndex && (found || answered)
                    Button {
                        tapped = i
                        // A wrong first tap is a wrong answer.
                        if i == weakIndex { withAnimation { found = true } } else { onAnswer(false) }
                    } label: {
                        Text(weak && answered ? fixOptions[fixCorrectIndex] : phrase)
                            .font(VTheme.slab(24))
                            .strikethrough(weak && !answered, color: VTheme.ink)
                            .foregroundStyle(weak && answered ? VTheme.green : weak ? VTheme.ink.opacity(0.6) : VTheme.red)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                    .allowsHitTesting(!found && !answered)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 20)
            .frame(minHeight: 170)
        }
        if found {
            ForEach(order, id: \.self) { i in
                Button(fixOptions[i]) { picked = i; onAnswer(i == fixCorrectIndex) }
                    .buttonStyle(AnswerStyle(mark: !answered ? .none : i == fixCorrectIndex ? .right : picked == i ? .wrong : .faded, centered: true))
                    .allowsHitTesting(!answered)
            }
        }
    }
}
