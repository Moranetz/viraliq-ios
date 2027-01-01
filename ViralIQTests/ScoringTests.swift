import XCTest
@testable import ViralIQ

/// Locks the progression math (the grep-only triage nearly skipped this app — it has the
/// same Duolingo-style engine as mindcraft). Verified correct, now guarded.
@MainActor
final class ScoringTests: XCTestCase {

    func testEarnedXPFormula() {
        XCTAssertEqual(GameState.earnedXP(correctCount: 5, total: 5, maxCombo: 3), 90) // 60+15+15
        XCTAssertEqual(GameState.earnedXP(correctCount: 3, total: 5, maxCombo: 2), 46) // 36+10+0
        XCTAssertEqual(GameState.earnedXP(correctCount: 0, total: 5, maxCombo: 0), 0)
    }

    func testPerfectBonusOnlyWhenAllCorrect() {
        let imperfect = GameState.earnedXP(correctCount: 4, total: 5, maxCombo: 4)
        let perfect   = GameState.earnedXP(correctCount: 5, total: 5, maxCombo: 4)
        XCTAssertEqual(perfect - imperfect, 12 + 15)
    }

    func testCompleteLessonAddsXPRefillsHeartsAndPerfectFlames() {
        let g = GameState()
        let xp0 = g.xp, flames0 = g.flames
        g.useHeart(); g.useHeart()
        g.completeLesson(skillId: -1, earnedXP: 40, wasPerfect: true)
        XCTAssertEqual(g.xp, xp0 + 40)
        XCTAssertEqual(g.hearts, 5)
        XCTAssertEqual(g.flames, flames0 + 5)
    }

    func testFifthLessonFinishesTheSkillAndOpensTheNext() {
        let g = GameState()
        for i in g.skills.indices { g.skills[i].progress = 0; g.skills[i].status = i == 0 ? .current : .locked }
        for n in 1...5 {
            XCTAssertEqual(g.skills[1].status, .locked, "before lesson \(n)")
            g.completeLesson(skillId: g.skills[0].id, earnedXP: 0, wasPerfect: false)
            XCTAssertEqual(g.skills[0].lessonsDone, n)
        }
        XCTAssertEqual(g.skills[0].status, .done)
        XCTAssertEqual(g.currentSkill?.id, g.skills[1].id)
    }

    func testLaterLessonsKeepTheSameEightQuestions() {
        var skill = QuestionsData.skills[0]
        XCTAssertEqual(skill.questionsForNextLesson(), skill.questions, "the first lesson keeps the written order")
        skill.progress = 0.2
        for _ in 0..<20 { XCTAssertEqual(Set(skill.questionsForNextLesson()), Set(skill.questions)) }
    }

    /// The longer headline used to win every A/B question, so you could score without reading.
    func testLengthDoesNotGiveTheAnswerAway() {
        var choices = 0, longestWins = 0
        for q in QuestionsData.skills.flatMap(\.questions) {
            let options: [String], right: Int
            switch q {
            case .ab(let versions, let winner, _): (options, right) = (versions, winner)
            case .fix(_, _, let fixes, let correct, _): (options, right) = (fixes, correct)
            case .rank(let hooks, let order, _): (options, right) = (hooks, order[0])
            default: continue
            }
            choices += 1
            if options[right].count == options.map(\.count).max() { longestWins += 1 }
        }
        XCTAssertEqual(choices, 24)
        XCTAssertLessThanOrEqual(longestWins, 12)
    }

    /// The hook-building puzzles used to end without saying why, or what the right order was.
    func testEveryQuestionExplainsItself() {
        let all = QuestionsData.skills.flatMap(\.questions)
        XCTAssertEqual(all.count, 56)
        for q in all {
            XCTAssertFalse(q.explanation.isEmpty, "\(q)")
            switch q {
            case .assemble(_, let fragments, let order, _):
                XCTAssertEqual(order.sorted(), Array(fragments.indices))
                XCTAssertNotNil(q.orderLine)
            case .rank(let hooks, let order, _):
                XCTAssertEqual(order.sorted(), Array(hooks.indices))
                XCTAssertNotNil(q.orderLine)
            default: XCTAssertNil(q.orderLine)
            }
        }
    }
}
