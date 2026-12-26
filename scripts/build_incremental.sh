#!/usr/bin/env bash
# Copyright (c) 2026 Md. Mehedi Hasan
# SPDX-License-Identifier: GPL-3.0-or-later

set -euo pipefail
shopt -s nullglob

require_env() {
    local var_name="$1"

    if [[ -z "${!var_name:-}" ]]; then
        echo "ERROR: $var_name environment variable is not set." >&2
        exit 1
    fi
}

require_file() {
    local file_path="$1"
    local description="$2"

    if [[ ! -f "$file_path" ]]; then
        echo "ERROR: $description not found: $file_path" >&2
        exit 1
    fi
}

echo "- Incremental OTA enabled"
require_env "PREVIOUS_TARGET_FILES"
require_env "TARGET_FILE"

require_file "$PREVIOUS_TARGET_FILES" "Previous target file"
require_file "$TARGET_FILE" "Target file"

echo "- Using previous target files: $PREVIOUS_TARGET_FILES"

echo "- Patching img2sdat"
perl -0777 -i -pe 's|^        (\(out_dir / f"\{tgt_image\.stem\}\.touched_src_ranges".*\n)        (\(out_dir / f"\{tgt_image\.stem\}\.touched_src_sha1".*)|        if b.touched_src_ranges:\n            $1            $2|m' "$TOOLS_DIR/bin/img2sdat"

echo "- Building incremental OTA"
shopt -s globstar
rm -f "$SRC_DIR"/**/installer/customize.sh "$SRC_DIR"/**/installer/install-end.edify
ROM_FILE="$OUT_DIR/rom.zip"
"$SRC_DIR/scripts/internal/build_incremental_ota_zip.sh" "$PREVIOUS_TARGET_FILES" "$TARGET_FILE" "$ROM_FILE"

echo "- Naming incremental OTA"
BUILD_INFO="$(unzip -p "$ROM_FILE" "build_info.txt")"
TIMESTAMP="$(date -d "@$(grep "^timestamp" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)" "+%Y%m%d")"
INCREMENTAL="$(grep "^incremental" <<< "$BUILD_INFO" | cut -d "=" -f 2 -s)"
ROM_FILENAME="UN1CA_${ROM_VERSION}_${TIMESTAMP}_${TARGET_CODENAME}_INCREMENTAL_${INCREMENTAL}${BUILD_TYPE}-sign.zip"

mv "$ROM_FILE" "$OUT_DIR/$ROM_FILENAME"
echo "- Done: $OUT_DIR/$ROM_FILENAME"