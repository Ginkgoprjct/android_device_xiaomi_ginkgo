#!/bin/bash
# Auto-apply Dynamic Island patches on lunch
# Signed-off-by: Nighty <66766390+khalifam0@users.noreply.github.com>

apply_ginkgo_patch() {
    local target_dir="$1"
    local patch_file="$2"
    local description="$3"

    if [ -d "$target_dir" ] && [ -f "$patch_file" ]; then
        local abs_patch
        abs_patch="$(readlink -f "$patch_file")"
        if git -C "$target_dir" apply --check -R "$abs_patch" >/dev/null 2>&1; then
            echo "[Ginkgo] $description already applied on $target_dir."
        elif git -C "$target_dir" apply --check "$abs_patch" >/dev/null 2>&1; then
            echo "[Ginkgo] Applying $description to $target_dir..."
            git -C "$target_dir" apply --whitespace=nowarn "$abs_patch"
        else
            echo "[Ginkgo] WARNING: Could not apply $description on $target_dir (may already be integrated)."
        fi
    fi
}

_GINKGO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_TOP_DIR="${ANDROID_BUILD_TOP:-.}"

apply_ginkgo_patch "${_TOP_DIR}/frameworks/base" "${_GINKGO_DIR}/patches/0001-frameworks_base-SystemUI-Add-Dynamic-Island.patch" "Dynamic Island SystemUI"
apply_ginkgo_patch "${_TOP_DIR}/packages/apps/AxionParts" "${_GINKGO_DIR}/patches/0002-packages_apps_AxionParts-Add-Dynamic-Island-settings.patch" "Dynamic Island Settings"
