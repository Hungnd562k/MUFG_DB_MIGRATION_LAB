#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

if [[ ! -f release-manifest.json ]]; then
  echo "Loi: khong tim thay release-manifest.json" >&2
  exit 1
fi

APP_VERSION="$(python3 -c 'import json; d=json.load(open("release-manifest.json", encoding="utf-8")); print(d.get("appVersion") or d.get("app_version") or "unknown")')"
SAFE_VER="$(printf '%s' "$APP_VERSION" | tr -c 'A-Za-z0-9._-' '_')"
mkdir -p dist

OUT_ZIP="dist/mufg-db-release-${SAFE_VER}.zip"
rm -f "$OUT_ZIP"

python3 - "$OUT_ZIP" <<'PY'
import os, sys, zipfile

out_zip = sys.argv[1]
count = 0
with zipfile.ZipFile(out_zip, "w", zipfile.ZIP_DEFLATED) as zf:
    zf.write("release-manifest.json", "release-manifest.json")
    for folder in ("migrations", "programmable"):
        if not os.path.isdir(folder):
            continue
        for dirpath, _, filenames in sorted(os.walk(folder)):
            for fn in sorted(filenames):
                if fn.lower().endswith(".sql"):
                    full = os.path.join(dirpath, fn)
                    rel = os.path.relpath(full, ".").replace(os.sep, "/")
                    zf.write(full, rel)
                    count += 1

size_mb = os.path.getsize(out_zip) / (1024 * 1024)
print(f"Da dong goi {out_zip} ({count} file .sql, {size_mb:.2f} MB)")
PY
