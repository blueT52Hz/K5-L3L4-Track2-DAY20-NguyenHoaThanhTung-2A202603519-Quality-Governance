# Báo cáo công bố orders

## R1 · Chất lượng và đối soát

Nguồn số liệu: [Chất lượng](../results/quality.json) · [Tích hợp](../results/integration.json) · [Đối soát Gold](../results/gate.json)

Q01 phát hiện 32/4.054 khóa sai số tiền và Q02 phát hiện 8/2.000 đơn sai trạng thái, khiến lô đầu vào nhận `HOLD`. Q03 và Q04 lần lượt ghi nhận 9 và 27 lần nhận lỗi trên 4.252, với hành động `QUARANTINE`. Q05 cảnh báo `WARN` cho 162/4.090 khóa trùng, còn Q06 có 60/4.252 lần nhận ngoài cửa sổ nhưng vẫn `PASS` ở ngưỡng 95%, kèm cảnh báo đến muộn riêng. Đổi hành động khi thất bại của Q05 hoặc Q06 thành `HOLD` sẽ chặn cả lô chỉ vì trùng hoặc trễ vượt ngưỡng, dù có thể khử replay và đối soát thành công. Gold so cả số hàng lẫn số tiền theo cutoff, ngày, vùng và tiền tệ để phát hiện sai lệch bù trừ giữa các nhóm. Trong ca `hold`, replay làm ứng viên tính O-1042 thành 480.000 VND so với 240.000 VND ở Silver, nên con trỏ giữ `gold-prev`.

## R2 · Nguồn đối chứng

Nguồn số liệu: [Quarantine](../results/quarantine.jsonl) · [Sự kiện gốc, dòng 370](../data/integration/order_events.jsonl#L370) · [Sổ thanh toán](../data/integration/payments_ledger.csv)

Lần nhận `orders:2:369` của đơn `O-01136`, phiên bản nguồn 2, mang trạng thái `paid` và số tiền nguyên dương 256.500 VND nên qua Q04. Sổ thanh toán ghi 256.000 VND cho cùng khóa, vì thế Q01 cách ly bản ghi với mã `ACCURACY_MISMATCH` do lệch 500 VND. Trong vận hành, cần đối chiếu với sổ giao dịch do hệ thống thanh toán quản lý độc lập, dùng cả mã đơn và phiên bản để tránh so nhầm với lần cập nhật trước.

## R3 · Hợp đồng và RACI

Nguồn số liệu: [JUnit](../results/ci/results.xml) · [Kết quả CI](../results/ci/summary.json) · [Phân công](../contracts/ownership.yaml)

Đổi tên cột bắt buộc ở 1.5.0 làm mất `status` mà consumer đang đọc, nên CI chặn với `BREAKING_REQUIRES_MAJOR`. Ở 2.0.0, ca thiếu phê duyệt dừng với `MISSING_CONSUMER_APPROVAL`, còn ca đủ phê duyệt đúng SHA-256 vượt qua fixture ánh xạ trạng thái và nhận `MIGRATION_VERIFIED`. Đề xuất thêm `order_status` dưới dạng optional ở 1.5.0, duy trì song song hai cột trong 30 ngày và chỉ bỏ `status` ở 2.0.0 sau khi `revenue_dashboard`, `cancel_training_set` và `orders_agent` duyệt đúng bản sẽ phát hành. Theo RACI, A là `orders_owner`, R gồm `orders_steward` và `platform_custodian`, C gồm `privacy_officer` và ba consumer trên.

## R4 · Lineage và độ phủ

Nguồn số liệu: [Sự kiện deck](../results/lineage/deck/events.jsonl) · [Đường đi deck](../results/lineage/deck/impact.json) · [Đường đi full](../results/lineage/full/impact.json)

Trong ca `deck`, run `normalize_orders` có ID `7924f02e-8cad-5692-bb04-7b3993fccb16` và đọc Bronze phiên bản `delta:14`. Hai cạnh đã ghi nhận xác nhận đường `bronze.order_events/after.status → silver.orders/status → serving.orders_agent/order_status`. Với độ phủ 2/3, tác động từ `source.orders/status` tới view vẫn là `POSSIBLE_IMPACT` vì thiếu cạnh từ nguồn vào Bronze. Ca `full` bổ sung cặp `START` và `COMPLETE` của `ingest_orders`, trong đó `COMPLETE` ghi ánh xạ cột còn thiếu, đưa độ phủ lên 3/3 và xác nhận tác động từ nguồn.

## R5 · Quyền đọc và lưu giữ

Nguồn số liệu: [Audit](../results/audit.jsonl) · [Phản hồi](../results/access.json) · [Đo PII](../results/pii.json) · [Căn cứ pháp lý](../docs/LEGAL_NOTES.md)

`req-01` cho `agent_north` đọc một đơn NORTH qua một truy vấn, còn `req-03` của cùng agent xin đọc SOUTH nhận `REGION_DENIED`, trả 0 hàng và chạy 0 truy vấn. Detector tìm đúng 78/78 đoạn định danh trong bộ công khai, với 0 báo nhầm và 0 bỏ sót. Hợp đồng xếp họ tên, email, điện thoại và số định danh vào `restricted`, nên ngay cả khi detector bỏ sót, view vẫn loại các cột gốc và chỉ cung cấp email đã che. Theo Điều 2 khoản 1, 11 Luật 91/2025/QH15 và Điều 3 khoản 1, 7, 11 Nghị định 356/2025/NĐ-CP, cần bảo vệ cả dữ liệu liên kết được với cá nhân, chẳng hạn `customer_id` khi nối với hồ sơ khách hàng. View giới hạn vùng và che các đoạn nhận diện được trong ghi chú, nhưng mã đơn và miền email vẫn có thể giúp nhận diện khi kết hợp với nguồn khác. Theo nguyên tắc giới hạn mục đích và thời gian lưu tại Điều 3 khoản 2–4 và Điều 14 khoản 1, 3 của Luật, đề xuất giữ quarantine tối đa 30 ngày để đối soát và phát lại, xóa sớm khi xử lý xong và ghi căn cứ cùng người duyệt cho ngoại lệ bắt buộc.
