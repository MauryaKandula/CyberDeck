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

The command runs core and selected application tests, builds an optimized executable and writes a fresh folder, portable ZIP and SHA-256 file under dist. Omit -Test for a build only. Use -Offline with a populated Cargo cache. The Cargo target retains its upstream internal name. Launch **CyberDeck.exe** from the generated folder, or extract the entire ZIP first. Settings reside under %LOCALAPPDATA%\CyberDeck\RustPreview.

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
