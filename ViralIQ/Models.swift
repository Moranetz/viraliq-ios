import Foundation
import SwiftUI

enum Question: Identifiable, Hashable {
    case assemble(topic: String, fragments: [String], correctOrder: [Int], explanation: String)
    case swipe(hook: String, isViral: Bool, explanation: String)
    case surgery(words: [String], killIndex: Int, explanation: String)
    case rank(hooks: [String], correctOrder: [Int], explanation: String)
    case ab(versions: [String], winnerIndex: Int, explanation: String)
    case roast(content: String, expertScore: Int, context: String, explanation: String)
    case fix(phrases: [String], weakIndex: Int, fixOptions: [String], fixCorrectIndex: Int, explanation: String)

    var id: Int {
        var h = Hasher()
        hash(into: &h)
        return h.finalize()
    }

    var explanation: String {
        switch self {
        case .assemble(_, _, _, let e),
             .swipe(_, _, let e),
             .surgery(_, _, let e),
             .rank(_, _, let e),
             .ab(_, _, let e),
             .roast(_, _, _, let e),
             .fix(_, _, _, _, let e):
            return e
        }
    }

    /// What the question was about, for the Answers tab.
    var title: String {
        switch self {
        case .assemble(let topic, _, _, _): return topic
        case .swipe(let hook, _, _): return hook
        case .surgery(let words, _, _): return words.joined(separator: " ")
        case .rank: return "Strongest first"
        case .ab: return "The stronger of two"
        case .roast(let content, _, _, _): return content
        case .fix(let phrases, _, _, _, _): return phrases.joined(separator: " ")
        }
    }

    var rightAnswer: String {
        switch self {
        case .assemble(_, let fragments, let order, _): return order.map { fragments[$0] }.joined(separator: " ")
        case .swipe(_, let stops, _): return stops ? "Stop" : "Scroll past"
        case .surgery(let words, let kill, _): return "Cut \u{201C}\(words[kill])\u{201D}"
        case .rank(let hooks, let order, _): return order.enumerated().map { "\($0.offset + 1). \(hooks[$0.element])" }.joined(separator: "\n")
        case .ab(let versions, let winner, _): return versions[winner]
        case .roast(_, let score, _, _): return "My score: \(score) out of 10"
        case .fix(let phrases, let weak, let fixes, let best, _):
            return phrases.enumerated().map { $0.offset == weak ? fixes[best] : $0.element }.joined(separator: " ")
        }
    }

    /// The right order, written out for someone who got it wrong.
    var orderLine: String? {
        switch self {
        case .assemble(_, let fragments, let order, _):
            return "The order I'd use: " + order.map { fragments[$0] }.joined(separator: " ")
        case .rank(let hooks, let order, _):
            return "My order:\n" + order.enumerated().map { "\($0.offset + 1). \(hooks[$0.element])" }.joined(separator: "\n")
        default:
            return nil
        }
    }
}

struct Skill: Identifiable, Hashable {
    enum Status: String, Codable, Hashable { case locked, current, done }

    let id: Int
    let name: String
    let descLine: String
    let sfSymbol: String
    let colorHex: String
    let colorDarkHex: String
    let questions: [Question]
    var status: Status = .locked
    var progress: Double = 0

    var lessonsDone: Int { Int((progress * 5).rounded()) }

    /// The first lesson runs in the written order. After that the same eight come back mixed.
    func questionsForNextLesson() -> [Question] { lessonsDone == 0 ? questions : questions.shuffled() }

    var color: Color { Color(hex: colorHex) }
    var colorDark: Color { Color(hex: colorDarkHex) }
}

extension Color {
    init(hex: String) {
        let s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "# "))
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        let r = Double((v >> 16) & 0xff) / 255.0
        let g = Double((v >> 8) & 0xff) / 255.0
        let b = Double(v & 0xff) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
    }
}

