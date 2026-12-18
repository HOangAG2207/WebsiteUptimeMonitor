# Website Uptime Monitor

Ứng dụng web giám sát trạng thái hoạt động website nội bộ (HTTP/HTTPS status, thời gian phản hồi, hạn chứng chỉ SSL, khớp từ khóa, lịch sử sự cố & biểu đồ Uptime 24h / 7d / 30d).

## Tech Stack
- **Backend**: Go + Gin Gonic + GORM (Clean Architecture)
- **Database**: PostgreSQL 16
- **Frontend**: React + TypeScript + Vite + Tailwind CSS + shadcn/ui + Recharts + Nginx

## Chạy toàn bộ dự án bằng Docker (Khuyên dùng)

```powershell
Copy-Item .env.example .env
docker compose up -d --build
```

Sau khi các container ở trạng thái `healthy`:
- **Frontend Dashboard**: `http://localhost:5173`
- **Backend API**: `http://localhost:8080/api/health`
- **PostgreSQL**: `localhost:5432`
- **Tài khoản Admin mặc định** (tự động seed khi bảng `users` trống): `admin` / `admin123` (hãy đổi mật khẩu sau khi đăng nhập).

Dừng hệ thống:
```powershell
docker compose down
```

## Chạy Local Development (không dùng Docker cho App)

### 1. Khởi chạy PostgreSQL
```powershell
docker compose up -d postgres
```

### 2. Chạy Backend (Go + Gin)
```powershell
cd backend
Copy-Item .env.example .env
go mod tidy
go run ./cmd/server
```

### 3. Chạy Frontend (React + Vite)
```powershell
cd frontend
Copy-Item .env.example .env
npm install
npm run dev
```

## Tài liệu dự án
Toàn bộ tài liệu phân tích, thiết kế kiến trúc, ADR, database, API và nhật ký thay đổi được lưu trong thư mục `.agent/`.
# WebsiteUptimeMonitor
