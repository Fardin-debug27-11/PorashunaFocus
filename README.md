# Porashuna Focus (iOS SwiftUI Pomodoro App)

Porashuna (পড়াশুনা) er jonno banano ekta clean, native iOS **Pomodoro Timer** app (iOS 16+, SwiftUI).

## Features
- **Keep Screen Awake (Never Sleep):** `ScreenAwakeManager` (`UIApplication.shared.isIdleTimerDisabled = true`) diye app open thaka ba timer chola kalin iPhone screen off hobe na.
- **Calls Only, Others Silent (Focus Guard):** Built-in `AppIntents` (`SetFocusFilterIntent`) + step-by-step **iOS Focus Mode & Shortcuts Automation** guide jate app open korlei sob notification silent hoye jay, sudhu **phone call** asbe.
- **5 Animated Pomodoro Graphics:**
  1. **Classic Tomato** (breathing red tomato + radial progress)
  2. **Growing Plant** (stem → leaves → blooming flower as session progresses)
  3. **Sand Hourglass** (flowing sand from top bulb to bottom bulb)
  4. **Study Candle** (melting wax body + glowing flickering flame)
  5. **Study Orbit Ring** (minimal ring with tick marks + orbiting dot)
- **Live Study Time Tracker:** Real-time **Studied Today** (seconds porjonto live count) + **All-Time Study Time**.
- **Session Counter, Subject Stats & History:** Today's completed sessions, Daily Goal bar, cycle dots (`● ● ○ ○`), Study Streak, 7-day SwiftUI `Charts` bar chart, **By Subject** breakdown, ebong completed session history (`UserDefaults` persisted).
- **App Icon Included:** Built-in 1024×1024 `AppIcon.png` in `Resources/Assets.xcassets`.
- **Presets & Audio Alerts:** 25/5, 50/10, 15/3, 90/20 presets, custom durations, subject tag, completion chime (`AVAudioSession`), haptics, ar local notifications.

## Project Structure
```
PomodoroStudyApp/
├── project.yml                         # XcodeGen spec (generates .xcodeproj on Mac)
├── Resources/
│   └── Info.plist                      # Display name & URL scheme (porashunafocus://)
└── Sources/
    ├── PomodoroStudyApp.swift          # App entry, scenePhase wake lock, URL handler
    ├── Models/
    │   └── PomodoroModels.swift        # Modes, graphic styles, presets, persistence models
    ├── Managers/
    │   ├── ScreenAwakeManager.swift    # Screen never-sleep manager
    │   └── StudyTimerViewModel.swift   # Wall-clock accurate timer, stats & persistence
    ├── Intents/
    │   └── StudyFocusFilter.swift      # iOS 16+ Focus Filter integration
    └── Views/
        ├── ContentView.swift           # Main timer dashboard & tab bar
        ├── PomodoroGraphicsView.swift  # 4 custom animated SwiftUI graphics
        ├── StatsAndHistoryView.swift   # Progress, 7-day chart & session log
        ├── FocusSetupGuideView.swift   # Calls-Only Focus + Shortcuts guide
        └── SettingsView.swift          # Presets, durations, wake lock & theme
```

## How to Build on iPhone (via Mac + Xcode)
1. Ei `PomodoroStudyApp` folder ta ekta Mac-e copy korun.
2. **Option A (XcodeGen — recommended):**
   ```bash
   brew install xcodegen
   cd PomodoroStudyApp
   xcodegen generate
   open PorashunaFocus.xcodeproj
   ```
3. **Option B (Manual Xcode):** Xcode-e new **iOS → App (SwiftUI)** project create korun (name: `PorashunaFocus`, iOS 16.0+), tarpor `Sources/` er sob `.swift` file ar `Resources/Info.plist` add korun.
4. Signing & Capabilities-e apnar Apple ID select korun, iPhone connect kore **Run (`⌘R`)** korun!

## Calls-Only Notification Setup (1 Minute)
> Note: Apple security policy karone kono third-party app directly code diye onno app-er notification silent korte pare na. Ei official iOS setup ta korle app open korar sathe sathei automatically sob silent hobe, sudhu call asbe:

1. **Settings → Focus → `+` → Custom** → nam din **"Study"**.
2. **People → Allow Calls From → `Everyone`** (ar **Allow Repeated Calls** ON korun).
3. **Apps** section empty rakhun (sobkichur notification silent thakbe).
4. Niche **Focus Filters → Add Filter → Porashuna Focus** select korun.
5. **Shortcuts app → Automation → `+` → App**:
   - Select **Porashuna Focus** → **Is Opened** + **Run Immediately** → Action: **Set Focus "Study" → Turn On**.
   - Arekta banan: **Is Closed** + **Run Immediately** → Action: **Set Focus "Study" → Turn Off**.
