# dotfiles

Every config here is symlinked into `$HOME`, so editing a dotfile in place
edits this repo. Commit and push when you're done. Works on macOS and on Arch
Linux (EndeavourOS, i3 on X11): `install.sh` links the shared configs on both
and the OS-specific ones on each.

## Fresh Mac

```sh
xcode-select --install
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
git clone git@github.com:baljinnyamday/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --brew --tools   # symlink configs, brew bundle, then claude / uv / cursor-agent
./macos.sh                    # key repeat, dock, finder defaults
```

## Fresh Arch / EndeavourOS

```sh
sudo pacman -S --needed git github-cli yay   # yay comes from EndeavourOS's repo; on plain Arch, build it from the AUR
gh auth login
gh repo clone baljinnyamday/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh --pacman --tools   # symlink configs, Pacfile (pacman + AUR), npm globals, VS Code extensions, then claude / uv / cursor-agent
```

`Pacfile` is the Brewfile's Arch counterpart; its header lists what was swapped
or left out. The npm globals and VS Code extensions still come from the
Brewfile, so those lists stay in one place.

Both: fill in `~/.gitconfig.local` (name, email, signing key) and put any
machine-specific env, such as a work package index or tokens, in
`~/.zshrc.local`. Neither file is tracked.

## What's here

