# claude-sync (private)

Đồng bộ `~/.claude` giữa các máy (Mac, EC2...) qua repo này, và chạy Claude Code 24/7 trên EC2, điều khiển từ điện thoại hoặc máy khác.

## Được đồng bộ
| Mục | Ghi chú |
|---|---|
| `settings.json`, `CLAUDE.md`, `keybindings.json`, `statusline-command.sh` | đường dẫn HOME được đổi tự động theo máy |
| `skills/`, `agents/`, `commands/`, `output-styles/` | trừ `skills/synced` (claude.ai tự quản) |
| `handoff/` | ghi chú bàn giao, tạo bằng skill `handoff` |
| `projects/*/memory/` | memory theo dự án |
| `projects/*/*.jsonl` | session: **gzip + che secret + thay ảnh bằng ảnh 1×1** → vẫn `claude --resume <id>` được |

Không đồng bộ: thông tin đăng nhập, `history.jsonl`, cache, `file-history`, subagent logs, dự án trong `ccsync.exclude` (mặc định Terralogic).
Thư mục project được chuẩn hoá theo HOME (`HOME-Documents-BileTeck`), nên chỉ cần clone code về **cùng đường dẫn tương đối** (`~/Documents/BileTeck/...`) là memory/session khớp.

## Máy Linux dùng chung với Claude công ty
`bash install-personal.sh` → Claude cá nhân dùng `~/.claude-personal`, không đụng `~/.claude` của công ty.
- Lệnh: `clp` (Claude cá nhân), `clpp` (chọn dự án/session như `cl`), `ccsync-p`, `ccproj-p`. `cl` vẫn là Claude công ty.
- Hook SessionStart/Stop/SessionEnd + systemd timer `ccsync-personal.timer` (10 phút) → đồng bộ như trên Mac.
- Exclude riêng máy: `~/.claude-personal/.ccsync.exclude` (settings/statusline giữ local; chặn terralogic/blazeup/harness).
- Dùng tài khoản Claude khác (vd công ty): `claude setup-token`, lưu `export CLAUDE_CODE_OAUTH_TOKEN=...` vào `~/.claude-personal/.oauth-token.env` (chmod 600).
- Code phải nằm **cùng đường dẫn tương đối như trên Mac** (`~/Documents/BileTeck/...`) để session/memory khớp; `clpp` tự clone đúng chỗ.

## Cài trên máy mới — 1 lệnh
```bash
gh auth login   # chỉ khi máy chưa đăng nhập tài khoản tuanbie
bash <(GH_TOKEN=$(gh auth token -u tuanbie) gh api -H 'Accept: application/vnd.github.raw' repos/tuanbie/claude-sync/contents/setup.sh)
```
Sau đó mở terminal mới, gõ **`cl`** → chọn dự án → chọn session cũ hoặc `+ Session moi`.
`cl backend` (bỏ qua bước chọn dự án) · `cl backend new` · `cl .` (thư mục hiện tại)

## Lệnh khác
```bash
ccsync            # pull + push
ccsync status     # xem trước
ccsync compact    # xoá lịch sử git khi repo phình (máy khác tự reset)
ccproj            # chọn dự án → mở claude trong tmux
ccproj rc <tên>   # bật Remote Control cho dự án → điều khiển từ app Claude / claude.ai/code
ccproj ls | sh <tên> | add <tên> <url> <đường-dẫn> [1]
```
Hook tự động:
- **Đầu session**: `ccsync pull`. Lệnh `cl` cũng pull trước khi hiện danh sách nên thấy ngay session vừa làm ở máy khác.
- **Xong mỗi lượt trả lời** (hook `Stop`): `ccsync hook --throttle 120` đẩy session lên GitHub, tối đa 1 lần/2 phút cho mỗi session; lượt cuối trong khoảng chờ vẫn được đẩy khi hết 2 phút.
- **Thoát session** (`SessionEnd`): đẩy ngay.
- Hook tách hẳn khỏi Claude (không làm chậm, không bị dừng khi Claude thoát). Nhật ký: `~/.claude/.ccsync-hook.log`.
- `.git` vượt 800 MB thì tự compact (`CCSYNC_COMPACT_MB` để đổi). Trên EC2 có thêm systemd timer chạy mỗi 10 phút.

Làm tiếp ở máy khác: `cl` → chọn dự án → chọn session → `claude --resume`. Claude đọc lại lịch sử có sẵn thay vì phải giải thích lại từ đầu. Session rất dài thì nên `/compact` trước khi chuyển máy để lượt đầu ở máy mới tốn ít token hơn.

## Cài trên máy mới (Mac/Linux)
```bash
gh repo clone tuanbie/claude-sync ~/claude-sync && ~/claude-sync/install.sh && ccsync pull
```

## EC2
```bash
~/claude-sync/ec2/deploy.sh ubuntu@<IP> ~/path/key.pem   # chạy trên Mac
ssh -i key.pem ubuntu@<IP> -t claude                     # đăng nhập Claude 1 lần, /exit
ssh ... 'sudo tailscale up --ssh'                        # tuỳ chọn: VPN, sau đó đóng port 22
```
Security group: chỉ mở 22/tcp (và 60000-61000/udp nếu dùng mosh) cho IP của bạn. Có Tailscale rồi thì đóng hẳn 22.

Làm việc trên EC2: `ccproj open backend`, code, `git push` → CI/CD build như bình thường. Trên điện thoại: app Claude → Code → chọn session `backend` (Remote Control) hoặc Termius qua Tailscale → `tmux attach`.
