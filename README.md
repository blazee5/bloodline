# Bloodline

A native terminal for macOS, Linux and Windows, written in [Blood](https://blood-lang.org). Command blocks, a completion menu, splits, tabs and an assistant that works in your terminal, in one small binary.

![A failed command marked red in its own block](docs/blocks.png)

## What it does

- **Command blocks.** Every command and its output is one block with an exit code. The time it took stands right after the command and counts while it runs. Jump between failed ones, copy the output, filter it, bookmark it, run it again.
- **Completion menu.** Tab in zsh opens a list with descriptions. Type to filter, Enter picks. Your own zsh completions and plugins keep working.
- **A command line you can edit.** Click to move the cursor, select with Shift or the mouse, undo, add lines. It is still the line editor of zsh.
- **Claude that works in your terminal.** Cmd+I (Ctrl+Shift+I) opens a talk over the terminal, Esc goes back, and it works on. While it asks something, Esc means no. Or type what you need right at the prompt and press Cmd+Enter (Ctrl+Enter). It reads the files, runs commands in your own shell, edits the code, checks the result and goes on until it is done. Each command is there with its output, each change with the lines before and after. A failed command has a Fix button, and `!` in the talk runs a command of your own. The settings can put the talk beside the terminal. By default it only looks around in the folder by itself and asks before everything else, with the command or the change in front of you. "On its own" lets it work without questions, except for dangerous things such as `rm -rf`, `sudo` or a forced push, changes outside of the folder and places of keys.

![Claude has run a failed test, fixed the code and run the test again](docs/claude.png)

- **Splits.** Type into all splits of a tab at once.
- **Tabs on top or on the left.** Tabs, splits and folders come back at the next start.
- **Palette and history search.** One key for actions and saved commands, one for history.
- **Blocks on the other side of ssh.** Cmd+Shift+E (Ctrl+Shift+Alt+E) at the prompt turns them on in ssh, docker, su or a nested shell. No files are made there.
- **Notifications** when a long command ends in the background (Linux needs `notify-send`, on Windows the taskbar button flashes), and a **global hotkey** on macOS and Windows to show or hide the window.
- **Settings in a window**: theme, font, tabs, notifications, Claude and saved commands. Every change applies at once and is kept in one TOML file, where your own themes go too.

No account and no telemetry. The program itself never asks for network access: `run` in [main.blood](main.blood) lists its effects, and `std.sys.Net` is not among them.

Claude works through [Claude Code](https://claude.com/claude-code), which you install and sign in to yourself. Bloodline starts your `claude` program when you send the first message, never before, and does not read its keys. What you write, the last commands, the output of the last one and the files it reads then go to Anthropic under your own account. Files that usually hold keys, such as `.env` or `~/.ssh`, are opened only after a yes, and commands that look like they hold a key are left out. Nothing is sent until you write there, press Fix or give it the typed line.

These rules read the text of a command, they are not a sandbox. A script that Claude runs can do whatever you can, and a search through the folder can show a line of any file in it. Use "On its own" where you would let a script run.

| | |
|---|---|
| ![Completion menu](docs/menu.png) | ![Typing into all splits](docs/splits.png) |
| Tab opens a menu with descriptions | One keyboard, all splits |

<img src="docs/settings.png" width="560" alt="The settings window: themes, font, tabs, switches and Claude">

## Download

Builds are on the [releases page](https://github.com/blazee5/bloodline/releases/latest).

- **macOS** 15 or later, Apple silicon: open the dmg and drag Bloodline to Applications. The app is not signed by an Apple developer, so macOS stops the first start. Open System Settings, Privacy & Security, and click Open Anyway.
- **Linux**, x86-64 or arm64, glibc 2.35 or later (Ubuntu 22.04, Debian 12, Fedora 36), a Vulkan driver: unpack the archive and run `sh install.sh`. It puts the program, its icon and a menu entry into `~/.local`.
- **Windows** 10 or 11, x86-64: unpack the zip and start `bloodline.exe`. The program is not signed, so SmartScreen asks before the first start. If Windows says that `VCRUNTIME140.dll` is missing, install the [Visual C++ Redistributable](https://aka.ms/vs/17/release/vc_redist.x64.exe).

An x86-64 processor needs AVX2, which means 2013 or later for Intel and 2015 or later for AMD.

## Build

You need [Blood](https://github.com/anomalyco/blood) 0.0.28 and Clang 16 or later.

```sh
git clone https://github.com/blazee5/bloodline
cd bloodline
```

**macOS 15 or later on Apple silicon**

```sh
sh app/build.sh
open Bloodline.app
```

The script also leaves a plain `./bloodline` binary, which takes a command to run: `./bloodline -- htop`. Notifications need `Bloodline.app`. An app you build yourself starts without questions. `sh app/dmg.sh` makes `bloodline-<version>-macos-arm64.dmg`.

**Linux, Wayland or X11, x86-64 or arm64**

```sh
sh app/linux.sh
```

This makes `bloodline-<version>-linux-<arch>.tar.gz`. The build needs the development files of Wayland, xcb, xkbcommon, FreeType, HarfBuzz and Fontconfig, and [wgpu-native](https://github.com/gfx-rs/wgpu-native/releases) 29 in `/usr/local`. [build.yml](.github/workflows/build.yml) has the exact list.

**Windows 10 or 11, x86-64**

```powershell
./app/windows.ps1
```

This makes `bloodline-<version>-windows-x86_64.zip`. The build needs the C++ tools of Visual Studio, a Windows SDK, Clang 16 or later in `PATH` and PowerShell 7. The script patches one header in a copy of a Blood package, [the reason is here](https://github.com/anomalyco/blood/issues/214). It is tested on Windows Server 2025, Windows 10 is not tested yet. `./app/windows.ps1 -Test` runs the tests, they need Git for Windows in `C:\Program Files\Git`. Windows does not tell a terminal that a program hides what is typed, so do not type a password into all splits there.

## Keys

| macOS | Linux and Windows | Action |
|---|---|---|
| Cmd+T | Ctrl+Shift+T | New tab |
| Cmd+D, Cmd+Shift+D | Ctrl+Shift+D, Ctrl+Shift+Alt+D | Split right, split down |
| Cmd+Opt+I | Ctrl+Alt+I | Type into all splits |
| Cmd+P, Cmd+R, Cmd+F | Ctrl+Shift+P, R, F | Palette, history, find |
| Cmd+I | Ctrl+Shift+I | Claude over the terminal |
| Cmd+Enter | Ctrl+Enter | Give the typed line to Claude |
| Cmd+Up, Cmd+Down | Ctrl+Shift+Up, Down | Previous and next block |
| Cmd+Shift+Up, Down | Ctrl+Shift+Alt+Up, Down | Previous and next failed command |
| Cmd+Shift+F | Ctrl+Shift+Alt+F | Filter the output of a block |
| Cmd+Shift+R | Ctrl+Alt+R | Run the command again |
| Cmd+Opt+Arrows | Alt+Shift+Arrows | Go to another split |
| Cmd+Shift+Enter | Ctrl+Shift+Enter | Zoom the split |
| Cmd+Shift+L | Ctrl+Shift+Alt+L | Tabs on the left or on top |
| Cmd+, | Ctrl+, | Settings |

The rule: Cmd is Ctrl+Shift, Cmd+Shift is Ctrl+Shift+Alt. A few keys differ because the desktop already uses them. Plain Ctrl keys stay with your programs. `bloodline --help` has the full list for your system.

## Shells

| | zsh | bash | fish | PowerShell |
|---|---|---|---|---|
| Blocks, exit codes, durations | yes | yes | yes | yes |
| Mouse and system keys in the command line | yes | no | no | no |
| Completion menu | yes | no | no | no |

Bloodline adds its hooks when it starts a shell. It does not change your `.zshrc` or your PowerShell profile.

## Numbers

Measured on an Apple M5 Pro with macOS, version 0.12.0. Size and tests are for 0.15.0:

- **Output:** 139 MB/s, the median of six runs, 120 MiB of colored text through a real PTY.
- **Size:** 5.6 MB binary, 12,850 lines of Blood and 6,887 lines of tests.
- **Tests:** 214, among them sessions in a real zsh, bash and PowerShell.

## Status

Young software on a pre-alpha language. One window per process, no key bindings of your own yet, no builds for Intel Macs. Bloodline talks to Claude through the control protocol of Claude Code, which is not documented and can change with its updates. It was tested with Claude Code 2.1.358.

## License

[MIT](LICENSE). The builds contain the work of others, their licenses are in [THIRD-PARTY.txt](app/THIRD-PARTY.txt).
