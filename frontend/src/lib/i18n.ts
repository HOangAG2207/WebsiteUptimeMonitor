export type Locale = "vi" | "en";

export interface LocaleOption {
  code: Locale;
  shortLabel: string;
  nativeName: string;
}

export const LOCALE_OPTIONS: LocaleOption[] = [
  { code: "vi", shortLabel: "VI", nativeName: "Tiếng Việt" },
  { code: "en", shortLabel: "EN", nativeName: "English" },
];

const vi = {
  // App / Common
  "app.loadingSession": "Đang tải phiên đăng nhập...",
  "common.cancel": "Hủy",
  "common.close": "Đóng",
  "common.refresh": "Làm mới",
  "common.all": "Tất cả",
  "common.up": "UP",
  "common.down": "DOWN",
  "common.paused": "Tạm dừng",
  "common.pending": "Đang chờ",
  "common.errorGeneric": "Có lỗi xảy ra",
  "common.cannotConnect": "Không thể kết nối",
  "common.duration": "Thời lượng",

  // Navigation / Layout
  "nav.dashboard": "Tổng quan",
  "nav.incidents": "Sự cố",
  "nav.settings": "Tài khoản",
  "nav.toggleTheme": "Đổi giao diện",
  "nav.logout": "Đăng xuất",
  "nav.switchLocale": "Đổi ngôn ngữ (VI / EN)",

  // Login
  "login.subtitle": "Đăng nhập hệ thống giám sát nội bộ",
  "login.identifier": "Tên đăng nhập hoặc Email",
  "login.password": "Mật khẩu",
  "login.submit": "Đăng nhập",
  "login.submitting": "Đang đăng nhập...",
  "login.failed": "Đăng nhập thất bại",

  // Dashboard
  "dashboard.title": "Tổng quan giám sát",
  "dashboard.subtitle":
    "Theo dõi trạng thái hoạt động, thời gian phản hồi, chứng chỉ SSL và từ khóa của các website nội bộ.",
  "dashboard.addWebsite": "Thêm Website",
  "dashboard.ongoingBannerPrefix": "Hiện có",
  "dashboard.ongoingBannerSuffix": "sự cố đang diễn ra cần kiểm tra!",
  "dashboard.viewIncidents": "Xem danh sách sự cố",
  "dashboard.sslBannerPrefix": "Có",
  "dashboard.sslBannerSuffix": "website có chứng chỉ SSL sắp hết hạn hoặc đã hết hạn!",
  "dashboard.sslFilterAction": "Lọc SSL cảnh báo",
  "dashboard.sslFilterLabel": "SSL cảnh báo",
  "dashboard.allGroups": "Tất cả nhóm",
  "dashboard.ungrouped": "Chưa phân nhóm",
  "dashboard.sslExpired": "SSL Hết hạn",
  "dashboard.sslWarningTooltip": "Cảnh báo trước {days} ngày",
  "dashboard.kpiTotal": "Tổng số Monitor",
  "dashboard.kpiPausedSub": "{count} đang tạm dừng",
  "dashboard.kpiUp": "Đang hoạt động (UP)",
  "dashboard.kpiUpSub": "Hoạt động ổn định",
  "dashboard.kpiDown": "Gặp sự cố (DOWN)",
  "dashboard.kpiDownSub": "{count} sự cố đang mở",
  "dashboard.kpiUptime24h": "Uptime 24h",
  "dashboard.kpiUptimeSub": "Trung bình toàn hệ thống",
  "dashboard.kpiAvgResponse": "Phản hồi TB",
  "dashboard.kpiSslExpiring": "{count} SSL sắp hết hạn",
  "dashboard.kpiSslValid": "SSL đều hợp lệ",
  "dashboard.searchPlaceholder": "Tìm theo tên hoặc URL...",
  "dashboard.loading": "Đang tải danh sách website...",
  "dashboard.emptyNoMonitors":
    "Chưa có website nào được theo dõi. Hãy thêm website đầu tiên!",
  "dashboard.emptyNoMatch": "Không tìm thấy website nào khớp với bộ lọc hiện tại.",
  "dashboard.addFirstWebsite": "Thêm Website đầu tiên",
  "dashboard.everyInterval": "Mỗi {seconds}s",
  "dashboard.checkedLabel": "Kiểm tra: {time}",
  "dashboard.errorLabel": "Lỗi: {error}",
  "dashboard.actionCheckNow": "Kiểm tra ngay",
  "dashboard.actionPause": "Tạm dừng",
  "dashboard.actionResume": "Tiếp tục",
  "dashboard.actionEdit": "Chỉnh sửa",
  "dashboard.actionDelete": "Xóa",
  "dashboard.confirmDelete":
    'Bạn có chắc muốn xóa monitor "{name}" và toàn bộ lịch sử kiểm tra?',

  // Heartbeat
  "heartbeat.ariaLabel": "Lịch sử kiểm tra gần nhất",
  "heartbeat.noData": "Chưa có dữ liệu",

  // Monitor Dialog
  "monitorDialog.editTitle": "Chỉnh sửa Monitor",
  "monitorDialog.addTitle": "Thêm Website theo dõi mới",
  "monitorDialog.description":
    "Cấu hình URL, chu kỳ kiểm tra, chứng chỉ SSL và từ khóa nội dung.",
  "monitorDialog.nameLabel": "Tên hiển thị *",
  "monitorDialog.namePlaceholder": "VD: Cổng thông tin nội bộ",
  "monitorDialog.groupLabel": "Nhóm trang web (tùy chọn)",
  "monitorDialog.groupPlaceholder": "VD: Cổng nội bộ, API, Khách hàng...",
  "monitorDialog.urlLabel": "URL trang web *",
  "monitorDialog.methodLabel": "HTTP Method",
  "monitorDialog.expectedStatusLabel": "HTTP Status kỳ vọng",
  "monitorDialog.intervalLabel": "Chu kỳ kiểm tra (giây, tối thiểu 15)",
  "monitorDialog.timeoutLabel": "Timeout (giây)",
  "monitorDialog.keywordLabel": "Từ khóa khớp nội dung (tùy chọn)",
  "monitorDialog.keywordPlaceholder":
    "VD: OK hoặc tên thương hiệu phải xuất hiện trong HTML/JSON",
  "monitorDialog.checkSslTitle": "Kiểm tra chứng chỉ SSL",
  "monitorDialog.checkSslDesc":
    "Theo dõi ngày hết hạn TLS/SSL với các địa chỉ HTTPS",
  "monitorDialog.sslWarningDaysLabel": "Cảnh báo SSL trước (ngày)",
  "monitorDialog.sslWarningDaysHint":
    "Hiển thị cảnh báo màu vàng khi chứng chỉ còn ≤ số ngày này",
  "monitorDialog.activeTitle": "Kích hoạt giám sát ngay",
  "monitorDialog.activeDesc":
    "Tắt tùy chọn này nếu muốn lưu ở trạng thái tạm dừng",
  "monitorDialog.saving": "Đang lưu...",
  "monitorDialog.saveChanges": "Lưu thay đổi",
  "monitorDialog.createMonitor": "Tạo Monitor",

  // Monitor Detail
  "detail.loading": "Đang tải chi tiết...",
  "detail.notFound": "Không tìm thấy monitor.",
  "detail.backToDashboard": "Quay lại Tổng quan",
  "detail.checkNow": "Kiểm tra ngay",
  "detail.statsHeading": "Thống kê hiệu năng & Uptime",
  "detail.range24h": "24 giờ",
  "detail.range7d": "7 ngày",
  "detail.range30d": "30 ngày",
  "detail.uptimeRate": "Tỷ lệ Uptime ({range})",
  "detail.checksSummary": "{up} UP / {down} DOWN ({total} lượt)",
  "detail.responseTime": "Thời gian phản hồi ({range})",
  "detail.minMax": "Min {min} ms • Max {max} ms",
  "detail.sslCert": "Chứng chỉ SSL",
  "detail.daysLeft": "{days} ngày",
  "detail.sslDisabled": "Không bật / HTTP",
  "detail.sslExpires": "Hết hạn: {date} ({issuer})",
  "detail.sslNoInfo": "Chưa có thông tin SSL",
  "detail.sslStatusValid": "An toàn",
  "detail.sslStatusExpiring": "Sắp hết hạn",
  "detail.sslStatusExpired": "Đã hết hạn",
  "detail.sslWarnThreshold": "Cảnh báo trước {days} ngày",
  "detail.keywordCheck": "Kiểm tra từ khóa",
  "detail.notConfigured": "Không cấu hình",
  "detail.expectedHttpInterval": "HTTP kỳ vọng: {status} • Chu kỳ {interval}s",
  "detail.chartTitle": "Biểu đồ thời gian phản hồi (ms)",
  "detail.chartDesc": "Độ trễ trung bình theo khung thời gian ({range})",
  "detail.chartNoData": "Chưa có đủ dữ liệu kiểm tra trong khoảng {range}.",
  "detail.chartSeriesName": "Độ trễ TB (ms)",
  "detail.incidentsTitle": "Lịch sử sự cố của trang web",
  "detail.noIncidents": "Chưa ghi nhận sự cố nào.",
  "detail.ongoing": "Đang diễn ra",
  "detail.resolved": "Đã khắc phục",
  "detail.startedAt": "Bắt đầu: {time}",
  "detail.recoveredAt": " • Phục hồi: {time}",
  "detail.logsTitle": "Nhật ký kiểm tra gần nhất (50 lượt)",
  "detail.colStatus": "Trạng thái",
  "detail.colTime": "Thời điểm",
  "detail.colHttp": "HTTP",
  "detail.colLatency": "Latency",
  "detail.colKeyword": "Keyword",
  "detail.colNote": "Ghi chú / Lỗi",
  "detail.keywordMatched": "Khớp",
  "detail.keywordNotMatched": "Không khớp",

  // Incidents Page
  "incidents.title": "Lịch sử sự cố (Incidents)",
  "incidents.subtitle":
    "Theo dõi toàn bộ các đợt gián đoạn hoạt động và thời gian phục hồi của các website.",
  "incidents.filterAll": "Tất cả",
  "incidents.filterOngoing": "Đang diễn ra",
  "incidents.filterResolved": "Đã khắc phục",
  "incidents.loading": "Đang tải danh sách sự cố...",
  "incidents.empty":
    "Không có sự cố nào trong bộ lọc này. Hệ thống đang hoạt động ổn định!",
  "incidents.startedAt": "Bắt đầu: {time}",
  "incidents.resolvedAt": " • Khắc phục: {time}",

  // Settings Page
  "settings.title": "Tài khoản & Quản trị nội bộ",
  "settings.subtitle":
    "Đổi mật khẩu cá nhân và quản lý danh sách người dùng được phép truy cập hệ thống.",
  "settings.changePasswordTitle": "Đổi mật khẩu",
  "settings.loggedInAs": "Đang đăng nhập với tài khoản",
  "settings.currentPassword": "Mật khẩu hiện tại",
  "settings.newPassword": "Mật khẩu mới (tối thiểu 6 ký tự)",
  "settings.updatePassword": "Cập nhật mật khẩu",
  "settings.updating": "Đang cập nhật...",
  "settings.passwordSuccess": "Đổi mật khẩu thành công.",
  "settings.passwordFailed": "Đổi mật khẩu thất bại",
  "settings.createUserTitle": "Tạo tài khoản nội bộ",
  "settings.createUserDesc": "Chỉ Admin mới có quyền thêm tài khoản mới.",
  "settings.username": "Username",
  "settings.email": "Email",
  "settings.initialPassword": "Mật khẩu ban đầu",
  "settings.role": "Vai trò",
  "settings.roleMember": "Member",
  "settings.roleAdmin": "Admin",
  "settings.createUserBtn": "Tạo tài khoản",
  "settings.userCreated": 'Đã tạo tài khoản "{username}".',
  "settings.userCreateFailed": "Không thể tạo tài khoản",
  "settings.userListTitle": "Danh sách tài khoản ({count})",
  "settings.confirmDeleteUser": 'Xóa tài khoản nội bộ "{username}"?',
  "settings.deleteFailed": "Xóa thất bại",
} as const;

