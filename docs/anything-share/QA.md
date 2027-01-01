# Anything Share — QA & Acceptance Matrix

> CI green status validates compilation and unit/selftests on `windows-2025`. It does **not** prove physical Wi-Fi radio compatibility or end-to-end UX across hardware.

| Area | Minimum Cases | Required Evidence | Current Status |
|---|---|---|---|
| **CI** | `verify.yml` + `build.yml` on same HEAD SHA | Run IDs, job outcomes, artifact size & SHA-256 | Verified on `9e4d629` (`verify` `53214910320`, `build` `53214910277`) |
| **Clean Install / Upgrade** | Fresh Windows 10 (`19041`) & Windows 11 x64 VM, upgrade, uninstall, coexistence with NekoDrop | VM logs, `modules.json`, effective `settings.json`, restored drivers | Pending isolated VM test |
| **LocalSend v2.1** | Windows ↔ Android/iOS/macOS/Linux, TCP/UDP `53317`, firewall, duplicate names | Device OS/app versions, SHA-256 origin/dest, listening ports | Initial real phone ↔ Windows transfer confirmed (2027-01-01) |
| **Quick Share** | Android ↔ Windows, same LAN, discovery, pairing, send/receive, cancel/reject | Versions, SHA-256 origin/dest | Pending full matrix |
| **AirDrop** | iOS/iPadOS/macOS send/receive, Off/LAN-only vs On-Demand vs Concurrent | PCI ID, radio backend/driver, OS version, timings | Pending real hardware matrix |
| **UI & A11y** | `Dusk` / `Forest` / `Vulcan` × dark/light × DPI scales, contrast, keyboard, narrator, tray, `Ctrl+Alt+S` | Screenshots without private data | Pending full pass |
| **Security & Updater** | Missing/corrupt `modules.json`, traversal, altered/missing SHA-256 digest, downgrade attempt, fallback Atom/HTML | Negative test outputs | Proposed hardening |
