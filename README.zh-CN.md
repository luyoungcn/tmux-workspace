<p align="center">
  <h1>tmux-workspace</h1>
  <p>项目会话自动创建 · 基于 <a href="https://github.com/gpakosz/.tmux">Oh my tmux!</a> 的分层配置</p>
</p>

---

## 这是什么？

**tmux-workspace** 是一层薄薄的增强，叠加在 [gpakosz/.tmux](https://github.com/gpakosz/.tmux) 之上。

每次启动 tmux，它自动创建预定义的项目会话——每个会话自动 cd 到指定目录、可选执行启动命令。早上打开终端就能立刻开始工作，不用手动重建工作区。

## 架构

```
~/.tmux.conf ──symlink──> ~/.tmux/.tmux.conf    ← gpakosz 基底 (git pull 升级)
~/.tmux.conf.local                                ← 个人偏好 + session 守护
~/.tmux/
  ├── .tmux.conf          ← gpakosz 原版配置，不动
  └── sessions.sh         ← 项目定义，日常只改这个
```

| 层 | 文件 | 编辑频率 |
|----|------|----------|
| 基础 | `~/.tmux/.tmux.conf` | 从不——`git pull` 升级 |
| 定制 | `~/.tmux.conf.local` | 很少——主题、按键、插件 |
| 项目 | `~/.tmux/sessions.sh` | 日常——增删项目 |

## 功能

- **自动创建会话**：tmux 服务器首次启动时（每次开机一次）
- **三种模式**：纯 shell、自动执行命令、多窗口布局
- **零额外依赖**：只需要 tmux + bash
- **分层设计**：基础配置、个人偏好、项目定义三层分离
- **幂等安全**：不会重复创建已存在的会话

## 快速开始

### 一行安装

```bash
curl -fsSL https://raw.githubusercontent.com/<user>/tmux-workspace/main/install.sh | bash
```

### 手动安装

```bash
git clone https://github.com/<user>/tmux-workspace.git /tmp/tmux-workspace
cd /tmp/tmux-workspace
bash install.sh
```

### 定义你的项目

编辑 `~/.tmux/sessions.sh`：

```bash
PROJECTS=(
  "dotfiles:~/.config:"
  "myapp:~/projects/myapp:"
  "api:~/projects/api-server:npm run dev"
)
```

### 启动

```bash
tmux
```

所有项目会话自动创建。`prefix + s` 交互式切换。

## 三种项目模式

### 模式 1：纯 shell

```bash
"myapp:~/projects/myapp:"
```

cd 后等你手动操作。

### 模式 2：shell + 启动命令

```bash
"api:~/projects/api-server:npm run dev"
```

cd 后自动执行命令，shell 保持打开。使用的是 `send-keys` 方式，命令退出后不会关闭窗口。

### 模式 3：多窗口布局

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

一个 session 里拆多个窗口（编辑器 + 服务器 + 日志）。

## 升级

```bash
# 升级 gpakosz 基底
cd ~/.tmux && git pull

# 升级 tmux-workspace 本身
# 重新运行 install.sh 即可
```

你的 `sessions.sh` 和个人定制不会被覆盖（已有文件会自动备份）。

## 小技巧

- **临时加一个会话**：`tmux new-session -d -s myapp -c ~/projects/myapp`
- **完全重启**：`tmux kill-server && tmux`
- **热重载配置**：`prefix + r`
- **快速编辑 sessions.sh**：`prefix + e` 然后导航到 `~/.tmux/sessions.sh`

## FAQ

### 修改 sessions.sh 后没有生效？

`sessions.sh` 只在 tmux 服务器**首次启动**时执行。修改后需要：

```bash
tmux kill-server && tmux
```

或者手动创建新会话：

```bash
tmux new-session -d -s newproject -c ~/code/newproject
```

### 某个项目没出现？

手动运行脚本看输出：

```bash
bash ~/.tmux/sessions.sh
```

路径不存在时会输出 `[tmux] WARNING: path not found for ...`。

### 怎么改成 Ctrl-a 作为前缀？

编辑 `~/.tmux.conf.local`，取消注释：

```tmux
set -gu prefix2
unbind C-a
unbind C-b
set -g prefix C-a
bind C-a send-prefix
```

## License

MIT — 详见 [LICENSE](LICENSE)。

基于 [gpakosz/.tmux](https://github.com/gpakosz/.tmux) 构建（WTFPLv2 / MIT 双授权）。
