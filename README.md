<div align="center">

<img src="docs/icon.png" width="112" height="112" alt="xtray icon" />

# xtray

**A lightweight, native macOS notch island utility written in pure Swift.**

Clipboard 2.0 · File Shelf · Quick Converter · Focus Timer & Calendar · Bunny AI Assistant

![macOS 14+](https://img.shields.io/badge/macOS-14%2B-0A0A0C?style=flat-square&logo=apple&logoColor=white)
![Swift 6](https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white)
![UI](https://img.shields.io/badge/UI-SwiftUI%20%2B%20AppKit-4F8EF7?style=flat-square)
![Tests](https://img.shields.io/badge/Tests-30%2F30%20passing-34C759?style=flat-square)
![i18n](https://img.shields.io/badge/Localization-RU%20%7C%20EN-8E8E93?style=flat-square)

<br />

<a href="#-features">Features</a> •
<a href="#-screenshots">Screenshots</a> •
<a href="#-quick-start">Quick Start</a> •
<a href="#-gestures--shortcuts">Shortcuts</a> •
<a href="#-architecture">Architecture</a> •
<a href="#-bunny-ai">Bunny AI</a>

</div>

---

## ✨ Features

`xtray` turns the area under your MacBook notch into a smooth, spring-animated floating capsule that stays completely invisible when collapsed and expands on hover or click.

| Tab | What it does |
| :--- | :--- |
| **Clipboard 2.0** | Live clipboard history with instant search, **pinned snippets** (persisted across restarts), **image thumbnails** (PNG/TIFF), **HEX/RGB/RGBA color swatches**, and automatic skipping of concealed/password types. |
| **File Shelf** | Drag files or folders directly into the notch to keep quick URL references. Native AppKit `NSDraggingSource` drag-out with **Copy-only mode** and **auto-remove after drop**. |
| **Quick Converter** | Instant conversion for **Currency** (live rates via `open.er-api.com` with offline fallback), **Length**, **Weight**, **Temperature**, **Data**, and **CSS** (`px/rem/em/pt`) — one-click copy. |
| **Focus & Calendar** | Pomodoro timer (`5 / 15 / 25 / 45 min`) with progress ring, live badge under the notch (or in the menu bar on non-notched displays), and read-only upcoming **EventKit** events. |
| **Bunny AI** | Built-in mini chat compatible with any OpenAI-style `/chat/completions` API (including local **LM Studio**). Features **thinking-mode toggle**, **Keychain** API key storage, and safe **zsh terminal execution** via collapsible command cards. |

### 🎨 Customization & Liquid Glass Settings
- **Dark Liquid Glass** Settings window with `NSVisualEffectView(.hudWindow)` backdrop.
- Full **theme & RGBA color customization** (Soft Black, Graphite, Pure Black, Light, Custom).
- Configurable **notch contour outline** (independent collapsed/expanded styles, solid/dashed, gradient, top fade, offset).
- **Spring animation presets** (Smooth, Snappy, Bouncy, Custom) with live speed & damping sliders.
- **Swipe sensitivity** tuning for continuous trackpad scrubbing across tabs.
- **Live RU / EN localization** (including island, settings, converter, calendar dates, and menu bar dropdown).
- **Automatic persistence** via `UserDefaults` + Keychain, plus **JSON import/export** for Bunny configuration.

---

## 📸 Screenshots

> Drop your captured screenshots into `docs/screenshots/` to display them automatically below.

| Island — Clipboard & Files | Island — Converter & Focus |
| :---: | :---: |
| <img src="docs/screenshots/island-clipboard.png" alt="Clipboard tab" width="420" /><br /><sub><i>docs/screenshots/island-clipboard.png</i></sub> | <img src="docs/screenshots/island-converter.png" alt="Converter tab" width="420" /><br /><sub><i>docs/screenshots/island-converter.png</i></sub> |

| Island — Bunny AI | Settings — Liquid Glass UI |
| :---: | :---: |
| <img src="docs/screenshots/island-bunny.png" alt="Bunny AI tab" width="420" /><br /><sub><i>docs/screenshots/island-bunny.png</i></sub> | <img src="docs/screenshots/settings.png" alt="Settings window" width="420" /><br /><sub><i>docs/screenshots/settings.png</i></sub> |

---

## 🚀 Quick Start

### Requirements
- **macOS 14.0+** (Sonoma or newer)
- **Xcode** / Swift 6.0 toolchain

### Run from SwiftPM
```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build -c release
```

### Build & launch `xtray.app` bundle
Packaging as a proper `.app` bundle ensures native macOS pop-up menus, Dock icon rendering, and `EventKit` permissions work cleanly:

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build -c debug
BIN_DIR=$(DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build -c debug --show-bin-path)
APP_DIR="./build/xtray.app"

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp "$BIN_DIR/xtray" "$APP_DIR/Contents/MacOS/xtray"
chmod +x "$APP_DIR/Contents/MacOS/xtray"

cat > "$APP_DIR/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key><string>xtray</string>
    <key>CFBundleIdentifier</key><string>com.local.xtray</string>
    <key>CFBundleName</key><string>xtray</string>
    <key>CFBundleDisplayName</key><string>xtray</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>LSUIElement</key><true/>
    <key>NSPrincipalClass</key><string>NSApplication</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSCalendarsFullAccessUsageDescription</key>
    <string>xtray reads upcoming calendar events to show them in the Focus tab.</string>
</dict>
</plist>
EOF

codesign --force --deep --sign - "$APP_DIR"
open "$APP_DIR"
```

---

## ⌨️ Gestures & Shortcuts

| Action | Input |
| :--- | :--- |
| Open / close island | Hover or click the notch area |
| Switch tabs continuously | Two-finger horizontal swipe (scrub across all 5 tabs) |
| Jump to specific tab | `⌘1` Clipboard · `⌘2` Files · `⌘3` Converter · `⌘4` Focus · `⌘5` Bunny |
| Open Settings | Gear icon inside the island or menu bar icon → `⌘,` |
| Clear active tab | Trash icon inside the island (keeps pinned snippets) |
| Quit | Menu bar icon → `⌘Q` |

---

## 🐰 Bunny AI

Bunny connects to any **OpenAI-compatible `/chat/completions`** endpoint.

- **Local LM Studio example:**
  - Base URL: `http://localhost:1234/v1`
  - Model: `google/gemma-4-e4b` (or any loaded model)
  - API Key: optional for `localhost`
- **Thinking mode toggle:** disable reasoning output for faster direct answers (`chat_template_kwargs.enable_thinking = false` + `<think>…</think>` stripping).
- **Safe terminal access:** when enabled, Bunny proposes compact zsh commands inside collapsible `Command · zsh` cards with **Run** / **Decline** confirmation buttons (auto-run is off by default).

---

## 🧱 Architecture

Clean OOP/SOLID separation with zero external dependencies:

```text
Sources/xtray/
├── App/
│   ├── main.swift
│   └── AppDelegate.swift              # Composition root
├── Domain/
│   ├── Models/                        # Value types, presets, languages, tab enums
│   └── Protocols/                     # Service & geometry abstractions
├── Services/
│   ├── AI/                            # BunnyChatService, KeychainHelper, TerminalCommandRunner
│   ├── Clipboard/                     # ClipboardMonitor
│   ├── Converter/                     # QuickConverterService
│   ├── Focus/                         # FocusTimerService, CalendarEventsService
│   ├── Localization/                  # L10n, Locales/{LocaleRU,LocaleEN}.swift
│   ├── Navigation/                    # CarouselSwipeController, DragIntentGuard
│   ├── Screen/                        # NotchGeometryCalculator
│   └── Settings/                      # AppSettings, UserDefaultsSettingsStore
└── Presentation/
    ├── Common/                        # AppIconGenerator, NativePopupPicker, FirstMouseHostingView, NotchShape, UITheme
    ├── Island/                        # IslandPanel, IslandView, NotchPanelController, DropTargetContainerView, Components/
    ├── Settings/                      # SettingsWindowController, SettingsView, Components/GlassComponents.swift
    └── StatusBar/                     # StatusBarController

Tests/xtrayTests/
├── BunnyAndStatusBarTests.swift
├── CarouselSwipeControllerTests.swift
├── ClickTargetAndFocusTests.swift
├── ClipboardAndServicesTests.swift
├── DragIntentGuardTests.swift
└── LocalizationTests.swift
```

---

## 🧪 Tests

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test
```

Covers swipe physics & halfway reversal, click-target reliability, drag-intent guard, clipboard search/color detection, converter math, focus timer, Bunny config/command extraction/cancellation, status bar behavior, and RU/EN localization completeness (**30/30 passing**).

---

## 🔒 Privacy & Security

- API keys are stored in **macOS Keychain** (`KeychainHelper`), never inside exported JSON configs (`includeAPIKey: false`).
- Password / concealed clipboard entries are ignored by default.
- Calendar access is strictly **read-only**.
- Terminal commands require explicit **Run** approval unless auto-run is enabled by the user.

---

<div align="center">
  <sub>Built with pure Swift, SwiftUI, and AppKit for macOS.</sub>
</div>
