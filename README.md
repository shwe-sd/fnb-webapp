# FNB WebApp

A lightweight Flutter wrapper that renders a configurable web URL inside a
native, full-screen WebView. It is designed as a thin "shell" app for an
F&B (Food & Beverage) point-of-sale web portal, letting the same web frontend
be deployed as an installable Android/iOS app.

On first launch the app prompts the operator for an **org code** (or full URL).
The value is persisted on the device, so subsequent launches open the saved
destination directly. A settings button in the corner lets the operator change
the URL at any time.

---

## Table of Contents

- [Features](#features)
- [How It Works](#how-it-works)
- [Project Structure](#project-structure)
- [Code Walkthrough (`lib/main.dart`)](#code-walkthrough-libmaindart)
- [URL Resolution Rules](#url-resolution-rules)
- [Dependencies](#dependencies)
- [Getting Started](#getting-started)
- [Configuration](#configuration)
- [App Icons](#app-icons)
- [Versioning](#versioning)

---

## Features

- **Full-screen WebView** with JavaScript enabled (unrestricted mode).
- **Persistent URL** — the configured destination is saved with
  `shared_preferences` and restored on every launch.
- **First-run setup dialog** — prompts for an org code / URL when no value is
  stored yet.
- **In-app settings button** — re-open the prompt to change the URL on demand.
- **Org-code shortcut** — typing the keyword `live` expands to a predefined
  production URL (see [URL Resolution Rules](#url-resolution-rules)).
- **Transparent background** with a black scaffold for a clean, edge-to-edge
  look inside the device safe area.

---

## How It Works

```
┌─────────────────────────────────────────────────────────┐
│ main()  →  MyApp  →  WebViewScreen (StatefulWidget)       │
└─────────────────────────────────────────────────────────┘
                         │
          initState()    │
                         ▼
        ┌──────────────────────────────────┐
        │ _initializeWebView()              │  configure controller
        │ _loadSavedUrl()                   │  read SharedPreferences
        └──────────────────────────────────┘
                         │
        saved URL?  ─────┴───── no ──► _promptForUrl()  (show dialog)
            │ yes                              │
            ▼                                  ▼
     loadRequest(savedUrl)             save + loadRequest(newUrl)
```

---

## Project Structure

```
FNB_webapp/
├── lib/
│   └── main.dart            # Entire app logic (single-file app)
├── assets/
│   └── app-logo.jpg         # Source image for launcher icons
├── pubspec.yaml             # Package metadata, dependencies, assets
└── README.md                # This file
```

---

## Code Walkthrough (`lib/main.dart`)

The whole application lives in one file. Below is a description of each part.

### `main()`

```dart
void main() => runApp(const MyApp());
```

Entry point. Boots the Flutter app by running the root `MyApp` widget.

### `MyApp`

A stateless root widget that builds a `MaterialApp` whose `home` is
`WebViewScreen`. `debugShowCheckedModeBanner` is disabled to hide the debug
ribbon in development builds.

### `WebViewScreen` / `_WebViewScreenState`

A stateful widget that owns the WebView and all URL logic.

| Member | Purpose |
| --- | --- |
| `_webViewController` | The `WebViewController` driving the embedded web page. |
| `_currentUrl` | The URL currently loaded (kept for state/reference). |

**Lifecycle — `initState()`**
Calls `_initializeWebView()` to configure the controller, then
`_loadSavedUrl()` to restore any previously stored destination.

**`_initializeWebView()`**
Creates the `WebViewController` and:
- enables JavaScript (`JavaScriptMode.unrestricted`),
- sets a transparent background color,
- registers a `NavigationDelegate` whose `onPageFinished` logs the loaded URL
  via `debugPrint`.

**`_loadSavedUrl()`**
Reads the `user_url` key from `SharedPreferences`:
- **If empty/null** → schedules `_promptForUrl()` after the first frame
  (using `addPostFrameCallback`, so a dialog can safely be shown).
- **If present** → stores it in `_currentUrl` and loads it in the WebView.

**`_promptForUrl()`**
Shows an `AlertDialog` titled *"System Alert"* with a text field
(*"Please insert org code."*). On **OK**, the trimmed input is resolved to a
full URL (see rules below), persisted to `SharedPreferences`, set into state,
and loaded into the WebView. On **Cancel**, nothing changes.

**`build()`**
Renders a black `Scaffold` with a `SafeArea` containing a `Stack`:
- the `WebViewWidget` fills the screen, and
- a `Positioned` settings `IconButton` (top-right) re-opens `_promptForUrl()`.

---

## URL Resolution Rules

When the operator submits a value in the prompt, it is converted to a URL as
follows:

| Input | Resulting URL |
| --- | --- |
| `live` | `https://app-harrys.evolut.com.sg/pos/sglive/Login.html` |
| Starts with `http` (e.g. `https://example.com`) | Used as-is |
| Anything else (e.g. `example.com`) | Prefixed with `https://` → `https://example.com` |

The resolved URL is stored under the `user_url` key in `SharedPreferences`.

> **Tip:** To reset the saved URL, tap the settings icon (top-right) and enter
> a new value.

---

## Dependencies

Declared in [`pubspec.yaml`](pubspec.yaml):

| Package | Version | Use |
| --- | --- | --- |
| `webview_flutter` | `4.13.0` | Embeds the native WebView. |
| `shared_preferences` | `^2.2.2` | Persists the configured URL. |
| `adaptive_dialog` | `^2.0.0` | Adaptive dialog helpers. |
| `cupertino_icons` | `^1.0.2` | iOS-style icon font. |

**Dev dependencies:** `flutter_lints`, `flutter_test`,
`flutter_launcher_icons`, `archive`.

> Note: `dependency_overrides` pins `archive: ^4.0.7`.

---

## Getting Started

### Prerequisites

- Flutter SDK (Dart `>=2.17.0 <3.0.0`, per `pubspec.yaml`).
- An Android/iOS toolchain (Android Studio / Xcode) or a connected device.

### Install & Run

```bash
# Fetch dependencies
flutter pub get

# Run on a connected device or emulator
flutter run
```

On first launch, enter your **org code** or full URL when prompted.

### Build Release Artifacts

```bash
# Android
flutter build apk --release        # or: flutter build appbundle

# iOS
flutter build ios --release
```

---

## Configuration

- **Stored key:** `user_url` (managed via `shared_preferences`).
- **Change the URL:** tap the gear icon in the top-right corner.
- **Default production shortcut:** the keyword `live` maps to the Harry's
  POS login page (see [URL Resolution Rules](#url-resolution-rules)). Update
  this mapping in [`lib/main.dart`](lib/main.dart) if your deployment differs.

---

## App Icons

Launcher icons are generated from `assets/app-logo.jpg` using
`flutter_launcher_icons`:

```bash
flutter pub run flutter_launcher_icons
```

Icon configuration lives in the `flutter_launcher_icons` section of
`pubspec.yaml` (Android icon name `launcher_icon`, iOS enabled).

---

## Versioning

Current version: **`1.0.4+4`** (`version: 1.0.4+4` in `pubspec.yaml`).

The format is `versionName+versionCode` — increment the build number after
the `+` for each store upload.
