#!/usr/bin/env bash
set -euo pipefail

# ============================================================================
# cmux-setup installer
# Replicates a Conductor-style IDE layout using cmux + lazygit + delta
#
# Layout:
#   +----------+----------------------------+-----------------+
#   |  cmux    |                            |    lazygit      |
#   |  sidebar |     Claude Code            |    (diff view)  |
#   |  tabs    |     (main pane)            |                 |
#   |          |                            +-----------------+
#   |          |                            |  dev server /   |
#   |          |                            |  terminal       |
#   +----------+----------------------------+-----------------+
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/jacobtellep/cmux-setup/main/install.sh | bash
#   or:
#   git clone https://github.com/jacobtellep/cmux-setup && cd cmux-setup && ./install.sh
# ============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BOLD="\033[1m"
GREEN="\033[0;32m"
YELLOW="\033[0;33m"
RED="\033[0;31m"
RESET="\033[0m"

info()  { echo -e "${GREEN}[+]${RESET} $1"; }
warn()  { echo -e "${YELLOW}[!]${RESET} $1"; }
error() { echo -e "${RED}[x]${RESET} $1"; }

# --- Preflight checks -------------------------------------------------------

echo ""
echo -e "${BOLD}cmux-setup installer${RESET}"
echo "Conductor-style terminal layout for macOS"
echo "-------------------------------------------"
echo ""

# Check macOS
if [[ "$(uname)" != "Darwin" ]]; then
  error "This setup is macOS-only (cmux is a native macOS app)."
  exit 1
fi

# Check Homebrew
if ! command -v brew &> /dev/null; then
  error "Homebrew is required. Install it from https://brew.sh"
  exit 1
fi

# --- Install dependencies ----------------------------------------------------

info "Installing dependencies via Homebrew..."

# cmux
if [ -d "/Applications/cmux.app" ]; then
  info "cmux is already installed."
else
  info "Installing cmux..."
  brew tap manaflow-ai/cmux
  brew install --cask cmux
fi

# Symlink cmux CLI for shell access
if ! command -v cmux &> /dev/null; then
  info "Symlinking cmux CLI to /usr/local/bin/cmux..."
  sudo ln -sf "/Applications/cmux.app/Contents/Resources/bin/cmux" /usr/local/bin/cmux
fi

# lazygit
if command -v lazygit &> /dev/null; then
  info "lazygit is already installed."
else
  info "Installing lazygit..."
  brew install lazygit
fi

# delta
if command -v delta &> /dev/null; then
  info "delta is already installed."
else
  info "Installing git-delta..."
  brew install git-delta
fi

# Nerd Font (for lazygit icons)
if fc-list 2>/dev/null | grep -qi "JetBrainsMono Nerd" || system_profiler SPFontsDataType 2>/dev/null | grep -qi "JetBrainsMono Nerd"; then
  info "JetBrainsMono Nerd Font is already installed."
else
  info "Installing JetBrainsMono Nerd Font..."
  brew install --cask font-jetbrains-mono-nerd-font 2>/dev/null || warn "Could not install Nerd Font via brew. Install manually from https://www.nerdfonts.com"
fi

# --- Copy config files -------------------------------------------------------

info "Setting up configuration files..."

# Ghostty / cmux config
GHOSTTY_DIR_1="$HOME/Library/Application Support/com.mitchellh.ghostty"
GHOSTTY_DIR_2="$HOME/.config/ghostty"

if [ -f "$GHOSTTY_DIR_1/config" ]; then
  GHOSTTY_CONFIG="$GHOSTTY_DIR_1/config"
  warn "Ghostty config already exists at: $GHOSTTY_CONFIG"
  echo "     Backing up to: ${GHOSTTY_CONFIG}.bak"
  cp "$GHOSTTY_CONFIG" "${GHOSTTY_CONFIG}.bak"
  cp "$SCRIPT_DIR/configs/ghostty-config" "$GHOSTTY_CONFIG"
  info "Ghostty config updated (backup saved)."
