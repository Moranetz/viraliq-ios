# ViralIQ

<img src="docs/doctors-hate-it.jpg" width="440" alt="An orange pill bottle. The label says DOCTORS HATE IT, and underneath, in brackets, it's water.">

One round of this iPhone game shows you an opening line and asks you to tap the word that weakens it. The answers include "probably", "might", "sort of", "basically" and "I think". Take them out and the line hits harder. It also claims more than the writer knew.

Every hook is printed on a pill bottle, loud on the label with the truth in small print. Your score comes the same way: IT CHANGED MY LIFE (4 of 8 right).

ViralIQ is for people who write posts and videos and want faster judgment about first lines. You put hooks in order, choose between two versions, or decide whether one would spread. There are 56 questions across seven skills.

The game rewards some lines nobody should believe. "Your doctor won't tell you this about water" counts as a winner, and "I analyzed 500 viral TikToks" gets 9 out of 10, though nobody analyzed anything. They're there to show how a hook is built. The scores are my own judgment, so what you're really training is agreement with me.

<p align="center">
  <img src="fastlane/screenshots/en-US/1-home-fresh.png" width="22%" alt="The home screen, a pill bottle for each skill">
  <img src="fastlane/screenshots/en-US/3-lesson-assemble.png" width="22%" alt="A question where you arrange fragments into a hook">
  <img src="fastlane/screenshots/en-US/5-reference.png" width="22%" alt="The Answers page, each question with its answer">
  <img src="fastlane/screenshots/en-US/6-profile.png" width="22%" alt="The score screen, printed on a bottle">
</p>

Nobody ran these hooks against each other. Some of the examples make claims about money, sleep and marriage to show how a hook is built, so use your own true ones.

| Skill | What you do |
|---|---|
| Hook Assembly | Put fragments in order |
| Swipe Instinct | Decide whether a hook would spread |
| Script Surgery | Tap the word that weakens the line |
| Rank & Stack | Order four hooks from best to worst |
| A/B Instinct | Pick the stronger of two versions |
| Roast Lab | Rate a hook, then see my score |
| Fix It | Find the weak phrase and choose a better one |

You start each lesson with five hearts and lose one for each wrong answer. Finishing five lessons in a skill unlocks the next one. The first lesson asks the eight questions in order, and later ones mix them up.

Everything stays on the phone. There's no account, no ads and no analytics. The app isn't on the App Store.

## Run it

```bash
xcodegen generate
open ViralIQ.xcodeproj
```

It needs iOS 17 or later. The questions are in `ViralIQ/QuestionsData.swift` and the scoring is in `ViralIQ/Models.swift`.

## Related

[MindCraft](https://github.com/Moranetz/mindcraft-ios) is about spotting persuasion in copy. [Reality Distortion](https://github.com/Moranetz/reality-distortion-ios) is about framing a reply to someone who pushes back.

## License

MIT.
