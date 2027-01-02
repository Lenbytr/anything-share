# Anything Share — Privacy and network policy

Anything Share is a community file-sharing application. It is designed for direct device-to-device transfers, not product analytics. It does not provide an in-app feedback upload service. The source-level changes below are not a completed packet-level certification; the release must still pass network and installation verification before distribution.

## Feedback and diagnostics

Report a problem by voluntarily opening [Anything Share GitHub Issues](https://github.com/Lenbytr/anything-share/issues) in your browser. The app opens that normal page only when you choose Report bug; it does not prefill an issue or send diagnostic reports, contact details, screenshots, files, or a report identifier. GitHub's own service privacy terms apply to content you decide to submit there. Do not include personal information in public issues.

The inherited NekoDrop feedback uploader and its continuous diagnostic-only buffer are removed from the desktop actor. Dormant local MCP diagnostic helpers remain for development and are not an in-app feedback upload service. Periodic recording of raw engine events and transfer-speed debug logs by the GPUI client is disabled. Explicitly requested local diagnostic reports and service/OS troubleshooting logs remain local; review and redact them before sharing manually. Previous local logs are not silently deleted by an update.

## Direct connections necessary for transfers

- **LocalSend v2.1:** UDP multicast discovery on `224.0.0.167:53317`, TCP/HTTPS on port 53317, server certificate fingerprint verification. Sends discovery device information and the files/text chosen for transfer directly to the peer.
- **Quick Share:** local mDNS, negotiated LAN transfer connection, Bluetooth/RFCOMM and UKEY2 pairing as applicable. Sends device/pairing metadata and selected files to the peer.
- **AirDrop:** local AWDL/Bluetooth and Wi-Fi peer link; local listener when active. Device identity and invitation information are necessary to negotiate a transfer. User-selected files are transferred directly.
- Received web links display the URL. The app does not automatically request the website, thumbnail or title from an Internet server for a notification. Opening the link is your decision.

Discovery can announce a device while it is discoverable, even without a file transfer. Use the availability/visibility controls to turn discovery and receiving off. The application is not an Internet relay for the default three protocols.

## Internet requests that are not analytics

- Updates are manual only: choosing Check for updates queries the releases of [Lenbytr/anything-share](https://github.com/Lenbytr/anything-share). An explicit download obtains the installer from GitHub and verifies its declared SHA-256 digest. The periodic updater and upstream camera-catalog refresh are no longer scheduled. GitHub receives the normal connection/request metadata; prefer WinGet once available.
- The full installer may obtain necessary firmware for an uncached supported Wi-Fi adapter and verifies firmware digests. The inherited full installer requires elevated permissions. Its driver path creates a local code-signing certificate, adds trust to Windows machine certificate stores, signs driver packages locally, and can add network rules, a service and a scheduled task. This is not a public Microsoft driver signature or release approval. That installer behavior has not been modified or validated in this privacy change; audit and transparent consent/restoration are required before release.
- Windows connectivity/captive-portal and user-initiated network/account operations are distinct from product telemetry. Inherited account/third-party plugin functionality still exists in parts of the source tree; the Rust runtime now restricts a missing or unreadable module manifest to its local-first allowlist. The inherited installer has separate upgrade and LAN-only defaults that can still generate a broader valid manifest; auditing and aligning that privileged script is a separate unresolved release blocker. Full packaging and static/packet audit of any optional module intentionally exposed for future use remains required.

## Local files retained

The program keeps settings, local device/peer identity, and paired or trusted device selections on the local PC (`%LOCALAPPDATA%\nekodrop`). The visible transfer history contains up to 200 records in memory for the current application session only (peer labels, file names/paths, URLs, time, size and result). These records are not read from or written to a history file and may be cleared in the interface. They disappear on process exit, so history-based notification actions from a prior session may no longer work. Legacy history files are not silently deleted or overwritten. Files received stay in the user's selected folder (default in Downloads). Historic logs from earlier versions may remain until the user explicitly removes them. The privileged Wi-Fi service can retain local network/restore state and troubleshooting logs under ProgramData; this is necessary for safe restoration, and must be checked as part of installation/uninstallation validation.

## Release gate (not yet certified)

Before a public installer or WinGet submission, verify the exact compiled artifact: clean Windows installation with normal protection; no background public-network egress on idle/receive; manual update and issue-page actions only to the stated GitHub destinations; no automatic URL-preview requests; review local retention, drivers/services/firewall rules and uninstall restoration. Also verify the dependency and optional-module inventory. Do not call the release a proven zero-telemetry build until these checks pass. The upstream historical privacy document is retained only for attribution and auditing.
