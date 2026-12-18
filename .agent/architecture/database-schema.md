# Thiết kế Cơ sở dữ liệu — PostgreSQL

## 1. Danh sách bảng

### 1.1. `users`
Lưu trữ tài khoản nội bộ đăng nhập hệ thống.

| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| --- | --- | --- | --- |
| `id` | `bigserial` | PK | Khóa chính |
| `username` | `varchar(64)` | UNIQUE, NOT NULL | Tên đăng nhập |
| `email` | `varchar(120)` | UNIQUE, NOT NULL | Email nội bộ |
| `password_hash` | `varchar(255)` | NOT NULL | Mật khẩu đã băm bcrypt |
| `role` | `varchar(20)` | NOT NULL, default `'member'` | `'admin'` hoặc `'member'` |
| `created_at` | `timestamptz` | NOT NULL | Thời điểm tạo |
| `updated_at` | `timestamptz` | NOT NULL | Thời điểm cập nhật |

### 1.2. `monitors`
Lưu cấu hình và trạng thái mới nhất của từng trang web được giám sát.

| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| --- | --- | --- | --- |
| `id` | `bigserial` | PK | Khóa chính |
| `name` | `varchar(120)` | NOT NULL | Tên trang web / dịch vụ |
| `url` | `varchar(2048)` | NOT NULL | Địa chỉ HTTP/HTTPS |
| `method` | `varchar(10)` | NOT NULL, default `'GET'` | `GET`, `HEAD`, `POST` |
| `expected_status` | `int` | NOT NULL, default `200` | Mã HTTP kỳ vọng |
| `interval_seconds` | `int` | NOT NULL, default `60` | Chu kỳ kiểm tra (giây, >= 15) |
| `timeout_seconds` | `int` | NOT NULL, default `10` | Timeout mỗi lần gọi (giây) |
| `keyword` | `varchar(255)` | default `''` | Từ khóa cần xuất hiện trong body (tùy chọn) |
| `check_ssl` | `boolean` | NOT NULL, default `true` | Kiểm tra hạn chứng chỉ SSL (HTTPS) |
| `is_active` | `boolean` | NOT NULL, default `true` | Đang bật hay tạm dừng |
| `current_status` | `varchar(20)` | NOT NULL, default `'pending'` | `'up'`, `'down'`, `'pending'` |
| `last_checked_at` | `timestamptz` | NULL | Lần kiểm tra gần nhất |
| `last_response_time_ms` | `int` | default `0` | Độ trễ lần kiểm tra gần nhất (ms) |
| `last_status_code` | `int` | default `0` | HTTP status code lần gần nhất |
| `last_error` | `text` | default `''` | Lỗi lần gần nhất (nếu có) |
| `ssl_expiry_at` | `timestamptz` | NULL | Ngày hết hạn chứng chỉ SSL |
| `ssl_days_left` | `int` | NULL | Số ngày còn lại của chứng chỉ SSL |
| `ssl_issuer` | `varchar(255)` | default `''` | Tổ chức cấp chứng chỉ SSL |
| `created_by` | `bigint` | FK -> `users.id` (SET NULL) | Người tạo |
| `created_at` | `timestamptz` | NOT NULL | Thời điểm tạo |
| `updated_at` | `timestamptz` | NOT NULL | Thời điểm cập nhật |

### 1.3. `check_results`
Lịch sử chi tiết từng lần kiểm tra (phục vụ biểu đồ Latency, tính Uptime 24h/7d/30d, và bảng log).

| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| --- | --- | --- | --- |
| `id` | `bigserial` | PK | Khóa chính |
| `monitor_id` | `bigint` | FK -> `monitors.id` (CASCADE), INDEX | Monitor liên kết |
| `status` | `varchar(20)` | NOT NULL | `'up'` hoặc `'down'` |
| `status_code` | `int` | default `0` | Mã HTTP trả về |
| `response_time_ms` | `int` | default `0` | Thời gian phản hồi (ms) |
| `keyword_matched` | `boolean` | NULL | `true`/`false` nếu có cấu hình keyword, `NULL` nếu không |
| `ssl_valid` | `boolean` | NULL | Trạng thái hợp lệ SSL |
| `ssl_days_left` | `int` | NULL | Số ngày còn lại của SSL tại thời điểm check |
| `error_message` | `text` | default `''` | Thông báo lỗi chi tiết |
| `checked_at` | `timestamptz` | NOT NULL, INDEX | Thời điểm kiểm tra |

- **Composite Index**: `(monitor_id, checked_at DESC)` để truy vấn nhanh theo mốc `24h`, `7d`, `30d`.

### 1.4. `incidents`
Ghi nhận các đợt gián đoạn hoạt động của từng monitor.

| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| --- | --- | --- | --- |
| `id` | `bigserial` | PK | Khóa chính |
| `monitor_id` | `bigint` | FK -> `monitors.id` (CASCADE), INDEX | Monitor gặp sự cố |
| `status` | `varchar(20)` | NOT NULL, INDEX | `'ongoing'` hoặc `'resolved'` |
| `cause` | `text` | default `''` | Nguyên nhân sự cố (timeout, status 500, keyword mismatch, SSL expired...) |
| `started_at` | `timestamptz` | NOT NULL, INDEX | Thời điểm bắt đầu DOWN |
| `resolved_at` | `timestamptz` | NULL | Thời điểm phục hồi UP |
| `duration_seconds` | `bigint` | default `0` | Tổng thời gian sự cố (giây) |
| `created_at` | `timestamptz` | NOT NULL | Thời điểm ghi nhận |
| `updated_at` | `timestamptz` | NOT NULL | Thời điểm cập nhật |

## 2. Migration & Seeding
- Sử dụng `GORM AutoMigrate` khi khởi động backend để tự động tạo/cập nhật bảng và chỉ mục.
- Seeder chạy tự động khi bảng `users` trống, tạo tài khoản Admin ban đầu theo biến môi trường (`ADMIN_USERNAME`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`).
