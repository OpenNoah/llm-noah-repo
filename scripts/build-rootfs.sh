#!/bin/bash
# Unpack an upgrade.bin with UBIFS volumes (NP1300 2.x, NP1380, NP1500, NP1501,
# NP2150) and pack the device's complete file tree again as
#   assets/rootfs/<model>/<model>-<version>-fullrootfs.tar.xz
#   assets/rootfs/<model>/<model>-<version>-udisk.tar.xz   user disk, raw FAT32 image
#   assets/images/<model>/<model>-<version>-rootfs.img     raw ext4 disk, sparse
#   assets/images/<model>/<model>-<version>-udisk.img      user disk, raw FAT32 as in the package
#   assets/images/<model>/<model>-<version>-build.log      output of this script and of the checks
#
# Usage: scripts/build-rootfs.sh MODEL VERSION upgrade.bin [image size, default 4G]
# Needs sudo for owners and device nodes, and to mount the user disk (read-only).
# Uses the NoahSplit tools in repos/NoahSplit (built with make).
set -euo pipefail
[ $# -ge 3 ] || { sed -n '2,14p' "$0"; exit 2; }
root=$(cd "$(dirname "$0")/.." && pwd)
model=$1 name=$1-$2 pkg=$(realpath "$3") size=${4:-4G}
tools=$root/repos/NoahSplit/zig-out/bin
mkdir -p "$root/tmp" "$root/assets/rootfs/$model" "$root/assets/images/$model"
work=$(mktemp -d "$root/tmp/rootfs-$model.XXXXXX")
cleanup() {
    mountpoint -q "$work/fat" && sudo umount "$work/fat"
    sudo rm -rf --one-file-system "$work"
}
trap cleanup EXIT
images=$root/assets/images/$model
exec > >(tee "$images/$name-build.log") 2>&1
tree=$work/tree
mkdir "$work/seg" "$work/fat" "$tree"

echo "== unpack $pkg"
"$tools/mkpkg" --extract "$pkg" "$work/seg/pkg.cfg" >"$work/extract.log" 2>&1 ||
    { tail -20 "$work/extract.log"; exit 1; }
grep -E "^(file|dev|fstype)=" "$work/seg/pkg.cfg" | paste - - -
tag=$(sed -n 's/^tag=//p' "$work/seg/pkg.cfg")
# UBI volume number -> segment file
declare -A vol
while read -r n f; do vol[$n]=$f; done < <(awk -F= '
    $1=="file"{f=$2} $1=="dev"{d=$2} $1=="fstype"&&$2=="ubifs"{sub(".*ubi0_","",d); print d, f}' "$work/seg/pkg.cfg")
echo "tag $tag, volumes: $(for n in "${!vol[@]}"; do echo -n "$n=${vol[$n]} "; done)"
[ -n "${vol[0]:-}" ] || { echo "no UBIFS root volume"; exit 1; }

sudo "$tools/ubifs" extract "$work/seg/${vol[0]}" "$tree" | tail -2
sudo chown 0:0 "$tree"; sudo chmod 755 "$tree"     # made above, not by ubifs
echo "== fstab"; grep '^ubi' "$tree/etc/fstab" || true
for n in "${!vol[@]}"; do
    case $n in [0-4]|6) ;; *) echo "volume $n: not handled"; exit 1 ;; esac
done
i=0
for dir in Settings ProgFS Data UsrFS; do
    i=$((i + 1))
    [ -n "${vol[$i]:-}" ] || continue
    grep -q "^ubi0:$dir[[:space:]]" "$tree/etc/fstab" ||
        { echo "volume $i is not $dir in fstab"; exit 1; }
    echo "== $dir"
    sudo "$tools/ubifs" extract "$work/seg/${vol[$i]}" "$tree/mnt/$dir" | tail -2
done

if [ -n "${vol[6]:-}" ]; then
    echo "== user disk"
    "$tools/ubifs" unref --tag="$tag" "$work/seg/${vol[6]}" "$work/udisk.img"
    # exits with 1 for any finding; the image stays as the vendor made it
    /usr/sbin/fsck.vfat -n "$work/udisk.img" || echo "fsck.vfat: exit code $?"
    sudo mount -t vfat -o loop,ro,nodev,nosuid,noexec,codepage=936,iocharset=utf8,dmask=022,fmask=022 \
        "$work/udisk.img" "$work/fat"
    sudo mkdir -p "$tree/mnt/UsrDisk"
    sudo cp -a "$work/fat/." "$tree/mnt/UsrDisk/"
    sudo umount "$work/fat"
    nice tar -C "$work" -cf - udisk.img | nice xz -T4 >"$work/udisk.tar.xz"
    cp --sparse=always "$work/udisk.img" "$images/$name-udisk.img"
    mv "$work/udisk.tar.xz" "$root/assets/rootfs/$model/$name-udisk.tar.xz"
fi

echo "== archive"
sudo find "$tree" -mindepth 1 -printf '%y\n' | sort | uniq -c | xargs
sudo nice tar -C "$tree" --numeric-owner -cf - . | nice xz -T4 >"$work/full.tar.xz"
mv "$work/full.tar.xz" "$root/assets/rootfs/$model/$name-fullrootfs.tar.xz"

echo "== disk image"
truncate -s "$size" "$work/rootfs.img"
sudo nice /usr/sbin/mkfs.ext4 -q -L noahroot -d "$tree" "$work/rootfs.img"
/usr/sbin/e2fsck -fn "$work/rootfs.img"
mv "$work/rootfs.img" "$images/$name-rootfs.img"
ls -lsh "$root/assets/rootfs/$model/$name"-*.xz "$images/$name"-*.img
