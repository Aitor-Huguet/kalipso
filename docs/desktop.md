# Kalipso desktop

Kalipso is [WezTerm](https://wezterm.org) packaged with
[this configuration](https://github.com/alexcolls/wezterm-config), twenty live-switchable themes and
FiraCode Nerd Font. It opens [kalipso-cli](cli.md) in the folder you start it from, or your login
shell if kalipso-cli isn't installed. On Windows it opens PowerShell.

It keeps its own copy of WezTerm and its config, so a WezTerm you already use is left alone.

## Launching

- From your applications menu or Start menu. It reopens the project you worked in last, with its
  files and tabs, or the first time shows the welcome, to pick a folder or read the tutorials.
- From a shell: `kalipso [directory]`. It opens a new window there and gives the shell its prompt back.

When kalipso-cli installs an update, it closes the window and opens a new one, from the new version,
in the same folder. See [Updates](installation.md#updates).

## Keys and themes

They are documented in the
[wezterm-config README](https://github.com/alexcolls/wezterm-config#keybindings). Its shell, prompt and
git settings aren't part of Kalipso. Alt+1 to Alt+0 switch its ten themes; kalipso-cli's
[Theme popover](cli.md) has ten more, five of them gradients, which the window draws behind the text.

Kalipso already passes the Alt keys through to [kalipso-cli](cli.md) while it runs, whose own keys
are in [Keyboard shortcuts](keys.md). The window adds:

| Key | Action |
|---|---|
| Alt+Shift+↑/↓/←/→ | Split: a terminal above, below, left or right of Kalipso, in the project's folder and Kalipso's theme. Also in F1 and the Layout popover |
| Alt+←/→ | Kalipso's tabs, then on into the split beside it, as if its panes were more tabs. Coming back in lands on Kalipso's nearest tab |
| Alt+↑/↓ | The split above or below |
| Ctrl+Shift+T | A new Kalipso in a new tab, on the welcome: another project, with its own session. The tab bar's **+** does the same, and tabs are named after their project. Also "New window" in the Project popover |
| Ctrl+Tab / Ctrl+Shift+Tab | Next / previous project tab (Ctrl+PgDn / Ctrl+PgUp too) |
| AltGr+→ / AltGr+← | Next / previous project tab, on Linux. AltGr pressed alone and then → within a second and a half switches too: WezTerm never says when AltGr is let go |
| AltGr, then 1 … 9 | Project tab 1 to 9, on Linux: tap AltGr, let it go, then press the number within a second and a half. Held, AltGr+number still types its character, such as `|`, `@` or `#` |

## What's been tried

- **Linux:** opening the window on Wayland, the Alt keys on X11, and updating and reopening on X11.
- **macOS:** not run by hand. The Dock may show the name WezTerm.
- **Windows:** not run by hand. `kalipso-cli` only runs through WSL there, and its Alt keys may not get
  through from it. Kalipso needs an OpenGL driver, which some virtual machines lack: without one no
  window opens, and the log in `%USERPROFILE%\.local\share\wezterm` says why.

To uninstall, see [Installation](installation.md#uninstalling).
