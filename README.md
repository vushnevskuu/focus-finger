# FingerFocus

A minimalist macOS focus app that locks you into a chosen display and discourages window/app switching. When you stray, a disapproving finger wags at you, plays an annoying sound, and brings you right back.

## What it does

1. **Setup** — Pick a display, set a focus duration, adjust volume, choose finger style
2. **Focus** — The app monitors which app is frontmost and which display it's on
3. **Violation** — If you switch away or move to another display, a floating overlay appears with an animated wagging finger, "Nope." text, a countdown, and an annoying sound
4. **Return** — After ~2 seconds, the app reactivates your focus target automatically
5. **Complete** — When the timer ends, you get a clean completion screen

## Required permissions

| Permission | Why |
|---|---|
| **Accessibility** | Monitor active windows and activate apps to return you to focus |
| **Screen Recording** | Detect which display a window belongs to via `CGWindowListCopyWindowInfo` |

The app shows a permission onboarding screen on first launch and won't let you start a session until both are granted.

## How enforcement works

1. `NSWorkspace.didActivateApplicationNotification` fires when any app comes to the foreground
2. `FocusEnforcer` checks if the newly active app matches the allowed target
3. `WindowInspector` uses `CGWindowListCopyWindowInfo` to determine which physical display the active window is on
4. If the app or display doesn't match, it's a **violation**:
   - A borderless `NSPanel` overlay appears on the violating screen
   - `NSSound` plays a short "Funk" system sound
   - After ~2s, `NSRunningApplication.activate()` brings the target app back
5. A 3-second cooldown prevents rapid-fire violations
6. A floating HUD on the focus display shows remaining time and violation count

## Building

Requires macOS 14+ and Swift 5.10+ (CommandLineTools or Xcode).

```bash
# Debug build
cd FingerFocus
swift build

# Run directly
.build/debug/FingerFocus

# Or build a .app bundle (release)
chmod +x build.sh
./build.sh
open FingerFocus.app
```

## Architecture

```
Sources/FingerFocus/
  App/           — SwiftUI @main + AppDelegate
  Models/        — FocusSession, DisplayTarget
  Services/      — ActiveAppMonitor, WindowInspector, FocusEnforcer,
                   TimerService, SoundPlayer, PermissionService
  UI/Setup/      — SetupView, DisplayPickerView, PermissionOnboarding
  UI/Session/    — SessionHUDView, CompletionView
  UI/Overlay/    — PunishmentOverlayController (NSPanel), PunishmentOverlayView
  UI/Components/ — PrimaryButton, SecondaryButton
  UI/Theme/      — AppTheme (colors, fonts, spacing)
```

## Limitations

- **macOS activation behavior**: `NSRunningApplication.activate()` is best-effort. Some apps (especially full-screen) may resist being deactivated. This is a macOS limitation, not a bug.
- **Window detection**: `CGWindowListCopyWindowInfo` requires Screen Recording permission. Without it, display-based violation detection won't work (app-based still will).
- **No full system lock**: The app observes, punishes, and returns — it does not aggressively trap the system. Users can always force-quit or end the session.
- **Single-app focus**: Currently locks to whatever app is frontmost when the session starts. If started from FingerFocus itself, it allows any app on the target display.
- **SPM build**: When built via `swift build` (not Xcode), the binary doesn't have a proper app bundle by default. Use `build.sh` to create one.
