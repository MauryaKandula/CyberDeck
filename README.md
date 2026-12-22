<p align="center"><img src="crates/rf-app/assets/cyberdeck-wordmark.svg" width="280" alt="CyberDeck"></p>

# CyberDeck for Windows

A Windows x64 desktop file manager with a dark teal interface, violet tabs and independent split panes. Browse drives, navigate by keyboard, preview documents and organize files by date. CyberDeck is an independent MIT-licensed project based on [RustyFiles 1.3.2](https://github.com/gelenmedya/rustyfiles/tree/2916fe123fb08b455ebc0698363e7d6c8fc4a197).

**Developer preview.** Evaluate with disposable copies. File operations change real data. Windows permissions apply. Keep Explorer available and leave system defaults unchanged. A signed stable installer is pending.

## Build the desktop app

Use Windows x64, PowerShell 7, Git, Rust with the x86_64-pc-windows-msvc toolchain, Visual Studio 2022 C++ build tools and a Windows SDK including rc.exe. The first build downloads locked Rust dependencies. Allow plenty of space for Cargo's compilation cache.

~~~powershell
git clone https://github.com/MauryaKandula/CyberDeck.git
Set-Location CyberDeck
pwsh -NoProfile -File ./Build-CyberDeck.ps1 -Test
~~~

The command runs core, Windows transfer and selected application tests, builds an optimized executable and writes a fresh folder, portable ZIP and SHA-256 file under dist. Omit -Test for a build only. Use -Offline with a populated Cargo cache. The Cargo target retains its upstream internal name. Launch **CyberDeck.exe** from the generated folder, or extract the entire ZIP first. Settings reside under %LOCALAPPDATA%\CyberDeck\RustPreview.

## Prepare a Windows installer for testing

Build the portable output first. Keep its folder and matching ZIP together. With the WiX 5.0.2 command-line tool, pass the actual paths to the generated directory and wix.exe.

~~~powershell
pwsh -NoProfile -File ./Package-CyberDeck.ps1 -PortableDirectory $portableDirectory -Wix $wixExe
~~~

The script builds a per-user MSI with a CyberDeck Start menu shortcut and writes a SHA-256 manifest. It checks the product name, version, installation scope, absence of custom actions and services, and all five payload hashes against the portable directory and ZIP. Matching hashes establish consistency across these local files. They do not authenticate a publisher.

This unsigned installer is for disposable Windows VM testing only. Snapshot the guest first. Test install, launching, repair, upgrade and uninstall, then revert the guest. The packaging script never installs the MSI.

## Archive writes

The build tests include archive collision checks. When creating, converting or editing an archive, existing .part files are treated as user data. Selected downloads can therefore be included in an archive. Review your selection before sharing it. If a destination becomes occupied during creation, inspect the existing file before retrying. Avoid editing the same archive from multiple apps.

## Recovering a transfer

A file at an unfinished destination may have changed since the interruption. Review any new conflict prompt before choosing Replace. Keep Both preserves the existing file. Cancel at this prompt leaves the recovery journal available. When no prompt handler is present the engine chooses Keep Both. Restarting a large unfinished transfer may require enough space to copy that file again.

For native copy-based moves, CyberDeck opens both files against concurrent writes and compares their contents. It removes each matching source through the handle it checked. This adds read traffic to cross-volume moves. Direct renames on one volume keep their existing behavior.

Close editors before moving files. If another program has either file open for writing during verification, the source stays in place and the copy may also remain. Compare both before retrying. Cancellation can leave a partially moved batch because verified files finish individually. Keep backups. Full installer and system integration testing remain open.

For native copy-based moves, verification includes named file streams such as NTFS alternate data streams. A missing or changed stream leaves the source in place. The verifier also keeps the source if it cannot read the stream list or protect all streams within its resource limits (256 named streams per file and a 1 MiB inventory). Avoid changing streams during a move. The check covers file streams only. Directory streams and shell-managed transfers require separate validation.

## Navigate

| Action | Shortcut |
| --- | --- |
| Enter a folder path | Ctrl+L |
| Parent folder | Alt+Up |
| Back or forward | Alt+Left or Alt+Right |
| Split the active view | Ctrl+Shift+D |
| Copy the selection to the opposite pane | Shift+F5 |

A folder argument sets the starting location. You can navigate above it and browse other accessible drives. This build launches the file manager independently. The upstream system installer, updater, dock startup and default folder registration are outside this preview. Some companion tools are unavailable.

## Project status

See [changes and validation](CHANGELOG.md), [contributing](CONTRIBUTING.md), [privacy](PRIVACY.md) and [security](SECURITY.md). This repository contains inherited components and design notes. Their presence does not establish feature parity or testing on other platforms.

CyberDeck changes are under the [MIT license](LICENSE). Original RustyFiles code is copyright Özer Güzel and retains its [MIT notice](UPSTREAM-LICENSE.txt). Third-party components retain their licenses. [Dependency inventory](DEPENDENCIES.txt) covers the Windows build. The notice audit is incomplete.