elif [ -f "$GHOSTTY_DIR_2/config" ]; then
  GHOSTTY_CONFIG="$GHOSTTY_DIR_2/config"
  warn "Ghostty config already exists at: $GHOSTTY_CONFIG"
  echo "     Backing up to: ${GHOSTTY_CONFIG}.bak"
  cp "$GHOSTTY_CONFIG" "${GHOSTTY_CONFIG}.bak"
  cp "$SCRIPT_DIR/configs/ghostty-config" "$GHOSTTY_CONFIG"
  info "Ghostty config updated (backup saved)."
else
  mkdir -p "$GHOSTTY_DIR_2"
  cp "$SCRIPT_DIR/configs/ghostty-config" "$GHOSTTY_DIR_2/config"
  info "Ghostty config created at: $GHOSTTY_DIR_2/config"
fi

# lazygit config
LAZYGIT_DIR="$HOME/Library/Application Support/lazygit"
mkdir -p "$LAZYGIT_DIR"
if [ -f "$LAZYGIT_DIR/config.yml" ]; then
  warn "lazygit config already exists. Backing up to config.yml.bak"
  cp "$LAZYGIT_DIR/config.yml" "$LAZYGIT_DIR/config.yml.bak"
fi
cp "$SCRIPT_DIR/configs/lazygit-config.yml" "$LAZYGIT_DIR/config.yml"
info "lazygit config installed."

# Git delta config — append to gitconfig if not already present
if grep -q "\[delta\]" "$HOME/.gitconfig" 2>/dev/null; then
  info "Delta config already present in ~/.gitconfig — skipping."
else
  info "Appending delta config to ~/.gitconfig..."
  echo "" >> "$HOME/.gitconfig"
  cat "$SCRIPT_DIR/configs/gitconfig-delta" >> "$HOME/.gitconfig"
  info "Delta pager configured in git."
fi

# --- Install workspace command ------------------------------------------------

info "Installing workspace command..."

mkdir -p "$HOME/.local/bin"
cp "$SCRIPT_DIR/bin/workspace" "$HOME/.local/bin/workspace"
chmod +x "$HOME/.local/bin/workspace"

# Ensure ~/.local/bin is in PATH
if ! echo "$PATH" | tr ':' '\n' | grep -q ".local/bin"; then
  SHELL_RC="$HOME/.zshrc"
  if [ -f "$HOME/.bashrc" ] && [ ! -f "$HOME/.zshrc" ]; then
    SHELL_RC="$HOME/.bashrc"
  fi
  if ! grep -q '.local/bin' "$SHELL_RC" 2>/dev/null; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$SHELL_RC"
    info "Added ~/.local/bin to PATH in $SHELL_RC"
  fi
fi

info "workspace command installed at: ~/.local/bin/workspace"

# --- Post-install instructions ------------------------------------------------

echo ""
echo "-------------------------------------------"
echo -e "${BOLD}Installation complete!${RESET}"
echo "-------------------------------------------"
echo ""
echo "Manual step required:"
echo "  Open cmux > Settings (Cmd+,) and set:"
echo "    Automation mode -> \"cmux processes only\""
echo ""
echo "Usage:"
echo "  workspace                    # layout for current directory"
echo "  workspace ~/code/my-app      # layout for a specific project"
echo ""
echo "Layout created:"
echo "  Left:         Main terminal (for Claude Code)"
echo "  Top-right:    lazygit (interactive diff view)"
echo "  Bottom-right: Dev server / build watcher terminal"
echo ""
echo "Keybinds (cmux):"
echo "  Cmd+D           Split right"
echo "  Cmd+Shift+D     Split down"
echo "  Opt+Cmd+Arrow   Navigate panes"
echo "  Cmd+B           Toggle sidebar"
echo "  Cmd+Shift+U     Jump to notification"
echo ""
echo -e "${GREEN}Restart your terminal to pick up PATH changes.${RESET}"
echo ""
