#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

fn main() {
    #[cfg(not(windows))]
    rf_app::main();
    #[cfg(windows)]
    {
        // Only the binary entry point changes process environment, before workers start.
        let Some(root) = std::env::var_os("LOCALAPPDATA").map(std::path::PathBuf::from)
            .filter(|p| p.is_absolute()) else { std::process::exit(2) };
        let profile = if std::env::var_os("CYBERDECK_REVIEW").as_deref() == Some(std::ffi::OsStr::new("1")) {
            // No contact with a previous session. Refuse an existing directory.
            let tmp = std::env::temp_dir().join(format!("CyberDeck-review-{}", std::process::id()));
            if !tmp.is_absolute() || std::fs::create_dir(&tmp).is_err() { std::process::exit(3); }
            tmp
        } else {
            root.join("CyberDeck").join("RustPreview")
        };
        if std::fs::create_dir_all(&profile).is_err() { std::process::exit(3); }
        // SAFETY: main is still single-threaded. The Windows process environment is
        // private to this process and its children. No global settings are changed.
        unsafe {
            std::env::set_var("RUSTYFILES_CONFIG_DIR", &profile);
            std::env::set_var("RUSTYFILES_MULTI_INSTANCE", "1");
            std::env::set_var("RUSTYFILES_LOOK_INSTANCE", format!("CyberDeck-{}", std::process::id()));
        }
        rf_app::cyberdeck::run();
    }
}