export type TranslationKey = keyof typeof vi;

const en: Record<TranslationKey, string> = {
  // App / Common
  "app.loadingSession": "Loading session...",
  "common.cancel": "Cancel",
  "common.close": "Close",
  "common.refresh": "Refresh",
  "common.all": "All",
  "common.up": "UP",
  "common.down": "DOWN",
  "common.paused": "Paused",
  "common.pending": "Pending",
  "common.errorGeneric": "Something went wrong",
  "common.cannotConnect": "Unable to connect",
  "common.duration": "Duration",

  // Navigation / Layout
  "nav.dashboard": "Overview",
  "nav.incidents": "Incidents",
  "nav.settings": "Account",
  "nav.toggleTheme": "Toggle theme",
  "nav.logout": "Log out",
  "nav.switchLocale": "Switch language (VI / EN)",

  // Login
  "login.subtitle": "Sign in to the internal monitoring system",
  "login.identifier": "Username or Email",
  "login.password": "Password",
  "login.submit": "Sign in",
  "login.submitting": "Signing in...",
  "login.failed": "Sign in failed",

  // Dashboard
  "dashboard.title": "Monitoring Overview",
  "dashboard.subtitle":
    "Track uptime status, response latency, SSL certificates, and keyword checks for internal websites.",
  "dashboard.addWebsite": "Add Website",
  "dashboard.ongoingBannerPrefix": "There are currently",
  "dashboard.ongoingBannerSuffix": "ongoing incident(s) requiring attention!",
  "dashboard.viewIncidents": "View incidents",
  "dashboard.sslBannerPrefix": "There are",
  "dashboard.sslBannerSuffix": "website(s) with expiring or expired SSL certificates!",
  "dashboard.sslFilterAction": "Filter SSL warnings",
  "dashboard.sslFilterLabel": "SSL Warning",
  "dashboard.allGroups": "All groups",
  "dashboard.ungrouped": "Ungrouped",
  "dashboard.sslExpired": "SSL Expired",
  "dashboard.sslWarningTooltip": "Warn {days}d before expiry",
  "dashboard.kpiTotal": "Total Monitors",
  "dashboard.kpiPausedSub": "{count} paused",
  "dashboard.kpiUp": "Operational (UP)",
  "dashboard.kpiUpSub": "Running smoothly",
  "dashboard.kpiDown": "Outage (DOWN)",
  "dashboard.kpiDownSub": "{count} active incidents",
  "dashboard.kpiUptime24h": "24h Uptime",
  "dashboard.kpiUptimeSub": "System-wide average",
  "dashboard.kpiAvgResponse": "Avg Response",
  "dashboard.kpiSslExpiring": "{count} SSL expiring soon",
  "dashboard.kpiSslValid": "All SSL certificates valid",
  "dashboard.searchPlaceholder": "Search by name or URL...",
  "dashboard.loading": "Loading monitors...",
  "dashboard.emptyNoMonitors":
    "No websites are being monitored yet. Add your first website!",
  "dashboard.emptyNoMatch": "No websites match the current filter.",
  "dashboard.addFirstWebsite": "Add First Website",
  "dashboard.everyInterval": "Every {seconds}s",
  "dashboard.checkedLabel": "Checked: {time}",
  "dashboard.errorLabel": "Error: {error}",
  "dashboard.actionCheckNow": "Check now",
  "dashboard.actionPause": "Pause",
  "dashboard.actionResume": "Resume",
  "dashboard.actionEdit": "Edit",
  "dashboard.actionDelete": "Delete",
  "dashboard.confirmDelete":
    'Are you sure you want to delete monitor "{name}" and all its check history?',

  // Heartbeat
  "heartbeat.ariaLabel": "Recent check history",
  "heartbeat.noData": "No data yet",

  // Monitor Dialog
  "monitorDialog.editTitle": "Edit Monitor",
  "monitorDialog.addTitle": "Add New Website Monitor",
  "monitorDialog.description":
    "Configure URL, check interval, SSL certificate tracking, and content keyword.",
  "monitorDialog.nameLabel": "Display Name *",
  "monitorDialog.namePlaceholder": "e.g. Internal Portal",
  "monitorDialog.groupLabel": "Website Group (optional)",
  "monitorDialog.groupPlaceholder": "e.g. Internal, API, Client...",
  "monitorDialog.urlLabel": "Website URL *",
  "monitorDialog.methodLabel": "HTTP Method",
  "monitorDialog.expectedStatusLabel": "Expected HTTP Status",
  "monitorDialog.intervalLabel": "Check Interval (seconds, min 15)",
  "monitorDialog.timeoutLabel": "Timeout (seconds)",
  "monitorDialog.keywordLabel": "Content Keyword (optional)",
  "monitorDialog.keywordPlaceholder":
    "e.g. OK or a keyword that must appear in HTML/JSON",
  "monitorDialog.checkSslTitle": "Check SSL Certificate",
  "monitorDialog.checkSslDesc":
    "Monitor TLS/SSL expiration dates for HTTPS endpoints",
  "monitorDialog.sslWarningDaysLabel": "SSL Expiry Warning (days)",
  "monitorDialog.sslWarningDaysHint":
    "Show amber warning when certificate has ≤ this many days left",
  "monitorDialog.activeTitle": "Activate Monitoring Immediately",
  "monitorDialog.activeDesc":
    "Turn off if you want to save this monitor in paused state",
  "monitorDialog.saving": "Saving...",
  "monitorDialog.saveChanges": "Save Changes",
  "monitorDialog.createMonitor": "Create Monitor",

  // Monitor Detail
  "detail.loading": "Loading details...",
  "detail.notFound": "Monitor not found.",
  "detail.backToDashboard": "Back to Overview",
  "detail.checkNow": "Check Now",
  "detail.statsHeading": "Performance & Uptime Statistics",
  "detail.range24h": "24 hours",
  "detail.range7d": "7 days",
  "detail.range30d": "30 days",
  "detail.uptimeRate": "Uptime ({range})",
  "detail.checksSummary": "{up} UP / {down} DOWN ({total} checks)",
  "detail.responseTime": "Response Time ({range})",
  "detail.minMax": "Min {min} ms • Max {max} ms",
  "detail.sslCert": "SSL Certificate",
  "detail.daysLeft": "{days} days",
  "detail.sslDisabled": "Disabled / HTTP",
  "detail.sslExpires": "Expires: {date} ({issuer})",
  "detail.sslNoInfo": "No SSL info available",
  "detail.sslStatusValid": "Valid",
  "detail.sslStatusExpiring": "Expiring soon",
  "detail.sslStatusExpired": "Expired",
  "detail.sslWarnThreshold": "Alert {days}d before expiry",
  "detail.keywordCheck": "Keyword Check",
  "detail.notConfigured": "Not configured",
  "detail.expectedHttpInterval": "Expected HTTP: {status} • Every {interval}s",
  "detail.chartTitle": "Response Time Chart (ms)",
  "detail.chartDesc": "Average latency over selected timeframe ({range})",
  "detail.chartNoData": "Not enough check data for the {range} window.",
  "detail.chartSeriesName": "Avg Latency (ms)",
  "detail.incidentsTitle": "Website Incident History",
  "detail.noIncidents": "No incidents recorded yet.",
  "detail.ongoing": "Ongoing",
  "detail.resolved": "Resolved",
  "detail.startedAt": "Started: {time}",
  "detail.recoveredAt": " • Recovered: {time}",
  "detail.logsTitle": "Recent Check Logs (Last 50)",
  "detail.colStatus": "Status",
  "detail.colTime": "Timestamp",
  "detail.colHttp": "HTTP",
  "detail.colLatency": "Latency",
  "detail.colKeyword": "Keyword",
  "detail.colNote": "Note / Error",
  "detail.keywordMatched": "Matched",
  "detail.keywordNotMatched": "Mismatch",

  // Incidents Page
  "incidents.title": "Incident History",
  "incidents.subtitle":
    "Track all service outages and recovery times across monitored websites.",
  "incidents.filterAll": "All",
  "incidents.filterOngoing": "Ongoing",
  "incidents.filterResolved": "Resolved",
  "incidents.loading": "Loading incidents...",
  "incidents.empty":
    "No incidents found for this filter. All systems are operational!",
  "incidents.startedAt": "Started: {time}",
  "incidents.resolvedAt": " • Resolved: {time}",

  // Settings Page
  "settings.title": "Account & Internal Administration",
  "settings.subtitle":
    "Change your password and manage internal users allowed to access the system.",
  "settings.changePasswordTitle": "Change Password",
  "settings.loggedInAs": "Signed in as",
  "settings.currentPassword": "Current Password",
  "settings.newPassword": "New Password (at least 6 characters)",
  "settings.updatePassword": "Update Password",
  "settings.updating": "Updating...",
  "settings.passwordSuccess": "Password updated successfully.",
  "settings.passwordFailed": "Failed to update password",
  "settings.createUserTitle": "Create Internal Account",
  "settings.createUserDesc": "Only Admins can add new user accounts.",
  "settings.username": "Username",
  "settings.email": "Email",
  "settings.initialPassword": "Initial Password",
  "settings.role": "Role",
  "settings.roleMember": "Member",
  "settings.roleAdmin": "Admin",
  "settings.createUserBtn": "Create Account",
  "settings.userCreated": 'Account "{username}" created.',
  "settings.userCreateFailed": "Failed to create account",
  "settings.userListTitle": "User Accounts ({count})",
  "settings.confirmDeleteUser": 'Delete internal account "{username}"?',
  "settings.deleteFailed": "Delete failed",
};

export const translations: Record<Locale, Record<TranslationKey, string>> = {
  vi,
  en,
};

export function translate(
  locale: Locale,
  key: TranslationKey,
  vars?: Record<string, string | number>
): string {
  let text = translations[locale][key] ?? translations.vi[key] ?? key;
  if (vars) {
    for (const [k, v] of Object.entries(vars)) {
      text = text.replace(new RegExp(`\\{${k}\\}`, "g"), String(v));
    }
  }
  return text;
}
