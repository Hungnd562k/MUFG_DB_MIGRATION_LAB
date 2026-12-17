#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

usage() {
  cat <<'EOF'
Cach dung:
  ./pack-release.sh <SCHEMA_NAME>   Dong goi rieng 1 schema trong schemas/<SCHEMA_NAME>/
  ./pack-release.sh --all           Dong goi tat ca schema co file .sql trong schemas/*/

Vi du:
  ./pack-release.sh MUFG_DSB
  ./pack-release.sh MUFG_VSD_GATEWAY
  ./pack-release.sh --all
EOF
}

pack_single_dir() {
  local src_dir="$1"
  local expected_dir_schema="${2:-}"

  local manifest_path="${src_dir}/release-manifest.json"
  if [[ ! -f "$manifest_path" ]]; then
    echo "Loi: khong tim thay ${manifest_path}" >&2
    return 1
  fi

  mkdir -p dist

  python3 - "$src_dir" "$expected_dir_schema" <<'PY'
import json, os, re, sys, zipfile

src_dir = sys.argv[1]
expected_dir_schema = (sys.argv[2] or "").strip().upper()
manifest_path = os.path.join(src_dir, "release-manifest.json")

with open(manifest_path, encoding="utf-8") as f:
    manifest = json.load(f)

raw_schema = (
    manifest.get("targetSchema")
    or manifest.get("target_schema")
    or manifest.get("schema")
    or manifest.get("schemaName")
    or manifest.get("schema_name")
    or ""
)
target_schema = str(raw_schema).strip().strip('"').upper()
if not target_schema:
    print(f"Loi: {manifest_path} bat buoc phai khai bao truong 'targetSchema' (vd: MUFG_DSB).", file=sys.stderr)
    sys.exit(1)

if not re.match(r"^[A-Z][A-Z0-9_]{1,63}$", target_schema):
    print(f"Loi: targetSchema '{target_schema}' khong hop le (chi gom chu cai, so, '_', bat dau bang chu cai).", file=sys.stderr)
    sys.exit(1)

if expected_dir_schema and target_schema != expected_dir_schema:
    print(
        f"Loi khoa cheo schema: thu muc la 'schemas/{expected_dir_schema}' nhung targetSchema trong manifest la '{target_schema}'!",
        file=sys.stderr,
    )
    sys.exit(1)

app_version = str(manifest.get("appVersion") or manifest.get("app_version") or "").strip()
if not app_version:
    print(f"Loi: {manifest_path} thieu truong 'appVersion'.", file=sys.stderr)
    sys.exit(1)

sql_files = []
for folder in ("migrations", "programmable"):
    folder_path = os.path.join(src_dir, folder)
    if not os.path.isdir(folder_path):
        continue
    for dirpath, _, filenames in sorted(os.walk(folder_path)):
        for fn in sorted(filenames):
            if fn.lower().endswith(".sql"):
                full = os.path.join(dirpath, fn)
                rel = os.path.relpath(full, src_dir).replace(os.sep, "/")
                sql_files.append((full, rel))

if not sql_files:
    print(f"Bo qua {target_schema}: chua co file .sql nao trong migrations/ hoac programmable/.")
    sys.exit(2)

safe_schema = re.sub(r"[^A-Za-z0-9._-]", "_", target_schema)
safe_ver = re.sub(r"[^A-Za-z0-9._-]", "_", app_version)
out_zip = os.path.join("dist", f"mufg-db-release-{safe_schema}-{safe_ver}.zip")
if os.path.exists(out_zip):
    os.remove(out_zip)

with zipfile.ZipFile(out_zip, "w", zipfile.ZIP_DEFLATED) as zf:
    zf.write(manifest_path, "release-manifest.json")
    for full, rel in sql_files:
        zf.write(full, rel)

size_mb = os.path.getsize(out_zip) / (1024 * 1024)
print(f"Da dong goi {out_zip} [schema={target_schema}, ver={app_version}] ({len(sql_files)} file .sql, {size_mb:.2f} MB)")
PY
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

# Che do repo da schema (schemas/<SCHEMA_NAME>/)
if [[ -d "schemas" ]]; then
  if [[ $# -eq 0 ]]; then
    echo "Loi: repo da schema yeu cau chi dinh ten schema hoac --all." >&2
    echo "Cac schema hien co:" >&2
    for d in schemas/*/; do
      [[ -d "$d" ]] && echo "  - $(basename "$d")" >&2
    done
    echo "" >&2
    usage >&2
    exit 1
  fi

  if [[ "$1" == "--all" ]]; then
    packed=0
    for d in schemas/*/; do
      [[ -d "$d" ]] || continue
      schema_dir_name="$(basename "$d")"
      set +e
      pack_single_dir "schemas/${schema_dir_name}" "$schema_dir_name"
      rc=$?
      set -e
      if [[ $rc -eq 0 ]]; then
        packed=$((packed + 1))
      elif [[ $rc -ne 2 ]]; then
        exit $rc
      fi
    done
    if [[ $packed -eq 0 ]]; then
      echo "Loi: khong co schema nao co file .sql de dong goi." >&2
      exit 1
    fi
    exit 0
  fi

  TARGET_ARG="$1"
  MATCHED_DIR=""
  for d in schemas/*/; do
    [[ -d "$d" ]] || continue
    base="$(basename "$d")"
    if [[ "${base^^}" == "${TARGET_ARG^^}" ]]; then
      MATCHED_DIR="$base"
      break
    fi
  done

  if [[ -z "$MATCHED_DIR" ]]; then
    echo "Loi: khong tim thay thu muc schema 'schemas/${TARGET_ARG}'." >&2
    exit 1
  fi

  set +e
  pack_single_dir "schemas/${MATCHED_DIR}" "$MATCHED_DIR"
  rc=$?
  set -e
  if [[ $rc -eq 2 ]]; then
    echo "Loi: schema '${MATCHED_DIR}' chua co file .sql nao trong migrations/ hoac programmable/." >&2
    exit 1
  fi
  exit $rc
fi

# Fallback: repo don schema (release-manifest.json nam ngay o thu muc goc)
pack_single_dir "." ""
