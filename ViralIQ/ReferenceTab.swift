import SwiftUI

/// Every question with its answer, one skill at a time, once you've done a lesson in it.
struct ReferenceTab: View {
    @EnvironmentObject var game: GameState
    @State private var open: Int? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text("Answers")
                    .font(VTheme.slab(38, .largeTitle))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                ForEach(game.skills) { skill in
                    let ready = skill.lessonsDone > 0
                    Group {
                        VStack(alignment: .leading, spacing: 14) {
                            Button {
                                withAnimation(.easeOut(duration: 0.2)) { open = open == skill.id ? nil : skill.id }
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: ready ? skill.sfSymbol : "lock.fill")
                                        .font(.title3.weight(.bold)).foregroundStyle(ready ? VTheme.red : VTheme.ink).frame(width: 34)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(skill.name).font(VTheme.slab(18, .headline))
                                        if !ready { Text("Opens after your first lesson in it").font(.subheadline) }
                                    }
                                    .multilineTextAlignment(.leading)
                                    Spacer(minLength: 0)
                                    if ready { Image(systemName: open == skill.id ? "chevron.up" : "chevron.down").font(.headline) }
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(PressStyle())
                            .disabled(!ready)
                            if open == skill.id {
                                ForEach(skill.questions) { q in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(q.title).font(.subheadline.weight(.semibold))
                                        Text(q.rightAnswer).font(.headline).foregroundStyle(VTheme.green)
                                        Text(q.explanation).font(.subheadline)
                                    }
                                    .fixedSize(horizontal: false, vertical: true)
                                    .accessibilityElement(children: .combine)
                                }
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(VTheme.ink)
                        .background(RoundedRectangle(cornerRadius: 20).fill(ready ? VTheme.label : Color(hex: "D9CCF2")))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 28)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(FieldBackground())
        #if DEBUG
        .onAppear { if ProcessInfo.processInfo.arguments.contains("-openAnswers") { open = 1 } }
        #endif
    }
}
