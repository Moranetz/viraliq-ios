import SwiftUI

struct HomeTab: View {
    @EnvironmentObject var game: GameState
    @State private var lesson: LessonId? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                if let skill = game.currentSkill {
                    Button { lesson = LessonId(id: skill.id) } label: {
                        Bottle(capHeight: 58, pills: skill.lessonsDone) {
                            LoudLabel(loud: skill.name, small: skill.descLine.lowercased(), size: 42)
                                .padding(.vertical, 26)
                        }
                        .padding(.horizontal, 28)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityHidden(true)   // the pill below does the same
                    Button(skill.status == .done ? "Take another" : "Take lesson \(skill.lessonsDone + 1)") {
                        lesson = LessonId(id: skill.id)
                    }
                    .buttonStyle(PillButtonStyle())
                    .accessibilityLabel("\(skill.name). \(skill.descLine). Start lesson \(min(skill.lessonsDone + 1, 5)) of 5")
                }
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible())], spacing: 18) {
                    ForEach(Array(game.skills.enumerated()), id: \.element.id) { i, skill in
                        SmallBottle(skill: skill, before: i > 0 ? game.skills[i - 1].name : "") {
                            lesson = LessonId(id: skill.id)
                        }
                    }
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 28)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(FieldBackground())
        #if DEBUG
        .onAppear {
            let args = ProcessInfo.processInfo.arguments
            if let i = args.firstIndex(of: "-openLesson"), i + 1 < args.count, let id = Int(args[i + 1]) {
                lesson = LessonId(id: id)
            }
        }
        #endif
        .fullScreenCover(item: $lesson) { item in
            LessonScreen(skillId: item.id) { lesson = nil }
                .environmentObject(game)
        }
    }
}

private struct LessonId: Identifiable { let id: Int }

struct SmallBottle: View {
    let skill: Skill
    let before: String
    let action: () -> Void

    private var locked: Bool { skill.status == .locked }
    private var small: String {
        switch skill.status {
        case .locked: return "after \(before)"
        case .done: return "finished"
        case .current: return "\(skill.lessonsDone) of 5 lessons"
        }
    }

    var body: some View {
        Button(action: action) {
            Bottle(capHeight: 32, empty: locked, pills: skill.lessonsDone) {
                VStack(spacing: 6) {
                    Text(skill.name.uppercased())
                        .font(VTheme.slab(19, .headline))
                        .foregroundStyle(locked ? VTheme.ink : VTheme.red)
                    Text("(\(small))")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(VTheme.ink)
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 6)
                .padding(.vertical, 12)
                .frame(minHeight: 100)
            }
        }
        .buttonStyle(PressStyle())
        .disabled(locked)
        .accessibilityLabel("\(skill.name), \(small)")
    }
}
