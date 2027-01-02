// SPDX-License-Identifier: GPL-2.0-only
//! Unified multi-call executable for all GPL-2.0-only AnythingShare Rust applets.
//!
//! Eliminates 8x duplicate static linking of `std`, `tokio`, `rustls`, `serde`,
//! and `windows-sys` across separate binaries while keeping the GPL-3.0-only
//! `anything-share-huaweishare.exe` strictly separate.
//!
//! Dispatch order:
//! 1. `argv[0]` executable stem (BusyBox-style): `anything-share-airdrop`, `anything-share-cli`,
//!    `anything-share-service-rs`, `anything-share-service`, `anything-share-localsend`, `anything-share-mta`,
//!    `anything-share-quickshare`, `anything-share-xiaomi`, `anything-share-flclash-link`.
//! 2. First CLI argument (`argv[1]`): `<applet> [args...]`, `--selftest`, or `--list`.

use std::path::Path;
use std::process::ExitCode;

const APPLETS: &[&str] = &[
    "airdrop",
    "localsend",
    "quickshare",
    "service",
    "cli",
];

fn applet_from_argv0(argv0: Option<&str>) -> Option<&'static str> {
    let raw = argv0?;
    let stem = Path::new(raw).file_stem()?.to_str()?;
    match stem.to_ascii_lowercase().as_str() {
        "anything-share-airdrop" | "anything-share-airdrop" => Some("airdrop"),
        "anything-share-localsend" | "anything-share-localsend" => Some("localsend"),
        "anything-share-quickshare" | "anything-share-quickshare" => Some("quickshare"),
        "anything-share-service" | "anything-share-service-rs" | "anything-share-service" => Some("service"),
        "anything-share-cli" | "anything-share-cli" => Some("cli"),
        _ => None,
    }
}

fn dispatch(applet: &str, args: Vec<String>) -> Option<ExitCode> {
    match applet {
        "airdrop" => Some(anything_share_airdrop::cli::run_from_args(args)),
        "localsend" => Some(anything_share_localsend::cli::run_from_args(args)),
        "quickshare" => Some(anything_share_quickshare::cli::run_from_args(args)),
        "service" | "service-rs" => Some(anything_share_service::run_from_args(args)),
        "cli" => Some(anything_share_cli::run_from_args(args)),
        _ => None,
    }
}

fn run_all_selftests() -> ExitCode {
    let checks: &[(&str, &[&str])] = &[
        ("airdrop", &["--selftest"]),
        ("service", &["--selftest"]),
        ("localsend", &["--selftest"]),
        ("quickshare", &["--selftest"]),
        ("cli", &["selftest"]),
    ];
    for (applet, args) in checks {
        let owned: Vec<String> = args.iter().map(|s| (*s).to_string()).collect();
        let code = dispatch(applet, owned).unwrap_or(ExitCode::FAILURE);
        if code != ExitCode::SUCCESS {
            eprintln!("anything-share-engine selftest failed in applet: {applet}");
            return code;
        }
    }
    println!(
        "anything-share-engine selftest: all {} applets passed",
        checks.len()
    );
    ExitCode::SUCCESS
}

fn main() -> ExitCode {
    let mut raw = std::env::args();
    let argv0 = raw.next();
    let rest: Vec<String> = raw.collect();

    if let Some(applet) = applet_from_argv0(argv0.as_deref()) {
        return dispatch(applet, rest).unwrap_or(ExitCode::FAILURE);
    }

    match rest.first().map(String::as_str) {
        Some("--list") => {
            for a in APPLETS {
                println!("{a}");
            }
            ExitCode::SUCCESS
        }
        Some("--selftest") => run_all_selftests(),
        Some("--help" | "-h") | None => {
            println!(
                "Usage: anything-share-engine <{}> [args...]\n       anything-share-engine --selftest | --list",
                APPLETS.join(" | ")
            );
            ExitCode::SUCCESS
        }
        Some(applet) => match dispatch(applet, rest[1..].to_vec()) {
            Some(code) => code,
            None => {
                eprintln!(
                    "anything-share-engine: unknown applet '{applet}' (expected one of: {})",
                    APPLETS.join(", ")
                );
                ExitCode::from(2)
            }
        },
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn argv0_stem_dispatch_matches_legacy_names() {
        assert_eq!(
            applet_from_argv0(Some(r"C:\Program Files\anything-share\anything-share-airdrop.exe")),
            Some("airdrop")
        );
        assert_eq!(
            applet_from_argv0(Some("anything-share-service-rs.exe")),
            Some("service")
        );
        assert_eq!(
            applet_from_argv0(Some("anything-share-quickshare.exe")),
            Some("quickshare")
        );
        assert_eq!(applet_from_argv0(Some("anything-share-engine.exe")), None);
    }

    /// All selftests at the same moment, in one process. LocalSend and Quick Share
    /// send real files to a second peer on this machine; AirDrop checks its TLS channel.
    #[test]
    fn all_protocols_pass_their_selftests_at_the_same_time() {
        const APPLETS: [&str; 3] = ["airdrop", "localsend", "quickshare"];
        for round in 0..3 {
            let start = std::sync::Barrier::new(APPLETS.len());
            let failed: Vec<&str> = std::thread::scope(|scope| {
                APPLETS
                    .map(|applet| {
                        let start = &start;
                        let run = scope.spawn(move || {
                            start.wait();
                            dispatch(applet, vec!["--selftest".into()])
                        });
                        (applet, run)
                    })
                    .into_iter()
                    .filter_map(|(applet, run)| {
                        (run.join().ok().flatten() != Some(ExitCode::SUCCESS)).then_some(applet)
                    })
                    .collect()
            });
            assert!(failed.is_empty(), "round {round}: {failed:?}");
        }
    }
}
