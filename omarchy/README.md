# Omarchy

Rebuilds this machine's setup on [Omarchy](https://omarchy.org) 4 (Arch Linux + Hyprland). Omarchy keeps its own
theme, top bar, launcher, notifications and lock screen. This adds my apps, shell, terminal and tmux, and brings over
the GNOME habits from the Ubuntu machine where they don't fight Omarchy's own keys. **No credentials live here.**

```bash
git clone https://github.com/Quantum-vik/dotfiles.git ~/dotfiles
~/dotfiles/omarchy/install.sh                     # everything, in order
~/dotfiles/omarchy/install.sh configs hyprland    # or just some steps
```

Then reboot once: the login shell, the Docker group and poweralertd all start clean after it.

| Step | What it does |
|---|---|
| `packages` | `packages/pacman.txt` (Arch and Omarchy repositories), `packages/aur.txt` (Chrome, pgAdmin, espanso, Citrix Workspace, Cloudflare WARP, hyprmoncfg), the Flathub apps from `../linux/packages/flatpak.txt`, and Docker without sudo through Omarchy's own prompt |
| `tools` | Postman, poweralertd 0.3.0 (pinned commit), Oh My Zsh + Powerlevel10k, tmux TPM; sets zsh as login shell, kitty as the terminal for Super+Return, Chrome as default browser; tells VS Code to use GNOME Keyring and stops Omarchy theme changes from replacing its color theme; lets Citrix trust Arch's root certificates; turns Cloudflare WARP on at every boot, with a fallback to the normal connection |
| `desktop` | MesloLGS NF + Monocraft fonts |
| `configs` | Symlinks shell, tmux and Claude Code configs, and the Omarchy kitty config; seeds git, ssh and espanso configs; Postman launcher; charger notifications |
| `hyprland` | Links `hypr/input.lua`, `hypr/bindings.lua` and `hypr/looknfeel.lua` (blur on, no gaps, cursor size 18) over Omarchy's empty override files; sets GTK's cursor size to match |
| `plugins` | Installs the shell plugins in `plugins/plugins.txt` and applies the bar layout in `plugins/bar.json`; warns when a plugin's code is newer than the reviewed commit |
| `fingerprint` | Runs Omarchy's fingerprint setup (sudo, password dialogs, lock screen). Its `libfprint-git` knows this laptop's reader, so nothing is built by hand |
| `fan` | HP laptops only: the Ubuntu fan helper and polkit policy, switched from **Omarchy menu → Setup → Fan**; a unit puts the machine in `cool` at every boot and resume |
| `look` | Applies `look.conf`: the Omarchy theme (Solitude), the wallpaper picked from `backgrounds/`, and the font. kitty's colours follow the theme, so this is the terminal theme too. After changing any of them, `./install.sh save-look` rewrites `look.conf` from the screen |
| `virt` | Starts libvirtd at boot, adds you to the `libvirt` group, and autostarts the default NAT network. Virtual Machine Manager then runs Linux and Windows guests; log out once after the group change |

Every step is safe to re-run. A file that differs from the repo is moved to `<file>.bak-<timestamp>`.

Shared with the Ubuntu setup, so a change in one place applies to both: `linux/shell/`, `tmux/`,
`claude/`, `linux/git/`, `linux/ssh/`, `linux/espanso/`, `linux/applications/`, `linux/power/`, `linux/fan/`.

## Layout

```
install.sh
packages/  pacman.txt  aur.txt
hypr/      input.lua  bindings.lua  looknfeel.lua  -> ~/.config/hypr/ (loaded after Omarchy's defaults)
kitty/     kitty.conf  open-actions.conf           -> ~/.config/kitty/ (theme, and where Ctrl+click sends things)
           kitty-open-clicked-word                 -> ~/.local/bin/ (what Ctrl+click runs)
warp/      warp-fallback  .service  .timer         -> ~/.local/bin, ~/.config/systemd/user/ (WARP fallback)
jira-sync/ jira-obsidian-sync  .service  .timer    -> ~/.local/bin, ~/.config/systemd/user/ (Jira -> Obsidian)
obsidian/  vault/  plugins.txt  work-hq.desktop    -> ~/Obsidian/Work (seeded), its theme + plugins, the launcher
plugins/   plugins.txt  bar.json                   -> ~/.config/omarchy/plugins/, the bar in ~/.config/omarchy/shell.json
voxtype/   config.toml                             -> ~/.config/voxtype/ (dictation; seeded, not linked)
look.conf                                          theme, wallpaper and font in use (save-look writes it, look applies it)
backgrounds/ <theme>/  <theme>.txt                -> ~/.config/omarchy/backgrounds/<theme>/ (wallpapers + where they came from)
menu/      omarchy-menu.jsonc                      -> ~/.config/omarchy/extensions/ (Setup -> Fan)
```

