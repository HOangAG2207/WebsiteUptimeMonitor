# Changelog — Website Uptime Monitor

Mọi phân tích, quyết định kiến trúc và thay đổi mã nguồn trong dự án đều được ghi nhận tại đây.

## [2026-12-18] — Trích xuất SQL Dump & Gom toàn bộ cấu hình Docker vào `docker/`

### Thay đổi Hạ tầng & Dữ liệu
- Trích xuất toàn bộ schema + dữ liệu PostgreSQL hiện tại (gồm nhóm `Cổng thông tin điện tử` và 102 website An Giang) ra [database/uptime_monitor.sql](../../database/uptime_monitor.sql).
- Gom toàn bộ file Docker vào thư mục `docker/`:
  - [docker/docker-compose.yml](../../docker/docker-compose.yml) (giữ `name: websiteuptimemonitor` để bảo toàn volume PostgreSQL hiện có)
  - [docker/backend.Dockerfile](../../docker/backend.Dockerfile) + `docker/backend.Dockerfile.dockerignore`
  - [docker/frontend.Dockerfile](../../docker/frontend.Dockerfile) + `docker/frontend.Dockerfile.dockerignore`
  - [docker/nginx.conf](../../docker/nginx.conf)
- Dọn các file Docker rời rạc cũ ở thư mục gốc, `backend/` và `frontend/`; cập nhật hướng dẫn trong [README.md](../../README.md).

## [2026-12-18] — Hiển thị số lần DOWN (24h) & Popup chi tiết lịch sử kiểm tra

### Thay đổi Backend & Frontend
- Backend ([monitor.go](../../backend/internal/domain/entity/monitor.go), [monitor_usecase.go](../../backend/internal/usecase/monitor_usecase.go)): Trả thêm `down_count_24h` trong API danh sách monitor.
- Frontend ([DownHistoryDialog.tsx](../../frontend/src/components/DownHistoryDialog.tsx), [DashboardPage.tsx](../../frontend/src/pages/DashboardPage.tsx)): Thay thanh Heartbeat 30 vạch bằng nút gọn hiển thị **số lần DOWN (24h)**; khi nhấn vào sẽ mở popup danh sách chi tiết gồm 3 tab (**Lần DOWN**, **Sự cố**, **Tất cả lượt kiểm tra**).

## [2026-12-18] — Tách file JSON đa ngôn ngữ & Thêm tiếng Trung (`zh`)

### Thay đổi Frontend (`frontend/src/`)
- Tách toàn bộ chuỗi dịch sang thư mục `frontend/src/locales/` theo từng file JSON riêng biệt: [vi.json](../../frontend/src/locales/vi.json), [en.json](../../frontend/src/locales/en.json), và bổ sung tiếng Trung [zh.json](../../frontend/src/locales/zh.json) (`中文`).
- Cập nhật [i18n.ts](../../frontend/src/lib/i18n.ts), [LocaleContext.tsx](../../frontend/src/context/LocaleContext.tsx), [utils.ts](../../frontend/src/lib/utils.ts) và [MonitorDetailPage.tsx](../../frontend/src/pages/MonitorDetailPage.tsx) hỗ trợ định dạng thời gian cho cả `vi-VN`, `en-US`, `zh-CN`.
- Tạo [SSLBadge.tsx](../../frontend/src/components/SSLBadge.tsx) hiển thị tooltip ngày hết hạn SSL (kèm nhà phát hành & ngưỡng cảnh báo) ngay khi di chuột vào badge SSL trên `DashboardPage` và `ManagePage`.

## [2026-12-18] — Thứ tự hiển thị nhóm (`sort_order`) & Thu gọn / Mở rộng nhóm trên Tổng quan

### Thay đổi Backend (`backend/`)
- Bổ sung cột `sort_order` (`default: 0`, có index) vào bảng `monitor_groups` và sắp xếp `FindAll` theo `sort_order ASC, name ASC`.

