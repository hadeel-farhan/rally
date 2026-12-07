# Rally — Build Plan (iPhone + Apple Watch)

Source of truth: the Figma file "Rally — Wireframes", page **Prototype v3** (scoring logic, flows, styling).
Brief: native **Swift + SwiftUI**, **watchOS companion**, **WatchConnectivity**, **SwiftData**, offline-first, optional CloudKit.

---

## 1. Tooling & how you'll work

| What | Choice |
|---|---|
| Editor | VS Code + the **Swift** extension (swiftlang) for editing; **SweetPad** extension to build/run on the iOS & watchOS simulators from VS Code |
| Build system | Xcode 16+ (must be installed — VS Code uses it under the hood) |
| Project file | **XcodeGen** (`project.yml` → generates `Rally.xcodeproj`). Readable, VS Code-friendly, no hand-edited pbxproj. One-time: `brew install xcodegen` |
| Min OS | iOS 17, watchOS 10 (needed for SwiftData + `@Observable`) |
| Tests | XCTest for the scoring engine (brief: “scoring logic must be deterministic and tested against sport rule examples”) |

## 2. Folder structure

```
rally/
├─ project.yml                 # XcodeGen spec: iOS app, watch app, RallyKit framework, tests
├─ README.md                   # setup + run instructions
├─ Packages/RallyKit/          # pure-Swift shared logic (iOS + watchOS), unit-tested
│  ├─ Sources/RallyKit/
│  │  ├─ Sport.swift           # 6 sports, metadata, default names, accent colours
│  │  ├─ Ruleset.swift         # per-match locked rules (golden point / advantage, target, win-by-2, cap…)
│  │  ├─ MatchState.swift      # scores, games, points, serve, history
│  │  ├─ ScoringEngine.swift   # protocol + RacketEngine (padel/tennis), RallyEngine (badminton), CountEngine (basketball/football/other)
│  │  ├─ ServeTracker.swift    # serve swaps per game (padel/tennis); rally winner serves (badminton)
│  │  ├─ UndoStack.swift       # full multi-step undo (prototype only had one step)
│  │  ├─ TeamColor.swift       # 6-colour palette, “sides can’t share a colour” rule
│  │  └─ SyncMessage.swift     # Codable messages for WatchConnectivity
│  └─ Tests/RallyKitTests/     # rule examples per sport (deuce/AD, golden point, 6–4 set, 21/win-by-2/cap 30, target + negatives, undo, serve)
├─ Rally/                      # iOS app
│  ├─ App/ (RallyApp.swift, AppRouter.swift)
│  ├─ DesignSystem/ (Theme, gradients & glows, GlassCard, PillButton, Toggle, Fonts)
│  ├─ Auth/ (Welcome, SignUp, SignIn, ProfileSetup, AuthStore)
│  ├─ Home/ (HomeView, WeekChart)
│  ├─ Match/ (SelectSport, SetupView, LiveRacketView, LiveCountView, LiveFootballView, EndMatchDialog, FullTimeView)
│  ├─ History/ (HistoryView, MatchDetailView)
│  ├─ Settings/ (SettingsView)
│  ├─ Persistence/ (SavedMatch @Model, MatchStore)
│  ├─ Connectivity/ (PhoneSession: WCSession delegate)
│  └─ Resources/ (Assets, fonts: Outfit + Plus Jakarta Sans — OFL licensed)
└─ RallyWatch/                 # watchOS app
   ├─ StartView, LiveRacketView, LiveCountView, PointConfirmationView (auto-return 1.6 s),
   │  EndConfirmView, MatchOverView
   └─ Connectivity/WatchSession.swift
```

## 3. Feature checklist (mirrors Prototype v3)

**Scoring engine (RallyKit)**
- Padel: 0/15/30/40, golden point at 40–40, games, set to 6 (win by 2) — *tiebreak at 6–6 added in code (prototype skipped it)*
- Tennis: advantage/deuce, games, sets (best of 1 or 3), tiebreak
- Badminton: rally scoring to 21, win by 2, cap 30, best of 1 or 3
- Basketball: +1/+2/+3, quarters, manual end
- Football: goals, halves, manual end, draws allowed
- Other: custom name, configurable point buttons (−1, +1, +2, +3, +5), target, win-by-2, negatives allowed
- Serve tracking (padel/tennis: swap per game; badminton: rally winner serves) + “Serving” indicator
- Multi-step undo (restores score, games and serve)
- Ruleset locked into each match

**iPhone**
- Welcome → Create account / Sign in → Profile setup → Home
- Home (greeting, “Start a match” hero, weekly bar chart, quick-start chips), tab bar Play / History / Settings
- Select sport → sport Setup (sides & colours with unique-colour rule, who serves first, sport options) → Live
- Live screens per sport type, last-action message bar, Undo, End → “Are you sure you want to end the match?”
- Full time (winner, score, Save match / Discard) → History (sport filter) → Match detail
- Settings (profile, default sport, ask-before-end, haptics, auto-save, Watch status, sign out)
- Haptic on every point

