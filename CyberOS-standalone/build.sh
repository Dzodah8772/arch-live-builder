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

# Verify the staged Live root filesystem, not just the source profile.
LIVE_ROOT="$WORK_DIR/x86_64/airootfs"
if [[ ! -d "$LIVE_ROOT" ]]; then
    echo "Ошибка: mkarchiso не оставил ожидаемый Live root filesystem: $LIVE_ROOT" >&2
    exit 1
fi
if [[ ! -x "$LIVE_ROOT/usr/local/bin/cyber-create-live-user" ]]; then
    echo "Ошибка: live-user helper is not executable in the staged ISO rootfs." >&2
    exit 1
fi
if ! grep -q '^cyber:' "$LIVE_ROOT/etc/passwd"; then
    echo "Ошибка: live user cyber was not created in the staged ISO rootfs." >&2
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
