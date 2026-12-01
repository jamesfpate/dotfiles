#!/usr/bin/env bash

set -e

echo "================================"
echo " Mac Bootstrap"
echo "================================"

# Derive dotfiles root from script location (this script lives in setup/)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(dirname "$SCRIPT_DIR")"
echo "Dotfiles: $DOTFILES_DIR"

# ── Homebrew ─────────────────────────────────────────────────────────────────
# Before chezmoi: its rexume script installs through brew. Brew only holds what mise can't (casks, rexume's tap);
# command-line tools come from mise.

echo ""
echo "→ Installing Homebrew..."
if [ ! -x /opt/homebrew/bin/brew ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
# Also when brew is installed but not yet on PATH (a rerun before .shellrc is in place): the chezmoi scripts need it.
eval "$(/opt/homebrew/bin/brew shellenv)"

# ── Mise ─────────────────────────────────────────────────────────────────────
# Its own installer, into ~/.local/bin, even with Homebrew present: .shellrc activates that copy and
# `mise self-update` only works on it.

echo ""
echo "→ Installing mise..."
if [ ! -x "$HOME/.local/bin/mise" ]; then
  curl https://mise.run | sh
fi

export PATH="$HOME/.local/bin:$PATH"
eval "$("$HOME/.local/bin/mise" activate bash)"

# ── Chezmoi + dotfiles ───────────────────────────────────────────────────────
# chezmoi through `mise exec` for this first run (mise's config, which lists chezmoi, is one of the files it writes).

echo "→ Applying dotfiles from $DOTFILES_DIR..."
mise exec chezmoi@latest -- chezmoi init --apply --source "$DOTFILES_DIR"

# Install mise tools
echo ""
echo "→ Installing mise tools..."
mise install

# ── Claude Code ──────────────────────────────────────────────────────────────

echo ""
echo "→ Installing Claude Code..."
if ! command -v claude &>/dev/null; then
  curl -fsSL https://claude.ai/install.sh | bash
fi

# ── Shell Color Scripts ──────────────────────────────────────────────────────

echo ""
echo "→ Installing shell-color-scripts..."
if ! command -v colorscript &>/dev/null; then
  git clone --depth=1 https://gitlab.com/dwt1/shell-color-scripts.git /tmp/shell-color-scripts || \
    git clone --depth=1 https://github.com/Misairuzame/shell-color-scripts.git /tmp/shell-color-scripts
  cd /tmp/shell-color-scripts
  sudo make install
  cd -
  rm -rf /tmp/shell-color-scripts
fi

# ── Fonts ────────────────────────────────────────────────────────────────────

echo ""
echo "→ Installing Meslo Nerd Font..."
oh-my-posh font install meslo

# ── Done ─────────────────────────────────────────────────────────────────────

echo ""
echo "================================"
echo " Setup complete!"
echo "================================"
echo ""
echo "Next steps:"
echo "  1. Open a new terminal (or: exec zsh)"
echo ""
echo "Installed:"
mise current
