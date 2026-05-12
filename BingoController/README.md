# 🎱 Bingo Controller — macOS App

A native macOS Bingo game controller built with **SwiftUI + AVKit**, designed for live events. Dark glassmorphic UI, looping background video, per-number video playback, and full persistence.

---

## 📁 File Structure

```
BingoController/
├── BingoControllerApp.swift      # @main App entry, WindowGroup, Scene setup
├── GameViewModel.swift           # All game state, persistence, audio/video logic
├── ContentView.swift             # Root layout: layers background, grid, overlays
├── HeaderView.swift              # Glassmorphic title bar with count badge + settings gear
├── BingoGridView.swift           # LazyVGrid (10 fixed columns) + BingoCellView
├── BottomControlsView.swift      # Undo / Rules / Reset buttons (glassmorphic bar)
├── BackgroundVideoView.swift     # NSViewRepresentable wrapping AVPlayerLayer (muted loop)
├── VideoOverlayView.swift        # Full-screen overlay AVPlayer; auto-dismisses at end
├── BingoOverlayView.swift        # Animated BINGO! graphic (triggered by "B" key)
└── SettingsView.swift            # Sheet: total numbers, folder/file pickers, shortcuts
```

---

## 🚀 Setting Up in Xcode

### 1. Create the Xcode Project
1. Open Xcode → **File → New → Project**
2. Choose **macOS → App**
3. **Product Name:** `BingoController`
4. **Interface:** SwiftUI
5. **Language:** Swift
6. **Bundle Identifier:** e.g. `com.yourname.BingoController`
7. Click **Next**, choose a location, and **Create**

### 2. Add the Source Files
1. Delete the auto-generated `ContentView.swift` (move to trash).
2. Drag all `.swift` files from this folder into the Xcode project navigator (check **"Copy items if needed"** and **"Add to target: BingoController"**).

### 3. Add the `bingo.mp3` Asset
1. Place your `bingo.mp3` file into the project folder.
2. Drag it into Xcode → **Add to target: BingoController**.
3. Ensure it appears in **Target → Build Phases → Copy Bundle Resources**.

### 4. Configure Entitlements / Capabilities
Since the app reads files from user-selected folders via `NSOpenPanel`, no special sandbox entitlements are required for file access — `NSOpenPanel` grants access automatically.

If you enable the **App Sandbox** capability, you must also add:
- `com.apple.security.files.user-selected.read-only` (or `read-write`)

To keep it simple during development, you can leave **App Sandbox = OFF**.

### 5. Set Minimum macOS Deployment Target
In **Target → General**, set **Minimum Deployments** to **macOS 13.0** or later (required for `.onKeyPress`, `onLongPressGesture`, and modern `Material` APIs).

### 6. Window Sizing (optional)
The `ContentView` sets `.frame(minWidth: 900, minHeight: 620)`. You can adjust these in `BingoControllerApp.swift`.

---

## ⚙️ Settings (In-App)

Open **Settings** (gear icon) to configure:

| Setting | Description |
|---|---|
| **Total Numbers** | How many numbered cells appear (default: 74) |
| **Number Videos Folder** | Folder containing `1.mov`, `2.mov`, … `74.mov` |
| **Background Video** | Any `.mov`/`.mp4` file; loops muted behind everything |
| **Rules Video** | Played when "Правила" button is pressed |

All settings are persisted via `@AppStorage` / `UserDefaults`.

---

## 🎮 Controls

| Action | Effect |
|---|---|
| **Single tap** on cell | Marks cell (red), plays corresponding video |
| **Double tap** on cell | Unmarks cell, removes from history |
| **Long press** on cell | Same as double tap — unmarks cell |
| **Отмена** (Undo) | Unmarks the last marked number |
| **Сброс** (Reset) | Clears all marks (requires confirmation) |
| **Правила** (Rules) | Plays the rules video overlay |
| **B key** | Toggles the animated BINGO! overlay + `bingo.mp3` |

---

## 🎨 Design Notes

- **Dark mode enforced** via `.preferredColorScheme(.dark)`
- **Glassmorphism**: header and bottom bar use `.ultraThinMaterial` with white gradient overlays
- **Grid**: always exactly 10 columns; cells are square (1:1 aspect ratio) using `GeometryReader`
- **Cell states**: normal (translucent white), hovered (brighter), marked (dark red gradient + X overlay)
- **Video overlay**: 16:9 centered card with rounded corners; tapping the dark surround dismisses it
- **BINGO overlay**: pulsing animated ring with gradient text; tap or press B to dismiss

---

## 📦 Dependencies

None — 100% native Apple frameworks:
- `SwiftUI`
- `AVKit` / `AVFoundation`
- `AppKit` (via `NSViewRepresentable`, `NSOpenPanel`)
