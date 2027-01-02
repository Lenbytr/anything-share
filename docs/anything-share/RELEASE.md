# Anything Share — Release Gate

No official GitHub Release has been published yet (`GET /repos/Lenbytr/anything-share/releases` returns `[]`). Version `1.0.0` in `installer/nekodrop.iss` is currently a **pre-release candidate**.

## Checklist Before Tagging / Publishing

1. Re-verify `main` HEAD SHA and confirm both `.github/workflows/verify.yml` and `.github/workflows/build.yml` passed on that **exact** SHA. Each Windows job must pass the read-only Defender checks before and after compilation or tests. Do not disable protection or add exclusions if a check or compilation fails. Historical CI runs using exclusions do not satisfy this gate. Pull requests exercise a fresh build without restoring old Rust caches; the final setup artifact is not uploaded from a pull request.
2. Reconcile product version (`installer/nekodrop.iss`) vs Cargo workspace version (`rust/Cargo.toml`) or document the intentional split.
3. Verify installer artifact size, SHA-256, and behavior of the in-app updater (`updater.rs`):
   - Origin restricted to `Lenbytr/anything-share`.
   - Reject missing/mismatched SHA-256 digests and downgrades.
   - Review whether legacy `nekodrop-*-setup.exe` fallback matching should remain.
   - Consider Authenticode signing (not currently configured).
4. Complete the required matrix items in [QA.md](QA.md), including clean-install check for `modules.json` and missing/corrupt fallback.
5. Verify third-party license notices (`GPL-2.0-only`, `docs/GPUI.md` linking exception, radio firmware licenses).
6. Obtain explicit owner approval before creating a tag `v*` or publishing a Release.
