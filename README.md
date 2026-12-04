# HP-Antigravity-Autocad-vn

Bộ cài giúp **Claude Code** phối hợp với **Antigravity** (Google) và **AutoCAD chạy ngầm** để xử lý bản vẽ, tiết kiệm token:

- **Claude**: đọc hồ sơ, lập file yêu cầu ngắn, chạy AutoCAD ngầm, **tự kiểm chứng bằng số đo độc lập**, báo cáo.
- **Antigravity**: viết / sửa script dài (AutoLISP, Python), phân tích dữ liệu lớn, phần lặp hàng loạt.
- **AutoCAD**: chạy bằng `accoreconsole` (không giao diện) trên **bản sao** file — không chiếm chuột, không đụng file gốc.

Viết cho kỹ sư AutoCAD tại Việt Nam, hướng dẫn tiếng Việt. Giấy phép MIT.

## Cài nhanh: dán một lời nhắn vào Claude Code

Yêu cầu trước: Windows 10/11, **AutoCAD bản đầy đủ 2020+** (AutoCAD LT không có AutoLISP / accoreconsole), **Antigravity đã cài và đăng nhập**, Claude Code.

Mở Claude Code trên máy cần cài, dán nguyên đoạn dưới vào ô chat:

```text
Hãy cài bộ phối hợp Claude + Antigravity + AutoCAD cho máy này theo repo https://github.com/HuuPhucGL/HP-Antigravity-Autocad-vn :
1. Tải repo về C:\HP-Antigravity-Autocad-vn (git clone; chưa có git thì tải ZIP từ GitHub và giải nén). Đọc README.md, skills/ và agents/.
2. Chạy kiem-tra.ps1 (powershell -ExecutionPolicy Bypass -File C:\HP-Antigravity-Autocad-vn\kiem-tra.ps1), báo tôi bảng kết quả. Thiếu phần mềm thì chỉ trang chính thức để tôi tự cài, không tự tải phần mềm lạ. Antigravity chưa mở thì nhắc tôi mở và đăng nhập.
3. Đọc cai-dat.ps1 trước khi chạy, rồi chạy: powershell -ExecutionPolicy Bypass -File C:\HP-Antigravity-Autocad-vn\cai-dat.ps1
   (bộ cài không ghi đè file đã có, sao lưu CLAUDE.md trước khi thêm mục phối hợp).
4. Chạy thử: powershell -ExecutionPolicy Bypass -File C:\HP-Antigravity-Autocad-vn\thu-nghiem\chay_thu.ps1 , mở PDF kết quả xem có hình chữ nhật 1000 x 500.
5. Thử giao Antigravity: viết file yêu cầu nhỏ (lệnh LISP vẽ hình vuông 300 mm, ghi số liệu kiểm chứng ra txt), giao bằng giao_antigravity.ps1 -ChoPhut 15, chạy lệnh đó ngầm bằng chay_accore.ps1 và tự kiểm lại số liệu.
6. Báo tôi bằng tiếng Việt: phần nào ĐẠT, phần nào tôi cần tự làm. Nhắc tôi khởi động lại Claude Code.
```

> Lệnh PowerShell gọi AutoCAD / Antigravity có thể bị sandbox của Claude Code chặn. Khi Claude hỏi quyền chạy, đọc lệnh rồi cho phép.

## Bộ này gồm

| Thành phần | Việc làm |
|---|---|
| `kiem-tra.ps1` | Kiểm tra máy (chỉ đọc): AutoCAD + accoreconsole, template, Antigravity đã cài / đang mở, Git, Python |
| `cai-dat.ps1` | Chép script, skill, agent vào `~/.claude`; thêm mục "Phối hợp Antigravity + AutoCAD" vào `CLAUDE.md` (có dấu mốc, không thêm 2 lần, có sao lưu). `-ThuMucClaude` để cài thử chỗ khác |
| `scripts/giao_antigravity.ps1` | Giao việc cho Antigravity: `-Kiemtra`, `-BriefFile`, `-ReportFile`, `-Title`, `-ChoPhut` (chờ dòng `<<HOAN THANH>>`) |
| `scripts/chay_accore.ps1` | Chạy `.scr` / `.lsp` bằng accoreconsole trên bản sao, có giới hạn thời gian, ghi log UTF-8 |
| `skills/hp-antigravity-autocad/` | Skill quy trình: kiểm tra → lập yêu cầu → giao → đọc mã → chạy ngầm → kiểm chứng → báo cáo |
| `agents/` | 5 agent chia việc (bảng dưới) |
| `thu-nghiem/` | Lệnh LISP mẫu `HP-THU` + `chay_thu.ps1` để thử kết nối (ra DWG + PDF + số liệu kiểm chứng) |
| `mau/CLAUDE-phoi-hop.md` | Đoạn quy tắc thêm vào CLAUDE.md |

