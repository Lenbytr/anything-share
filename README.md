# Anything Share

**Clean, Liquid Glass file sharing for Windows** — unifying **Apple AirDrop**, **Google Quick Share**, and **LocalSend v2.1** in a native **Rust + GPUI `=0.3.0`** desktop app.

> Built as a focused fork of [zheznanohana/nekodrop](https://github.com/zheznanohana/nekodrop) (`GPL-2.0-only`).
> **Current status:** pre-release candidate (`AppVersion 1.0.0` in `installer/nekodrop.iss`, Cargo workspace `0.1.0`, no official GitHub Release published yet).

## Why Anything Share?

**Share without switching ecosystems.**

Anything Share grew out of the need to bring together devices from different ecosystems. Instead of relying on a separate app for each transfer method, it aims to unite **AirDrop**, **Quick Share**, and **LocalSend** in a simple, cohesive Windows experience.

It builds on [NekoDrop](https://github.com/zheznanohana/nekodrop), keeping the essential protocols while simplifying the interface and features that do not contribute to everyday file sharing. Its goal is to make sending and receiving files between nearby devices more natural, direct, and accessible, with a visual experience consistent with [Anything Convert](https://github.com/Lenbytr/anything-convert). Cross-ecosystem interoperability is treated as a goal and an actively validated capability: **LocalSend transfers have already been tested on real devices**, while physical AirDrop and Quick Share hardware tests have not yet been completed.

## Features

- **3 Active Protocols (enabled in the default Windows installer):**
  - **Apple AirDrop** (`nekodrop-airdrop`) — AWDL + BLE wake with C/C++ Wi-Fi radio backends (Concurrent, On-Demand, and LAN-Only modes). Hardware compatibility varies by adapter and driver; see [docs/anything-share/QA.md](docs/anything-share/QA.md).
  - **Google Quick Share** (`nekodrop-quickshare`) — mDNS LAN + BLE/RFCOMM with UKEY2 verification. Enabled by default (`QuickShareOn: true` in `settings.rs` since `9e4d629`, subject to `modules.json`).
  - **LocalSend v2.1** (`nekodrop-localsend`) — mTLS / HTTPS + UDP multicast (`224.0.0.167:53317`) on port `53317`. Enabled by default (`LocalSendOn: true` in `settings.rs` since `9e4d629`, subject to `modules.json`).
- **Liquid Glass UI & 3 Themes (`Dusk` · `Forest` · `Vulcan`) + Light / Dark Mode:**
  - **Dusk:** obsidian black with electric blue accent (`#5EA2FF` / `#007AFF`), `SF Pro Text`, macOS-style title bar.
  - **Forest:** emerald dark with forest green accent (`#34D399` / `#059669`), `Roboto`, Windows title bar.
  - **Vulcan:** obsidian crimson with volcanic red accent (`#FF5A5F` / `#DC2626`), `Segoe UI Variable Text`, Windows title bar.
  - Centered floating glass bottom dock (`layout.rail = "bottom"`), single frosted white app mark (`anything-share-light.png`), and tri-arc tray icon.
- **Core Windows Utilities:**
  - Radar / List / Grid views, Finder-style window, Drag & Drop / `Ctrl+V` clipboard send, Transfer History, Linked Devices, System Tray, Windows 11 Explorer Context Menu (`IExplorerCommand`), global shortcut (`Ctrl+Alt+S`), HEIC→JPG conversion, and GitHub Releases updater (`Lenbytr/anything-share`, requiring SHA-256 digest).

## Scope & Inherited Code (Transparency)

- The **default installer UX** hides/disables the plugin store, third-party themes import, font picker, Apple ID login flow, and legacy Chinese ecosystem protocols via `modules.json` and simplified locales (`es.json` / `en.json`).
- **Important distinction:** hidden/disabled in the UI does **not** mean physically removed from the workspace. Crates such as `nekodrop-mcp`, `nekodrop-appleid-tpm`, and `nekodrop-plugin-sdk` remain in `rust/Cargo.toml` for build/test compatibility with upstream, and `modules.rs` defaults to `unmanaged` if `modules.json` is absent.
- Upstream docs directly under `docs/` (`ALPHA-ARCHITECTURE.md`, `COMPATIBILITY.md`, `PRIVACY.md`, `TESTING.md`) reflect historical or upstream NekoDrop context; Anything Share documentation lives under [`docs/anything-share/`](docs/anything-share/).

## Documentation

- [Architecture](docs/anything-share/ARCHITECTURE.md)
- [QA & Acceptance Matrix](docs/anything-share/QA.md)
- [Release Gate](docs/anything-share/RELEASE.md)
- [Privacy Inventory](docs/anything-share/PRIVACY.md)

## Building (Cloud CI)

GitHub Actions (`windows-2025`) runs:
- `.github/workflows/verify.yml` — protocol tests, desktop/core/GPUI tests, and release build/selftests.
- `.github/workflows/build.yml` — native client, C/C++ Wi-Fi radios + `awdld`, and Inno Setup 6 installer (`AnythingShare-*-setup.exe`).

Minimum Windows target declared in `installer/nekodrop.iss`: `10.0.19041` (not yet independently verified on a clean Windows 10 VM).

## License

Licensed under **GPL-2.0-only** (with the GPUI Apache-2.0 linking exception preserved from upstream `docs/GPUI.md`). Full credit to [zheznanohana/nekodrop](https://github.com/zheznanohana/nekodrop) and its upstream driver/protocol contributors.