### Thay đổi Frontend (`frontend/`)
- Cập nhật [ManagePage.tsx](../../frontend/src/pages/ManagePage.tsx) thêm ô **Thứ tự hiển thị** khi tạo/sửa nhóm và badge thứ tự trên từng nhóm.
- Cập nhật [DashboardPage.tsx](../../frontend/src/pages/DashboardPage.tsx): Sắp xếp các nhóm theo `sort_order`, mặc định **luôn thu gọn** khi vào trang và cho phép bấm vào từng thanh nhóm để **thu gọn / mở rộng** danh sách website (hiển thị tóm tắt số lượng UP/DOWN ngay trên thanh tiêu đề nhóm) kèm nút **Thu gọn tất cả / Mở rộng tất cả**.

## [2026-12-18] — Nhập 102 website xã/phường/đặc khu An Giang & Gỡ form đổi mật khẩu khỏi tab Tài khoản

### Thay đổi Dữ liệu & Frontend
- Nhập 102 website từ `danh_sach_102_dvhc_an_giang_website_monitor.xlsx` vào nhóm **Cổng thông tin điện tử** trên PostgreSQL (`monitor_groups` + `monitors`).
- Gỡ bỏ khung đổi mật khẩu trên [SettingsPage.tsx](../../frontend/src/pages/SettingsPage.tsx) (giữ duy nhất trong dropdown tài khoản góc trên bên phải).

## [2026-12-18] — Tách trang Quản lý Website & Nhóm (`/manage`)

### Thay đổi Frontend (`frontend/src/`)
- Tạo trang riêng [ManagePage.tsx](../../frontend/src/pages/ManagePage.tsx) (route `/manage`, mục **Quản lý** trên thanh điều hướng [Layout.tsx](../../frontend/src/components/Layout.tsx)) gồm 2 tab:
  - **Website**: Bảng danh sách cấu hình đầy đủ (Tên, Nhóm, Method/HTTP/Chu kỳ, SSL, Trạng thái) kèm tìm kiếm, lọc nhóm/trạng thái và các nút Thêm Website / Kiểm tra ngay / Tạm dừng / Sửa / Xóa.
  - **Nhóm trang web**: Form tạo/đổi tên nhóm (chỉ gồm tên nhóm gọn nhẹ) và danh sách các nhóm kèm số lượng website trực thuộc.
- Tinh gọn [DashboardPage.tsx](../../frontend/src/pages/DashboardPage.tsx) thành bảng theo dõi trạng thái trực tiếp (KPI, cảnh báo sự cố/SSL, thanh Heartbeat, nút kiểm tra nhanh và nút chuyển sang trang Quản lý).

## [2026-12-18] — Bảng `monitor_groups` trong PostgreSQL & Quản lý nhóm CRUD

### Thay đổi Backend (`backend/`)
- Tạo bảng `monitor_groups` (`id`, `name` unique, `description`, `color`, `created_at`, `updated_at`) và khóa ngoại `monitors.group_id` (`ON DELETE SET NULL`):
  - Domain: [monitor_group.go](../../backend/internal/domain/entity/monitor_group.go), [monitor_group_repository.go](../../backend/internal/domain/repository/monitor_group_repository.go).
  - Infrastructure: [models.go](../../backend/internal/infrastructure/persistence/postgres/models.go), [monitor_group_repo.go](../../backend/internal/infrastructure/persistence/postgres/monitor_group_repo.go), [db.go](../../backend/internal/infrastructure/persistence/postgres/db.go), [monitor_repo.go](../../backend/internal/infrastructure/persistence/postgres/monitor_repo.go) (`Preload("Group")`).
  - UseCase & Delivery: [monitor_group_usecase.go](../../backend/internal/usecase/monitor_group_usecase.go), [monitor_group_handler.go](../../backend/internal/delivery/http/handler/monitor_group_handler.go), [router.go](../../backend/internal/delivery/http/router.go) (`GET/POST/PUT/DELETE /api/groups`), [main.go](../../backend/cmd/server/main.go).

### Thay đổi Frontend (`frontend/`)
- Tạo [GroupManagerDialog.tsx](../../frontend/src/components/GroupManagerDialog.tsx) cho phép tạo, sửa tên/mô tả/màu sắc và xóa nhóm trực tiếp từ Dashboard.
- Cập nhật [MonitorDialog.tsx](../../frontend/src/components/MonitorDialog.tsx) chọn nhóm từ danh sách DB kèm nút `+` tạo nhanh nhóm mới ngay trong form, và cập nhật [DashboardPage.tsx](../../frontend/src/pages/DashboardPage.tsx) lọc & hiển thị theo `group_id`.

