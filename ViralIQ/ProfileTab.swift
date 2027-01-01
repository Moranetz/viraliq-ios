import SwiftUI

struct ProfileTab: View {
    @EnvironmentObject var game: GameState

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Bottle(capHeight: 58, pills: nil) {
                    VStack(spacing: 18) {
                        LoudLabel(loud: "Level \(game.xp / 100 + 1)", small: "\(game.xp) XP", size: 44)
                        VStack(spacing: 10) {
                            row("Lessons", "\(game.lessonsCompleted)")
                            row("Skills finished", "\(game.mastered) of \(game.skills.count)")
                            row("Flames", "\(game.flames)")
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.vertical, 30)
                }
                .padding(.horizontal, 16)
                Text("You get 5 flames when all eight answers are right.")
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 28)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(FieldBackground())
    }

    private func row(_ name: String, _ value: String) -> some View {
        HStack {
            Text(name).font(.headline)
            Spacer()
            Text(value).font(VTheme.slab(22)).offset(y: 2)
        }
        .foregroundStyle(VTheme.ink)
        .accessibilityElement(children: .combine)
    }
}
