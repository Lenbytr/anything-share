// SPDX-License-Identifier: GPL-2.0-only
//! Headless Windows Win32/WinRT platform layer for AnythingShare (zero GUI/WebView deps).
//!
//! Implements [`anything_share_core::platform_hooks`] traits (`DpapiCipher`,
//! `PluginPlatformHooks`, `ClashController`) alongside WinRT BLE/GATT/RFCOMM
//! handles (`QuickShareBleHandle`, `WakeHandle`, `scan_mta_diagnostics`,
//! `PluginBleProxy`), AppContainer sandboxing, Windows Firewall COM rules,
//! Clash TUN watcher management, and UAC elevation helpers.

pub mod ble;
pub mod clash_tun;
pub mod dpapi;
pub mod firewall;
pub mod hooks;
pub mod sandbox;
pub mod uac;

pub use hooks::{
    clash_controller, dpapi_cipher, install_core_hooks, plugin_platform_hooks, CorePlatformHooks,
    WinClashController, WinDpapiCipher, WinPluginPlatformHooks,
};