## [2026-12-18] — Phân nhóm Website, Màu trạng thái SSL & Cảnh báo SSL tùy chỉnh số ngày

### Thay đổi Backend (`backend/`)
- Bổ sung `group_name` (nhóm trang web, tối đa 80 ký tự, có index) và `ssl_warning_days` (số ngày cảnh báo SSL trước khi hết hạn, 1–365, mặc định 14) trên các tầng: [monitor.go](../../backend/internal/domain/entity/monitor.go), [models.go](../../backend/internal/infrastructure/persistence/postgres/models.go), [monitor_usecase.go](../../backend/internal/usecase/monitor_usecase.go), [monitor_handler.go](../../backend/internal/delivery/http/handler/monitor_handler.go).
- Cập nhật [dashboard_usecase.go](../../backend/internal/usecase/dashboard_usecase.go) tính `ssl_expiring_soon_count` dựa theo ngưỡng `ssl_warning_days` riêng của từng monitor.

### Thay đổi Frontend (`frontend/`)
- Cập nhật [MonitorDialog.tsx](../../frontend/src/components/MonitorDialog.tsx) thêm ô **Nhóm trang web** (gợi ý tự động các nhóm hiện có qua `<datalist>`) và ô **Cảnh báo SSL trước (ngày)** khi bật kiểm tra SSL.
- Cập nhật [DashboardPage.tsx](../../frontend/src/pages/DashboardPage.tsx) & [MonitorDetailPage.tsx](../../frontend/src/pages/MonitorDetailPage.tsx):
  - Hiển thị phân nhóm trang web cùng bộ lọc nhóm và bộ lọc **SSL cảnh báo**.
  - Màu trạng thái SSL dạng viền (`outline`, nền trong suốt): **Xanh dương** (còn hạn), **Vàng** (trong ngưỡng cảnh báo ≤ `ssl_warning_days`), **Đỏ** (đã hết hạn).
  - Thêm banner cảnh báo màu vàng trên Dashboard khi có website sắp/đã hết hạn SSL.

## [2026-12-18] — Dropdown tài khoản (Đổi mật khẩu & Đăng xuất), Locale Dropdown & Sửa `tsconfig`

### Thay đổi Frontend (`frontend/`)
- **Dropdown tài khoản góc trên bên phải**:
  - Tạo [ChangePasswordDialog.tsx](../../frontend/src/components/ChangePasswordDialog.tsx) cho phép đổi mật khẩu nhanh từ bất kỳ trang nào.
  - Cập nhật [Layout.tsx](../../frontend/src/components/Layout.tsx) gom thông tin tài khoản, nút **Đổi mật khẩu** và nút **Đăng xuất** (màu đỏ) vào dropdown menu gọn gàng.
- **Locale Dropdown mở rộng nhiều ngôn ngữ**:
  - Bổ sung danh sách `LOCALE_OPTIONS` trong [i18n.ts](../../frontend/src/lib/i18n.ts) và thiết kế lại [LocaleSwitcher.tsx](../../frontend/src/components/LocaleSwitcher.tsx) thành menu dropdown (biểu tượng Globe + mã ngôn ngữ + danh sách tên bản địa có dấu chọn).
- **Sửa cảnh báo TypeScript 6/7**: Gỡ bỏ `baseUrl` (đã deprecated) trong [tsconfig.json](../../frontend/tsconfig.json) và [tsconfig.app.json](../../frontend/tsconfig.app.json), giữ nguyên `paths: { "@/*": ["./src/*"] }`.

## [2026-12-18] — Cập nhật Logo thương hiệu mới (`logo.png`)

### Thay đổi Frontend (`frontend/`)
- Sao chép [logo.png](../../logo.png) vào [frontend/public/logo.png](../../frontend/public/logo.png) để làm favicon trong [frontend/index.html](../../frontend/index.html) và hiển thị qua [BrandLogo.tsx](../../frontend/src/components/BrandLogo.tsx) trên thanh điều hướng [Layout.tsx](../../frontend/src/components/Layout.tsx) và trang [LoginPage.tsx](../../frontend/src/pages/LoginPage.tsx).

