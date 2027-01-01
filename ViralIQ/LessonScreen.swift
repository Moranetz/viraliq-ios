import SwiftUI

struct LessonScreen: View {
    @EnvironmentObject var game: GameState
    @State var skillId: Int
    let onClose: () -> Void

    @State private var questions: [Question] = []
    @State private var idx = 0
    @State private var hearts = 5
    @State private var combo = 0
    @State private var maxCombo = 0
    @State private var correctCount = 0
    @State private var answered = false
    @State private var wasCorrect = false
    @State private var ending: Ending? = nil
    @State private var opened: String? = nil

    enum Ending { case finished, outOfHearts }

    init(skillId: Int, onClose: @escaping () -> Void) {
        _skillId = State(initialValue: skillId)
        self.onClose = onClose
    }

    private var skill: Skill { game.skills.first { $0.id == skillId } ?? game.skills[0] }

    var body: some View {
        VStack(spacing: 0) {
            header
            if let ending {
                LessonEnd(ending: ending, correct: correctCount, total: questions.count, maxCombo: maxCombo,
                          opened: opened, next: game.currentSkill?.name ?? skill.name) {
                    if opened != nil { skillId = game.currentSkill?.id ?? skillId }
                    begin()
                }
            } else if questions.indices.contains(idx) {
                ScrollView {
                    QuestionView(question: questions[idx], answered: answered, onAnswer: handleAnswer)
                        // A fresh view per question, so one question's picks never show in the next.
                        .id(idx)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .frame(maxWidth: 560)
                    .frame(maxWidth: .infinity)
                }
                .id(idx)
                .safeAreaInset(edge: .bottom, spacing: 0) { if answered { result } }
            }
        }
        .background(FieldBackground())
        .onAppear { if questions.isEmpty { begin() } }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.headline.weight(.heavy))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Close lesson")
            if ending == nil {
                HStack(spacing: 4) {
                    ForEach(questions.indices, id: \.self) { i in
                        Capsule().fill(i < idx || (i == idx && answered) ? VTheme.orange : .white.opacity(0.3)).frame(height: 8)
                    }
                }
                .accessibilityElement()
                .accessibilityLabel("Question \(idx + 1) of \(questions.count)")
                HStack(spacing: 5) {
                    Image(systemName: "heart.fill").foregroundStyle(Color(hex: "FF8A9B"))
                    Text("\(hearts)").monospacedDigit()
                }
                .font(.headline)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(hearts) heart\(hearts == 1 ? "" : "s") left")
            } else { Spacer() }
        }
        .foregroundStyle(.white)
        .padding(.leading, 6)
        .padding(.trailing, 18)
        .padding(.top, 6)
    }

    private var result: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(wasCorrect ? "Right" : "Not quite", systemImage: wasCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(VTheme.slab(20))
                    .foregroundStyle(wasCorrect ? VTheme.green : VTheme.red)
                Spacer()
                if combo >= 2 { Text("\(combo) in a row").font(.subheadline.weight(.bold)) }
            }
            if !wasCorrect, let line = questions[idx].orderLine {
                Text(line).font(.subheadline.weight(.bold)).fixedSize(horizontal: false, vertical: true)
            }
            Text(questions[idx].explanation)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
            Button("Continue", action: handleContinue).buttonStyle(PillButtonStyle())
        }
        .foregroundStyle(VTheme.ink)
        .padding(16)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity)
        .background(UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24)
            .fill(VTheme.label).ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { VTheme.red.frame(height: 6).padding(.horizontal, 24) }
    }

    private func begin() {
        questions = skill.questionsForNextLesson()
        idx = 0; combo = 0; maxCombo = 0; correctCount = 0
        answered = false; wasCorrect = false; opened = nil; ending = nil
        game.hearts = 5   // every lesson starts full
        hearts = 5
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "-question"), i + 1 < args.count, let n = Int(args[i + 1]) { idx = n }
        if let i = args.firstIndex(of: "-finish"), i + 1 < args.count, let n = Int(args[i + 1]) {
            correctCount = n; maxCombo = n; ending = n < 4 ? .outOfHearts : .finished
            if args.contains("-opened") { opened = game.skills[1].name }
        }
        #endif
    }

    private func handleAnswer(isCorrect: Bool) {
        guard !answered else { return }
        withAnimation(.easeOut(duration: 0.2)) { answered = true }
        wasCorrect = isCorrect
        // The result opens below the answers, where VoiceOver wouldn't notice it.
        UIAccessibility.post(notification: .announcement,
                             argument: [isCorrect ? "Right." : "Not quite.", isCorrect ? nil : questions[idx].orderLine,
                                        questions[idx].explanation].compactMap { $0 }.joined(separator: " "))
        if isCorrect {
            combo += 1
            maxCombo = max(maxCombo, combo)
            correctCount += 1
        } else {
            combo = 0
            hearts = max(0, hearts - 1)
            game.useHeart()
        }
        UINotificationFeedbackGenerator().notificationOccurred(isCorrect ? .success : .error)
    }

    private func handleContinue() {
        if hearts == 0 { ending = .outOfHearts; return }
        if idx + 1 < questions.count {
            answered = false
            wasCorrect = false
            idx += 1
            return
        }
        // Saved here, so closing the app on the last screen doesn't lose the lesson.
        let current = game.currentSkill?.id
        game.completeLesson(skillId: skillId,
                            earnedXP: GameState.earnedXP(correctCount: correctCount, total: questions.count, maxCombo: maxCombo),
                            wasPerfect: correctCount == questions.count)
        if let now = game.currentSkill, now.id != current { opened = now.name }
        ending = .finished
    }
}
