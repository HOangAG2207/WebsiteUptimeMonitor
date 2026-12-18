# Kiến trúc Hệ thống — Website Uptime Monitor

## 1. Tổng quan kiến trúc

```
┌──────────────────────────────────────────────────────────┐
│                 Frontend (React + Vite)                  │
│   Tailwind CSS + shadcn/ui + Recharts + Fetch API        │
└───────────────────────────┬──────────────────────────────┘
                            │ REST API (JSON + Bearer JWT)
┌───────────────────────────▼──────────────────────────────┐
│          Backend (Go + Gin — Clean Architecture)         │
│  ┌────────────────────────────────────────────────────┐  │
│  │  delivery/http (Gin Router, Handlers, Middleware)  │  │
│  └─────────────────────────┬──────────────────────────┘  │
│                            ▼                             │
│  ┌────────────────────────────────────────────────────┐  │
│  │  usecase (Auth, Monitor, Dashboard, Incident,      │  │
│  │           Checker & Scheduler Worker Pool)         │  │
│  └─────────────────────────┬──────────────────────────┘  │
│                            ▼                             │
│  ┌────────────────────────────────────────────────────┐  │
│  │  domain (Entities, Errors, Repo & Service Ports)   │  │
│  └─────────────────────────▲──────────────────────────┘  │
│                            │ implements                  │
│  ┌─────────────────────────┴──────────────────────────┐  │
│  │  infrastructure (Postgres/GORM, JWT/bcrypt, Prober)│  │
│  └─────────────────────────┬──────────────────────────┘  │
└────────────────────────────┼─────────────────────────────┘
                             │ TCP 5432
┌────────────────────────────▼─────────────────────────────┐
│               PostgreSQL 16 (Docker Compose)             │
└──────────────────────────────────────────────────────────┘
```

## 2. Cấu trúc thư mục dự án

```
WebsiteUptimeMonitor/
├── .agent/                          # Tài liệu phân tích, kiến trúc, ADR, kế hoạch, changelog
├── backend/                         # Go + Gin Gonic (Clean Architecture)
│   ├── cmd/server/main.go           # Composition Root (DI wiring + graceful shutdown)
│   ├── internal/
│   │   ├── domain/                  # Core: entities, errors, repository & service interfaces
│   │   │   ├── entity/
│   │   │   ├── repository/
│   │   │   ├── service/
│   │   │   └── errors.go
│   │   ├── usecase/                 # Application logic & background scheduler
│   │   ├── infrastructure/          # Concrete adapters
│   │   │   ├── config/
│   │   │   ├── persistence/postgres/
│   │   │   ├── security/
│   │   │   └── prober/
│   │   └── delivery/http/           # Gin HTTP transport (handlers, middleware, router)
│   ├── .env.example
│   └── go.mod
├── frontend/                        # React + TypeScript + Vite + Tailwind + shadcn/ui
│   ├── src/
│   │   ├── components/
│   │   ├── context/
│   │   ├── lib/
│   │   ├── pages/
│   │   └── types/
│   └── package.json
├── docker-compose.yml               # PostgreSQL 16 container
├── .env.example
└── README.md
```

## 3. Thiết kế Background Checker & Scheduler (trong tầng `usecase`)
- **Scheduler Tick**: Quét định kỳ các monitor đang `is_active = true` đã tới chu kỳ kiểm tra.
- **In-flight Guard**: Dùng `sync.Map` theo `monitor_id` đảm bảo không chạy chồng chéo trên cùng 1 monitor.
- **Worker Pool**: Giới hạn đồng thời bằng semaphore channel (mặc định 20 workers).
- **Prober Adapter (`infrastructure/prober`)**: Thực hiện HTTP/HTTPS request, đo latency (ms), kiểm tra chứng chỉ TLS/SSL (`NotAfter`, `Issuer`, số ngày còn lại) và khớp từ khóa (tối đa 1MB body).
- **Incident State Machine (`usecase/checker_usecase.go`)**:
  - `DOWN` khi chưa có sự cố đang mở -> mở Incident mới (`status = ongoing`).
  - `UP` khi đang có sự cố đang mở -> đóng Incident (`status = resolved`, tính `duration_seconds`).

## 4. Bảo mật nội bộ
- `infrastructure/security/password.go`: băm mật khẩu bằng `bcrypt`.
- `infrastructure/security/jwt.go`: phát hành & xác thực JWT HS256.
- `delivery/http/middleware/`: `AuthRequired` cho mọi route `/api/*` (trừ `/api/health`, `/api/auth/login`), `AdminOnly` cho `/api/users/*`.
