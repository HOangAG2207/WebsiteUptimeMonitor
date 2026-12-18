# Đặc tả REST API — Website Uptime Monitor

Base URL: `/api`
Format: `application/json`
Auth: `Authorization: Bearer <jwt_token>` (bắt buộc với mọi route trừ `/api/health` và `/api/auth/login`).

## 1. Health Check
- `GET /api/health` — Kiểm tra trạng thái backend & kết nối PostgreSQL.

## 2. Authentication (`/api/auth`)
- `POST /api/auth/login`
  - Body: `{ "identifier": "admin", "password": "..." }` (chấp nhận `username` hoặc `email`)
  - Response: `{ "token": "...", "user": { "id", "username", "email", "role" } }`
- `GET /api/auth/me` — Lấy thông tin user đang đăng nhập.
- `PUT /api/auth/password`
  - Body: `{ "current_password": "...", "new_password": "..." }`

## 3. Internal Users (`/api/users`) — Chỉ Admin
- `GET /api/users` — Danh sách tài khoản nội bộ.
- `POST /api/users` — Tạo tài khoản nội bộ mới (`username`, `email`, `password`, `role`).
- `DELETE /api/users/:id` — Xóa tài khoản nội bộ (không cho phép tự xóa chính mình).

## 4. Dashboard Overview (`/api/dashboard`)
- `GET /api/dashboard/summary`
  - Trả về tổng quan: `total_monitors`, `up_count`, `down_count`, `paused_count`, `pending_count`, `avg_response_time_ms`, `overall_uptime_24h`, `ongoing_incidents_count`.

## 5. Monitors (`/api/monitors`)
- `GET /api/monitors` — Danh sách tất cả monitors kèm `uptime_24h`, `recent_heartbeats` (30 điểm gần nhất cho thanh trạng thái trên Dashboard).
- `POST /api/monitors` — Tạo monitor mới (tự động kích hoạt check đầu tiên ngay sau khi tạo).
- `GET /api/monitors/:id` — Chi tiết 1 monitor.
- `PUT /api/monitors/:id` — Cập nhật cấu hình monitor.
- `DELETE /api/monitors/:id` — Xóa monitor (cascade xóa check_results và incidents).
- `POST /api/monitors/:id/toggle` — Tạm dừng hoặc tiếp tục theo dõi (`is_active`).
- `POST /api/monitors/:id/check` — Thực hiện kiểm tra ngay lập tức và trả về `CheckResult` mới nhất.
- `GET /api/monitors/:id/stats?range=24h|7d|30d` — Thống kê chi tiết:
  - `uptime_percentage`, `total_checks`, `up_checks`, `down_checks`, `avg_response_time_ms`, `min_response_time_ms`, `max_response_time_ms`
  - `series`: dữ liệu theo khung thời gian (bucketed) để vẽ biểu đồ Latency & Uptime.
- `GET /api/monitors/:id/checks?limit=50` — Danh sách log kiểm tra gần nhất.

## 6. Incidents (`/api/incidents`)
- `GET /api/incidents?status=all|ongoing|resolved&monitor_id=&limit=50` — Danh sách sự cố kèm thông tin tên & URL của monitor.
