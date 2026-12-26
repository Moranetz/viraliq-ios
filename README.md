# ViralIQ

An iPhone game for practising the first line of a post. There are seven skills and 56 questions, eight per skill.

<p align="center">
  <img src="fastlane/screenshots/en-US/1-home-fresh.png" width="22%" alt="The home screen with the list of skills">
  <img src="fastlane/screenshots/en-US/3-lesson-assemble.png" width="22%" alt="A question where you arrange fragments into a hook">
  <img src="fastlane/screenshots/en-US/5-reference.png" width="22%" alt="The page explaining each skill">
  <img src="fastlane/screenshots/en-US/6-profile.png" width="22%" alt="The profile screen with your totals">
</p>

The answers and scores are my judgment. Nobody ran these hooks against each other. Some of the examples make claims about money, sleep and marriage to show how a hook is built, so use your own true ones.

| Skill | What you do |
|---|---|
| Hook Assembly | Put fragments in order |
| Swipe Instinct | Decide in two seconds whether a hook would spread |
| Script Surgery | Tap the word that weakens the line |
| Rank & Stack | Order four hooks from best to worst |
| A/B Instinct | Pick the stronger of two versions |
| Roast Lab | Rate a hook, then see my score |
| Fix It | Find the weak phrase and choose a better one |

You start each lesson with five hearts and lose one for each wrong answer. Finishing five lessons in a skill unlocks the next one.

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
