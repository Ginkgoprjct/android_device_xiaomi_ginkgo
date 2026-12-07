#!/bin/bash

# Override host metadata to make builds more reproducible and avoid leaking info
export BUILD_USERNAME=muhm
export BUILD_HOSTNAME=android-build-ginkgo

apply_ginkgo_patch() {
    local target_dir="$1"
    local patch_file="$2"
    local description="$3"

    if [ ! -d "$target_dir" ]; then
        echo "[Ginkgo] Skipping $description: target not found ($target_dir)."
        return
    fi

    if [ ! -f "$patch_file" ]; then
        echo "[Ginkgo] ❌ Patch file not found: $patch_file"
        return
    fi

    local abs_patch
    abs_patch="$(readlink -f "$patch_file")"

    if git -C "$target_dir" apply --check -R "$abs_patch" >/dev/null 2>&1; then
        echo "[Ginkgo] ℹ️ $description already applied."
    elif git -C "$target_dir" apply --check "$abs_patch" >/dev/null 2>&1; then
        echo "[Ginkgo] Applying $description..."
        if git -C "$target_dir" apply --whitespace=nowarn "$abs_patch"; then
            echo "[Ginkgo] ✅ $description applied."
        else
            echo "[Ginkgo] ❌ Failed to apply $description."
        fi
    else
        echo "[Ginkgo] ⚠️ Could not apply $description (conflict or already integrated)."
    fi
}

_GINKGO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
_TOP_DIR="$(cd "${_GINKGO_DIR}/../../.." && pwd)"

apply_ginkgo_patch "${_TOP_DIR}/frameworks/native" "${_GINKGO_DIR}/patches/disable_hw_overlays.patch" "SurfaceFlinger disable HW overlays"
apply_ginkgo_patch "${_TOP_DIR}/frameworks/base" "${_GINKGO_DIR}/patches/0001-frameworks_base-SystemUI-Add-Dynamic-Island.patch" "Dynamic Island SystemUI"
apply_ginkgo_patch "${_TOP_DIR}/packages/apps/AxionParts" "${_GINKGO_DIR}/patches/0002-packages_apps_AxionParts-Add-Dynamic-Island-settings.patch" "Dynamic Island Settings"
