# MUFG DB Migration Lab (`MUFG_DSB`)

Kho lưu trữ Single Source of Truth cho toàn bộ script Oracle DB của hệ thống DSB MUFG, tương thích trực tiếp với tính năng **Migrate DB** trên `itmonitor` / `ITMonitorWeb`.

## 1. Cấu trúc thư mục

```text
.
├── release-manifest.json     # Khai báo appVersion & minDbVersion (Version Guard)
├── pack-release.sh           # Script đóng gói release .zip (dist/mufg-db-release-<ver>.zip)
├── migrations/               # DDL / DML chạy 1 lần, khóa SHA-256 checksum
│   ├── V20261216_0001__baseline_sequences.sql
│   ├── V20261216_0002__baseline_tables.sql
│   └── V20261216_0003__baseline_indexes.sql
└── programmable/             # PL/SQL & View (chạy lại tự động khi checksum đổi + COMPILE_SCHEMA)
    ├── types/
    ├── views/
    ├── functions/
    ├── procedures/
    ├── packages/             # Mỗi file gồm PACKAGE SPEC + '/' + PACKAGE BODY + '/'
    └── triggers/
```

## 2. Quy tắc viết script mới

1. **Thay đổi cấu trúc/dữ liệu (`migrations/`):**
   - Bắt buộc đặt tên theo chuẩn Timestamp:
     - Có mã ticket: `V{YYYYMMDD}_{HHMM}__{TICKET}_{DESC}.sql` (vd `V20261217_0930__DSB-101_add_audit_column.sql`)
     - Không có ticket: `V{YYYYMMDD}_{HHMM}__{DESC}.sql` (vd `V20261217_1015__add_sysparams_flag.sql`)
   - **Tuyệt đối không sửa file trong `migrations/` sau khi đã áp dụng** lên DB — `itmonitor` sẽ phát hiện `CHECKSUM_MISMATCH` và khóa nút **Apply**.
2. **Thay đổi PL/SQL & View (`programmable/`):**
   - Sửa trực tiếp trên file cố định tương ứng (tận dụng `git diff` từng dòng).
   - Khi đóng gói và **Apply**, `itmonitor` tự phát hiện file đổi SHA-256, thực thi lại, sau đó chạy `DBMS_UTILITY.COMPILE_SCHEMA` và trả danh sách `USER_ERRORS` lên màn hình.
3. **Nâng cấp phiên bản (`release-manifest.json`):**
   - Khi giữ nguyên bản phát hành: giữ nguyên `appVersion` khớp `CURRENT_APP_VERSION` của DB.
   - Khi nâng cấp sang bản mới (vd `4.1230.1` → `4.1231.0`): cập nhật `"appVersion": "4.1231.0"` và `"minDbVersion": "4.1230.1"`.

## 3. Cách đóng gói & dùng thử trên `ITMonitorWeb`

```bash
chmod +x pack-release.sh
./pack-release.sh
# Tạo ra file: dist/mufg-db-release-4.1230.1.zip
```

1. Mở `http://localhost:7111/migrate-db`, chọn DB đích `Oracle Local Dev (MUFG_DSB)`.
2. Tải gói `dist/mufg-db-release-4.1230.1.zip` lên (tài khoản Admin: `admin1`).
3. Với bản nền đầu tiên trên DB đã có sẵn object: bấm **Baseline DB** (đánh dấu toàn bộ script nền là `BASELINED` vào `ITMON_SCHEMA_HISTORY` mà không chạy lại SQL, đồng thời thiết lập `CURRENT_APP_VERSION = 4.1230.1`).
4. Từ lần thay đổi tiếp theo: thêm file mới trong `migrations/` hoặc sửa 1 file trong `programmable/`, chạy `./pack-release.sh`, upload gói mới lên web, xem **Kế hoạch đối chiếu** rồi bấm **Apply Migration**.