| Path | Linked to | Notes |
|---|---|---|
| `zsh/` | `~/.zshrc`, `~/.zshenv` | starship, zoxide, fzf, direnv, nvm, pnpm, bun, uv. Starts in ~0.1s: nvm loads on first use, completions rescan hourly (`rm ~/.zcompdump && reload` to force) |
| `git/` | `~/.gitconfig`, `~/.config/git/ignore`, `~/.config/git/os.gitconfig` | delta pager, zdiff3, identity from `~/.gitconfig.local`; gpg and gh paths from `os-darwin` / `os-linux.gitconfig` |
| `aerospace/` | `~/.aerospace.toml` | i3-style tiling, see keys below |
| `ghostty/` | `~/.config/ghostty/config` | Catppuccin Mocha, JetBrainsMono Nerd Font, drop-down quick terminal. cmux reads it too |
| `cmux/` | `~/.config/cmux/cmux.json` | Warp-style vertical tabs on top of Ghostty, ctrl+tab cycles the sidebar, cmd+hjkl moves between splits |
| `starship/` | `~/.config/starship.toml` | gruvbox powerline prompt |
| `tmux/` | `~/.tmux.conf` | no plugins, Catppuccin status bar on top, popups for lazygit/claude/sessions |
| `lazygit/` | `~/Library/Application Support/lazygit/config.yml`, Linux `~/.config/lazygit/config.yml` | delta diffs, Cursor as editor, claude + gh custom commands |
| `nvim/` | `~/.config/nvim` | |
| `yazi/keymap.toml` | `~/.config/yazi/keymap.toml` | `z` jumps with zoxide, `Z` with fzf (yazi's defaults swapped) |
| `linux/i3/` | `~/.config/i3` (Linux) | i3 + i3blocks + their scripts: AeroSpace's part, see Linux extras |
| `linux/rofi/`, `linux/dunst/` | `~/.config/rofi`, `~/.config/dunst/dunstrc` | launcher / power menu, notifications |
| `linux/polybar/` | `~/.config/polybar` | the top bar, hidden until super-shift-/, and its module scripts |
| `linux/flameshot/` | `~/.config/flameshot/` (copied once, not linked) | captures through X11, since the screenshot portal has no backend on i3; no help overlay |
| `linux/xprofile`, `linux/xinitrc` | `~/.xprofile`, `~/.xinitrc` | session env read by LightDM (Qt apps follow the GTK theme); `xinitrc` only for `startx` |
| `linux/gtk/` | `~/.config/gtk-{3,4}.0/settings.ini` | Arc-Dark; nwg-look edits these through the symlinks. Dark mode itself is the `color-scheme` gsetting, set by install.sh |
| fontconfig's `10-sub-pixel-rgb.conf` | `~/.config/fontconfig/conf.d/` (linked by install.sh) | sharper text: RGB subpixel smoothing, for a normal landscape LCD. Delete the link to undo |
| `linux/copyq/` | `~/.config/copyq/` (copied once, not linked) | CopyQ settings and commands, incl. the ctrl-shift-v menu. History stays local |
| `linux/bin/` | `~/.local/bin/` (Linux) | `pbcopy` / `pbpaste` over xclip or wl-clipboard, so every `\| pbcopy` here works unchanged; `stale` lists apps still running binaries an update replaced; `agent-screen` gives an AI agent a screen of its own, see Linux extras; `librepods-open` shows the LibrePods (AirPods) window; AirPods setup and the hi-res mic build are in `linux/LIBREPODS.md` |
| `linux/applications/` | `~/.local/share/applications/` | the LibrePods launcher entry, pointed at `librepods-open`. LibrePods crashes without a tray and opens its window only from the tray icon, so the script starts snixembed and restarts LibrePods |
| `linux/keyd.conf` | `/etc/keyd/default.conf` (opt-in) | Caps Lock: tap Esc, hold Ctrl, see Linux extras |
| `linux/xorg-keyrepeat.conf` | `/etc/X11/xorg.conf.d/10-keyrepeat.conf` (copied with sudo) | key repeat matching `macos.sh`: 250 ms, then 60 a second |
| `bin/` | `~/.local/bin/` | every file gets linked, so a new script only needs `./install.sh`. `claude-in <folder>` (new cmux tab, or a Ghostty window outside cmux), `link-agent-docs [dir]`, `tmux-sessionizer [dir]`, plus the longer commands listed in `zsh/ALIASES.md` (`cc*` pipeline, `ship`, `wrm`, fzf pickers) |
| `Brewfile` | | refresh with `brew bundle dump --force --describe` |
| `Pacfile` | | Arch packages, `./install.sh --pacman`; lines after `[aur]` go through yay |
| `macos.sh` | | `defaults write` settings |

## Linux extras

i3 (`linux/i3/config`) plays AeroSpace's part. On top of EndeavourOS's i3 defaults:

| Key / command | Action |
|---|---|
| super-enter | Ghostty, on the current workspace (xfce4-terminal until Ghostty is installed) |
| super-w | page W, an empty letter workspace |
| super-c / m / i / o / g / t / n / y | app pages, like AeroSpace's alt-letter: Claude / Slack / Cursor / Outlook / Gmail / Teams / Notion / YouTube. Jumps to the app, or starts it on its page. Claude and the mail, Teams, Notion and YouTube pages are Chrome `--app` windows |
| super-shift-w / c / m / i / o / g / t / n / y | move the focused window to that page |
| super-b | Zen, the default browser, on the current workspace (alt-b opens Chrome on the Mac) |
| super-e / s | i3's toggle split / stacking, as on the Mac; super-/ and super-, also work (tiles / accordion) |
| super-shift-r | restart i3, which rereads the config |
| super-shift-d / f | window switcher (rofi) / Thunar |
| super-shift-s | flameshot: select an area, copied to the clipboard as soon as you let go; works over open app menus |
| super-shift-/ | show or hide the top bar: workspaces, now playing, date, updates, keyboard layout, Bluetooth (click: Overskride), Wi-Fi (click: nmtui), volume, CPU, GPU, RAM, disk, do not disturb, tray |
| volume keys | change the volume with a popup showing the level; super for 1% steps |
| super-\` | drop-down Ghostty, an i3 scratchpad (Ghostty's own quick terminal needs Wayland) |
| ctrl-shift-v | CopyQ clipboard history (Maccy) |
| Print | flameshot: select an area, annotate, copy or save |
| `sysup` | `yay -Syu`, remove orphans, then `stale` |
| `stale` | apps still running replaced binaries: restart them, or reboot after big updates |
| `caff [cmd]` | keep the machine awake (`systemd-inhibit`) |

Zen's shortcuts are linked from `linux/zen/`: ctrl-b compact mode (hides the sidebar), ctrl-s bookmarks sidebar, ctrl-1…9 tabs. Change them in Zen's settings and the repo file changes too. Add-ons, bookmarks and passwords aren't in the repo: sign in to a Mozilla account in Zen to sync them.

### A desktop for agents

`agent-screen` gives an AI agent its own invisible screen: a second X server (Xvnc on `:1`) with
its own pointer, keyboard focus and D-Bus. The agent clicks and types there while you keep using i3;
it can't move your mouse, take your focus or open a window on your screen.

| Command | Action |
|---|---|
| `agent-screen start` | start the screen (1280x800, openbox) |
| `agent-screen run zen-browser` | open an app on it; starts the screen if needed |
| `agent-screen view` | watch in a VNC window, or take over, e.g. to log in to something for the agent |
| `agent-screen stop` | close it and every app on it |

The agent drives it from its shell: `DISPLAY=:1 xdotool mousemove 400 300 click 1 type 'hello'` to act,
`DISPLAY=:1 maim shot.png` to see. Apps opened with `run` get their own home folder
(`~/.local/share/agent-desktop/home`), so their profiles don't collide with the copies you have open,
and their logins persist between runs. Your files are still reachable by full path. VNC listens only on
a socket in `$XDG_RUNTIME_DIR`, no network port. The Mac has no second screen: agents there use
`agent-desktop` (installed by agent-cli-tooling), which works apps through the accessibility tree
without moving your pointer.

Opt-in, both need root:

```sh
# Caps Lock: tap for Esc, hold for Ctrl, in every app and the TTY
sudo install -Dm644 linux/keyd.conf /etc/keyd/default.conf && sudo systemctl enable --now keyd
# compressed swap in RAM (macOS compresses memory by default; without it a runaway build freezes the box),
# zswap off (it caches in front of zram and defeats it), and earlyoom to close the biggest app before RAM
# runs out, never the session or remote access. zram starts at the next boot.
sudo pacman -S zram-generator earlyoom \
  && printf '[zram0]\nzram-size = ram / 4\ncompression-algorithm = zstd\n' | sudo tee /etc/systemd/zram-generator.conf \
  && echo 'w /sys/module/zswap/parameters/enabled - - - - N' | sudo tee /etc/tmpfiles.d/zswap-off.conf \
  && echo "EARLYOOM_ARGS=\"-r 3600 -n --avoid '(^|/)(init|systemd|Xorg|sshd|i3|lightdm|tailscaled|rustdesk|claude)\$'\"" \
     | sudo tee /etc/default/earlyoom && sudo systemctl enable --now earlyoom
# weekly mirror ranking near Singapore (keeps a backup of the current list)
sudo cp /etc/pacman.d/mirrorlist{,.bak} && printf -- '--save /etc/pacman.d/mirrorlist\n--protocol https\n--country SG,JP,HK,TW\n--latest 10\n--sort rate\n' \
  | sudo tee /etc/xdg/reflector/reflector.conf && sudo systemctl enable --now reflector.timer
```

**Per machine, not in the repo:** `~/.gitconfig.local`, `~/.zshrc.local`, `~/.XCompose` (Caps Lock
text snippets like your email; this repo is public), the wallpaper
(`~/Desktop/mt1.jpg`), the monitor layout `~/.screenlayout/monitor.sh` (make it with arandr), and the
mouse name in the `xinput` line of `linux/i3/config` (`xinput list` shows yours).

**Updating EndeavourOS** (learned the hard way on a year-old install):

- After a big `sysup`, run `stale` and restart what it lists, or reboot. An app still running its old
  binary can break against the new one: CopyQ's ctrl-shift-v menu hung until it was restarted.
- Don't blindly accept these `.pacnew` files, they'd drop local setup: `pacman.conf` ([endeavouros] and
  [multilib] repos), `locale.gen` (en_US, mn_MN), `lightdm.conf` (i3 session, autologin), `hosts`.
  Merge by hand instead of `pacdiff`.
- Read the AUR diff before building; the AUR has had malicious uploads. `slack` there is an unrelated
  CLI: the app is `slack-desktop`.

## AeroSpace keys

`alt` is the modifier.

| Key | Action |
|---|---|
| alt-enter | open cmux |
| alt-shift-enter | new Ghostty window |
| alt-h / j / k / l | focus window (wraps around) |
| alt-shift-h / j / k / l | move window |
| ctrl-alt-h / j / k / l | focus monitor |
| ctrl-alt-shift-h / l | move window to monitor |
| alt-1 … 9, alt-0 | workspace 1 … 9, 0 |
| alt-shift-1 … 0 | move window to workspace |
| alt-tab | previous workspace |
| alt-shift-tab | move workspace to next monitor |
| alt-n / c / s / t / o / w / e | Notion / Claude / Slack / Teams / Outlook / cmux / Cursor workspace, launches the app |
| alt-shift-n / c / s / t / o / w / e | move window to that app's workspace |
| alt-b | open Chrome |
| alt-f | fullscreen |
| alt-shift-space | toggle floating |
| alt-slash, alt-comma | tiles / accordion layout |
| alt-minus, alt-equal | shrink / grow |
| alt-r | resize mode: h/j/k/l, `=` balances, esc |
| alt-shift-q | close window |
| alt-shift-r | reload config |
| alt-shift-; | service mode: r flatten, f float, backspace close others, alt-shift-hjkl join |

## Terminal keys

**cmux** (vertical tabs, reads the Ghostty config)

| Key | Action |
|---|---|
| cmd-1 … 9 | jump to sidebar tab |
| ctrl-tab / ctrl-shift-tab | next / previous sidebar tab |
| cmd-n | new sidebar tab (workspace) |
| cmd-t | new tab inside the workspace |
| cmd-b | show / hide sidebar |
| cmd-shift-r | rename workspace |
| cmd-d / cmd-shift-d | split right / down |
| cmd-h / j / k / l | move between splits (only when the workspace is split, so cmd-h hide / cmd-k clear still work) |
| cmd-shift-enter | zoom split |
| cmd-shift-u | jump to the agent waiting for you |
| ctrl-cmd-shift-d | diff viewer |
| cmd-shift-w | close workspace |

**Ghostty** (horizontal native tabs; under AeroSpace each tab leaves an empty gap, [AeroSpace#68](https://github.com/nikitabobko/AeroSpace/issues/68), so prefer cmux or new windows)

| Key | Action |
|---|---|
| cmd-1 … 8, cmd-9 | jump to tab, last tab |
| ctrl-tab / ctrl-shift-tab | next / previous tab |
| cmd-shift-left / right | move tab |
| cmd-shift-r | rename tab |
| cmd-d / cmd-shift-d | split right / down |
| cmd-alt-arrows | move between splits |
| cmd-shift-enter | zoom split |
| ctrl-\` (anywhere) | drop-down quick terminal |

**tmux** (prefix is ctrl-b). For SSH and the plain-Ghostty fallback; inside cmux use workspaces and splits instead, see `zsh/ALIASES.md`

| Key | Action |
|---|---|
| prefix f | fzf session picker (`ts` outside cmux and tmux) |
| prefix w / s | tree of windows / sessions with preview |
| prefix g / C / t | popup lazygit / claude / scratch shell |
| prefix \| / - | split right / down in current folder |
| prefix h j k l, H J K L | move / resize panes (repeatable) |
| prefix tab, shift-tab | last window, last session |
| prefix < / > | move window left / right |
| prefix v | copy mode: v select, ctrl-v block, y copy |
| prefix X | kill session |
| prefix r | reload config |

**lazygit** extras (press `?` for everything)

| Where | Key | Action |
|---|---|---|
| files | ctrl-g | claude drafts the commit message, you edit it |
| branches | ctrl-v | claude reviews branch vs main |
| commits | ctrl-x | claude explains the commit |
| branches | S | push and open PR |
| branches | ctrl-n | check out an open PR |
| branches | D | delete branches merged into main |
| diff | \| | cycle delta / side-by-side |
