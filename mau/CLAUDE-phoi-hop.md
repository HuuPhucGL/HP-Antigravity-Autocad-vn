<!-- HP-ANTIGRAVITY-BAT-DAU (muc nay do bo cai HP-Antigravity-Autocad-vn them vao) -->
## Phối hợp Antigravity + AutoCAD
- Đầu mỗi việc lớn: kiểm tra Antigravity bằng
  `powershell -ExecutionPolicy Bypass -File "<<THU_MUC_SCRIPT>>\giao_antigravity.ps1" -Kiemtra`.
  Chưa mở thì nhờ người dùng mở Antigravity.
- Chia việc để tiết kiệm token:
  - Antigravity: viết/sửa script dài (LISP, Python), phân tích dữ liệu lớn, phần lặp hàng loạt.
  - Claude: đọc hồ sơ, lập thông số + file yêu cầu ngắn, chạy, kiểm chứng bằng số đo độc lập, báo người dùng.
- Cách giao: viết `YEU CAU CHO ANTIGRAVITY.md`, chạy `giao_antigravity.ps1 -BriefFile ... -ReportFile ... -Title ...`
  trong nền, chờ đến khi file báo cáo có dòng `<<HOAN THANH>>`. Giao file đích riêng, không cho Antigravity
  ghi đè file đang dùng hay mở file .dwg gốc.
- Antigravity có thể báo "đạt" khi sai: luôn tự kiểm lại kết quả, sai thì ghi mục "Đính chính".
- Chờ quá khoảng 30 phút hoặc Antigravity không phản hồi: Claude tự làm và báo người dùng.
- AutoCAD chạy ngầm bằng `<<THU_MUC_SCRIPT>>\chay_accore.ps1` (accoreconsole) trên bản sao; không điều khiển
  chuột/bàn phím, không ghi đè hay xóa bản vẽ gốc. Kiểm tra kết quả bằng PDF/ảnh hoặc file số liệu xuất ra.
- Chia việc cho agent (tùy chọn): xem skill `hp-antigravity-autocad`.
<!-- HP-ANTIGRAVITY-KET-THUC -->
