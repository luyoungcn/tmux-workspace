<p align="center">
  <h1>tmux-workspace</h1>
  <p>Auto-creating project sessions · Layered on <a href="https://github.com/gpakosz/.tmux">Oh my tmux!</a></p>
</p>

---

## What is this?

**tmux-workspace** adds automatic project-session creation to [gpakosz/.tmux](https://github.com/gpakosz/.tmux) (Oh my tmux!).

When you start tmux, it automatically creates pre-defined sessions — each opening to a specific directory and optionally running a startup command. No more manually setting up your workspace every morning.

## Architecture

```
~/.tmux.conf ──symlink──> ~/.tmux/.tmux.conf    ← gpakosz (git pull to update)
~/.tmux.conf.local                                ← your customizations + session guard
~/.tmux/
  ├── .tmux.conf          ← gpakosz base, never touch
  ├── sessions.sh         ← project definitions, edit this daily
  └── sessions.sh         ← installed by this project
```

| Layer | File | Edited? |
|-------|------|---------|
| Base | `~/.tmux/.tmux.conf` | Never — `git pull` to upgrade |
| Customizations | `~/.tmux.conf.local` | Rarely — theme, bindings, plugins |
| Projects | `~/.tmux/sessions.sh` | Daily — add/remove projects |

## Features

- **Auto-create sessions** on tmux server start (once per boot)
- **Three modes**: simple shell, auto-run command, multi-window layouts
- **Zero dependencies** beyond tmux and bash
- **Layered design**: separates base config, personal preferences, and project definitions
- **Idempotent**: won't duplicate existing sessions

## Quick Start

### One-line install

```bash
curl -fsSL https://raw.githubusercontent.com/<user>/tmux-workspace/main/install.sh | bash
```

### Manual install

```bash
git clone https://github.com/<user>/tmux-workspace.git /tmp/tmux-workspace
cd /tmp/tmux-workspace
bash install.sh
```

### Define your projects

Edit `~/.tmux/sessions.sh`:

```bash
PROJECTS=(
  "dotfiles:~/.config:"
  "myapp:~/projects/myapp:"
  "api:~/projects/api-server:npm run dev"
)
```

### Launch

```bash
tmux
```

All sessions are created automatically. Switch between them with `prefix + s`.

## Project Modes

### Mode 1: Simple shell

```bash
"myapp:~/projects/myapp:"
```

Opens a shell in the directory. You drive from there.

### Mode 2: Shell + startup command

```bash
"api:~/projects/api-server:npm run dev"
```

cd's to the directory then runs the command. The shell stays open after the command finishes.

### Mode 3: Multi-window layout

```bash
create_custom_layouts() {
  local name="myapp"
  local path="$HOME/projects/myapp"

  tmux has-session -t "$name" 2>/dev/null && return

  tmux new-session   -d -s "$name" -c "$path" -n editor
  tmux new-window    -t "$name"   -c "$path" -n server
  tmux send-keys     -t "$name:server" 'npm run dev' Enter
  tmux new-window    -t "$name"   -c "$path" -n logs
  tmux select-window -t "$name:editor"
}
```

Create a session with multiple named windows — editor, server, logs, etc.

## Upgrading

```bash
# Upgrade the gpakosz base
cd ~/.tmux && git pull

# Upgrade tmux-workspace itself
# Re-run install.sh from the latest repo
```

Your `sessions.sh` and customizations are never overwritten (existing files are backed up).

## Tips

- **Add a project temporarily**: `tmux new-session -d -s myapp -c ~/projects/myapp`
- **Kill all sessions and restart**: `tmux kill-server && tmux`
- **Reload config without restart**: `prefix + r`
- **Edit sessions.sh quickly**: `prefix + e` then navigate to `~/.tmux/sessions.sh`

## License

MIT — see [LICENSE](LICENSE).

Built on top of [gpakosz/.tmux](https://github.com/gpakosz/.tmux) (WTFPLv2 / MIT dual-licensed).
