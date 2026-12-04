---
name: hp-antigravity-autocad
description: "Phối hợp Claude Code với Antigravity (Google) và AutoCAD chạy ngầm để làm việc bản vẽ tiết kiệm token: Claude lập yêu cầu ngắn, Antigravity viết LISP/Python dài, Claude chạy bằng accoreconsole trên bản sao file .dwg rồi tự kiểm chứng kết quả. Dùng khi người dùng nói \"giao Antigravity\", \"viết LISP\", \"chạy lệnh AutoCAD hàng loạt\", \"xử lý file dwg ngầm\", \"kết nối Antigravity với AutoCAD\", \"kiểm tra Antigravity\", kể cả khi không nhắc tên skill."
---

# Claude + Antigravity + AutoCAD (chạy ngầm)

Script nằm ở `~/.claude/hp-antigravity/scripts/` (bộ cài chép vào):
- `giao_antigravity.ps1` — giao việc cho Antigravity, `-Kiemtra` để kiểm tra, `-ChoPhut N` để chờ xong.
- `chay_accore.ps1` — chạy AutoCAD ngầm (accoreconsole) trên bản sao, ghi log.

## Nguyên tắc
- **Không chiếm máy người dùng:** không điều khiển chuột/bàn phím, không mở AutoCAD có giao diện, không đưa cửa sổ lên trước.
- **Không đụng file gốc:** chép sang thư mục làm việc rồi mới chạy; lưu bản mới bằng tên mới. Không xóa file khi chưa hỏi.
- **Không tin báo cáo "đạt":** Antigravity từng bịa số và báo đạt khi sai. Claude luôn tự đo lại độc lập; sai thì ghi mục **Đính chính**.
- Thiếu thông số kỹ thuật (kích thước, cao độ, layer, tỷ lệ) thì hỏi người dùng, không tự đoán.
- Đường dẫn có chữ tiếng Việt có dấu có thể làm AutoCAD báo "Illegal characters in path": làm trong thư mục không dấu (vd `C:\HP_TAM\<viec>`).
- Lệnh PowerShell chạy accoreconsole/Antigravity nên chạy nền; nếu sandbox chặn thì cần quyền chạy ngoài sandbox.

## Quy trình
1. **Kiểm tra:** `powershell -ExecutionPolicy Bypass -File "%USERPROFILE%\.claude\hp-antigravity\scripts\giao_antigravity.ps1" -Kiemtra`.
   - `CHUA MO` → nhờ người dùng mở Antigravity và đăng nhập. `CHUA CAI` → Claude tự làm phần viết script.
2. **Lập yêu cầu** `YEU CAU CHO ANTIGRAVITY.md` (ngắn, đủ): mục tiêu, đầu vào (đường dẫn), file đích riêng, quy ước (tên file không dấu, đầu file ghi tên lệnh – công dụng – cách dùng – ngày, chú thích tiếng Việt, lời nhắc không dấu, UNDO Begin/End), tiêu chí đạt có số đo cụ thể, cấm mở .dwg gốc.
3. **Giao:** `giao_antigravity.ps1 -BriefFile ... -ReportFile ... -Title ... -ChoPhut 30` (chạy nền). Quá 30 phút → Claude tự viết.
4. **Đọc lại mã** Antigravity viết trước khi chạy (không có lệnh xóa file, không ghi đè ngoài thư mục làm việc).
5. **Chạy ngầm:** viết `.scr` (vd `(load "lenh.lsp")`, gọi lệnh, `_.QSAVE`), rồi
   `chay_accore.ps1 -Dwg <file gốc> -Scr <lenh.scr> -Ra <thư mục làm việc>`.
6. **Kiểm chứng độc lập:** cho LISP ghi số liệu ra `.txt`/`.csv` (đếm đối tượng, chiều dài, diện tích) hoặc in PDF (`-PLOT` với `DWG To PDF.pc3`) rồi xem ảnh. So với tiêu chí đạt.
7. **Báo người dùng:** file ra, số đo kiểm chứng, phần Đính chính (nếu có), cách nạp LISP bằng `APPLOAD` và tên lệnh.

## Chia việc cho agent (tùy chọn)
Muốn chia việc thì Claude chính làm chỉ huy, giao cho các agent (thư mục `~/.claude/agents/`):

| Bước | Agent | Ghi chú |
|---|---|---|
| 1 | `cai-dat-kiem-may` | Chỉ đọc |
| 2–3 | `antigravity-giao-viec` | Việc dài, lặp; chạy nền |
| 2' | `lisp-viet-nhanh` | Việc ngắn (< ~80 dòng) hoặc Antigravity không phản hồi |
| 5 | `autocad-chay-ngam` | Chỉ chạy trên bản sao |
| 6 | `kiem-chung-ket-qua` | Đo độc lập, ghi Đính chính |

Mỗi agent trả báo cáo `KẾT QUẢ / FILE RA / ĐÃ KIỂM / LỖI CÒN / CÂU HỎI`. Chỉ huy hỏi người dùng các mục `CÂU HỎI`.

## Lỗi hay gặp
| Hiện tượng | Xử lý |
|---|---|
| `CHUA MO` khi -Kiemtra | Mở Antigravity, đăng nhập, chạy lại |
| Antigravity đã cập nhật, `agentapi` báo lỗi | Giao diện nội bộ đã đổi: Claude tự viết script, báo người dùng kiểm tra bản mới của repo |
| Antigravity nhận việc (có `conversationId`) nhưng `-ChoPhut` báo `QUA GIO`, không có file báo cáo | Antigravity thường đang chờ người dùng bấm cho phép ghi file / chạy lệnh trong cửa sổ của nó. Nhờ người dùng xem cửa sổ Antigravity, hoặc bật tự cho phép trong cài đặt Antigravity. Không chờ được thì Claude tự viết (`lisp-viet-nhanh`) |
| accoreconsole `QUA GIO` | Script chờ nhập liệu (thiếu tham số lệnh) hoặc hộp thoại; kiểm tra `.scr` đủ dòng trả lời, dùng lệnh dạng `-LENH` |
| "Illegal characters in path" | Chuyển sang thư mục không dấu |
| Chữ tiếng Việt lỗi trong LISP | Viết dạng `\U+XXXX`, font Unicode (Arial) |
