#!/bin/bash
# Dynamic Island Patches for Xiaomi Ginkgo (AxionOS)
# Signed-off-by: Nighty <66766390+khalifam0@users.noreply.github.com>

PATCHES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="${ANDROID_BUILD_TOP:-$(cd "${PATCHES_DIR}/../../../.." && pwd)}"

C_GREEN="\033[1;32m"
C_RED="\033[1;31m"
C_YELLOW="\033[1;33m"
C_RESET="\033[0m"

apply_git_patch() {
    local target_dir="$1"
    local patch_file="$2"
    local desc="$3"

    if [ ! -d "$target_dir" ]; then
        echo -e "${C_RED}[Dynamic Island] ✖ Directory not found: ${target_dir}${C_RESET}"
        return 1
    fi

    if [ ! -f "$patch_file" ]; then
        echo -e "${C_RED}[Dynamic Island] ✖ Patch file not found: ${patch_file}${C_RESET}"
        return 1
    fi

    local abs_patch
    abs_patch="$(readlink -f "$patch_file")"

    if git -C "$target_dir" apply --check -R "$abs_patch" >/dev/null 2>&1; then
        echo -e "${C_GREEN}[Dynamic Island] ✔ Already applied: ${desc} on ${target_dir}${C_RESET}"
    elif git -C "$target_dir" apply --check "$abs_patch" >/dev/null 2>&1; then
        if git -C "$target_dir" apply --whitespace=nowarn "$abs_patch"; then
            echo -e "${C_GREEN}[Dynamic Island] ✔ Successfully applied: ${desc} on ${target_dir}${C_RESET}"
        else
            echo -e "${C_RED}[Dynamic Island] ✖ Failed to apply: ${desc} on ${target_dir}!${C_RESET}"
        fi
    else
        echo -e "${C_YELLOW}[Dynamic Island] ℹ ${desc} is already integrated on ${target_dir}${C_RESET}"
    fi
}

echo -e "${C_GREEN}=== Applying Ginkgo Dynamic Island Patches (by Nighty) ===${C_RESET}"
apply_git_patch "${ROOT_DIR}/frameworks/base" "${PATCHES_DIR}/0001-frameworks_base-SystemUI-Add-Dynamic-Island.patch" "Dynamic Island SystemUI"
apply_git_patch "${ROOT_DIR}/packages/apps/AxionParts" "${PATCHES_DIR}/0002-packages_apps_AxionParts-Add-Dynamic-Island-settings.patch" "Dynamic Island Settings"
echo -e "${C_GREEN}=== Patches check complete ===${C_RESET}"
