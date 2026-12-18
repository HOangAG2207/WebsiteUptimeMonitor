# ADR-001: Tái cấu trúc Backend theo Clean Architecture

- **Ngày**: 2026-12-18
- **Trạng thái**: Đã hoàn thành

## Bối cảnh
Phiên bản khởi tạo ban đầu đặt GORM trực tiếp trong `handlers/` và `checker/`. Khi dự án mở rộng (thêm cảnh báo Telegram/Webhook/Email, thêm loại kiểm tra TCP/Ping/DNS, viết unit test cho nghiệp vụ), việc tách biệt nghiệp vụ khỏi framework (Gin, GORM) là cần thiết.

## Quyết định
Tái cấu trúc `backend/internal/` theo **Clean Architecture** với nguyên tắc Dependency Rule (mọi phụ thuộc đều hướng vào `domain`):

1. **`internal/domain/`** (Core — không phụ thuộc framework bên ngoài):
   - `entity/`: Các thực thể thuần Go (`User`, `Monitor`, `CheckResult`, `Incident`, `ProbeOutcome`, `MonitorStats`, `DashboardSummary`).
   - `repository/`: Các interface cổng truy xuất dữ liệu (`UserRepository`, `MonitorRepository`, `CheckResultRepository`, `IncidentRepository`, `HealthChecker`).
   - `service/`: Các interface cổng hạ tầng (`Prober`, `TokenService`, `PasswordHasher`).
   - `errors.go`: Các lỗi nghiệp vụ chuẩn (`ErrNotFound`, `ErrConflict`, `ErrInvalidCredentials`, `ErrInvalidInput`, `ErrForbidden`).

2. **`internal/usecase/`** (Application Business Rules — chỉ phụ thuộc `domain`):
   - `auth_usecase.go`: Xác thực, đổi mật khẩu, quản trị người dùng nội bộ.
   - `monitor_usecase.go`: CRUD Monitor, validate URL/chu kỳ, tính toán thống kê `24h`/`7d`/`30d` theo bucket.
   - `dashboard_usecase.go`: Tổng hợp chỉ số KPI toàn hệ thống.
   - `incident_usecase.go`: Truy vấn lịch sử sự cố.
   - `checker_usecase.go`: Thực thi 1 lượt kiểm tra, đồng bộ máy trạng thái Incident (`ongoing` <-> `resolved`) và Scheduler worker pool.

3. **`internal/infrastructure/`** (Adapters & Drivers):
   - `config/`: Đọc cấu hình `.env`.
   - `persistence/postgres/`: Kết nối PostgreSQL qua GORM, AutoMigrate, Admin Seeding, GORM model & mapper sang `domain/entity`, cài đặt các repository.
   - `security/`: Cài đặt `TokenService` (JWT HS256) và `PasswordHasher` (bcrypt).
   - `prober/`: Cài đặt `Prober` (HTTP/HTTPS, Latency, TLS/SSL Expiry, Keyword Matching).

4. **`internal/delivery/http/`** (Interface Adapters — Gin Gonic):
   - `middleware/`: `AuthRequired`, `AdminOnly`, `CORS`.
   - `handler/`: Các Gin handler chỉ làm nhiệm vụ parse request, gọi `usecase` và ánh xạ `domain.Err*` sang HTTP status code.
   - `router.go`: Đăng ký routes.

5. **`cmd/server/main.go`** (Composition Root):
   - Khởi tạo và tiêm phụ thuộc (Manual Dependency Injection) toàn bộ các tầng, quản lý graceful shutdown.

## Hệ quả
- Nghiệp vụ (`usecase`) hoàn toàn độc lập với Gin và PostgreSQL/GORM, dễ viết unit test bằng mock.
- Dễ dàng mở rộng các adapter mới ở v2 (Alerting: Telegram/Webhook/Email, Prober: TCP/Ping) mà không sửa code nghiệp vụ cốt lõi.
- Hợp đồng REST API (`/api/*`) giữ nguyên 100%, không ảnh hưởng đến Frontend.
