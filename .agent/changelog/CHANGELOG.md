# Changelog — Website Uptime Monitor

Mọi phân tích, quyết định kiến trúc và thay đổi mã nguồn trong dự án đều được ghi nhận tại đây.

## [2026-12-18] — Nâng kích thước giao diện (UI Scale & Readability)

### Thay đổi Frontend (`frontend/src/`)
- Nâng kích thước đồng bộ toàn bộ bộ thành phần UI nền tảng (`components/ui/`): `Button` (`h-11`, `text-base`), `Input` (`h-11`, `text-base`), `Label` (`text-base`), `Badge` (`px-3 py-1`, `text-sm`), `Card` (`p-6`, `text-xl`/`text-base`), `Dialog` (`p-7`, `text-xl`), `Switch` (`h-6 w-11`), `Tabs` (`h-11`, `text-base`).
- Mở rộng khung bố cục `Layout.tsx` (`max-w-[1440px]`, thanh header `h-16`, logo/nav/icon to rõ hơn), tăng kích thước thanh `HeartbeatBar.tsx` (`h-8 w-2.5`) và `MonitorDialog.tsx` (`max-w-2xl`).
- Cập nhật cỡ chữ, khoảng đệm, biểu tượng, biểu đồ (`h-80`, trục `13px`, tooltip `14px`) và bảng nhật ký trên cả 5 trang: `DashboardPage`, `MonitorDetailPage`, `IncidentsPage`, `SettingsPage`, `LoginPage`.

## [2026-12-18] — Docker hóa toàn bộ hệ thống (Full-stack Docker Compose)

### Thay đổi hạ tầng & Triển khai
- Tạo [backend/Dockerfile](../../backend/Dockerfile) (multi-stage Go 1.25 Alpine -> Alpine 3.21 kèm `ca-certificates` hỗ trợ kiểm tra TLS/SSL) và `backend/.dockerignore`.
- Tạo [frontend/Dockerfile](../../frontend/Dockerfile) (multi-stage Node 22 Alpine -> Nginx 1.27 Alpine), [frontend/nginx.conf](../../frontend/nginx.conf) (SPA fallback + reverse proxy `/api/` -> `http://backend:8080/api/`) và `frontend/.dockerignore`.
- Cập nhật [docker-compose.yml](../../docker-compose.yml), [.env.example](../../.env.example), và [README.md](../../README.md) để chạy đồng bộ 3 dịch vụ:
  - `uptime_monitor_postgres` (PostgreSQL 16 Alpine, cổng `5432`, healthcheck `pg_isready`)
  - `uptime_monitor_backend` (Go + Gin Clean Architecture, cổng `8080`, healthcheck `/api/health`)
  - `uptime_monitor_frontend` (React + Nginx, cổng `5173`)
- Khởi chạy thành công bằng `docker compose up -d --build`.
- Khắc phục cảnh báo/lỗi đỏ IDE trên `backend/` và `docker-compose.yml`:
  - Thêm `go.work` ở thư mục gốc (`use ./backend`) để `gopls` nhận diện Go module trong workspace monorepo.
  - Chuẩn hóa `docker-compose.yml`: bọc chuỗi cho toàn bộ biến môi trường (`environment`) và đổi `postgres_data:` thành `postgres_data: {}` theo chuẩn Compose JSON Schema.
- Đổi tên Go module từ `uptime-monitor-backend` sang `github.com/HOangAG2207/WebsiteUptimeMonitor` trên `backend/go.mod` và toàn bộ các file `.go`; xác minh `go test -v ./backend/...` và `go build ./backend/...` đều PASS.

## [2026-12-18] — Tái cấu trúc Backend theo Clean Architecture (ADR-001)

### Phân tích & Quyết định kiến trúc
- Ghi nhận [ADR-001](../architecture/adr-001-clean-architecture.md) và cập nhật [system-design.md](../architecture/system-design.md).
- Áp dụng **Dependency Rule** cho toàn bộ `backend/internal/`:
  - `internal/domain/` (`entity/`, `repository/`, `service/`, `errors.go`): Tầng lõi thuần Go, không import Gin/GORM/JWT/bcrypt.
  - `internal/usecase/` (`auth_usecase.go`, `monitor_usecase.go`, `dashboard_usecase.go`, `incident_usecase.go`, `checker_usecase.go`): Chứa toàn bộ logic nghiệp vụ và Background Scheduler, chỉ phụ thuộc `domain`.
  - `internal/infrastructure/` (`config/`, `persistence/postgres/`, `security/`, `prober/`): Các adapter triển khai cổng của `domain` (PostgreSQL/GORM repositories + transactional `CheckRecorder`, JWT HS256, bcrypt, HTTP/SSL/Keyword Prober).
  - `internal/delivery/http/` (`middleware/`, `handler/`, `router.go`): Tầng giao vận Gin Gonic, ánh xạ `domain.Err*` sang HTTP status code.
  - `cmd/server/main.go`: Composition Root thực hiện Dependency Injection giữa các tầng.
