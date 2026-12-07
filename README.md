# Rally

Fast sports scorekeeping for iPhone and Apple Watch: padel, tennis, badminton, basketball, football and custom games.
Design source: Figma "Rally — Wireframes", page **Prototype v3**. Build plan: [PLAN.md](PLAN.md).

## Requirements
- macOS with **Xcode 16+** (includes the iOS 17 / watchOS 10 simulators)
- **XcodeGen**: `brew install xcodegen`
- Optional, to work from VS Code: the **Swift** (swiftlang) and **SweetPad** extensions (VS Code will suggest them)

## First run
```bash
cd ~/Documents/rally
xcodegen generate          # creates Rally.xcodeproj from project.yml (re-run after adding files)
open Rally.xcodeproj
```
In Xcode: select the **Rally** target → *Signing & Capabilities* → pick your Team (a free Apple ID works for the simulator).
Then choose an iPhone simulator and press **Run** (⌘R). For the watch, pick the **RallyWatch** scheme and a paired Apple Watch simulator.

### From VS Code instead
1. Open the `rally` folder in VS Code and install the recommended extensions.
2. Run `xcodegen generate` in the terminal.
3. SweetPad sidebar → choose scheme **Rally** and a simulator → *Build & Run*.

## Tests
The scoring engine lives in a Swift package and can be tested on its own:
```bash
cd Packages/RallyKit && swift test
```

## Project layout
| Folder | What |
|---|---|
| `Packages/RallyKit` | Shared, UI-free logic: sports, rules, scoring engines, team colours (unit-tested) |
| `Shared/` | SwiftUI design system used by both apps (colours, fonts, glass cards, buttons) |
| `Rally/` | iPhone app |
| `RallyWatch/` | Apple Watch app |
| `project.yml` | XcodeGen spec (the `.xcodeproj` is generated and git-ignored) |

## Firebase (Milestone 4)
Accounts use Firebase Auth (email, Apple, Google) and Firestore. When we get there you'll add `Rally/GoogleService-Info.plist` (git-ignored).
Until then the app runs fully offline.

## Fonts
Outfit and Plus Jakarta Sans, both SIL Open Font License (see `Rally/Resources/Fonts/OFL-*.txt`).

## Scoring engine (RallyKit) at a glance
```swift
var match = Match(ruleset: .standard(for: .padel, firstServer: .a))
match.score(.a)                 // → .point(.a, amount: 1)
match.state.pointLabel(for: .a) // "15"
match.state.server              // .a  (swaps after each game)
match.undo()                    // multi-step undo, restores score, games and serve
match.endEarly().winner         // whoever is ahead, nil = draw
```
| Sport | Engine | Rules covered by tests |
|---|---|---|
| Padel | Racket | 0/15/30/40, golden point, 6 games win by 2, tiebreak at 6–6 (to 7, win by 2), sets |
| Tennis | Racket | advantage/deuce, sets, best of 3/5, tiebreak serve rotation |
| Badminton | Rally | every rally scores, 21 win by 2, cap at 30, best of 3, rally winner serves |
| Basketball | Count | +1/+2/+3, quarters, manual end |
| Football | Count | goals, halves, manual end, draws |
| Other | Count | custom buttons incl. −1, negative scores, target with optional win-by-2 |
