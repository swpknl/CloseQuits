# CloseQuits

Make the red close button actually quit. CloseQuits is a tiny macOS menu bar app that quits an app when you close its last window. It's a free RedQuits alternative that runs natively on Apple Silicon.

**Website:** https://swpknl.github.io/CloseQuits/

[![CI](https://github.com/swpknl/CloseQuits/actions/workflows/ci.yml/badge.svg)](https://github.com/swpknl/CloseQuits/actions/workflows/ci.yml)

- Native on Apple Silicon and Intel
- Quits politely, so apps can still ask you to save changes
- Per-app exclusions
- Starts at login (you can turn this off)
- No network access, no analytics, no dependencies

Requires macOS 13 or later.

## Install

### Homebrew

```sh
brew tap swpknl/tap
brew trust --cask swpknl/tap/closequits
brew install --cask closequits
```

Then open CloseQuits and allow it in **System Settings → Privacy & Security → Accessibility**.

### Manual download

1. Download the zip from the [latest release](https://github.com/swpknl/CloseQuits/releases/latest).
2. Unzip it and move **CloseQuits.app** to **Applications**.
3. Open it, then allow it in **System Settings → Privacy & Security → Accessibility**.

### If macOS blocks the app

Releases that aren't notarized by Apple are blocked on first launch. Try to open the app once, then go to **System Settings → Privacy & Security** and click **Open Anyway**. Or build it from source.

## Use

Click the ⓧ icon in the menu bar:

| Menu item | What it does |
|---|---|
| Enabled | Turns CloseQuits on or off |
| Never Quit *App* | Keeps the app you're using running with no windows |
| Excluded Apps | Lists exclusions; click one to remove it |
| Start at Login | Launches CloseQuits when you log in. On by default |

Finder is never quit. Only the red button triggers CloseQuits; ⌘W and ⌘M don't.

## Known limitations

- Windows on other desktops (Spaces) may not be reported by macOS, so an app can quit while it still has a window elsewhere. Exclude apps where this matters.
- Some apps, such as WhatsApp, don't expose their windows to Accessibility. For these, CloseQuits looks for a click in the window's top-left corner and quits only if the window then disappears. A minimized window in such an app isn't counted.

## Privacy

CloseQuits needs Accessibility access to tell whether you clicked a close button and how many windows an app has left. It watches left mouse clicks only, never keystrokes, and sends nothing anywhere.

## Build from source

Requires Xcode 15 or later.

```sh
swift test
./scripts/build-app.sh
open dist/CloseQuits.app
```

## Uninstall

Turn off **Start at Login**, quit CloseQuits, delete the app, and remove it from the Accessibility list.

## License

[MIT](LICENSE)
