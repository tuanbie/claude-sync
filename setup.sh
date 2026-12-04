#!/usr/bin/env bash
# Cai dat 1 lenh tren may moi (macOS / Linux / WSL):
#   bash <(GH_TOKEN=$(gh auth token -u tuanbie) gh api -H 'Accept: application/vnd.github.raw' repos/tuanbie/claude-sync/contents/setup.sh)
# Tu cai: git, gh, fzf, tmux, python3, Claude Code; clone ~/claude-sync bang tai khoan tuanbie; cai lenh cl/ccsync; keo du lieu ve.
set -euo pipefail
say() { printf "\n\033[1;36m== %s\033[0m\n" "$*"; }

say "Goi can thiet"
if [ "$(uname)" = Darwin ]; then
  command -v brew >/dev/null || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  for p in git gh fzf tmux; do command -v $p >/dev/null || brew install -q $p; done
  command -v python3 >/dev/null || xcode-select --install
elif command -v apt-get >/dev/null; then
  sudo apt-get update -qq && sudo apt-get install -y -qq git fzf tmux python3 curl
  if ! command -v gh >/dev/null; then
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg status=none
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
    sudo apt-get update -qq && sudo apt-get install -y -qq gh
  fi
else
  sudo dnf install -y -q git fzf tmux python3 'dnf-command(config-manager)'
  command -v gh >/dev/null || { sudo dnf config-manager --add-repo https://cli.github.com/packages/rpm/gh-cli.repo; sudo dnf install -y -q gh; }
fi
export PATH="$HOME/.local/bin:$PATH"
command -v claude >/dev/null || curl -fsSL https://claude.ai/install.sh | bash

say "GitHub tuanbie"
if ! gh auth token --user tuanbie >/dev/null 2>&1; then
  prev=$(gh api user --jq .login 2>/dev/null || true)
  echo "Dang nhap GitHub bang tai khoan tuanbie:"
  gh auth login --hostname github.com --git-protocol https --web
  [ -n "$prev" ] && [ "$prev" != tuanbie ] && gh auth switch --user "$prev" || true   # giu tai khoan active cu
fi
TOKEN=$(gh auth token --user tuanbie)

say "Repo ~/claude-sync"
if [ -d "$HOME/claude-sync/.git" ]; then
  git -C "$HOME/claude-sync" -c "http.extraheader=AUTHORIZATION: basic $(printf 'tuanbie:%s' "$TOKEN" | base64 | tr -d '\n')" pull -q
else
  GH_TOKEN="$TOKEN" gh repo clone tuanbie/claude-sync "$HOME/claude-sync" -- -q
fi
cd "$HOME/claude-sync"
git config user.name tuanbie
git config user.email tuanbie@users.noreply.github.com
git config --unset-all credential.https://github.com.helper 2>/dev/null || true
git config credential.https://github.com.helper ''
git config --add credential.https://github.com.helper '!f(){ echo username=tuanbie; echo password=$(gh auth token --user tuanbie); }; f'

say "Cai lenh cl / ccsync + hook"
bash ./install.sh
./bin/ccsync pull -q || true

say "Xong!"
echo "(Neu may nay chua dang nhap Claude: chon du an xong Claude se hoi dang nhap 1 lan.)"
echo "Mo terminal moi (hoac: exec \$SHELL) roi go:  cl"