**Apple Watch**
- Start list → Live (racket / count) with Serving tag and small End button
- Point confirmation (“1 point for Omar & Lina”, auto-return 1.6 s, Undo / End match)
- End confirmation → Match over (Save match / Discard)
- Two-way sync with the phone (live score + saved matches)

## 4. Decisions (confirmed)
1. **Accounts → Firebase** (chosen). Firebase Auth with **email/password, Sign in with Apple and Google**. Firestore stores the user profile and syncs saved matches (SwiftData stays the local, offline-first store; Firestore is the cloud copy). The Watch never talks to Firebase; it syncs through the phone.
   - You'll need: a Firebase project, an iOS app registered with bundle id `com.hadeelfarhan.rally`, the `GoogleService-Info.plist` dropped into `Rally/` (git-ignored), and the Email, Apple and Google providers enabled. Sign in with Apple also needs a paid Apple Developer account.
   - The app runs without the plist: auth screens show a "Firebase not configured" notice and let you continue as a guest.
2. **Project → XcodeGen** (chosen).
3. **Pace → stop after each milestone** (chosen) so you can build it on your Mac.
4. **Fonts**: Outfit and Plus Jakarta Sans (OFL) are bundled in `Rally/Resources/Fonts`, with a system-font fallback.
5. **CloudKit**: not needed, since Firestore covers sync.

## 5. Milestones
| # | Milestone | Done when |
|---|---|---|
| M1 ✅ | Scaffold: `project.yml`, app + watch + RallyKit targets, design tokens, README | `xcodegen` + build succeeds on your Mac |
| M2 ✅ | RallyKit scoring engine + serve + undo + **unit tests** for all 6 sports | `swift test` green (run on your Mac) |
| M3 ✏️ | iPhone core loop: Select sport → Setup → Live → End dialog → Full time → History (SwiftData) | Can play & save every sport in Simulator |
| M4 | Firebase Auth (email, Apple, Google) + Firestore profile/match sync, Home, Settings | Sign up / sign in works; saved matches appear in Firestore |
| M5 | Watch app + WatchConnectivity sync | Score on watch, appears on phone |
| M6 | Polish: haptics, accessibility (Dynamic Type, VoiceOver labels, 44pt+ targets), app icon, QA checklist | Ready for 5–8 tester validation (brief §Validation) |

## 6. What I can / can’t do from here
- I write all code, the XcodeGen spec, tests and README directly into this folder, committing per milestone.
- My shell here is Linux, so **I can’t run Xcode/simulators**. You run `xcodegen && open Rally.xcodeproj` (or SweetPad in VS Code) and send me any build errors; I fix them.

## 7. Gaps & edge cases (user walkthrough, 7 Dec)
Handled now: app closed/crashed mid-match → resume prompt · screen stays awake while scoring · one confirmed undo + Edit score · Discard asks first · empty-match note on Full time.

Open (to decide):
| # | Gap | Proposal |
|---|---|---|
| 1 | Accidental double tap scores 2 (only 1 undo) | Ignore a second tap on the same side within ~0.4 s |
| 2 | Phone in pocket scores by accident | "Lock" toggle on the live screen, hold to unlock |
| 3 | Change-of-ends reminders (tennis odd games, badminton at 11) | Banner + haptic |
| 4 | Missing formats: super tiebreak to 10 instead of a 3rd set, short sets to 4, pro set to 8, basketball overtime, football extra time/penalties | Add to setup options |
| 5 | Running clocks (basketball, football) | Start/pause match clock |
| 6 | Doubles: which partner serves | Track serve rotation per player |
| 7 | Custom games with 3+ players/teams, rounds | Later version |
| 8 | Re-typing the same friends' names every time | Remember recent names & colours per sport |
| 9 | Rematch straight from Full time | "Save & rematch" button |
| 10 | Share a result (WhatsApp/Instagram) | Share card image + text |
| 11 | Fix a saved match (typo, wrong score) | Edit in Match detail |
| 12 | Court orientation (who's on my left) | Swap sides / side-by-side layout |
| 13 | Outdoor glare, very large text sizes, VoiceOver score announcements | High-contrast mode, layout tests at XXL, accessibility announcements |
| 14 | Matches saved before signing up | Merge into the account on sign-up (M4) |
| 15 | App Store: in-app account deletion + privacy policy required | Include in M4 Settings |
| 16 | Phone and Watch scoring at the same time | Single source of truth on phone, last-write-wins with action IDs (M5) |
| 17 | Both teams / spectators following the score | Out of MVP scope (brief open decision) |
