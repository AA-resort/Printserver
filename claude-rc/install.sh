#!/usr/bin/env bash
# Installs a systemd *user* service that runs `claude remote-control`
# in a detached tmux session named "claude-rc", started at boot (via linger).
# Run on printserver as the normal user (not root):  bash install.sh
set -euo pipefail

SESSION=claude-rc
WORKDIR=/home/admin3d
UNIT_DIR="$HOME/.config/systemd/user"
UNIT="$UNIT_DIR/claude-rc.service"

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this as your normal user, not root." >&2; exit 1
fi

# 1. tmux
if ! command -v tmux >/dev/null; then
  echo "Installing tmux..."
  sudo apt-get update && sudo apt-get install -y tmux
fi
TMUX_BIN=$(command -v tmux)

# 2. claude full path
CLAUDE_BIN=$(command -v claude || true)
if [ -z "$CLAUDE_BIN" ]; then
  echo "claude not found in PATH. Install it first." >&2; exit 1
fi
CLAUDE_BIN=$(readlink -f "$CLAUDE_BIN")
echo "tmux:   $TMUX_BIN"
echo "claude: $CLAUDE_BIN"

# 3. linger so the user manager starts at boot without a login
sudo loginctl enable-linger "$USER"

# 4. unit file
mkdir -p "$UNIT_DIR"
cat > "$UNIT" <<EOF
[Unit]
Description=Claude Code remote-control in tmux session $SESSION
After=network-online.target
Wants=network-online.target

[Service]
Type=forking
WorkingDirectory=$WORKDIR
Environment=PATH=$(dirname "$CLAUDE_BIN"):/usr/local/bin:/usr/bin:/bin
ExecStart=$TMUX_BIN new-session -d -s $SESSION -c $WORKDIR $CLAUDE_BIN remote-control
ExecStop=$TMUX_BIN kill-session -t $SESSION
Restart=always
RestartSec=10

[Install]
WantedBy=default.target
EOF
echo "Wrote $UNIT"

# 5. enable + start
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
systemctl --user daemon-reload
systemctl --user enable --now claude-rc.service

# 6. check
sleep 3
systemctl --user --no-pager status claude-rc.service || true
echo
echo "linger: $(loginctl show-user "$USER" -p Linger)"
"$TMUX_BIN" ls
echo
echo "--- claude-rc pane ---"
"$TMUX_BIN" capture-pane -p -t "$SESSION" | tail -n 20