## Differences from the Ubuntu desktop

| On Ubuntu (GNOME) | On Omarchy |
|---|---|
| US + India layouts, switched with Super+Space | Same layouts, switched with **Left Alt + Right Alt** (Super+Space is Omarchy's menu) |
| 225 ms key repeat, natural scrolling and tap-to-click on the touchpad, traditional mouse wheel | Same |
| Ctrl+←/→ switches workspace, Ctrl+Shift+←/→ moves the window, 4 workspaces | Same, four to a screen. Hyprland numbers workspaces across the whole desktop, so each monitor owns a band by position: leftmost 1–4, next 5–8. Stepping stays on the screen holding focus and pulls its own workspace back if that workspace is showing elsewhere. Super+1…9 still reach any of them |
| Super+L locks | Same. Omarchy's workspace layout toggle moves to **Super+Alt+L** |
| Super+V opens CopyQ | Super+V opens Omarchy's clipboard history. CopyQ isn't installed. Omarchy's "universal paste" on Super+V is gone; Ctrl+V pastes |
| Shift+Super+3/4/5 screenshots | **Print** (Omarchy's) or **Alt+Shift+4**, like Cmd+Shift+4 on the Mac. Super+Shift+number moves windows between workspaces there |
| Fan toggle in Quick Settings | Omarchy menu → Setup → Fan (Auto / Cool / Quiet), same helper, no password. The modes cap CPU power rather than drive the fan, which HP's firmware owns: on this laptop a full load is ~96 °C on `auto`, ~79 °C on `cool` and ~52 °C on `quiet`, with one fan that runs 3,300–4,220 rpm. `fan-mode.service` applies `cool` at boot and after resume |
| Fingerprint also at the login screen | sudo, password dialogs and lock screen. The login screen asks for the password |
| Charger notifications (poweralertd) | Same |
| tmux sessions come back after logout and reboot | Same. Omarchy's own `~/.config/tmux/tmux.conf` is moved aside, because tmux would load it on top of this repo's config |
| Apps reopen after logout (Another Window Session Manager) | Nothing equivalent on Hyprland |
| Dock, hot corners, Astra Monitor in the top bar | None. Apps: Super+Alt+Space. Activity: Super+Ctrl+T (btop) or Mission Center |
| WhiteSur theme, Sonoma wallpapers | Omarchy's themes (Solitude by default). kitty follows them, with a see-through background over Hyprland's blur |
| Docker group added directly | Omarchy's `omarchy-setup-security-sudoless-docker` explains the risk and asks first |

zsh replaces Omarchy's bash, so Omarchy's bash aliases and starship prompt aren't used. `linux/shell/zshrc`
activates mise, which Omarchy uses to install `claude` and `gh`.

## AUR packages

`packages/aur.txt` lists Chrome, pgAdmin, espanso, Citrix Workspace, Cloudflare WARP and hyprmoncfg. On Ubuntu these come from signed vendor
repositories or checksum-verified downloads. On Arch they come from AUR build scripts, which individual volunteers
maintain and yay runs without showing them. Read one before the first install with `yay -Gp <name>`.

## Cloudflare WARP

On this machine's BSNL connection, downloads from Fastly (PyPI for uv and pip, GitHub, Flathub) crawled at about
2 Mbit/s per connection, with 6–7% of packets arriving out of order, while Google and Cloudflare gave 130–200 Mbit/s.
Speed tests looked fine because they open many connections at once. Through WARP, Cloudflare's free VPN, the same
PyPI download ran at 70–116 Mbit/s with no reordering, so the `tools` step turns it on at every boot.

All traffic then leaves through Cloudflare, and websites see a Cloudflare address. Local network devices stay outside
the tunnel. `warp-cli disconnect` turns it off (for example if a work VPN or Citrix misbehaves); `warp-cli connect`
turns it back on and keeps it on across reboots. On a connection without this problem, leave it off.

If Cloudflare stops passing traffic, `warp/warp-fallback` keeps the internet working. A user timer runs it every
minute:

| Situation | What it does |
|---|---|
| WARP on, pages load | Nothing |
| WARP on, nothing loads through it, but the normal connection works | Switches WARP off, notifies, and tries WARP again every 5 minutes; switches back once it works |
| Nothing loads with or without WARP | Leaves WARP on: the connection itself is down, so switching would only flap |
| On the fallback, and another VPN (from the VPN bar widget, say) now carries the traffic | Ends the fallback and leaves WARP off, so two tunnels never share the routes |
| WARP switched off by hand | Leaves it off. Only a fallback it started itself is undone |

Run `warp-fallback` in a terminal to see what it decides, or `journalctl --user -u warp-fallback` for its history.

## Clicking things in the terminal

Ctrl+click opens whatever is under the cursor, in the program that suits it:

| Under the cursor | Opens |
|---|---|
| `omarchy/README.md`, `hypr/bindings.lua:12` | VS Code, at the line |
| A directory | VS Code, as a folder |
| `#41` | That issue or PR on GitHub, through `gh browse` |
| `https://…` | Chrome |
| Anything in Neovim | Its definition, or the link, inside Neovim (`kitty/ctrl_click.py` passes the click on) |

A terminal only receives characters, so a path is not a link unless the program marked it as one (an OSC 8
hyperlink), and Claude Code marks nothing: the hyperlinks it used to emit for file paths have been missing since
v2.1.216 (anthropics/claude-code#79839), and `#41` was never a link (#89084). So the click does not wait to be
handed a link. `kitty/kitty.conf` maps it to select the word under the cursor and pass it to
`kitty/kitty-open-clicked-word`, which works out what the word is. Three things that cost an afternoon:

- Both halves have to ride on the **press**. A mapping on the release never fires, because kitty keeps the
  release of a selection to itself.
- The mapping needs `--allow-remote-control`, or the script gets no socket to read the selection back through,
  Omarchy's `allow_remote_control socket-only` notwithstanding, and `grabbed`, or Claude Code and nvim swallow it.
- `:` had to join `path:line` into one word, through `select_by_word_characters`, or the line number was lost.

Finding what a relative path is relative to is the real work, since inside tmux kitty sees only the tmux client:
the script tries the terminal's directory, the directory of the pane last used, the git root of either, then
every git repository under `$HOME`, most recently touched first. A `#41` with no repository around the pane
falls back the same way and sends a notification naming the repository it chose. A word it cannot place is left
alone rather than opening something random. `KITTY_OPEN_CLICKED_WORD_LOG=1` traces the decisions.

Links that programs *do* mark are still handled by kitty itself on Ctrl+Shift+click, routed by
`kitty/open-actions.conf` to the same places. `linux/shell/aliases.zsh` asks the tools that can mark them to do
so (`ls --hyperlink=auto`, `rg --hyperlink-format=kitty`, which carries the line number), and `tmux/tmux.conf`
tells tmux to pass them through, which it otherwise drops (for clients that attach after it).

Keyboard pickers cover the same ground without the mouse. Each labels every match on screen; press the letter:
Ctrl+Shift+F for a file path into VS Code, Ctrl+Shift+I for a `#41`, Ctrl+Shift+E for a URL (kitty's own).

## Dictation

Hold **F9** and talk; let go and the transcript types itself in wherever the cursor is. **Super+Ctrl+X** toggles
instead of holding, which suits longer stretches. Omarchy provides both keys ([its own
`bindings/voxtype.lua`](https://github.com/basecamp/omarchy)) and offers the install from its menu; the
`dictation` step of `install.sh` does the same unattended.

It is [voxtype](https://voxtype.io) and it runs **entirely on this machine**: whisper.cpp against a model in
`~/.local/share/voxtype/models`, so nothing is recorded anywhere and it works offline. Nothing like Claude Code's
`/voice`, which streams the audio to Anthropic to transcribe. A user systemd service (`voxtype.service`) keeps the
daemon resident, because loading the model on every keypress would be the slow part.

The pre-built backends all ship in the package, and the active one is whichever `/usr/bin/voxtype` points at. The
install step moves that to the Vulkan build on any machine with a GPU, which on the HP 250R G10 means the Raptor
Lake iGPU does the transcribing. Check with `voxtype setup gpu --status`; it takes effect on the next daemon
restart, not immediately.

`config.toml` is **seeded, not linked**: voxtype rewrites it when a new version migrates settings (it leaves the
old one as `config.toml.bak`), which would clobber a symlink. After changing settings, copy the file back into
`voxtype/` here. What the current one sets, beyond Omarchy's defaults:

| | |
| --- | --- |
| `whisper.model = "base.en"` | English-only, 142 MB. `small.en` is more accurate and, on the GPU, barely slower |
| `hotkey.enabled = false` | Hyprland owns the keys, so voxtype's own hotkey layer stays out of the way |
| `output.mode = "type"` | types at the cursor through wtype, falling back to the clipboard if that fails |
| `audio.pause_media = true` | pauses whatever is playing while recording |
| feedback + notifications off | the bar indicator and the on-screen overlay are the only feedback |
| `audio.max_duration_secs = 60` | a recording is cut off at a minute |

Punctuation is not spoken — saying "comma" types the word — but whisper punctuates from the phrasing. The `.en`
model is English-only; Hindi or mixed speech needs a multilingual model (`base`, `small`, `large-v3-turbo`) and
`language = "auto"`.

## Jira → Obsidian sync

`jira-sync/jira-obsidian-sync` writes every Jira issue ever assigned to me into the `~/Obsidian/Work` vault, one
note per issue in `Jira/`, and rewrites `Progress.md` (charts, plus a collapsible list behind every number),
`New.md` (what was assigned to me today and this week) and `Board.md` (Kanban). Only the synced properties are
overwritten; anything added to a note by hand (project, due, tags, the body) is kept. The timer runs it every day
at 09:00, 12:00, 15:00, 18:00 and 21:00, and catches up at the next boot if the laptop was off. It uses only the
Python standard library.

Credentials, by hand (an API token from https://id.atlassian.com/manage-profile/security/api-tokens):

```bash
echo 'JIRA_EMAIL=you@company.com' > ~/.config/jira-sync.env
secret-tool store --label='Jira sync' service jira-sync    # paste the token at the prompt
jira-obsidian-sync                                         # run once now
```

## Obsidian

The `obsidian` step sets up the vault the sync writes into:

- `obsidian/vault/`: its settings (`.obsidian/*.json`, plugin settings) and skeleton (`Home.md`, `Tasks.base`,
  `Jira History.base`, `Templates/`). Seeded, so copied only when missing: Obsidian rewrites its own settings, and
  the notes are mine. To record a settings change made in the app, copy the file back into `obsidian/vault/`.
- `obsidian/plugins.txt`: the Minimal theme and community plugins (Style Settings, Minimal Theme Settings, Kanban,
  Charts, Calendar, Homepage, Iconize) at fixed release tags, fetched from GitHub. They're third-party code that
  runs inside Obsidian; read a release before bumping its tag.
- `obsidian/work-hq.desktop`: the Work HQ launcher. It opens the vault, and Homepage then opens Home (pinned) and
  today's daily note. A link that names a file would make Homepage skip that.

Obsidian keeps community plugins off in a new vault: on first launch, Settings → Community plugins → Turn on
community plugins, then reload. Notes, daily notes and the Jira notes are not in this repo.

## Wallpapers

`backgrounds/<theme>/` holds the wallpapers for a theme and the `backgrounds` step of `install.sh` links each one
into `~/.config/omarchy/backgrounds/<theme>/` — the folder Omarchy treats as your own backgrounds for that theme,
cycled together with the theme's own by `omarchy-theme-bg-next`. Set one directly with
`omarchy-theme-bg-set <path>`. They are linked, not copied, so dropping a picture into the repo folder puts it on
the machine without rerunning anything.

`backgrounds/<theme>.txt` records where each image came from and what was done to it: `resize:WxH` for one bigger
than any screen here, `cropbottom:N` where a stock-site watermark was cut off the bottom and the picture scaled
back to full height rather than stretched. The images are fan art and belong to their artists.

Two things learned the hard way, both worth knowing before editing a wallpaper in place:

- The shell caches a background **by path**. Overwrite a file with new content under the same name and the screen
  does not change; give the new version a new filename.
- A 7680x4320 wallpaper costs quickshell roughly 120 MB of memory per screen, on two 1080p panels that gain
  nothing from it. Hence the 1920x1080 copy of the Going Merry, which is the one the machine uses.

## Shell plugins

`plugins/plugins.txt` lists the Omarchy shell plugins from [plugins.omarchy.org](https://plugins.omarchy.org), each
pinned to the commit whose full source was read before it was installed. Plugins run unsandboxed inside
`omarchy-shell` with your user's rights, and the marketplace's "Verified" label means automated checks passed, not a
security audit. When a plugin's code moves past its pinned commit, the `plugins` step says so and prints the
`git log -p` command to read the change. Update a plugin with `omarchy plugin update <id>`, which shows the diff
first, then move its commit in `plugins.txt`.

| Plugin | What it is for | Know before using |
|---|---|---|
| GitHub | PRs, reviews, issues, Actions in the bar | Notifications need `gh auth refresh -s notifications` |
| Herdr | Running herdr servers and their agents | Deleting a stopped session takes one click |
| Port Watch | Local dev servers and listening ports | Stops only your own processes, after a second click |
| Session Browser | Resume Claude Code, Codex and other agent sessions | |
| Docker | Running containers and their RAM limits | Hovering a row and pressing ←/→ changes its memory limit at once |
| X-Ray | Trace a window, port, container or file to its process | Ctrl+P pauses the selected process without asking |
| Agent Skills Manager | Every skill and MCP server the coding agents load | Read-only |
| Toolroll | Offline JSON, JWT, hash and format tools | Saves each tool's last input to `~/.local/state/omarchy/toolroll.json`; don't paste secrets |
| Clockwork | Pomodoro, stopwatch, timers | |
| Screen Time | Per-app screen time | History stays local |
| Omaplug | Browse, enable and remove plugins | Its Update buttons apply new code without showing it; update from a terminal |
| Which Key | Shortcut guide while a modifier is held | Its keyboard hook refuses the symlinked `hypr/bindings.lua`, so the guide stays off |
| VPN (fork) | Switch between Cloudflare WARP and Proton, Mullvad, Windscribe or NetworkManager VPNs | Installed from Quantum-vik/omarchy-vpn, which adds WARP; turning one VPN on turns the others off. Accept WARP's terms once (click the hint in its panel) |
| OmaStats | One CPU readout in the bar; its dropdown has CPU, memory, disks, network, sensors and battery | Looks up the public IP (ipify, icanhazip, ifconfig.me) on its Network tab; `omarchy bar set crmne.omastats publicIp false` stops it |
| hyprmoncfg | Monitor layout profiles, matched by make, model and serial, that apply themselves on hotplug, lid close and wake; per-display brightness; a workspace planner | Needs its daemon `hyprmoncfgd` (packages/aur.txt). The daemon switches off Omarchy's monitor watcher (clamshell mode, lost-display recovery) as soon as it runs, and with no saved profile handles neither, so install.sh starts it only once a profile exists. Managing monitors adds an include line to `~/.config/hypr/hyprland.lua` and a marked block to `monitors.lua`; `hyprmoncfg unmanage` hands monitors back to Omarchy. If its workspace planner is used, keep the 1–4 / 5–8 split that `hypr/bindings.lua` steps through |

`plugins/bar.json` is the bar layout: the coding widgets on the left after the workspaces; Clockwork, Screen Time,
Which Key, Omaplug, a single OmaStats readout, the system icons and hyprmoncfg beside the display icon on the right. Without it every plugin lands on the right, which pushes the system icons past the screen edge on
this laptop's 1200-point-wide bar.

## Status

Written against Omarchy 4.0.3 (September 2026) and not yet run on a real Omarchy install. What was checked:

- Every package name exists in Arch's, Omarchy's or the AUR repositories.
- Hyprland 0.56.2 `--verify-config` accepts `hypr/*.lua` loaded with Omarchy's defaults.
- The `configs` and `hyprland` steps ran twice in an Arch container.
- poweralertd builds on Arch.

## Deliberately not in this repo

The same credentials as on Ubuntu: SSH keys, `~/.kube`, `~/.aws`, `~/.pgpass`, pgAdmin servers, `gh auth login`,
VS Code Settings Sync. See [`../linux/README.md`](../linux/README.md#deliberately-not-in-this-repo). Project folders,
Docker images and browser profiles aren't dotfiles either: copy them over separately.
