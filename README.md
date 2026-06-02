# Chrome (accessibility)

A macOS wrapper app that launches Google Chrome with full accessibility mode enabled (`--force-renderer-accessibility=complete`). This exposes the complete AX tree including HTML tag names, DOM ids, and class attributes via the macOS Accessibility API — required for tools that automate Chrome using Apple's accessibility APIs (e.g. Google Meet automation).

## What it does

- Launches real Google Chrome with `--force-renderer-accessibility=complete`
- Bundles Chrome's own icon and presents as "Chrome (accessibility)" in Finder and Dock
- Distributed as a `.dmg` for drag-and-drop install
- Uses Spotlight (`mdfind`) to find Chrome regardless of install path

## Why

Plain `--force-renderer-accessibility` enables most accessibility modes but omits `kHTML`. The `=complete` value forces `ui::kAXModeComplete`, which includes:

- `kNativeAPIs` — native macOS AX API
- `kWebContents` — web page content in the AX tree
- `kInlineTextBoxes` — inline text nodes
- `kScreenReader` — screen reader mode
- `kHTML` — HTML tag names, DOM ids, and class attributes

`kHTML` is demand-driven: Chrome serves HTML attributes once an AX client reads the tree. `chrome://accessibility/` shows the HTML row as off while idle; it activates as soon as any client connects.

## Install (no Terminal needed)

1. Download `ChromeAccessibility.dmg` from the [Releases](../../releases) page
2. Open the DMG
3. Drag **Chrome (accessibility)** to `/Applications`
4. Launch it from Applications or Spotlight

The app is a universal binary (Apple Silicon + Intel), requires macOS 12+, and needs Google Chrome installed.

## Build from source

Requires Xcode Command Line Tools (`xcode-select --install`).

```bash
./build.sh        # compiles universal binary, assembles .app
./package-dmg.sh  # wraps .app into ChromeAccessibility.dmg
```

The built app and DMG are included in the repo (`build/`) so most users can skip this step.

## Usage

1. Quit Google Chrome fully (⌘Q)
2. Launch **Chrome (accessibility)** instead of Chrome
3. Use any macOS Accessibility API client to read the tree — DOM ids and classes will be present

## Verify it works

With Chrome open on any web page, run:

```bash
swift verify-html-ax.swift
```

Requires Terminal to have Accessibility permission in `System Settings → Privacy & Security → Accessibility`.

Expected output includes `[PAGE ...]` rows with real DOM `id=` and `class=` values from the page, ending with:

```
✅ kHTML ACTIVE — Chrome is exposing HTML tag names + DOM attributes.
```

## Notes

- The app is ad-hoc signed (`codesign --sign -`) for a stable identity across rebuilds
- No Accessibility permission required by the wrapper itself — it only launches Chrome
- If Chrome is already running when the wrapper is opened, the flag is ignored (Chrome reuses the existing process). Always quit Chrome first.