## Agent chia việc

| Agent | Nhiệm vụ |
|---|---|
| `cai-dat-kiem-may` | Kiểm tra máy và kết quả cài đặt (chỉ đọc) |
| `antigravity-giao-viec` | Viết file yêu cầu, giao Antigravity, chờ `<<HOAN THANH>>`, đọc lại mã trước khi chạy |
| `lisp-viet-nhanh` | Viết LISP / `.scr` ngắn trực tiếp, hoặc thay Antigravity khi nó không phản hồi |
| `autocad-chay-ngam` | Chạy accoreconsole trên bản sao, đọc log, xử lý quá giờ |
| `kiem-chung-ket-qua` | Đo lại độc lập, so tiêu chí đạt, ghi mục **Đính chính** khi báo cáo sai |

Claude chính làm chỉ huy; mỗi agent trả báo cáo `KẾT QUẢ / FILE RA / ĐÃ KIỂM / LỖI CÒN / CÂU HỎI`. Không muốn chia việc thì cứ dùng skill bình thường.
Cài kiểu plugin: `/plugin marketplace add HuuPhucGL/HP-Antigravity-Autocad-vn` rồi `/plugin install hp-antigravity-autocad-vn@hp-antigravity-autocad-vn` (cách này không chép script và không sửa CLAUDE.md — nên dùng `cai-dat.ps1`).

## Lưu ý quan trọng

- **Giao diện nội bộ của Antigravity:** `giao_antigravity.ps1` đọc file `~/.gemini/antigravity/daemon/hub_*.json` và gọi lệnh `language_server.exe agentapi`. Đây không phải giao diện công khai, Antigravity cập nhật có thể làm script hết chạy. Khi đó Claude tự viết script (agent `lisp-viet-nhanh`). Kiểm tra lại bằng `giao_antigravity.ps1 -Kiemtra`.
- **Antigravity có thể báo "đạt" khi sai.** Quy trình bắt buộc Claude đo lại độc lập.
- **An toàn file:** mọi lệnh chạy trên bản sao; bộ cài không ghi đè, không xóa file của bạn.
- Đường dẫn có chữ tiếng Việt có dấu có thể làm AutoCAD báo "Illegal characters in path" — làm việc trong thư mục không dấu.
- Đã chạy thử trên Windows 11 + AutoCAD 2023. Bản khác: cần kiểm tra.

## Gỡ cài đặt
Xóa thư mục `~/.claude/hp-antigravity`, `~/.claude/skills/hp-antigravity-autocad`, 5 file agent trong `~/.claude/agents`, và đoạn giữa hai dấu mốc `HP-ANTIGRAVITY-BAT-DAU` / `HP-ANTIGRAVITY-KET-THUC` trong `CLAUDE.md`.

## Repo liên quan
- [HP-MCP-Autocad](https://github.com/HuuPhucGL/HP-MCP-Autocad) — MCP điều khiển AutoCAD trực tiếp (có chốt không xóa, không ghi đè).
- [HP-skill-revit-VN](https://github.com/HuuPhucGL/HP-skill-revit-VN) — bộ skill Revit + 14 agent.
- [HP-MCP-Revit-vn](https://github.com/HuuPhucGL/HP-MCP-Revit-vn) — kết nối Claude ↔ Revit.

## Giấy phép
MIT. Xem [LICENSE](LICENSE).
