# Kế hoạch Triển khai — Website Uptime Monitor

## Giai đoạn 1: Khởi tạo dự án & Tài liệu `.agent`
- [x] Thiết lập cấu trúc `.agent/` (requirements, system-design, database-schema, api-spec, plan, changelog)
- [x] Tạo `docker-compose.yml` cho PostgreSQL 16, `.env.example`, `.gitignore`, `README.md`

## Giai đoạn 2: Backend (Go + Gin Gonic + PostgreSQL)
- [x] Khởi tạo `go.mod` và cấu trúc `backend/`
- [x] Thiết lập cấu hình `.env`, kết nối PostgreSQL qua GORM, AutoMigrate, seed tài khoản Admin
- [x] Xây dựng Auth nội bộ (JWT + bcrypt + Middleware + quản lý User cho Admin)
- [x] Xây dựng Engine kiểm tra HTTP/HTTPS, Latency, SSL Certificate Expiry, Keyword Matching
- [x] Xây dựng Scheduler nền (worker pool + in-flight guard + Incident state machine)
- [x] Xây dựng REST API handlers cho Dashboard, Monitors, Stats (24h/7d/30d), Checks, Incidents

## Giai đoạn 3: Frontend (React + Vite + Tailwind CSS + shadcn/ui)
- [x] Khởi tạo Vite React TypeScript + Tailwind CSS + shadcn/ui components
- [x] Xây dựng AuthContext, API Client, trang Đăng nhập nội bộ & Layout điều hướng
- [x] Xây dựng Dashboard Overview (KPI cards, Ongoing Incidents banner, Monitor list với thanh heartbeat & SSL badge)
- [x] Xây dựng Form Thêm / Sửa Monitor (hỗ trợ URL, Method, Expected Status, Interval, Timeout, Keyword, SSL check)
- [x] Xây dựng trang Chi tiết Monitor (Uptime 24h/7d/30d, biểu đồ Latency/Uptime, SSL details, Check Logs, Incidents)
- [x] Xây dựng trang Lịch sử Sự cố (Incidents) & trang Quản lý Tài khoản nội bộ / Đổi mật khẩu

## Giai đoạn 4: Kiểm thử & Hoàn thiện
- [x] Kiểm tra build Backend (`go test -v ./...`, `go build ./...`) — PASS
- [x] Kiểm tra build Frontend (`npm run build`, TypeScript check) — PASS
- [x] Cập nhật toàn bộ tài liệu và `.agent/changelog/CHANGELOG.md`
