#!/usr/bin/env bash
# Chay TREN MAC: dua bootstrap len EC2 va chay.
#   ec2/deploy.sh <user@ip> <duong-dan-key.pem>
# Token GitHub cua tai khoan tuanbie duoc chuyen qua SSH (stdin) de EC2 clone duoc repo private.
set -euo pipefail
HOST="${1:?user@ip, vd ubuntu@1.2.3.4}"
KEY="${2:?duong dan file .pem}"
DIR="$(cd "$(dirname "$0")" && pwd)"
SSH=(ssh -i "$KEY" -o StrictHostKeyChecking=accept-new "$HOST")

chmod 600 "$KEY"
echo "== Kiem tra ket noi"; "${SSH[@]}" 'uname -a'

echo "== Cai gh tam (neu can) va dang nhap tuanbie"
scp -i "$KEY" "$DIR/bootstrap.sh" "$HOST:/tmp/ccsync-bootstrap.sh"
# chay bootstrap lan 1 de cai gh; neu chua co auth no se bo qua phan clone
"${SSH[@]}" 'bash /tmp/ccsync-bootstrap.sh' || true
gh auth token --user tuanbie | "${SSH[@]}" 'gh auth login --with-token && gh auth status'
echo "== Chay bootstrap lan 2 (clone repo, cai hook, systemd)"
"${SSH[@]}" 'bash /tmp/ccsync-bootstrap.sh'
echo
echo "Tiep theo: ${SSH[*]} -t 'claude'   # de dang nhap Claude 1 lan"
