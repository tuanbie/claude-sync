#!/usr/bin/env bash
# Chay TREN EC2 (Ubuntu 22.04/24.04 hoac Amazon Linux 2023), bang user dang nhap (ubuntu/ec2-user).
# Duoc goi boi ec2/deploy.sh tu Mac. Chay lai nhieu lan van an toan.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

echo "== Goi he thong"
if command -v apt-get >/dev/null; then
  sudo apt-get update -qq
  sudo apt-get install -y -qq git tmux mosh fzf python3 rsync curl unzip build-essential ripgrep jq
  if ! command -v gh >/dev/null; then
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg status=none
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
    sudo apt-get update -qq && sudo apt-get install -y -qq gh
  fi
  if ! command -v node >/dev/null; then
    curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash - >/dev/null
    sudo apt-get install -y -qq nodejs
  fi
else
  sudo dnf install -y -q git tmux python3 rsync tar unzip gcc-c++ make jq 'dnf-command(config-manager)'
  sudo dnf config-manager --add-repo https://cli.github.com/packages/rpm/gh-cli.repo || true
  sudo dnf install -y -q gh
  command -v node >/dev/null || { curl -fsSL https://rpm.nodesource.com/setup_22.x | sudo bash - >/dev/null; sudo dnf install -y -q nodejs; }
fi

# swap 4G cho build Node/RN tren may it RAM
if ! swapon --show | grep -q swapfile; then
  sudo fallocate -l 4G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile >/dev/null && sudo swapon /swapfile
  echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab >/dev/null
fi

echo "== Claude Code"
command -v claude >/dev/null || [ -x "$HOME/.local/bin/claude" ] || curl -fsSL https://claude.ai/install.sh | bash
export PATH="$HOME/.local/bin:$PATH"

echo "== Tailscale"
command -v tailscale >/dev/null || curl -fsSL https://tailscale.com/install.sh | sh

echo "== GitHub (tuanbie) + repo claude-sync"
if gh auth status >/dev/null 2>&1; then
  gh auth setup-git
  [ -d "$HOME/claude-sync/.git" ] || gh repo clone tuanbie/claude-sync "$HOME/claude-sync"
  git -C "$HOME/claude-sync" pull -q || true
  git config --global user.name >/dev/null || git config --global user.name tuanbie
  git config --global user.email >/dev/null || git config --global user.email tuanbie@users.noreply.github.com
  bash "$HOME/claude-sync/install.sh"
  "$HOME/claude-sync/bin/ccsync" pull
else
  echo "!! Chua dang nhap gh. Chay: gh auth login  roi chay lai script nay."
fi

echo "== tmux"
[ -f "$HOME/.tmux.conf" ] || cat > "$HOME/.tmux.conf" <<'EOF'
set -g mouse on
set -g history-limit 100000
set -g default-terminal "tmux-256color"
set -g status-right "#S | %H:%M"
EOF

echo "== systemd: ccsync moi 10 phut + Remote Control khi khoi dong"
mkdir -p "$HOME/.config/systemd/user"
cat > "$HOME/.config/systemd/user/ccsync.service" <<EOF
[Unit]
Description=claude-sync
[Service]
Type=oneshot
Environment=PATH=$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin
ExecStart=$HOME/.local/bin/ccsync sync -q --idle 600
EOF
cat > "$HOME/.config/systemd/user/ccsync.timer" <<'EOF'
[Unit]
Description=claude-sync moi 10 phut
[Timer]
OnBootSec=2min
OnUnitActiveSec=10min
[Install]
WantedBy=timers.target
EOF
cat > "$HOME/.config/systemd/user/ccproj-rc.service" <<EOF
[Unit]
Description=Bat Remote Control cho cac du an rc=1
After=network-online.target
[Service]
Type=oneshot
RemainAfterExit=yes
Environment=PATH=$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin
ExecStart=$HOME/.local/bin/ccproj rc-all
[Install]
WantedBy=default.target
EOF
sudo loginctl enable-linger "$USER"
systemctl --user daemon-reload
systemctl --user enable --now ccsync.timer
[ -d "$HOME/claude-sync" ] && systemctl --user enable ccproj-rc.service

echo
echo "== Bootstrap xong. Viec can lam bang tay (1 lan):"
command -v tailscale >/dev/null && ! tailscale status >/dev/null 2>&1 && echo "  sudo tailscale up --ssh      # dang nhap Tailscale"
echo "  claude                       # dang nhap Claude (/login), xong thi /exit"
echo "  ccproj ls                    # xem du an; ccproj rc <ten> de bat Remote Control"