## [2026-12-18] — Tối ưu Dark Mode mượt hơn, cân đối kích thước UI & rà soát Responsive

### Thay đổi Frontend (`frontend/src/`)
- **Dark Mode mượt hơn**:
  - Thêm hiệu ứng chuyển màu 280ms (`html.theme-transition` trong [index.css](../../frontend/src/index.css) kích hoạt tạm thời qua [ThemeContext.tsx](../../frontend/src/context/ThemeContext.tsx) khi bấm nút đổi theme), bổ sung `color-scheme: light/dark` và tinh chỉnh bảng màu `.dark` dịu mắt hơn.
  - Bổ sung nút đổi theme ngay trên trang [LoginPage.tsx](../../frontend/src/pages/LoginPage.tsx).
- **Cân đối lại kích thước UI**: Thu gọn các thành phần từ mức quá lớn về mức vừa vặn (`Button` `h-10`/`h-9`, `Input` `h-10`, `Badge` `text-xs`, `Layout` `max-w-7xl` & header `h-14`, `HeartbeatBar` `h-6 w-1.5 sm:h-7 sm:w-2`, tiêu đề trang `text-xl sm:text-2xl`).
- **Rà soát Responsive**:
  - `DialogContent` dùng `w-[calc(100vw-2rem)]` để không sát mép màn hình mobile.
  - `DashboardPage`: Lưới KPI `grid-cols-2 sm:grid-cols-3 lg:grid-cols-5`, thanh `HeartbeatBar` có `overflow-x-auto` tránh vỡ khung mobile, thẻ monitor tách dòng gọn gàng trên `< lg`.
  - `MonitorDetailPage`: Thanh chọn khung thời gian (`24h/7d/30d`) giãn đều trên mobile, bảng nhật ký dùng `min-w-[600px]` trong khung cuộn ngang, URL tự ngắt dòng không tràn khung.

## [2026-12-18] — Lưu trạng thái Dark/Light Mode qua `localStorage`

### Thay đổi Frontend (`frontend/`)
- Tạo [ThemeContext.tsx](../../frontend/src/context/ThemeContext.tsx) lưu trạng thái `dark` / `light` vào `localStorage` (`uptime_monitor_theme`) và bọc ứng dụng trong [App.tsx](../../frontend/src/App.tsx).
- Thêm script khởi tạo sớm trong [index.html](../../frontend/index.html) để áp dụng đúng theme trước khi render (tránh nhấp nháy giao diện khi tải lại trang).
- Cập nhật [Layout.tsx](../../frontend/src/components/Layout.tsx) sử dụng `useTheme()`.

## [2026-12-18] — Hỗ trợ đa ngôn ngữ (Locale `vi` / `en`, mặc định `vi`)

### Thay đổi Frontend (`frontend/src/`)
- Tạo từ điển đa ngôn ngữ [i18n.ts](../../frontend/src/lib/i18n.ts) hỗ trợ đầy đủ tiếng Việt (`vi`) và tiếng Anh (`en`) cùng [LocaleContext.tsx](../../frontend/src/context/LocaleContext.tsx) (mặc định `vi`, lưu tùy chọn vào `localStorage`, đồng bộ `document.documentElement.lang`).
- Tạo nút chuyển đổi ngôn ngữ [LocaleSwitcher.tsx](../../frontend/src/components/LocaleSwitcher.tsx) (`VI | EN`) và gắn trên thanh điều hướng [Layout.tsx](../../frontend/src/components/Layout.tsx) cũng như trang [LoginPage.tsx](../../frontend/src/pages/LoginPage.tsx).
- Cập nhật [utils.ts](../../frontend/src/lib/utils.ts) (`formatRelativeTime`, `formatDateTime`) và kết nối bản dịch trên toàn bộ các trang/thành phần (`App`, `DashboardPage`, `MonitorDetailPage`, `IncidentsPage`, `SettingsPage`, `MonitorDialog`, `HeartbeatBar`).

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
