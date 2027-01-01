import SwiftUI

/// The label shouts. The small print tells you how it went.
struct LessonEnd: View {
    let ending: LessonScreen.Ending
    let correct: Int
    let total: Int
    let maxCombo: Int
    /// The skill this lesson unlocked, if it did.
    let opened: String?
    let next: String
    let onAgain: () -> Void

    private var loud: String {
        if ending == .outOfHearts { return "Nobody saw it coming" }
        if correct == total { return "Flawless" }
        return correct >= 6 ? "Experts are stunned" : "It changed my life"
    }

    private var small: String {
        if ending == .outOfHearts { return "you ran out of hearts" }
        return "\(correct) of \(total) right"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Bottle(capHeight: 58) {
                    LoudLabel(loud: loud, small: small, size: 40).padding(.vertical, 34)
                }
                .padding(.horizontal, 24)
                .accessibilityElement(children: .combine)
                VStack(spacing: 4) {
                    if ending == .finished {
                        let xp = GameState.earnedXP(correctCount: correct, total: total, maxCombo: maxCombo)
                        Text(correct == total ? "\(xp) XP and 5 flames" : "\(xp) XP").font(.title3.weight(.bold))
                        if maxCombo >= 2 { Text("Longest run: \(maxCombo)") }
                    } else {
                        Text("They're full again for the next try.").font(.title3.weight(.semibold))
                    }
                    if let opened { Label("\(opened) is open now", systemImage: "lock.open.fill").font(.headline).padding(.top, 8) }
                }
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                Button(ending == .outOfHearts ? "Try again" : opened != nil ? "Start \(next)" : "Take another", action: onAgain)
                    .buttonStyle(PillButtonStyle())
            }
            .padding(16)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
    }
}
