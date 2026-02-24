# cmux-setup

Replicate [Conductor](https://conductor.build)'s IDE-style terminal layout using [cmux](https://www.cmux.dev) (a Ghostty-based macOS terminal), [lazygit](https://github.com/jesseduffield/lazygit), and [delta](https://github.com/dandavison/delta).

```
+------------------+-----------------------------+------------------+
|                  |                             |                  |
|   cmux vertical  |                             |    lazygit       |
|   sidebar tabs   |       Claude Code           |    (diff panel)  |
|                  |       (main pane)            |    ~40% width    |
|   - repo name    |                             |                  |
|   - git branch   |       ~60% width            |   uncommitted +  |
|   - port info    |                             |   committed      |
|   - notification |                             |   changes        |
|     badges       |                             |                  |
|                  |                             +------------------+
|                  |                             |                  |
|                  |                             |  Dev server /    |
|                  |                             |  build watcher   |
|                  |                             |  (terminal)      |
|                  |                             |                  |
+------------------+-----------------------------+------------------+
```

## Why

Conductor is a great Mac-native IDE for AI coding workflows, but it's closed-source and opinionated. This repo recreates its core layout using open tools:

| Conductor feature | This setup |
|---|---|
| Vertical sidebar tabs with repo/branch info | cmux's native sidebar (shows git branch, working directory, ports, notification badges) |
| Diff panel (uncommitted + committed changes) | lazygit in a split pane, configured with a Conductor-like dark theme |
| Inline diff viewer with syntax highlighting | delta as the git pager (line numbers, dark mode, hyperlinks) |
| Separate terminal panel | Bottom-right split pane in cmux |
| Agent notification badges | cmux's built-in notification system (OSC 9/99/777 escape sequences, works with Claude Code out of the box) |
| Built-in browser for localhost | cmux's embedded browser (Cmd+Shift+L) |

## What's included

```
cmux-setup/
  install.sh                    # One-command installer for everything
  bin/
    workspace                   # CLI to create the 3-pane layout
  configs/
    ghostty-config              # Ghostty/cmux terminal config
    lazygit-config.yml          # Conductor-style lazygit theme
    gitconfig-delta             # Delta pager config for git
```

## Prerequisites

- **macOS** (cmux is a native macOS app)
- **[Homebrew](https://brew.sh)**

## Install

### Option 1: Clone and run

```bash
git clone https://github.com/jacobtellep/cmux-setup.git
cd cmux-setup
./install.sh
```

### Option 2: One-liner

```bash
curl -fsSL https://raw.githubusercontent.com/jacobtellep/cmux-setup/main/install.sh | bash
```

### What the installer does

1. Installs **cmux**, **lazygit**, **git-delta**, and **JetBrainsMono Nerd Font** via Homebrew
2. Copies config files (with backups of any existing configs):
   - Ghostty/cmux config (`~/.config/ghostty/config` or `~/Library/Application Support/com.mitchellh.ghostty/config`)
   - lazygit config (`~/Library/Application Support/lazygit/config.yml`)
   - Appends delta pager settings to `~/.gitconfig`
3. Installs the `workspace` command to `~/.local/bin/`
4. Adds `~/.local/bin` to your PATH if not already there

### Post-install (manual step)

Open **cmux > Settings** (Cmd+,) and set:

| Setting | Value |
|---|---|
| Automation mode | **cmux processes only** |

This allows the `workspace` script to automate pane creation via cmux's socket API.

## Usage

```bash
# Create the layout for the current directory
workspace

# Create the layout for a specific project
workspace ~/code/my-project
```

This opens cmux (if not running) and creates:

| Pane | Position | Purpose |
|---|---|---|
| Main terminal | Left (~60%) | Claude Code, editor, or general shell |
| lazygit | Top-right (~40%) | Interactive diff view — uncommitted and committed changes |
| Dev terminal | Bottom-right | Dev server, build watcher, test runner |

After the workspace is created, start Claude Code in the main pane:

```bash
claude
```

## Keybinds

### cmux (workspace & pane management)

| Action | Keybind |
|---|---|
| New workspace | Cmd+N |
| Split right | Cmd+D |
| Split down | Cmd+Shift+D |
| Navigate panes | Option+Cmd+Arrow |
| Toggle sidebar | Cmd+B |
| Jump to notification | Cmd+Shift+U |
| Open embedded browser | Cmd+Shift+L |
| Switch workspace 1-8 | Cmd+1 through Cmd+8 |
| Close workspace | Cmd+Shift+W |
| Clear scrollback | Cmd+K |

### lazygit

| Action | Keybind |
|---|---|
| Switch panels | Tab |
| Stage/unstage file | Space |
| Commit | c |
| Push | P |
| Pull | p |
| Toggle file tree | ` (backtick) |
| Scroll diff | Arrow keys / j/k |
| Quit | q |

## Configuration details

### Ghostty / cmux config

The terminal config (`configs/ghostty-config`) sets:

- **Background**: `#102a27` at 90% opacity — dark teal, easy on the eyes
- **Font**: JetBrainsMono Nerd Font (with fallbacks to JetBrains Mono, Iosevka, SF Mono, Menlo)
- **Font size**: 20
- **Split styling**: Unfocused panes dim to 85% opacity with a subtle `#1a3d39` divider
- **Keybinds**: Cmd+Option+Left/Right for tab switching, Shift+Enter for newline in prompts

cmux reads this file automatically — no separate cmux config needed.

### lazygit config

The lazygit config (`configs/lazygit-config.yml`) is tuned for a narrow side panel:

- **Theme**: Dark colors matching the Ghostty background (`#1a3d39` selection highlight)
- **File tree**: Enabled (shows directory structure like Conductor's changes panel)
- **Nerd Font icons**: Enabled (version 3)
- **Side panel**: 25% width, expands on focus
- **Delta pager**: Pretty diffs with line numbers and hyperlinks
- **Auto-refresh**: Picks up file changes from Claude Code automatically
- **No clutter**: Command log, tips, footer, and bottom line all disabled

### Delta (git pager)

The gitconfig additions (`configs/gitconfig-delta`) configure delta as the default git pager:

- **Line numbers**: On
- **Dark mode**: On
- **Side-by-side**: Off (better for narrow panes)
- **Navigate**: On (use n/N to jump between diff sections)
- **Merge conflicts**: diff3 style (shows base, ours, theirs)

## Customization

### Change the color scheme

Edit `configs/ghostty-config`:

```
background = #your-color
```

Then update `configs/lazygit-config.yml` to match:

```yaml
gui:
  theme:
    selectedLineBgColor:
      - "#your-color"
```

And `configs/ghostty-config`:

```
split-divider-color = #your-color
```

### Adjust pane proportions

The `workspace` script creates 50/50 splits by default. After the layout is created, drag the split dividers to your preferred proportions. cmux will remember the sizing within a session.

### Add more panes

Edit `bin/workspace` to add additional splits. For example, to add a fourth pane for tests:

```bash
# After creating the bottom-right pane, split it again
keystroke "D" using {command down, shift down}
delay 0.3
keystroke "npm test -- --watch"
key code 36
```

## How it works

The `workspace` command uses AppleScript to automate cmux's keyboard shortcuts:

1. Opens cmux (or activates it if running)
2. Creates a new workspace (Cmd+N)
3. Navigates to the project directory
4. Splits right (Cmd+D) and launches lazygit
5. Splits the right pane down (Cmd+Shift+D) for the dev terminal
6. Returns focus to the main left pane

This approach works because cmux exposes the same keybinds as Ghostty for split management. When cmux's socket API adds pane resize commands, the script can be updated to set exact proportions.

## Notifications

cmux automatically detects when Claude Code (and other AI agents) need attention via terminal escape sequences. No hooks needed — it works out of the box:

- **Blue ring**: Appears on the pane border when an agent needs input
- **Sidebar badge**: Unread count shown on the workspace tab
- **Cmd+Shift+U**: Jump to the most recent unread notification
- **macOS notifications**: Desktop alerts for background workspaces

## Limitations

1. **No saved layouts**: cmux doesn't support declarative layout presets yet. The `workspace` script recreates the layout each time via AppleScript.
2. **50/50 default splits**: Pane resizing isn't available via the socket API yet. Manual drag required for 60/40 proportions.
3. **AppleScript dependency**: The layout script relies on macOS accessibility features. You may need to grant terminal access in System Settings > Privacy & Security > Accessibility.
4. **macOS only**: cmux is a native macOS app. No Linux or Windows support.

## Dependencies

| Tool | Purpose | Install |
|---|---|---|
| [cmux](https://www.cmux.dev) | Terminal with vertical tabs, splits, notifications | `brew tap manaflow-ai/cmux && brew install --cask cmux` |
| [lazygit](https://github.com/jesseduffield/lazygit) | TUI git client for the diff panel | `brew install lazygit` |
| [delta](https://github.com/dandavison/delta) | Pretty git diffs with syntax highlighting | `brew install git-delta` |
| [JetBrainsMono Nerd Font](https://www.nerdfonts.com) | Terminal font with icons | `brew install --cask font-jetbrains-mono-nerd-font` |

## License

MIT
