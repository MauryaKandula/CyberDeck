//! Window-only entry point. Avoid running installer hooks, default-folder registration,
//! shared IPC, global key hooks, startup tasks or background update checks.
use super::*;
use std::sync::OnceLock;

pub(crate) static RUNNING: OnceLock<bool> = OnceLock::new();

pub fn run() {
    // Media workers communicate over pipes with the main file manager. Handle only
    // these one-shot jobs here, never the shell host, elevation or updater verbs.
    let arg = std::env::args_os().nth(1);
    let verb = arg.as_deref().and_then(|a| a.to_str());
    if video_thumb_helper::is_arg(verb) { std::process::exit(video_thumb_helper::run()); }
    if convert_audio::is_arg(verb) {
        std::process::exit(convert_audio::run(&std::env::args().skip(2).collect::<Vec<_>>()));
    }
    if convert_video_helper::is_arg(verb) {
        std::process::exit(convert_video_helper::run(&std::env::args().skip(2).collect::<Vec<_>>()));
    }
    if convert_table::is_arg(verb) {
        std::process::exit(convert_table::run(&std::env::args().skip(2).collect::<Vec<_>>()));
    }
    if verb == Some(convert_cli::HEIF_WORKER_ARG) {
        std::process::exit(convert_cli::run_heif_worker(&std::env::args_os().skip(2).collect::<Vec<_>>()));
    }
    if verb == Some(convert_cli::ARG) {
        std::process::exit(convert_cli::run(&std::env::args().skip(2).collect::<Vec<_>>()));
    }
    // Only the starting location belongs to the launch request. Every pane can
    // navigate elsewhere, including Up, drive roots and UNC shares.
    let args: Vec<_> = std::env::args_os().skip(1).collect();
    let selection = select_arg(&args.iter().map(|s| s.to_string_lossy().into_owned()).collect::<Vec<_>>());
    let folder = if let Some(target) = selection {
        let path = std::path::absolute(target).unwrap_or_else(|_| std::process::exit(2));
        *workspace::START_SELECT.lock().unwrap() = path.file_name().map(|s| s.to_string_lossy().into_owned());
        Some(path.parent().unwrap_or(&path).to_path_buf())
    } else {
        match args.as_slice() {
            [] => None,
            [path] if !path.is_empty() && !path.to_string_lossy().starts_with('-') =>
                Some(std::path::absolute(path).unwrap_or_else(|_| std::process::exit(2))),
            _ => std::process::exit(2),
        }
    };
    let review = std::env::var_os("CYBERDECK_REVIEW").as_deref() == Some(std::ffi::OsStr::new("1"));
    RUNNING.set(review).expect("one startup");
    rf_win::window::set_app_id("CyberDeck.RustPreview");
    install_panic_log();
    rf_win::fp_guard::install();
    rf_win::shell::suppress_critical_error_dialogs();
    rf_win::thumbs::keep_gdiplus_alive();
    fast_start::before_app(true);
    // Do profile IO before GPUI's UI loop. Settings::load applies the theme and
    // locale, but startup services remain off in this distribution.
    let prefs = settings::Settings::load();
    let saved_tags = tags::load();
    if let Some(profile) = settings::app_dir() {
        rf_win::fastcopy::set_journal_dir(profile.join("jobs"));
        rf_win::foldersize::shared_cache().persist(profile.join("foldersizes.bin"));
    }
    gpui_kit::application().with_assets(gpui_kit::assets::AllAssets).run(move |cx| {
        rf_win::shell::mark_ui_thread();
        gpui_kit::init(cx);
        cx.set_global(prefs);
        rf_core::sort::set_turkish_collation(rf_win::encoding::user_locale_is_turkish());
        rf_core::sort::set_char_collator(rf_win::collate::compare_chars);
        if !rf_win::encoding::user_locale_is_turkish() {
            rf_core::textload::set_locale_hint(None);
        }
        settings::apply_component_theme(cx);
        settings::prewarm_icon_pack(cx);
        cx.set_global(saved_tags);
        cx.set_global(stopped_drives::StoppedDrives::default());
        let ops = cx.new(status_center::Ops::new);
        cx.observe(&ops, |ops, cx| {
            status_center::sync_popup(&ops, cx);
            status_center::sync_taskbar(&ops, cx);
        }).detach();
        cx.set_global(status_center::OpsGlobal(ops));
        actions::rebind(cx);
        cx.on_keyboard_layout_change(actions::rebind).detach();
        keymap_editor::init(cx);
        theme::follow_system_accent(cx);
        cx.set_quit_mode(gpui_kit::QuitMode::Explicit);
        // Preserve the upstream transfer drain on close, even without the tray.
        cx.on_window_closed(move |cx, id| {
            workspace::save_closed_placement(id, cx);
            last_window::settle(cx, false);
        }).detach();
        cx.spawn(async move |cx| {
            let _ = cx.update(|cx| {
                if !open_main_window_made(folder.map(Location::Path), None, None, cx) {
                    std::process::exit(4);
                }
                fast_start::remember(cx);
                status_center::offer_resume(cx);
                cx.activate(true);
            });
        }).detach();
    });
}
