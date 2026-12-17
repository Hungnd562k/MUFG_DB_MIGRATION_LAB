# MUFG DB Migration Lab (Multi-Schema)

Kho lưu trữ Single Source of Truth cho toàn bộ script Oracle DB của các schema hệ thống MUFG (vd `MUFG_DSB`, `MUFG_VSD_GATEWAY`), tương thích trực tiếp với tính năng **Migrate DB** (kèm **Schema Guard 4 lớp**) trên `itmonitor` / `ITMonitorWeb`.

## 1. Cấu trúc thư mục đa schema

```text
.
├── pack-release.sh                   # Đóng gói .zip riêng cho từng schema (./pack-release.sh <SCHEMA> | --all)
├── dist/                             # Gói đầu ra: dist/mufg-db-release-<SCHEMA>-<VER>.zip
└── schemas/
    ├── MUFG_DSB/
    │   ├── release-manifest.json     # Bắt buộc có targetSchema + appVersion (+ minDbVersion khi nâng cấp)
    │   ├── migrations/               # DDL / DML chạy 1 lần, khóa SHA-256 checksum
    │   └── programmable/             # PL/SQL & View (chạy lại tự động khi checksum đổi + COMPILE_SCHEMA)
    │       ├── types/
    │       ├── views/
    │       ├── functions/
    │       ├── procedures/
    │       ├── packages/             # Mỗi file gồm PACKAGE SPEC + '/' + PACKAGE BODY + '/'
    │       └── triggers/
    └── MUFG_VSD_GATEWAY/
        ├── release-manifest.json     # targetSchema = "MUFG_VSD_GATEWAY"
        ├── migrations/
        └── programmable/
```

## 2. Quy tắc viết script & bảo vệ đa schema

1. **Khai báo `targetSchema` bắt buộc trong `schemas/<SCHEMA>/release-manifest.json`:**
   - Trường `"targetSchema"` phải trùng chính xác với tên thư mục `schemas/<SCHEMA>/` (script `pack-release.sh` sẽ báo lỗi ngay nếu lệch).
   - Khi tải lên `/migrate-db`, `itmonitor` đối chiếu chéo 3 chiều (`manifest.targetSchema` vs `TargetSchema` của DB đích vs `TARGET_SCHEMA` lưu trong `ITMON_DB_METADATA`). Nếu lệch, **cả nút Baseline DB lẫn Apply Migration đều bị khóa cứng**.
   - **Không** dùng `ALTER SESSION SET CURRENT_SCHEMA = <schema_khac>` hoặc gắn prefix DDL sang schema khác trong script — bộ quét tĩnh SQL sẽ gắn trạng thái `CHÉO SCHEMA` và khóa Apply.
2. **Thay đổi cấu trúc/dữ liệu (`migrations/`):**
   - Bắt buộc đặt tên theo chuẩn Timestamp:
     - Có mã ticket: `V{YYYYMMDD}_{HHMM}__{TICKET}_{DESC}.sql` (vd `V20261217_0930__DSB-101_add_audit_column.sql`)
     - Không có ticket: `V{YYYYMMDD}_{HHMM}__{DESC}.sql` (vd `V20261217_1015__add_sysparams_flag.sql`)
   - **Tuyệt đối không sửa file trong `migrations/` sau khi đã áp dụng** lên DB — `itmonitor` sẽ phát hiện `CHECKSUM_MISMATCH` và khóa nút **Apply**.
3. **Thay đổi PL/SQL & View (`programmable/`):**
   - Sửa trực tiếp trên file cố định tương ứng (tận dụng `git diff` từng dòng).
   - Khi đóng gói và **Apply**, `itmonitor` tự phát hiện file đổi SHA-256, thực thi lại, sau đó chạy `DBMS_UTILITY.COMPILE_SCHEMA` và trả danh sách `USER_ERRORS` lên màn hình.
4. **Nâng cấp phiên bản (`release-manifest.json`):**
   - Khi giữ nguyên bản phát hành: giữ nguyên `appVersion` khớp `CURRENT_APP_VERSION` của DB, đặt `"minDbVersion": null`.
   - Khi nâng cấp sang bản mới (vd `4.1231.0` → `4.1231.1`): cập nhật `"appVersion": "4.1231.1"` và `"minDbVersion": "4.1231.0"`.

## 3. Cách đóng gói & triển khai trên `ITMonitorWeb`

```bash
chmod +x pack-release.sh

# Đóng gói riêng 1 schema:
./pack-release.sh MUFG_DSB
# -> dist/mufg-db-release-MUFG_DSB-4.1231.1.zip

# Hoặc đóng gói toàn bộ schema có script:
./pack-release.sh --all
```

1. Mở `http://localhost:7111/migrate-db`, chọn DB đích (vd `Oracle Local Dev (MUFG_DSB) [LOCAL · MUFG_DSB]`).
2. Tải gói `dist/mufg-db-release-MUFG_DSB-4.1231.1.zip` lên (tài khoản Admin: `admin1`).
3. Với bản nền đầu tiên trên DB đã có sẵn object: bấm **Baseline DB** (đánh dấu toàn bộ script nền là `BASELINED` vào `ITMON_SCHEMA_HISTORY`, đồng thời ghi `CURRENT_APP_VERSION` và `TARGET_SCHEMA` vào `ITMON_DB_METADATA`).
4. Từ lần thay đổi tiếp theo: thêm file mới trong `schemas/<SCHEMA>/migrations/` hoặc sửa file trong `schemas/<SCHEMA>/programmable/`, chạy `./pack-release.sh <SCHEMA>`, upload gói mới lên web, xem **Kế hoạch đối chiếu** rồi bấm **Apply Migration**.
