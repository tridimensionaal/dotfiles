# Sway keybinding help

Status: proposed; awaiting design approval.

## Intent and size

Add a small Shellbox command, `sway-keys`, that prints the user's Sway
keybindings as a readable terminal tree. A Sway shortcut opens the same output
in Alacritty. This is a small change: one standalone Bash helper, descriptive
comments and a shortcut in the existing Sway configuration, documentation, and
focused parser checks.

The user chose a Shellbox helper over installing a dedicated viewer, then
suggested terminal output like `tree` instead of the initially proposed wmenu
interface. Terminal output is the revised proposal. The script belongs in
`/home/stack-and-heap/projects/shellbox`, as requested.

## Research and approaches

- [Remontoire](https://github.com/regolith-linux/remontoire) reads specially
  formatted comments containing a category, description, and key combination.
  Its adjacent documentation is useful, but repeating each key combination in
  comments creates another value to maintain.
- [WhichKey](https://github.com/folke/which-key.nvim#%EF%B8%8F-mappings) obtains
  descriptions from a mapping's `desc` attribute. This is the useful model:
  associate descriptions with the binding that actually defines the keys.
  The dotfiles already use WhichKey in Neovim.
- [Hyprland](https://wiki.hypr.land/0.54.0/configuring/binds/) supports `bindd`
  descriptions exposed through `hyprctl binds`. This demonstrates native
  registration and discovery; Sway has no equivalent description field in its
  documented `bindsym` syntax.
- [Swindings](https://github.com/sondalex/swindings) provides a dedicated Sway
  viewer and an explicit `--follow-includes` option. It would add an application
  dependency and require checking its parsing against this configuration.
- [keybind-find](https://github.com/Benjmhart/keybind-find) reads Sway bindings,
  includes, and variables, plus shortcuts from other applications. Its wider
  command-palette scope exceeds this terminal listing request.

The viable approaches were an existing viewer launched from dotfiles, or a
Shellbox helper consuming the dotfiles. The user selected the latter. Compared
with a separate viewer, the helper adds parsing code to maintain but uses tools
already present and can print ordinary shell output. A maintained static cheat
sheet would be simpler initially, but duplicates the binding definitions.

## Current configuration and ownership

The entrypoint `sway/.config/sway/config` includes ordered fragments. Currently
there are 63 enabled `bindsym` definitions: 50 in `40-bindings.conf`, 11 in
`60-modes.conf`, and two in `70-scratchpad.conf`. Three layout bindings are
commented out and must stay absent from the listing. Variables in `00-vars.conf`
define the modifier, direction keys, and applications. The keyboard uses `latam`.

[Sway's documented `get_config`](https://github.com/swaywm/sway/blob/master/swaymsg/swaymsg.1.scd)
does not expand includes. A listing therefore needs to read included files,
rather than only extract `bindsym` lines from that response.

- Dotfiles own the actual bindings, adjacent descriptions, grouping comments,
  and shortcut.
- Shellbox owns the executable at
  `example-domains/sway/scripts/sway-keys` and its domain documentation. This
  tracked location follows the repository's existing examples; `domains/` and
  generated `bin/` links are ignored by Git.
- Shellbox's existing loader exposes the command through `bin/`. Sway launches
  it using a full path because Shellbox currently initializes in `.zshrc`, and
  its shell-added PATH cannot be assumed in the compositor.

## Proposed behavior

Running `sway-keys` prints a tree to standard output and returns. It can be
scrolled in the terminal, redirected, or piped to tools such as `less` and `rg`.
There is no interactive picker or new running service.

Illustrative excerpt:

```text
sway
├── Applications
│   └── Super+t  Open terminal
├── Windows
│   └── Super+q  Close focused window
└── Resize mode
    ├── h       Shrink width
    └── Escape  Return to default mode
```

The helper defaults to `${XDG_CONFIG_HOME:-$HOME/.config}/sway/config` and accepts
`--config PATH` for another entrypoint, plus `--help`.

It reads the entrypoint and follows includes in order, supporting relative
paths, absolute paths, globs, home paths, and configured path variables needed
by this setup. It avoids processing the same file repeatedly. It understands
`set` variables, normal `bindsym`/`bindcode` definitions, binding options, and
mode blocks. It skips disabled lines and displays mode-specific keys in their
own branch. `Mod4` is displayed as `Super`; key variables such as `$left` resolve
to their configured values. Binding options such as `--locked` and `--release`
remain visible as qualifiers.

Use explicit comments immediately beside existing bindings:

```text
# @group Applications
# @desc Open terminal
bindsym $mod+t exec $term
```

Descriptions and groups are metadata. The key combination always comes from
the actual binding. A binding without a description is still listed, using its
command text as a fallback. Config contents are parsed as data; shell commands
and command substitutions are never executed.

The proposed shortcut is `Super+F1`, which is free in the current configuration
and avoids punctuation placement on the `latam` keyboard. It launches
Alacritty with `--hold`, a descriptive title, and the full Shellbox command path.
The terminal stays open after printing so the output remains readable.

## Boundaries and validation

The listing describes configuration files on disk, including edits awaiting a
Sway reload. It does not claim to query the compositor's complete runtime
binding table. General configuration generation, application shortcuts,
shortcut execution, and a graphical help overlay are outside this change.
Unrecognized syntax must not be silently presented as fully supported.

Implementation choices left to the builder are Bash/Awk organization,
column spacing, and error wording. Keep dependencies to ordinary shell tools.

Validate include order and paths, variables, disabled lines, binding options,
resize modes, and descriptions with focused fixtures. Check that all 63 current
bindings, plus the new help binding, appear with the right keys and modes.
Run shell syntax checks, the relevant Shellbox loader checks, and the dotfiles'
Sway validation. Inspect the actual terminal output before reporting success.
