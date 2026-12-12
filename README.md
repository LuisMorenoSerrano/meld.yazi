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

Add these bindings to `keymap.toml` (usually `~/.config/yazi/keymap.toml`):

```toml
[mgr]
prepend_keymap = [
    { on = "M", run = "plugin meld", desc = "Compare with Meld (GUI)" },
    { on = "<A-m>", run = "plugin meld tmeld", desc = "Compare with tmeld (TUI)" },
]
```

If `[mgr]` already exists, add `prepend_keymap` inside it instead of declaring `[mgr]` again. If `prepend_keymap` already exists, add the two bindings to that list without replacing its existing entries.

Select 2 or 3 items of the same type (all files or all folders) before using the corresponding shortcut. Selections are combined across all open tabs, including both panes of `split-tabs`; the same path selected in multiple tabs counts only once. Check other tabs for selections if the total is unexpected. `M` opens Meld; `<A-m>` opens `tmeld` in the terminal and returns to Yazi when it exits.

## AI assistance

Gemini 4 Hydrogen was used through GitHub Copilot in VS Code exclusively to assist with the plugin's Lua implementation.

## License

[MIT](LICENSE)
