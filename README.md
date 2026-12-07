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
