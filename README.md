<div align="center">

<img src="docs/icon.png" width="112" height="112" alt="xtray icon" />

# xtray

**Turn the dead space beneath your MacBook notch into a blazing-fast command center.**

Pure Swift. Zero dependencies. Invisible when closed — springs alive when you need it.

[![Release](https://img.shields.io/github/v/release/meoodev/xtray?style=flat-square&color=4F8EF7&label=Download)](https://github.com/meoodev/xtray/releases/latest)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-0A0A0C?style=flat-square&logo=apple&logoColor=white)
![Swift 6](https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white)
![UI](https://img.shields.io/badge/UI-SwiftUI%20%2B%20AppKit-4F8EF7?style=flat-square)
![Tests](https://img.shields.io/badge/Tests-30%2F30%20passing-34C759?style=flat-square)
![i18n](https://img.shields.io/badge/Localization-RU%20%7C%20EN-8E8E93?style=flat-square)

<br />

[**⬇ Download v1.0.0**](https://github.com/meoodev/xtray/releases/latest) •
[Preview](#-preview) •
[Features](#-features) •
[Bunny AI](#-bunny-ai) •
[Shortcuts](#-gestures--shortcuts) •
[Build from Source](#-build-from-source)

<br />

<img src="docs/screenshots/island-clipboard.png" alt="xtray island preview" width="680" />

</div>

---

## 📸 Preview

Every screenshot below is rendered directly from `xtray`'s real SwiftUI & AppKit views.

| **Quick Converter** | **Focus Timer & Calendar** |
| :---: | :---: |
| <img src="docs/screenshots/island-converter.png" alt="Quick Converter tab" width="440" /> | <img src="docs/screenshots/island-focus.png" alt="Focus tab" width="440" /> |
| Currency (live + offline), Length, Weight, Temp, Data & CSS | Pomodoro countdown with live notch badge & read-only EventKit |

| **Bunny AI Assistant** | **Liquid Glass Settings** |
| :---: | :---: |
| <img src="docs/screenshots/island-bunny.png" alt="Bunny AI tab" width="440" /> | <img src="docs/screenshots/settings.png" alt="Settings window" width="440" /> |
| Local LM Studio or any OpenAI-compatible API + safe zsh cards | Full RGBA themes, spring physics, contour styling & RU/EN i18n |

---

## ✨ Features

`xtray` floats seamlessly below the menu bar as a compact, spring-animated capsule — **5 focused tools, one fluid two-finger swipe away.**

| Tool | Highlights |
| :--- | :--- |
| 📋 **Clipboard 2.0** | Real-time history with instant search, **pinned snippets** persisted across restarts, **PNG/TIFF image previews**, **HEX/RGB/RGBA color swatches**, and automatic skipping of password/concealed items. |
| 📁 **File Shelf** | Drag files or folders onto the notch to stage URL references. Native AppKit `NSDraggingSource` drag-out supports **Copy-only mode** (never moves originals) and **auto-remove after drop**. |
| ⇄ **Quick Converter** | One-click copy conversions across **Currency** (live rates from `open.er-api.com` + offline fallback), **Length**, **Weight**, **Temperature**, **Data**, and **CSS** (`px / rem / em / pt`). |
| ⏱ **Focus & Calendar** | Pomodoro timer (`5 / 15 / 25 / 45 min`) with progress ring, completion chime, live badge under the notch (or in the menu bar on non-notched Macs), and read-only **EventKit** events. |
| 🐰 **Bunny AI** | Fast inline AI chat for any OpenAI-compatible `/chat/completions` endpoint (tuned out of the box for local **LM Studio**). Includes **thinking-mode toggle**, **Keychain** API key storage, and collapsible `<terminal>` zsh command cards. |

### 🎨 Built to Blend In
- **Zero-distraction collapsed state** — completely hidden when idle with an optional crisp contour outline.
- **Dark Liquid Glass Settings** built with `NSVisualEffectView(.hudWindow)` and native macOS pop-up menus.
- **Full theme & RGBA customization** — Soft Black, Graphite, Pure Black, Light, and Custom presets.
- **Tuned spring physics** — Smooth, Snappy, Bouncy, and Custom animation curves + adjustable trackpad swipe sensitivity.
- **Live RU / EN localization** — switches every tab, setting, converter unit, calendar date, and menu bar item instantly.
- **Automatic persistence** — all preferences save live to `UserDefaults`, API keys to macOS Keychain, plus **JSON import/export** for Bunny configs.

---

## 🐰 Bunny AI

Connect Bunny to any **OpenAI-compatible `/chat/completions`** server in seconds:

- **Local LM Studio (recommended):**
  - Base URL: `http://localhost:1234/v1`
  - Model: `google/gemma-4-e4b` (or any model you have loaded)
  - API Key: optional for `localhost`
- **Thinking-mode toggle:** send `chat_template_kwargs.enable_thinking = false` and strip `<think>…</think>` blocks for crisp, direct answers.
- **Safe terminal access:** when enabled, Bunny proposes compact zsh commands inside collapsible `Command · zsh` cards with explicit **Run / Decline** approval (auto-run is off by default).

---

## ⌨️ Gestures & Shortcuts

| Action | Input |
| :--- | :--- |
| Open / close island | Hover or click the notch area |
| Scrub across tabs | Two-finger horizontal swipe |
| Jump to tab | `⌘1` Clipboard · `⌘2` Files · `⌘3` Converter · `⌘4` Focus · `⌘5` Bunny |
| Open Settings | Gear button in island or menu bar → `⌘,` |
| Clear active tab | Trash button in island *(keeps pinned snippets)* |
| Quit | Menu bar icon → `⌘Q` |

---

## 🚀 Install or Build from Source

### Option 1 — Prebuilt Release (Recommended)
1. Download **`xtray-v1.0.0-macOS.zip`** from [**Releases**](https://github.com/meoodev/xtray/releases/latest).
2. Unzip and move **`xtray.app`** to `/Applications`.
3. On first launch (ad-hoc signed), right-click → **Open** (or clear quarantine with `xattr -cr /Applications/xtray.app`).

### Option 2 — Build from Source
Requires **macOS 14.0+** and **Xcode / Swift 6.0**.

```bash
git clone https://github.com/meoodev/xtray.git
cd xtray

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build -c release
BIN_DIR=$(DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build -c release --show-bin-path)
APP_DIR="./build/xtray.app"

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp "$BIN_DIR/xtray" "$APP_DIR/Contents/MacOS/xtray"
chmod +x "$APP_DIR/Contents/MacOS/xtray"
# Add Info.plist & AppIcon.icns, then:
codesign --force --deep --sign - "$APP_DIR"
open "$APP_DIR"
```

---

## 🧱 Architecture

Clean OOP/SOLID separation with **zero external packages**:

```text
Sources/xtray/
├── App/               # main.swift, AppDelegate (composition root)
├── Domain/            # Models (presets, tabs, clipboard, Bunny) & Protocols
├── Services/          # AI, Clipboard, Converter, Focus, Localization, Navigation, Screen, Settings
└── Presentation/      # Common (icon, native popups, shapes), Island, Settings (Liquid Glass), StatusBar

Tests/xtrayTests/      # 30 XCTest unit tests covering physics, clicks, drag guards, converter, Bunny & i18n
```

Run tests:
```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test
```

---

## 🔒 Privacy & Security

- API keys live in **macOS Keychain** (`KeychainHelper`) and are never included in exported JSON configs.
- Concealed / password clipboard entries are ignored by default.
- Calendar integration is strictly **read-only**.
- Terminal commands require explicit confirmation unless auto-run is enabled.

---

<div align="center">
  <sub>Made with pure Swift, SwiftUI, and AppKit for macOS.</sub>
</div>
