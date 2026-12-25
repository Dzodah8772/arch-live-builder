#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    exec sudo "$0" "$@"
fi

PROFILE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
WORK_DIR="$PROFILE_DIR/work"
OUT_DIR="$PROFILE_DIR/out"

cd "$PROFILE_DIR"

# archiso is installed by the Dockerfile; native builds install it per README.

# Refuse to recursively delete data hidden behind nested mounts. The root
# Docker bind mount at out/ is expected, but mounts below it are not.
assert_no_mounts_in_tree() {
    local dir="$1"
    local allow_root_mount="$2"
    local canonical_dir mount_target

    canonical_dir="$(realpath -m -- "$dir")"
    while IFS= read -r mount_target; do
        mount_target="$(realpath -m -- "$mount_target")"
        if [[ "$mount_target" == "$canonical_dir" && "$allow_root_mount" == "yes" ]]; then
            continue
        fi
        if [[ "$mount_target" == "$canonical_dir" || "$mount_target" == "$canonical_dir/"* ]]; then
            echo "Ошибка: обнаружена точка монтирования внутри $dir: $mount_target" >&2
            echo "Сначала безопасно размонтируйте её; очистка отменена." >&2
            return 1
        fi
    done < <(findmnt -rn --raw -o TARGET)
}

# work is disposable build state. Guard against symlinks before removing it.
if [[ -L "$WORK_DIR" ]]; then
    echo "Ошибка: work не должен быть символической ссылкой." >&2
    exit 1
fi
assert_no_mounts_in_tree "$WORK_DIR" no
rm -rf -- "$WORK_DIR"
mkdir -p -- "$WORK_DIR"

# out may be a Docker bind mount. Keep the directory itself and clear only
# its contents so the mounted path remains available to the container.
if [[ -L "$OUT_DIR" ]]; then
    echo "Ошибка: out не должен быть символической ссылкой." >&2
    exit 1
fi
mkdir -p -- "$OUT_DIR"
assert_no_mounts_in_tree "$OUT_DIR" yes
find "$OUT_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +

mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$PROFILE_DIR"

# Validate the actual SquashFS embedded in the ISO. mkarchiso removes its
# temporary airootfs staging directory after producing the image, so checking
# WORK_DIR/x86_64/airootfs would inspect a path that does not exist.
SQUASHFS="$WORK_DIR/iso/arch/x86_64/airootfs.sfs"
if [[ ! -s "$SQUASHFS" ]]; then
    echo "Ошибка: не найден итоговый Live SquashFS: $SQUASHFS" >&2
    exit 1
fi
if ! command -v unsquashfs >/dev/null 2>&1; then
    echo "Ошибка: unsquashfs недоступен; проверка Live rootfs невозможна." >&2
    exit 1
fi

# The pacman hook invokes this helper through /usr/bin/bash, so its execute
# bit is not required; it must be present and readable in the final image.
if ! unsquashfs -cat "$SQUASHFS" usr/local/bin/cyber-create-live-user >/dev/null; then
    echo "Ошибка: live-user helper отсутствует или не читается в итоговом SquashFS." >&2
    exit 1
fi
if ! unsquashfs -cat "$SQUASHFS" etc/passwd | grep -q '^cyber:'; then
    echo "Ошибка: пользователь cyber не создан в итоговом Live SquashFS." >&2
    exit 1
fi

shopt -s nullglob
iso_files=( "$OUT_DIR"/*.iso )
if (( ${#iso_files[@]} == 0 )); then
    echo "Ошибка: mkarchiso завершился без создания ISO." >&2
    exit 1
fi

# Generate and immediately verify checksums using filenames relative to out.
(
    cd "$OUT_DIR"
    sha256sum -- *.iso > SHA256SUMS
    sha256sum -c SHA256SUMS
)

echo "ISO готов:"
ls -lh -- "${iso_files[@]}" "$OUT_DIR/SHA256SUMS"