- Dọn bỏ các package phẳng cũ (`internal/auth`, `checker`, `config`, `database`, `handlers`, `middleware`, `models`, `router`).
- Giữ nguyên 100% hợp đồng REST API `/api/*` tương thích với Frontend.

### Kiểm thử
- `go test -v ./...` — PASS (`internal/infrastructure/prober`: 3/3 tests pass).
- `go build ./...` — PASS (không có lỗi biên dịch).

## [2026-12-18] — Xây dựng MVP hoàn chỉnh (Go/Gin + PostgreSQL + React/Vite/Tailwind/shadcn)

### 1. Phân tích & Thiết kế (`.agent/`)
- Khởi tạo toàn bộ cấu trúc tài liệu trong `.agent/`:
  - `.agent/README.md`
  - `.agent/analysis/requirements.md`
  - `.agent/architecture/system-design.md`
  - `.agent/architecture/database-schema.md`
  - `.agent/architecture/api-spec.md`
  - `.agent/plans/implementation-plan.md`
  - `.agent/changelog/CHANGELOG.md`
- Chốt phạm vi MVP:
  - Đăng nhập nội bộ bằng JWT (seed sẵn Admin, không mở đăng ký công khai, Admin quản lý tài khoản nội bộ).
  - Giám sát HTTP/HTTPS status code, độ trễ (latency), hạn chứng chỉ SSL, khớp từ khóa nội dung (keyword).
  - Lịch sử sự cố (Incidents) & biểu đồ Uptime/Latency theo mốc `24h` / `7d` / `30d`.
  - PostgreSQL chạy bằng Docker Compose (`docker-compose.yml`).

### 2. Hạ tầng & Cấu hình gốc
- Tạo `docker-compose.yml` (PostgreSQL 16 Alpine + healthcheck + persistent volume).
- Tạo `.env.example`, `.gitignore`, `README.md`.

### 3. Backend (`backend/`)
- Khởi tạo Go module `uptime-monitor-backend` với Gin Gonic, GORM (PostgreSQL driver), JWT (`golang-jwt/jwt/v5`), `bcrypt`, `godotenv`.
- Models & Database (`internal/models/`, `internal/database/`):
  - `User`, `Monitor`, `CheckResult`, `Incident` với AutoMigrate và composite index `(monitor_id, checked_at DESC)`.
  - Tự động seed tài khoản Admin ban đầu khi bảng `users` trống.
- Auth & Security (`internal/auth/`, `internal/middleware/`):
  - JWT HS256, `AuthRequired`, `AdminOnly`, `CORS`.
- Engine kiểm tra & Scheduler (`internal/checker/`):
  - `checker.go`: kiểm tra HTTP status, đo response time (ms), đọc chứng chỉ TLS/SSL (ngày hết hạn, số ngày còn lại, issuer), kiểm tra khớp từ khóa trong body (tối đa 1MB).
  - `scheduler.go`: worker pool giới hạn đồng thời, `sync.Map` in-flight guard chống chạy chồng chéo, Incident state machine tự động mở/đóng sự cố.
  - `checker_test.go`: unit tests cho kịch bản UP + keyword match, keyword mismatch, và status code mismatch — đã chạy PASS.
- REST API (`internal/handlers/`, `internal/router/`, `cmd/server/main.go`):
  - `/api/health`, `/api/auth/*`, `/api/users/*`, `/api/dashboard/summary`, `/api/monitors/*` (CRUD, toggle, check now, stats 24h/7d/30d, check logs), `/api/incidents`.

### 4. Frontend (`frontend/`)
- Khởi tạo Vite + React 19 + TypeScript + Tailwind CSS + shadcn/ui primitives (Radix UI + CVA + tailwind-merge + Lucide + Recharts).
- Xây dựng đầy đủ giao diện:
  - `LoginPage`: Đăng nhập nội bộ.
  - `DashboardPage`: KPI tổng quan, banner sự cố đang diễn ra, bộ lọc tìm kiếm/trạng thái, danh sách monitor với thanh Heartbeat 30 điểm, badge SSL, thao tác Check Now / Pause / Edit / Delete, tự động làm mới mỗi 15s.
  - `MonitorDialog`: Form thêm/sửa monitor đầy đủ tùy chọn.
  - `MonitorDetailPage`: Thống kê Uptime % & Latency, bộ lọc `24h` / `7d` / `30d`, biểu đồ Recharts, thông tin SSL & Keyword, lịch sử sự cố và 50 log kiểm tra gần nhất.
  - `IncidentsPage`: Danh sách sự cố toàn hệ thống có lọc trạng thái.
  - `SettingsPage`: Đổi mật khẩu và quản lý tài khoản nội bộ (Admin).
- Đã kiểm tra build TypeScript + Vite (`npm run build`) — PASS (`dist/` sinh thành công, 0 lỗi).
