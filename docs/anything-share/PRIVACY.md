# Anything Share — Privacy & Network Surface (Draft)

> Upstream `docs/PRIVACY.md` describes NekoDrop (including Cloudflare/feedback services). This draft tracks Anything Share's own surface pending a full packet-level audit.

## Local Ports & LAN Traffic

- **LocalSend v2.1:** UDP multicast `224.0.0.167:53317` (discovery) and TCP `53317` (HTTPS transfer, with server certificate fingerprint verification; receiver does not require client TLS certificates). Direct LAN only.
- **Quick Share:** mDNS (`5353/UDP`) and LAN transfer port negotiated per session.
- **AirDrop:** AWDL / BLE wake and direct peer link (`8771` local receiver when active in AirDrop mode).

## Outbound Internet Requests

- **Updater (`nekodrop-core/src/updater.rs`):** checks `Lenbytr/anything-share` on GitHub (API REST with Atom/HTML fallback) when update checks run or are triggered manually (`↻`).
- No telemetry or cloud relay is required for LocalSend, Quick Share, or AirDrop transfers.

## Local Data & Logs

- Settings: `%LOCALAPPDATA%\nekodrop\settings.json`.
- Engine log: `%LOCALAPPDATA%\nekodrop\engine.log` (may contain device names, local IPs, and connection timestamps — review before sharing publicly).
- Default receive folder: `%USERPROFILE%\Downloads\nekodrop`.

## Pending Audit Items

- Full dependency/network audit of inherited crates (`nekodrop-mcp`, `nekodrop-appleid-tpm`, `feedback.rs`) to verify zero unintended outbound calls when hidden/disabled in the UI.
- Reconcile/archive upstream `docs/PRIVACY.md` wording once verified.
