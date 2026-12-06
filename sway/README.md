# Sway

The Sway config lives under `~/.config/sway`.

## Layout

- `config` is the entrypoint and includes ordered files from `config.d/`
- `00-vars.conf` defines the modifier, direction keys, terminal, browser, and launcher
- `10-input.conf` sets the keyboard layout to `latam`
- `20-output.conf` sets the wallpaper, the CCS MGMG2441P's 1080p/200 Hz mode, and the monitor rotation shortcut's target
- `30-appearance.conf` sets gaps, borders, focus behavior, and colors
- `40-bindings.conf` defines launch, focus, workspace, layout, and hardware keybindings
- `50-rules.conf` defines workspace assignment and floating utility windows
- `60-modes.conf` defines resize mode
- `70-scratchpad.conf` defines scratchpad bindings
- `80-startup.conf` starts desktop services

## Notable Bindings

- `Mod+t`: open Alacritty
- `Mod+d`: open `wmenu-run`
- `Mod+Shift+b`: open Firefox
- `Mod+q`: close the focused window
- `Mod+Shift+c`: reload Sway
- `Mod+Shift+e`: confirm and exit Sway
- `Mod+h/j/k/l`: move focus
- `Mod+Shift+h/j/k/l`: move windows
- `Mod+Ctrl+h/l`: move the focused workspace to the output on the left/right
- `Mod+Shift+m`: swap the logical left/right positions of two active outputs
- `Mod+Shift+r`: toggle the monitor set in `$portrait_output` between landscape and 270° portrait
- `Mod+1..0`: switch workspaces
- `Mod+Shift+1..0`: move window to workspace
- `Mod+r`: resize mode
- `Mod+minus`: show scratchpad
- `Mod+Shift+minus`: move window to scratchpad
- `Print` / `ImpPnt`: select a rectangle and open it in Swappy to save, copy, or annotate

Screenshots use `grim`, `slurp`, and `swappy`, with `wl-clipboard` for copying and `otf-font-awesome` for toolbar icons. Both Arch installation profiles include these dependencies. In Swappy, use `Ctrl+s` to save or `Ctrl+c` to copy.

The audio bindings use PipeWire's native `wpctl` interface. Volume increases are capped at 100%.

The rotation shortcut follows the Samsung LF24T450F by its make, model, and serial
number when you swap sides or change ports. If you replace it, update
`$portrait_output` in `20-output.conf` using the values from `swaymsg -t get_outputs`.

## Startup

Sway starts:

- `gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'`
- `waybar`, restarted on reload
- `nm-applet --indicator`
- `polkit-gnome-authentication-agent-1`

On startup and reload, Sway sets Firefox as the default handler for web links and HTML files.

The optional `~/.config/systemd/user/codex-app-server.service` is retained for
manual rollback of the Codex startup workaround. Sway does not start it, and it
is not enabled at login. To start it manually, run
`systemctl --user start codex-app-server.service` without `sudo`.

## Desktop Rules

Firefox is assigned to workspace 2. Utility windows such as NetworkManager, Pavucontrol, Thunar, GNOME Calendar, and GNOME Power Statistics open as centered floating windows.

## Assumptions

- Wallpaper path: `~/Pictures/wallpapers/picture_1.jpg`
- Polkit agent path: `/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1`
- GUI profile installs this package together with `alacritty`, `waybar`, and `gtk`.
- The output-position toggle requires exactly two active outputs.
