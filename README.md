# Anything Share

**Universal, clean, Liquid Glass file sharing for Windows** — unifying **Apple AirDrop**, **Google Quick Share**, and **LocalSend v2** in a lightweight native Rust + GPUI desktop app.

> Built as a streamlined, focused fork of [zheznanohana/nekodrop](https://github.com/zheznanohana/nekodrop) (GPL-2.0-only).

## Features

- **3 Native Protocols (Zero Bloat):**
  - **AirDrop** (iPhone, iPad, Mac) — native AWDL + BLE wake with full Intel, MediaTek, Realtek, Qualcomm, and USB Wi-Fi radio support (Concurrent, On-Demand, and LAN-Only modes).
  - **Google Quick Share** (Android — Pixel, Samsung, etc.) — mDNS LAN + BLE/RFCOMM with UKEY2 pairing verification.
  - **LocalSend v2** (Linux, Windows, macOS, Android, iOS) — mTLS over LAN port `53317`.
- **Clean Liquid Glass UI & 3 OS Themes (`Tahoe` · `Android` · `PC`) + Light / Dark Mode:**
  - **Tahoe:** Apple Liquid Glass translucency (Windows Acrylic blur), rounded glass surfaces, macOS-style chrome.
  - **Android:** Material Expressive tonal surfaces and rounded pill geometry.
  - **PC:** Native Windows 11 Fluent Mica and system accent.
- **Essential Utilities Only:**
  - Radar & List views, Drag & Drop / `Ctrl+V` clipboard send, Transfer History, Linked Devices, System Tray, Windows 11 Explorer Context Menu, Global Shortcut, HEIC→JPG conversion, Integrated Wi-Fi Manager (Concurrent mode), and direct GitHub Releases auto-updates.
- **Removed Bloat:**
  - No Plugin Store, no AppContainer third-party plugin runtime, no OPPO/Xiaomi/Huawei engines, no Relay, no Apple ID iCloud 7.21 login, no MCP server, no Clash TUN, no legacy C#/WPF or WebView2/Tauri code.

## Building (Cloud CI)

Every push to `main` runs `.github/workflows/verify.yml` on `windows-2025` to test all kept Rust crates, execute protocol/service/engine selftests, and upload the compiled Windows x64 binaries (`anything-share-windows-x64`).

## License

Licensed under **GPL-2.0-only** (with the GPUI Apache-2.0 linking exception preserved from upstream `docs/GPUI.md`). Full credit to [zheznanohana/nekodrop](https://github.com/zheznanohana/nekodrop) and its upstream driver/protocol contributors.
