# meld.yazi

Compare 2 or 3 files or folders from Yazi using [Meld](https://meldmerge.org/) (GUI) or `tmeld` (TUI).

## Requirements

- [Yazi](https://yazi-rs.github.io/)
- `meld` for GUI comparisons and/or `tmeld` for terminal comparisons. The corresponding executable must be available in `PATH`.

## Platform support

This plugin is Linux-specific: launching the Meld GUI uses `setsid` to detach it from Yazi.

## Installation

Install the plugin with Yazi's package manager:

```sh
ya pkg add LuisMorenoSerrano/meld
```

Alternatively, install the plugin manually in Yazi's plugin directory as `meld.yazi` (for example, `~/.config/yazi/plugins/meld.yazi/`).

## Configuration

Add these entries to `keymap.toml` (usually `~/.config/yazi/keymap.toml`):

```toml
[[mgr.prepend_keymap]]
on   = "M"
run  = "plugin meld"
desc = "Compare 2/3 elements (files or folders) with 'Meld' (GUI)"

[[mgr.prepend_keymap]]
on   = "<A-m>"
run  = "plugin meld tmeld"
desc = "Compare 2/3 elements (files or folders) with 'tmeld' (TUI)"
```

Select 2 or 3 items of the same type (all files or all folders) before using the corresponding shortcut. `M` opens Meld; `<A-m>` opens `tmeld` in the terminal and returns to Yazi when it exits.

## AI assistance

Gemini 4 Hydrogen was used through GitHub Copilot in VS Code exclusively to assist with the plugin's Lua implementation.

## License

[MIT](LICENSE)
