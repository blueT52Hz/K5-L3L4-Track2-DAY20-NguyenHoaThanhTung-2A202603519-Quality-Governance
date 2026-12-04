# Phản tư kỹ thuật

| Nội dung | Ghi nhận |
|---|---|
| Một quyết định kỹ thuật đã đổi sau phép kiểm | Ở CP2, mình giữ bản Gold đang dùng khi phép đối soát cho thấy một sự kiện phát lại khiến đơn `O-1042` bị tính thành 480.000 VND, gấp đôi mức 240.000 VND ở Silver. Mình chỉ chuyển từ `HOLD` sang `PUBLISH` khi bản Gold mới khớp với Silver cả về số hàng (2) lẫn tổng tiền (460.000 VND), như ghi trong [kết quả đối soát](../results/gate.json). |
| Một giới hạn còn lại | Phép đo PII đạt 78/78 trên bộ công khai. Một ghi chú chứa tên riêng viết tự do vẫn có thể đi qua bộ dò chỉ nhận email, điện thoại và số định danh. Trước khi mở quyền đọc ghi chú thật, cần kiểm tra thêm mẫu văn bản đã gắn nhãn tên riêng. |
| Mức dùng AI và cách kiểm tra | Dùng OpenAI Codex hướng dẫn triển khai CP0–CP6. Cách kiểm tra chạy pipeline và bộ chấm công khai, lần theo `raw_ref` đến dòng 370 và sổ thanh toán, rồi đối chiếu run ID, quyết định truy cập và số truy vấn với bằng chứng do chương trình sinh. |
