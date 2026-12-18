<div align="center">

# MATRIX Header

**A fast, themeable, pure-bash header and prompt for Termux.**
Matrix rain intro, gradient logo, live system panel with color-coded progress bars.

![shell](https://img.shields.io/badge/shell-bash-4EAA25?logo=gnubash&logoColor=white)
![platform](https://img.shields.io/badge/platform-Termux%20%7C%20Android-3DDC84?logo=android&logoColor=white)
![deps](https://img.shields.io/badge/dependencies-none%20required-brightgreen)
![license](https://img.shields.io/badge/license-MIT-blue)

</div>

---

## Preview

```
 ███╗   ███╗ █████╗ ████████╗██████╗ ██╗██╗  ██╗
 ████╗ ████║██╔══██╗╚══██╔══╝██╔══██╗██║╚██╗██╔╝
 ██╔████╔██║███████║   ██║   ██████╔╝██║ ╚███╔╝
 ██║╚██╔╝██║██╔══██║   ██║   ██╔══██╗██║ ██╔██╗
 ██║ ╚═╝ ██║██║  ██║   ██║   ██║  ██║██║██╔╝ ██╗
 ╚═╝     ╚═╝╚═╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝╚═╝╚═╝  ╚═╝
 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ░ secure shell · 02:04 ░

  USER    │ root@termux
  DEVICE  │ TECNO CK7n · Android 14
  TIME    │ Fri 18 Dec 2026  02:04
  UPTIME  │ 3d 4h 12m
  BATTERY │ 38% CHARGING          ████░░░░░░░░  38%
  RAM     │ 2100M / 6000M         ████░░░░░░░░  35%
  STORAGE │ 62G / 110G            ██████░░░░░░  56%
  IP      │ 192.168.1.24
  VPN     │ Tailscale 100.x.x.x

┌──[MATRIX]─[~/projects]─ git main ✔
└──╼ ❯
```

In a real terminal every line has its own color, the logo is a dark-to-bright gradient, and bars switch green, yellow or red as they fill.

## Features

| Feature | Details |
|---|---|
| Matrix rain intro | Short falling-code animation, then the logo. Toggle with `mxrainoff`. |
| Gradient logo | Built-in MATRIX block logo, or any text through figlet fonts. |
| Live info panel | User, device, time, uptime, battery, RAM, storage, IP. |
| Progress bars | Color-coded by load: green under 60%, yellow under 85%, red above. |
| Security row | Optional Tailscale, ADB and Frida status for reverse-engineering setups. |
| Smart prompt | Current folder, git branch, and a green or red status for the last command. |
| 5 themes | green, red, blue, purple, gold. |
| Control portal | Full interactive menu with emblem, theme swatches, backup, update and uninstall. |
| Fast and clean | Plain bash. No oh-my-zsh, no shell change, easy uninstall. |

## Install

```bash
pkg install -y curl
curl -fsSL https://raw.githubusercontent.com/Matrix1999/matrix-termux-header/main/matrix-install.sh | bash
exec bash
```

Or clone it:

```bash
pkg install -y git
git clone https://github.com/Matrix1999/matrix-termux-header.git
bash matrix-termux-header/matrix-install.sh
exec bash
```

For the battery line, also run `pkg install termux-api` and install the Termux:API app. Without it the script tries the system battery file and skips the line if unreadable.

## The Portal

Type **`mx`** (or `mhelp`, or `matrix`) to open the full control center. Every menu is numbered: type a number and press Enter. Type `0` (or `q`) to go back.

```
        ▄▄▄████████▄▄▄
      ▄██▀▀▀      ▀▀▀██▄
     ██▀  ██▄      ▄██  ▀██
     ██   ██ ▀█▄▄█▀ ██   ██
     ██   ██   ▀▀   ██   ██
      ██▄ ▀▀        ▀▀ ▄██
       ▀██▄▄        ▄▄██▀
          ▀▀██▄▄▄▄██▀▀
             ▀▀██▀▀
   ◢◤ M A T R I X   P O R T A L ◥◣  v1.1
 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  name MATRIX │ theme green │ rain on │ panel on
 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  [1]  Appearance
  [2]  Startup
  [3]  Tools
  [4]  System info
  [5]  Commands
  [6]  Update
  [7]  About
  [8]  Uninstall
  [0]  Exit

  Select an option (0-8) ❯
```

| Menu | What you can do |
|---|---|
| Appearance | Change the header name, pick a color theme with swatches, choose the logo font |
| Startup | Toggle the rain intro, the info panel and the security row |
| Tools | Replay the intro, preview the banner, back up, restore or reset settings |
| System info | Live device, memory, storage and network details |
| Commands | Quick reference for every command |
| Update | Pull the latest version from GitHub and restart the shell |
| About | Version, repo and config location |
| Uninstall | Remove everything after typing UNINSTALL to confirm |

## Commands

| Command | What it does |
|---|---|
| `mxname TEXT` | Change the header text |
| `mxtheme green\|red\|blue\|purple\|gold` | Switch color theme |
| `mxfont NAME` | Logo font for custom names: big, slant, standard, small, shadow, block, banner, script |
| `mxrain` | Replay the intro |
| `mxrainon` / `mxrainoff` | Enable or disable the intro |
| `mxpanel 0\|1` | Hide or show the info panel |
| `mx` / `mhelp` / `matrix` | Open the full portal |
| `mxhelp` | Short command list |

Settings are stored in `~/.matrix/config`:

```bash
NAME="MATRIX"
THEME="green"
FONT="matrix"
RAIN="1"
PANEL="1"
SECURITY="1"
```

## Uninstall

```bash
bash matrix-install.sh --uninstall
```

This removes `~/.matrix`, the `.hushlogin` file, and the block it added to `~/.bashrc`.

## How it works

1. The installer writes `~/.matrix/matrix.sh` and a default config.
2. It adds one sourced block to `~/.bashrc`, marked with `MATRIX HEADER` comments so it can be removed cleanly.
3. On each new interactive shell it plays the intro once and prints the banner. Child shells do not repeat it.
4. System data comes from `/proc`, `df`, `getprop` and `ip`, with no network calls at startup.

## License

MIT
