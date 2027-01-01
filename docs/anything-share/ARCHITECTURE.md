# Anything Share — Architecture

- **Product:** Anything Share (`AppVersion 1.0.0` candidate in `installer/nekodrop.iss`; Cargo workspace `0.1.0`; `MinVersion=10.0.19041`).
- **UI Framework:** Native Rust + `gpui = "=0.3.0"` / `gpui_platform = "=0.3.0"` (`rust/crates/nekodrop-gpui/Cargo.toml`, `edition = "2024"`; workspace `edition = "2021"`). No WebView2, Tauri, or WPF in the shipping client.
- **Themes:** `app/client/Themes/{dusk,forest,vulcan}.nekotheme` (`schemaVersion: 3`, `base: "fluent"`, `mode: "auto"`, `chrome.backdrop: "acrylic"`, `layout.rail: "bottom"`). Legacy IDs `tahoe`/`android`/`pc` map to `dusk`/`forest`/`vulcan` in `skin.rs` and `navigation.rs`.

## Layers

1. **Presentation (`nekodrop-gpui`)**: Liquid Glass materials (`material.rs`), bottom floating dock (`navigation.rs`), radar/list/grid (`radar.rs`), themes (`skin.rs`), hardware panel (`hardware.rs`), About/Updater UI (`about.rs`, `quick.rs`).
2. **Windows Shell (`nekodrop-win-shell`, `app/shellext`)**: system tray (`tray.rs`), global hotkey (`DEFAULT_HOTKEY = "Ctrl+Alt+S"`), Explorer `IExplorerCommand` sparse package, toast notifications, `dragfloat`.
3. **Core (`nekodrop-core`)**: settings (`settings.rs` — `local_send_on: true`, `quick_share_on: true` by default), module gating (`modules.rs`), localization (`l10n.rs` + `app/client/Locales/{es,en}.json`), GitHub Releases updater (`updater.rs` targeting `Lenbytr/anything-share`).
4. **Unified Engine (`nekodrop-engine`) & Workers**:
   - `nekodrop-airdrop` + `awdld.exe` + Wintun + C/C++ radio backends (`aicradio`, `iwmradio`, `iwxradio`, `mtkradio`, `mtradio`, `qcaradio`, `rtw89radio`, `radiocommon`).
   - `nekodrop-quickshare` (mDNS LAN + BLE/RFCOMM, UKEY2).
   - `nekodrop-localsend` (LocalSend v2.1, UDP multicast `224.0.0.167:53317`, HTTPS TCP `53317`, with server certificate fingerprint verification (receiver does not require client TLS certificates)).

## Clean-Install & Module Gating Note

- `settings.rs` defaults `local_send_on = true` and `quick_share_on = true` (since `9e4d629`); `apple_id_plus_on`, `huawei_share_on`, `xiaomi_share_on`, `mta_on`, `mta_v1_on`, and `relay_on` remain `false`.
- `modules.rs::apply_to_settings()` disables any protocol not present in `modules.json`.
- **Known gap to harden:** when `modules.json` is missing/corrupt, `EnabledModules::unmanaged()` returns `listed() == true` for legacy modules (everything except `apple_id_plus`). A future code PR should add an explicit fail-safe allowlist for Anything Share builds.

## Compatibility Identifiers

For build stability and upstream alignment, internal staging names (`nekodrop.exe`, `nekodrop-engine.exe`), crate names (`nekodrop-*`), `AUMID` (`nekodrop.app`), and `MENU_PACKAGE` (`nekodrop.shell`) remain internal while visible branding is **Anything Share**. Coexistence with an existing upstream NekoDrop install has not yet been tested in an isolated VM.
