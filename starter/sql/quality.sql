-- Q01
-- Accuracy: ledger không có dòng cùng khóa, hoặc số tiền khác ledger.
SELECT e.unit_id FROM scope e
LEFT JOIN ledger l ON l.order_id = e.order_id AND l.source_seq = e.source_seq
WHERE l.order_id IS NULL OR e.amount_vnd IS DISTINCT FROM l.amount_vnd
-- Q02
-- Consistency: snapshot cùng cutoff không có dòng, hoặc status khác.
SELECT e.unit_id FROM scope e
LEFT JOIN status_snapshot s ON s.order_id = e.order_id AND s.cutoff_utc = e.cutoff_utc
WHERE s.order_id IS NULL OR e.status IS DISTINCT FROM s.status
-- Q03
-- Completeness: customer_id NULL hoặc chỉ gồm ký tự trắng (kể cả tab, xuống dòng).
SELECT unit_id FROM scope
WHERE customer_id IS NULL OR regexp_full_match(customer_id, '[\s\x{0B}\p{Z}]*')
-- Q04
-- Validity: kiểu gốc của amount và miền giá trị nghiệp vụ.
SELECT unit_id FROM scope
WHERE amount_is_integer IS NOT TRUE
   OR amount_vnd IS NULL
   OR amount_vnd < 0
   OR status IS NULL
   OR status NOT IN ('pending', 'paid', 'cancelled', 'refunded')
-- Q05
-- Uniqueness: mỗi khóa nguồn bị lặp chỉ tính một lần.
SELECT unit_id FROM scope
GROUP BY order_id, source_seq, unit_id
HAVING count(*) > 1
-- Q06
-- Timeliness: nhận trước khi phát sinh, hoặc trễ quá 300 giây.
SELECT unit_id FROM scope
WHERE epoch_us(ingest_ts) - epoch_us(event_at) NOT BETWEEN 0 AND 300000000
