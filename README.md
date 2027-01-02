# Anything Share

**Clean, Liquid Glass file sharing for Windows** — unifying **Apple AirDrop**, **Google Quick Share**, and **LocalSend v2.1** in a native **Rust + GPUI `=0.3.0`** desktop app.

> A reimagined file-sharing experience for Windows, built on the open-source foundations of [NekoDrop](https://github.com/zheznanohana/nekodrop) and inspired by [LocalSend](https://github.com/localsend/localsend) (Apache-2.0). Anything Share retains the `GPL-2.0-only` license of its NekoDrop codebase.
> **Current status:** pre-release candidate (`AppVersion 1.0.0` in `installer/nekodrop.iss`, Cargo workspace `0.1.0`, no official GitHub Release published yet).

## Why Anything Share?

**Share without switching ecosystems.**

Anything Share grew out of an everyday reality: a Windows PC as the central workstation, an iPhone as a daily companion, and the frequent need to receive files from Android phones (such as Samsung, Xiaomi, and other devices supporting Quick Share or LocalSend). Moving a photo or document used to mean sending it to yourself through WhatsApp, reaching for a USB drive or external disk, or juggling a separate app for each ecosystem.

Apple AirDrop, Google Quick Share, and LocalSend each solve a distinct part of that problem. Anything Share reimagines them into one direct, intuitive Windows hub—eliminating messaging intermediaries and physical drives, while keeping a visual language consistent with [Anything Convert](https://github.com/Lenbytr/anything-convert).

LocalSend played both a creative and a technical role in shaping this project: beyond inspiring the hub's focus on simple, local-first transfers, its open protocol is part of Anything Share's interoperability. Anything Share includes a native Rust engine (`nekodrop-localsend`) compatible with the **LocalSend v2.1 protocol specification**, enabling direct transfers with the official LocalSend app on other devices. To keep provenance clear: this refers to protocol compatibility rather than reusing the official Flutter app's source code—the Rust implementation originates from the open-source foundations of NekoDrop.

Building on those foundations, Anything Share preserves the essential protocols while stripping away interface clutter and focusing on the everyday sharing experience. Cross-ecosystem interoperability is approached transparently as a goal under active validation: **LocalSend transfers have already been tested on real devices**, while physical AirDrop and Quick Share hardware tests have not yet been completed (no universal compatibility or Xiaomi Share support is claimed).

## Features

- **3 Active Protocols (enabled in the default Windows installer):**
  - **Apple AirDrop** (`nekodrop-airdrop`) — AWDL + BLE wake with C/C++ Wi-Fi radio backends (Concurrent, On-Demand, and LAN-Only modes). Hardware compatibility varies by adapter and driver; see [docs/anything-share/QA.md](docs/anything-share/QA.md).
  - **Google Quick Share** (`nekodrop-quickshare`) — mDNS LAN + BLE/RFCOMM with UKEY2 verification. Enabled by default (`QuickShareOn: true` in `settings.rs` since `9e4d629`, subject to `modules.json`).
  - **LocalSend v2.1** (`nekodrop-localsend`) — HTTPS + server certificate fingerprint verification and UDP multicast (`224.0.0.167:53317`) on port `53317`. Enabled by default (`LocalSendOn: true` in `settings.rs` since `9e4d629`, subject to `modules.json`).
- **Liquid Glass UI & 3 Themes (`Dusk` · `Forest` · `Vulcan`) + Light / Dark Mode:**
  - **Dusk:** obsidian black with electric blue accent (`#5EA2FF` / `#007AFF`), `SF Pro Text`, macOS-style title bar.
  - **Forest:** emerald dark with forest green accent (`#34D399` / `#059669`), `Roboto`, Windows title bar.
  - **Vulcan:** obsidian crimson with volcanic red accent (`#FF5A5F` / `#DC2626`), `Segoe UI Variable Text`, Windows title bar.
  - Centered floating glass bottom dock (`layout.rail = "bottom"`), single frosted white app mark (`anything-share-light.png`), and tri-arc tray icon.
- **Core Windows Utilities:**
  - Radar / List / Grid views, Finder-style window, Drag & Drop / `Ctrl+V` clipboard send, Transfer History, Linked Devices, System Tray, Windows 11 Explorer Context Menu (`IExplorerCommand`), global shortcut (`Ctrl+Alt+S`), HEIC→JPG conversion, and manual GitHub Releases updater (`Lenbytr/anything-share`, requiring SHA-256 digest).

## Scope & Inherited Code (Transparency)

- The **default installer UX** hides/disables the plugin store, third-party themes import, font picker, Apple ID login flow, and legacy Chinese ecosystem protocols via `modules.json` and simplified locales (`es.json` / `en.json`).
- **Important distinction:** hidden/disabled in the UI does **not** mean physically removed from the workspace. Crates such as `nekodrop-mcp`, `nekodrop-appleid-tpm`, and `nekodrop-plugin-sdk` remain in `rust/Cargo.toml` for build/test compatibility with upstream, and the Rust runtime in `modules.rs` restricts missing or unreadable manifests to the local-first default module set (the inherited installer fallback still requires review). See our [privacy and network policy](docs/anything-share/PRIVACY.md) for the source-level privacy changes, session-only history, and release verification gate.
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

## Acknowledgements

- **[LocalSend](https://github.com/localsend/localsend)** — Special thanks to **Tien Nam Do (`@Tienisto`)** and the LocalSend community for creating an extraordinary open-source app and defining the open **LocalSend v2.1 protocol**. LocalSend both inspired this hub and powers part of its interoperability through a protocol-compatible native Rust engine (`nekodrop-localsend`, originating from NekoDrop rather than the official Flutter codebase) that communicates directly with the official LocalSend app on other devices.
- **[NekoDrop](https://github.com/zheznanohana/nekodrop)** — Heartfelt thanks to **`zheznanohana`** and all NekoDrop contributors for the open-source codebase foundation, protocol implementations, and Windows radio backends that make Anything Share possible.

## License

Licensed under **GPL-2.0-only** (with the GPUI Apache-2.0 linking exception preserved from upstream `docs/GPUI.md`). All upstream notices, credits, and applicable attributions to [zheznanohana/nekodrop](https://github.com/zheznanohana/nekodrop) and its driver/protocol contributors are preserved in full.
