# DailyGames

A minimal macOS menu bar app for tracking your daily word and geography games.

Lives in the menu bar. One click opens a popover showing all your games for the day. Checkboxes reset automatically at midnight.

![Screenshot placeholder](docs/screenshot.png)

---

## Games included

| Game | URL |
|------|-----|
| Wordle | nytimes.com/games/wordle |
| Connections | nytimes.com/games/connections |
| Connections Companion | nytimes.com/games/connections/companion |
| Zip | nytimes.com/games/zip |
| Globle | globle-game.com |
| Octordle | octordle.com |

To add or change games, edit the `games` array in `GameStore.swift`.

---

## Requirements

- macOS 13 Ventura or later
- Xcode 15 or later
- An Apple Developer account (free tier works for local builds; paid account required for notarization)

---

## Setup

1. Clone the repo:
   ```bash
   git clone https://github.com/yourusername/DailyGames.git
   cd DailyGames
   ```

2. Open the project in Xcode:
   ```bash
   open DailyGames.xcodeproj
   ```

3. In Xcode, go to **DailyGames target > Signing & Capabilities** and set your development team.

4. Update `PRODUCT_BUNDLE_IDENTIFIER` in Build Settings to something unique (e.g. `com.yourname.DailyGames`).

5. Press `Cmd+R` to build and run.

The app will appear in your menu bar with a gamecontroller icon.

---

## How to install (distribute to others)

### Option 1: Direct build (no notarization, personal use only)

Build the app in Xcode (**Product > Archive**), then export it. The recipient may need to right-click > Open on first launch to bypass Gatekeeper, since the app is not notarized.

### Option 2: Notarized build (recommended for sharing)

Notarization allows the app to run on any Mac without Gatekeeper warnings.

**Prerequisites:** Apple Developer Program membership ($99/year).

**Steps:**

1. In Xcode, select **Product > Archive**.

2. In the Organizer, click **Distribute App**, choose **Direct Distribution**, and follow the prompts. Xcode will sign and submit the app to Apple's notarization service automatically.

3. Once notarization is approved (usually under 5 minutes), click **Export** to get the signed `.app`.

### Option 3: Package as a .dmg

After exporting the notarized `.app`:

```bash
# Create a .dmg with the app and an Applications shortcut
hdiutil create -volname "DailyGames" \
  -srcfolder /path/to/DailyGames.app \
  -ov -format UDZO \
  DailyGames.dmg
```

For a more polished drag-install DMG (with background image and layout), use [create-dmg](https://github.com/create-dmg/create-dmg):

```bash
brew install create-dmg

create-dmg \
  --volname "DailyGames" \
  --window-size 600 400 \
  --icon-size 100 \
  --app-drop-link 400 200 \
  --icon "DailyGames.app" 200 200 \
  "DailyGames.dmg" \
  "/path/to/exported/DailyGames.app"
```

Staple the notarization ticket to the DMG so it passes Gatekeeper offline:

```bash
xcrun stapler staple DailyGames.dmg
```

---

## Project structure

```
DailyGames/
├── DailyGames/
│   ├── DailyGamesApp.swift       # App entry point, MenuBarExtra scene
│   ├── ContentView.swift         # Popover UI
│   ├── GameStore.swift           # State, UserDefaults persistence, midnight reset
│   ├── Game.swift                # Model struct
│   ├── DailyGames.entitlements   # Sandbox entitlements for notarization
│   └── Assets.xcassets/
└── DailyGames.xcodeproj/
```

---

## License

MIT
