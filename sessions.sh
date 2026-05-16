#!/usr/bin/env bash
# =============================================================================
# Session definitions — the only file you edit day to day
# =============================================================================
# Format: "name:path:command(optional)"
#   name:    short name shown in `tmux ls`
#   path:    absolute path or ~-prefixed, skipped if not found
#   command: leave empty to just cd; otherwise runs after cd (shell stays open)
#
# Quick reference:
#   Just a shell    → "myapp:~/projects/myapp:"
#   Run a command   → "api:~/projects/api:npm run dev"
#   Multi-window    → use create_custom_layouts() below
#
# After editing: tmux kill-server && tmux  (or create sessions manually)
# =============================================================================

PROJECTS=(
  "dotfiles:~/.config:"

  # Uncomment and customize:
  # "myapp:~/projects/myapp:"
  # "api:~/projects/api-server:npm run dev"
  # "frontend:~/projects/frontend:yarn dev"
  # "notes:~/notes:"
  # "infra:~/infra:"
)

# =============================================================================
# Custom multi-window layouts (optional)
# =============================================================================
# Use tmux native commands to build sessions with multiple windows.
# Example included below.

create_custom_layouts() {
  # --- Example: editor + server + logs in one session ---
  #
  # local name="myapp"
  # local path="$HOME/projects/myapp"
  # tmux has-session -t "$name" 2>/dev/null && return
  # tmux new-session   -d -s "$name" -c "$path" -n editor
  # tmux new-window    -t "$name"   -c "$path" -n server
  # tmux send-keys     -t "$name:server" 'npm run dev' Enter
  # tmux new-window    -t "$name"   -c "$path" -n logs
  # tmux select-window -t "$name:editor"
  # echo "[tmux] Created custom layout: $name"

  :
}

# =============================================================================
# Creation logic — no need to modify below
# =============================================================================

for entry in "${PROJECTS[@]}"; do
  [[ -z "$entry" || "$entry" =~ ^[[:space:]]*# ]] && continue

  IFS=':' read -r name path cmd <<< "$entry"
  eval path="$path"

  tmux has-session -t "$name" 2>/dev/null && continue

  if [ ! -d "$path" ]; then
    echo "[tmux] WARNING: path not found for '$name': $path"
    continue
  fi

  tmux new-session -d -s "$name" -c "$path"

  if [ -n "$cmd" ]; then
    tmux send-keys -t "$name" "$cmd" Enter
  fi

  echo "[tmux] Created session: $name ($path)"
done

create_custom_layouts