@MainActor
final class GameState: ObservableObject {
    @Published var xp: Int = 0
    @Published var hearts: Int = 5
    @Published var flames: Int = 30
    @Published var lessonsCompleted: Int = 0
    @Published var skills: [Skill] = []

    private static let saveKey = "viraliq.gamestate.v1"

    private struct SkillSnap: Codable { var status: String; var progress: Double }
    private struct Snapshot: Codable {
        var xp: Int; var hearts: Int; var flames: Int; var lessonsCompleted: Int
        var skills: [Int: SkillSnap]
    }

    init() {
        var initial = QuestionsData.skills
        if let firstIdx = initial.indices.first {
            initial[firstIdx].status = .current
        }
        self.skills = initial
        load()
    }

    /// Restore persisted progress (skill definitions stay code-sourced; only
    /// mutable status/progress + the counters are restored by id).
    private func load() {
        guard let data = UserDefaults.standard.data(forKey: Self.saveKey),
              let snap = try? JSONDecoder().decode(Snapshot.self, from: data) else { return }
        xp = snap.xp; hearts = snap.hearts
        flames = snap.flames; lessonsCompleted = snap.lessonsCompleted
        for i in skills.indices {
            if let s = snap.skills[skills[i].id] {
                if let st = Skill.Status(rawValue: s.status) { skills[i].status = st }
                skills[i].progress = s.progress
            }
        }
    }

    func save() {
        var skillSnaps: [Int: SkillSnap] = [:]
        for s in skills { skillSnaps[s.id] = SkillSnap(status: s.status.rawValue, progress: s.progress) }
        let snap = Snapshot(xp: xp, hearts: hearts, flames: flames,
                            lessonsCompleted: lessonsCompleted, skills: skillSnaps)
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: Self.saveKey)
        }
    }

    #if DEBUG
    /// Drives the real save()->load() path and asserts progress survives a cold
    /// round-trip. Run via the RT_SELFTEST launch env var.
    static func roundTripSelfTest() -> String {
        UserDefaults.standard.removeObject(forKey: Self.saveKey)
        let a = GameState()
        a.xp = 99; a.flames = 12; a.lessonsCompleted = 3
        if !a.skills.isEmpty { a.skills[0].status = .done; a.skills[0].progress = 1.0 }
        a.save()
        let b = GameState()
        var f: [String] = []
        if b.xp != 99 { f.append("xp") }
        if b.flames != 12 { f.append("flames") }
        if b.lessonsCompleted != 3 { f.append("lessons") }
        if b.skills.first?.status != .done { f.append("skillStatus") }
        if b.skills.first?.progress != 1.0 { f.append("skillProgress") }
        UserDefaults.standard.removeObject(forKey: Self.saveKey)
        return f.isEmpty ? "PASS" : "FAIL: \(f.joined(separator: ","))"
    }
    #endif

    var currentSkill: Skill? { skills.first { $0.status == .current } ?? skills.last }

    var mastered: Int { skills.filter { $0.status == .done }.count }

    func completeLesson(skillId: Int, earnedXP: Int, wasPerfect: Bool) {
        xp += earnedXP
        lessonsCompleted += 1
        hearts = 5
        if wasPerfect { flames += 5 }
        guard let idx = skills.firstIndex(where: { $0.id == skillId }) else { return }
        skills[idx].progress = min(1.0, skills[idx].progress + 0.2)
        if skills[idx].progress >= 1.0 {
            skills[idx].status = .done
            if idx + 1 < skills.count, skills[idx + 1].status == .locked {
                skills[idx + 1].status = .current
            }
        }
        save()
    }

    func useHeart() {
        hearts = max(0, hearts - 1)
        save()
    }

    static func earnedXP(correctCount: Int, total: Int, maxCombo: Int) -> Int {
        let base = correctCount * 12 + maxCombo * 5
        let perfect = (correctCount == total) ? 15 : 0
        return base + perfect
    }
}
