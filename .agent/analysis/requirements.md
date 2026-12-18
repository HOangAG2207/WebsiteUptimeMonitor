# Phân tích Yêu cầu — Website Uptime Monitor

## 1. Mục tiêu dự án
Xây dựng ứng dụng web giám sát trạng thái hoạt động (Uptime Monitoring) của các trang web/dịch vụ HTTP(S) cho mục đích sử dụng nội bộ.

## 2. Tech Stack tối thiểu
- **Backend**: Go + Gin Gonic (`github.com/gin-gonic/gin`), GORM (`gorm.io/gorm`)
- **Database**: PostgreSQL 16 (triển khai cục bộ qua Docker Compose, cấu hình kết nối bằng `.env`)
- **Frontend**: React + TypeScript + Vite + Tailwind CSS + shadcn/ui + Recharts + Lucide Icons

## 3. Quyết định phạm vi MVP (đã chốt với người dùng)

| Hạng mục | Quyết định |
| --- | --- |
| Xác thực | Có đăng nhập nội bộ (JWT Auth). Không mở đăng ký công khai; tự động seed tài khoản Admin ban đầu qua biến môi trường, Admin có thể tạo/xóa tài khoản nội bộ khác. |
| Tính năng giám sát | 1. Kiểm tra HTTP/HTTPS status code & thời gian phản hồi (latency ms).<br>2. Kiểm tra hạn chứng chỉ SSL (TLS certificate expiry) & khớp từ khóa (keyword) trong nội dung phản hồi.<br>3. Lịch sử sự cố (Incidents) & biểu đồ Uptime/Latency theo mốc `24h` / `7d` / `30d`. |
| Cảnh báo (Alerting) | Chưa gửi cảnh báo ra ngoài (Telegram/Email/Webhook) ở v1; tập trung hiển thị trực quan trên Dashboard trước, thiết kế sẵn kiến trúc mở rộng cho v2. |
| Cơ sở dữ liệu | PostgreSQL chạy qua `docker-compose.yml`, kết nối cấu hình qua `.env`. |

## 4. Yêu cầu chức năng chi tiết (MVP)

### 4.1. Xác thực & Người dùng nội bộ
- Đăng nhập bằng `username` / `email` và `password` -> trả về JWT token.
- Tự động tạo tài khoản admin mặc định khi khởi động lần đầu nếu DB chưa có user (cấu hình qua `ADMIN_USERNAME`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`).
- Quản lý tài khoản nội bộ (chỉ role `admin`): xem danh sách, tạo tài khoản mới, xóa tài khoản (không tự xóa chính mình).
- Đổi mật khẩu cho người dùng hiện tại.

### 4.2. Quản lý Monitor (Trang web cần theo dõi)
- CRUD Monitor:
  - Tên hiển thị (`name`)
  - URL (`url`, hỗ trợ `http://` và `https://`)
  - HTTP Method (`GET`, `HEAD`, `POST`)
  - Mã trạng thái kỳ vọng (`expected_status`, mặc định `200`)
  - Chu kỳ kiểm tra (`interval_seconds`, tối thiểu 15s, mặc định 60s)
  - Timeout (`timeout_seconds`, mặc định 10s)
  - Từ khóa kiểm tra (`keyword`, tùy chọn — nếu điền, response body phải chứa chuỗi này)
  - Bật/tắt kiểm tra chứng chỉ SSL (`check_ssl`, mặc định `true` với HTTPS)
  - Trạng thái tạm dừng / kích hoạt (`is_active`)
- Nút kiểm tra ngay lập tức (**Check Now**) cho từng monitor.

### 4.3. Engine Kiểm tra định kỳ (Background Checker)
- Chạy nền song song theo từng chu kỳ của mỗi monitor.
- Ghi nhận kết quả: trạng thái (`UP` / `DOWN`), HTTP status code, thời gian phản hồi (`response_time_ms`), thông báo lỗi (`error_message`), kết quả khớp keyword (`keyword_matched`), ngày hết hạn chứng chỉ SSL (`ssl_expiry_at`, `ssl_days_left`, `ssl_issuer`).
- Tự động quản lý vòng đời sự cố (**Incidents**):
  - Khi monitor chuyển từ `UP`/`PENDING` sang `DOWN`: mở một Incident mới (`status = ongoing`).
  - Khi monitor phục hồi từ `DOWN` sang `UP`: đóng Incident đang mở (`status = resolved`, tính `duration_seconds`).

### 4.4. Dashboard & Báo cáo
- Tổng quan: Tổng số monitor, số lượng UP / DOWN / PAUSED, thời gian phản hồi trung bình, tỷ lệ Uptime 24h, banner sự cố đang diễn ra.
- Danh sách monitor kèm thanh heartbeat lịch sử gần nhất, badge SSL (cảnh báo khi sắp hết hạn < 14 ngày hoặc đã hết hạn), latency, nút Check Now / Pause / Edit / Delete.
- Chi tiết Monitor:
  - Thống kê Uptime % & Avg/Min/Max Latency theo bộ lọc `24h`, `7d`, `30d`.
  - Biểu đồ đường thời gian phản hồi (Response Time) và tỷ lệ uptime theo khung thời gian.
  - Thông tin chứng chỉ SSL & kiểm tra Keyword.
  - Bảng lịch sử kiểm tra gần nhất & lịch sử sự cố của monitor.
- Trang Incidents: danh sách toàn bộ sự cố (lọc `all` / `ongoing` / `resolved`).

## 5. Phạm vi mở rộng sau MVP (Future Backlog)
- Gửi cảnh báo qua Webhook (Discord/Slack), Telegram Bot, Email SMTP.
- Trang trạng thái công khai (Public Status Page).
- Giám sát TCP / Ping / DNS.
- Chính sách dọn dẹp dữ liệu cũ (Data retention / rollup).
