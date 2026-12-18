# `.agent` — Project Knowledge Base & Change Tracking

Thư mục này lưu trữ toàn bộ tài liệu phân tích, thiết kế kiến trúc, đặc tả cơ sở dữ liệu, API, kế hoạch triển khai và nhật ký thay đổi của dự án **Website Uptime Monitor**.

## Cấu trúc thư mục

- `analysis/requirements.md` — Yêu cầu chức năng, phi chức năng và phạm vi MVP.
- `architecture/system-design.md` — Kiến trúc tổng thể (Backend Go/Gin Clean Architecture, Worker Checker, Frontend React/Vite/Tailwind/shadcn, PostgreSQL).
- `architecture/adr-001-clean-architecture.md` — Quyết định kiến trúc (ADR-001) cho việc tổ chức Backend theo Clean Architecture.
- `architecture/database-schema.md` — Thiết kế bảng, quan hệ, chỉ mục PostgreSQL.
- `architecture/api-spec.md` — Đặc tả REST API và luồng xác thực nội bộ (JWT).
- `plans/implementation-plan.md` — Kế hoạch triển khai theo từng giai đoạn và trạng thái tiến độ.
- `changelog/CHANGELOG.md` — Nhật ký mọi phân tích và thay đổi trong quá trình phát triển dự án.

## Quy ước cập nhật

1. Mọi quyết định kiến trúc hoặc thay đổi schema/API đều được cập nhật trực tiếp vào các file tương ứng trong `architecture/`.
2. Mọi đợt thay đổi mã nguồn hoặc thêm tính năng đều được ghi nhận vào `changelog/CHANGELOG.md`.
3. Tiến độ từng hạng mục được phản ánh trong `plans/implementation-plan.md`.
