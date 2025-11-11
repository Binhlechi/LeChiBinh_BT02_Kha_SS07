-- Tạo bảng customer
CREATE TABLE customer (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(15)
);

-- Tạo bảng orders
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customer(customer_id),
    total_amount DECIMAL(10,2),
    order_date DATE
);
-- Thêm khách hàng
INSERT INTO customer (full_name, email, phone) VALUES
('Nguyễn Văn An', 'an@example.com', '0901234567'),
('Trần Thị Bình', 'binh@example.com', '0912345678'),
('Lê Văn Cường', 'cuong@example.com', '0923456789'),
('Phạm Thị Dung', 'dung@example.com', '0934567890'),
('Hoàng Văn Em', 'em@example.com', '0945678901'),
('Võ Thị Lan', 'lan@example.com', '0956789012'),
('Đỗ Văn Nam', 'nam@example.com', '0967890123'),
('Bùi Thị Oanh', 'oanh@example.com', '0978901234'),
('Trịnh Văn Phong', 'phong@example.com', '0989012345'),
('Lý Thị Quỳnh', 'quynh@example.com', '0990123456');

-- Thêm đơn hàng (nhiều tháng khác nhau)
INSERT INTO orders (customer_id, total_amount, order_date) VALUES
-- Tháng 1/2025
(1, 1500000, '2025-01-15'),
(2, 2300000, '2025-01-20'),
(3, 4500000, '2025-01-25'),
-- Tháng 2/2025
(1, 3200000, '2025-02-10'),
(4, 1200000, '2025-02-15'),
(5, 6800000, '2025-02-20'),
-- Tháng 3/2025
(2, 5500000, '2025-03-05'),
(3, 2100000, '2025-03-12'),
(6, 8900000, '2025-03-18'),
-- Tháng 4/2025
(1, 4800000, '2025-04-08'),
(7, 3300000, '2025-04-15'),
(8, 7200000, '2025-04-22'),
-- Tháng 5/2025
(2, 2900000, '2025-05-05'),
(9, 5100000, '2025-05-14'),
(10, 4400000, '2025-05-20'),
-- Tháng 6/2025
(1, 6500000, '2025-06-03'),
(3, 3800000, '2025-06-10'),
(5, 9200000, '2025-06-25');
--YC1. Tạo một View tên v_order_summary hiển thị:
--a. full_name, total_amount, order_date
--b. (ẩn thông tin email và phone)
-- Tạo View v_order_summary
CREATE VIEW v_order_summary AS
SELECT 
    c.full_name,
    o.total_amount,
    o.order_date
FROM customer c
JOIN orders o ON c.customer_id = o.customer_id;

-- Kiểm tra View
SELECT * FROM v_order_summary
ORDER BY order_date DESC;
--YC2. Viết truy vấn để xem tất cả dữ liệu từ View
-- Xem tất cả dữ liệu từ View
SELECT * FROM v_order_summary;

-- Xem với điều kiện lọc
SELECT * FROM v_order_summary
WHERE total_amount > 5000000
ORDER BY total_amount DESC;

-- Xem theo tháng cụ thể
SELECT * FROM v_order_summary
WHERE EXTRACT(MONTH FROM order_date) = 6
  AND EXTRACT(YEAR FROM order_date) = 2025;

-- Đếm số đơn hàng theo tên khách hàng
SELECT 
    full_name,
    COUNT(*) AS order_count,
    SUM(total_amount) AS total_spent
FROM v_order_summary
GROUP BY full_name
ORDER BY total_spent DESC;
--YC3. Cập nhật tổng tiền đơn hàng thông qua View (gợi ý: dùng WITH CHECK OPTION nếu cần)
CREATE OR REPLACE VIEW v_order_editable AS
SELECT 
    order_id,
    customer_id,
    total_amount,
    order_date
FROM orders
WHERE total_amount > 0
WITH CHECK OPTION;

UPDATE v_order_editable
SET total_amount = total_amount * 1.1
WHERE order_id = 1;
SELECT * FROM v_order_editable WHERE order_id = 1;
--Yc4. Tạo một View thứ hai v_monthly_sales thống kê tổng doanh thu mỗi tháng
CREATE VIEW v_monthly_sales AS
SELECT 
    EXTRACT(YEAR FROM order_date) AS year,
    EXTRACT(MONTH FROM order_date) AS month,
    TO_CHAR(order_date, 'YYYY-MM') AS year_month,
    COUNT(*) AS total_orders,
    SUM(total_amount) AS total_revenue,
    AVG(total_amount) AS avg_order_value,
    MIN(total_amount) AS min_order,
    MAX(total_amount) AS max_order
FROM orders
GROUP BY 
    EXTRACT(YEAR FROM order_date),
    EXTRACT(MONTH FROM order_date),
    TO_CHAR(order_date, 'YYYY-MM')
ORDER BY year, month;
SELECT * FROM v_monthly_sales;
--YC5. Thử DROP View và ghi chú sự khác biệt giữa DROP VIEW và DROP MATERIALIZED VIEW trong PostgreSQL
DROP VIEW IF EXISTS v_order_summary;
DROP VIEW IF EXISTS v_order_editable;
DROP VIEW IF EXISTS v_monthly_sales;

CREATE VIEW v_order_summary AS
SELECT 
    c.full_name,
    o.total_amount,
    o.order_date
FROM customer c
JOIN orders o ON c.customer_id = o.customer_id;
-- Tạo MATERIALIZED VIEW
CREATE MATERIALIZED VIEW mv_monthly_sales AS
SELECT 
    EXTRACT(YEAR FROM order_date) AS year,
    EXTRACT(MONTH FROM order_date) AS month,
    TO_CHAR(order_date, 'YYYY-MM') AS year_month,
    COUNT(*) AS total_orders,
    SUM(total_amount) AS total_revenue
FROM orders
GROUP BY 
    EXTRACT(YEAR FROM order_date),
    EXTRACT(MONTH FROM order_date),
    TO_CHAR(order_date, 'YYYY-MM');
-- Xem dữ liệu
SELECT * FROM mv_monthly_sales;

--SO SÁNH: DROP VIEW vs DROP MATERIALIZED VIEW
=================================================================

--1. DROP VIEW (View thông thường):
   -----------------------------------
   - Xóa định nghĩa của View (query logic)
   - KHÔNG lưu trữ dữ liệu vật lý, chỉ lưu query definition
   - Khi query View, PostgreSQL thực thi query thời gian thực
   - Dữ liệu luôn real-time (lấy từ bảng gốc)
   - Chiếm ít disk space (chỉ lưu định nghĩa)
   - DROP VIEW nhanh vì chỉ xóa metadata
   
   Cú pháp: DROP VIEW view_name;

--2. DROP MATERIALIZED VIEW:
   -----------------------------------
   - Xóa cả định nghĩa VÀ dữ liệu đã được lưu trữ vật lý
   - Lưu trữ kết quả query dưới dạng physical data trên disk
   - Khi query Materialized View, đọc trực tiếp từ stored data (nhanh)
   - Dữ liệu KHÔNG tự động cập nhật, cần REFRESH MATERIALIZED VIEW
   - Chiếm nhiều disk space (lưu cả data và indexes)
   - DROP MATERIALIZED VIEW chậm hơn vì phải xóa physical data
   
   Cú pháp: DROP MATERIALIZED VIEW mat_view_name;
