# Bloodline

A native macOS terminal written in [Blood](https://blood-lang.org). Command blocks, a completion menu, splits and tabs in one 4.7 MB binary.

![A failed command marked red in its own block](docs/blocks.png)

## What it does

- **Command blocks.** Every command and its output is one block with an exit code and a duration. Jump between failed ones, copy the output, filter it, bookmark it, run it again.
- **Completion menu.** Tab in zsh opens a list with descriptions. Type to filter, Enter picks. Your own zsh completions and plugins keep working.
- **A command line you can edit.** Click to move the cursor, select with Shift or the mouse, undo, add lines. It is still the line editor of zsh.
- **Splits.** Type into all splits of a tab at once.
- **Tabs on top or on the left.** Tabs, splits and folders come back at the next start.
- **Palette and history search.** Cmd+P for actions and saved commands, Cmd+R for history.
- **Blocks on the other side of ssh.** Cmd+Shift+E at the prompt turns them on in ssh, docker, su or a nested shell. No files are made there.
- **Notifications** when a long command ends in the background, and a **global hotkey** to show or hide the window.
- **Themes and settings** in one TOML file, applied without a restart.

No account, no AI, no telemetry. The program itself never asks for network access: `run` in [main.blood](main.blood) lists its effects, and `std.sys.Net` is not among them.

| | |
|---|---|
| ![Completion menu](docs/menu.png) | ![Typing into all splits](docs/splits.png) |
| Tab opens a menu with descriptions | One keyboard, all splits |

## Build

You need macOS 15 or later on Apple silicon, [Blood](https://github.com/anomalyco/blood) 0.0.28 and Clang 16 or later.

```sh
git clone https://github.com/blazee5/bloodline
cd bloodline
sh app/build.sh
open Bloodline.app
```

The script also leaves a plain `./bloodline` binary, which takes a command to run: `./bloodline -- htop`. Notifications need `Bloodline.app`. The app is signed ad hoc, so it is meant for the machine that built it.

## Keys

| Keys | Action |
|---|---|
| Cmd+T, Cmd+D, Cmd+Shift+D | New tab, split right, split down |
| Cmd+Opt+I | Type into all splits |
| Cmd+P, Cmd+R, Cmd+F | Palette, history, find |
| Cmd+Up, Cmd+Down | Previous and next block |
| Cmd+Shift+Up, Cmd+Shift+Down | Previous and next failed command |
| Cmd+Shift+F | Filter the output of a block |
| Cmd+Shift+R | Run the command again |
| Cmd+Shift+L | Tabs on the left or on top |
| Cmd+, | Settings |

`bloodline --help` has the full list.

## Shells

| | zsh | bash | fish |
|---|---|---|---|
| Blocks, exit codes, durations | yes | yes | yes |
| Mouse and Mac keys in the command line | yes | no | no |
| Completion menu | yes | no | no |

Bloodline adds its hooks when it starts a shell. It does not change your `.zshrc`.

## Numbers

Measured on an Apple M5 Pro, version 0.12.0:

- **Output:** 139 MB/s, the median of six runs, 120 MiB of colored text through a real PTY.
- **Size:** 4.7 MB binary, 7,314 lines of Blood and 5,005 lines of tests.
- **Tests:** 151, among them sessions in a real zsh and bash.

## Status

Young software on a pre-alpha language. One window per process, no key bindings of your own yet, no Intel, Linux or Windows builds.

## License

[MIT](LICENSE)
