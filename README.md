<div align="center">

<img src="docs/icon.png" width="96" height="96" alt="xtray" />

# xtray

A small macOS utility that lives under the notch.

[![Release](https://img.shields.io/github/v/release/meoodev/xtray?style=flat-square&label=release)](https://github.com/meoodev/xtray/releases/latest)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-111?style=flat-square)
![Swift](https://img.shields.io/badge/Swift-6-f05138?style=flat-square)

[Download](https://github.com/meoodev/xtray/releases/latest) · [Screenshots](#screenshots) · [Build](#build)

<br />

<img src="docs/screenshots/island-clipboard.png" alt="xtray clipboard" width="640" />

</div>

## What's inside

Five tabs under the notch, switched with a two-finger swipe or `⌘1`–`⌘5`:

- **Clipboard** — search history, pin snippets, preview images and HEX/RGB colors. Password managers are ignored.
- **Files** — drop files or folders to keep references handy, then drag them back out (copy-only and auto-remove options).
- **Converter** — currency, length, weight, temperature, data sizes, and CSS units. Click any row to copy.
- **Focus** — simple Pomodoro timer with a badge under the notch and upcoming calendar events.
- **Bunny** — mini chat for any OpenAI-compatible API (local LM Studio works out of the box), with optional terminal command confirmation.

Settings include themes (dark and light), custom colors, contour outline, animation timing, swipe sensitivity, and English/Russian UI.

## Screenshots

| Converter | Focus |
| :---: | :---: |
| <img src="docs/screenshots/island-converter.png" alt="Converter" width="420" /> | <img src="docs/screenshots/island-focus.png" alt="Focus" width="420" /> |

| Bunny | Settings |
| :---: | :---: |
| <img src="docs/screenshots/island-bunny.png" alt="Bunny" width="420" /> | <img src="docs/screenshots/settings.png" alt="Settings" width="420" /> |

## Shortcuts

- Hover or click the notch — open / close
- Two-finger horizontal swipe — switch tabs
- `⌘1`–`⌘5` — jump to a tab
- `⌘,` — open settings
- `⌘Q` — quit (from the menu bar icon)

## Install

Download `xtray-v1.0.0-macOS.dmg` from [Releases](https://github.com/meoodev/xtray/releases/latest), open it, and drag `xtray.app` into `Applications`.

Because the app is ad-hoc signed, on first launch right-click it and choose **Open** (or run `xattr -cr /Applications/xtray.app`).

## Build

Requires macOS 14+ and Xcode / Swift 6.

```bash
git clone https://github.com/meoodev/xtray.git
cd xtray
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build -c release
```

Tests:

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test
```

## Notes

- Settings are saved automatically; API keys are stored in macOS Keychain.
- Calendar access is read-only.
- For local Bunny setup (e.g. LM Studio), use `http://localhost:1234/v1` and any loaded model name.

## Local Text & Translation

The **Text** tab runs completely offline using lightweight quantized models downloaded on demand per language:

- **Speech-to-Text (`tinyasr` + `tinylid`)** — [github.com/dkaraush/tinyasr](https://github.com/dkaraush/tinyasr)
  - Supports live streaming dictation with automatic spoken language detection (`tinylid`) and full-context finalization.
- **Translation (`tinytranslate`)** — [github.com/dkaraush/tinytranslate](https://github.com/dkaraush/tinytranslate)
  - Modular on-device neural translation (`core` + per-language `enc`/`dec` packs) with instant **Translate ↔ Show original** toggle.

Build and install the local CLI wrappers:

```bash
./scripts/build-text-engines.sh
```
