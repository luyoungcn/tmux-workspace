#!/usr/bin/env bash
set -e

# =============================================================================
# tmux-workspace — Installer
# =============================================================================
# One command to set up a layered tmux environment:
#   gpakosz/.tmux (base) + tmux-workspace (session auto-creation)
# =============================================================================

REPO="https://github.com/gpakosz/.tmux.git"
TMUX_DIR="$HOME/.tmux"
TMUX_CONF="$HOME/.tmux.conf"
TMUX_CONF_LOCAL="$HOME/.tmux.conf.local"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# ---- helpers ------------------------------------------------------------------

info()  { printf '\033[1;34m➜\033[0m %s\n' "$*"; }
ok()    { printf '\033[1;32m✓\033[0m %s\n' "$*"; }
warn()  { printf '\033[1;33m⚠\033[0m %s\n' "$*"; }
err()   { printf '\033[1;31m✗\033[0m %s\n' "$*"; exit 1; }
backup(){ [ -e "$1" ] && cp "$1" "$1.bak.$(date +%Y%m%d%H%M%S)" && warn "Backed up: $1"; }

# ---- prerequisites -----------------------------------------------------------

command -v tmux >/dev/null 2>&1 || err "tmux is required. Install with: brew install tmux"
info "tmux $(tmux -V) detected"

# ---- base: gpakosz/.tmux -----------------------------------------------------

if [ -d "$TMUX_DIR/.git" ] && [ "$(cd "$TMUX_DIR" && git remote get-url origin 2>/dev/null)" = "$REPO" ]; then
  info "Updating gpakosz/.tmux..."
  cd "$TMUX_DIR" && git pull --ff-only
else
  if [ -d "$TMUX_DIR" ]; then
    backup "$TMUX_DIR"
  fi
  info "Cloning gpakosz/.tmux..."
  rm -rf "$TMUX_DIR"
  git clone --depth 1 "$REPO" "$TMUX_DIR"
fi
ok "gpakosz/.tmux ready"

# ---- symlink -----------------------------------------------------------------

if [ -L "$TMUX_CONF" ] || [ -f "$TMUX_CONF" ]; then
  backup "$TMUX_CONF"
fi
ln -sf .tmux/.tmux.conf "$TMUX_CONF"
ok "Symlink: ~/.tmux.conf -> .tmux/.tmux.conf"

# ---- local config ------------------------------------------------------------

backup "$TMUX_CONF_LOCAL"
cp "$SCRIPT_DIR/.tmux.conf.local" "$TMUX_CONF_LOCAL"
ok "Installed: ~/.tmux.conf.local"

# ---- sessions script ---------------------------------------------------------

cp "$SCRIPT_DIR/sessions.sh" "$TMUX_DIR/sessions.sh"
chmod +x "$TMUX_DIR/sessions.sh"
ok "Installed: ~/.tmux/sessions.sh"

# ---- done --------------------------------------------------------------------

echo ""
echo "  ╔══════════════════════════════════════════════════════════════╗"
echo "  ║           tmux-workspace installed successfully!            ║"
echo "  ╠══════════════════════════════════════════════════════════════╣"
echo "  ║  1. Edit ~/.tmux/sessions.sh to define your projects        ║"
echo "  ║  2. Edit ~/.tmux.conf.local to tweak appearance & bindings  ║"
echo "  ║  3. Run: tmux                                              ║"
echo "  ╚══════════════════════════════════════════════════════════════╝"
echo ""
