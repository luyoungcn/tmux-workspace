#!/usr/bin/env bash
# =============================================================================
# Example: complex multi-project setup
# =============================================================================
# Copy this to ~/.tmux/sessions.sh and customize.

PROJECTS=(
  # Simple shell sessions
  "dotfiles:~/.config:"
  "notes:~/notes:"

  # Auto-start dev servers
  "api:~/projects/api-server:npm run dev"
  "frontend:~/projects/frontend:yarn dev"
)

create_custom_layouts() {
  # ---- myapp: 3-window layout (editor + server + logs) ----
  local name="myapp"
  local path="$HOME/projects/myapp"

  if ! tmux has-session -t "$name" 2>/dev/null; then
    tmux new-session   -d -s "$name" -c "$path" -n editor
    tmux new-window    -t "$name"   -c "$path" -n server
    tmux send-keys     -t "$name:server" 'npm run dev' Enter
    tmux new-window    -t "$name"   -c "$path" -n logs
    tmux select-window -t "$name:editor"
    echo "[tmux] Created custom layout: $name ($path)"
  fi
}
