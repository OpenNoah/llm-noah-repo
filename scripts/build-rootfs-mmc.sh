#!/bin/bash
# Like build-rootfs.sh, for packages that hold the partitions of an SD/MMC disk
# as NIMG segments (NP6800, NP6800+). Makes the same files.
#
# Usage: scripts/build-rootfs-mmc.sh MODEL VERSION upgrade.bin [image size, default 4G]
# Needs sudo for owners and device nodes, and to mount the partitions (read-only).
# Uses the NoahSplit tools in repos/NoahSplit (built with make).
set -euo pipefail
[ $# -ge 3 ] || { sed -n '2,8p' "$0"; exit 2; }
root=$(cd "$(dirname "$0")/.." && pwd)
model=$1 name=$1-$2 pkg=$(realpath "$3") size=${4:-4G}
tools=$root/repos/NoahSplit/zig-out/bin
images=$root/assets/images/$model archives=$root/assets/rootfs/$model
mkdir -p "$root/tmp" "$archives" "$images"
work=$(mktemp -d "$root/tmp/rootfs-$model.XXXXXX")
cleanup() {
    mountpoint -q "$work/part" && sudo umount "$work/part"
    sudo rm -rf --one-file-system "$work"
}
trap cleanup EXIT
exec > >(tee "$images/$name-build.log") 2>&1
tree=$work/tree
mkdir "$work/seg" "$work/part" "$tree"

echo "== unpack $pkg"
"$tools/mkpkg" --extract "$pkg" "$work/seg/pkg.cfg"
# partition number -> segment file
declare -A part
while read -r n f; do part[$n]=$f; done < <(awk -F= '
    $1 == "file" { f = $2 }
    $1 == "dev"  { d = $2 }
    $1 == "fstype" && $2 == "nimg" { sub(".*mmcblk0p", "", d); print d, f }' "$work/seg/pkg.cfg")
echo "partitions: $(for n in "${!part[@]}"; do echo -n "$n=${part[$n]} "; done)"
for n in "${!part[@]}"; do
    case $n in 2|3|5|6|7) ;; *) echo "partition $n: not handled"; exit 1 ;; esac
done

# rcS and fstab: p2 root, p3 internal3, p5 internal1, p6 internal2, p7 user disk
for p in 2: 3:mnt/Settings 5:mnt/ProgFS 6:mnt/Data 7:mnt/UsrDisk; do
    n=${p%%:*} dir=$tree/${p#*:}
    [ -n "${part[$n]:-}" ] || { echo "no partition $n"; exit 1; }
    echo "== partition $n: /${p#*:}"
    "$tools/nimg" decode "$work/seg/${part[$n]}" "$work/part.img"
    rm "$work/seg/${part[$n]}"
    if [ "$n" = 7 ]; then
        /usr/sbin/fsck.vfat -n "$work/part.img" || echo "fsck.vfat: exit code $?"
        opt=codepage=936,iocharset=utf8,dmask=022,fmask=022 type=vfat
    else
        /usr/sbin/e2fsck -fn "$work/part.img" || echo "e2fsck: exit code $?"
        opt=noload type=ext3
    fi
    sudo mount -t $type -o "loop,ro,nodev,nosuid,noexec,$opt" "$work/part.img" "$work/part"
    sudo mkdir -p "$dir"
    sudo cp -a "$work/part/." "$dir/"
    sudo umount "$work/part"
    [ "$n" = 7 ] || rm "$work/part.img"
done
echo "version: $(sudo cat "$tree/mnt/ProgFS/.version")"

echo "== user disk"
cp --sparse=always "$work/part.img" "$work/udisk.img"; rm "$work/part.img"
nice tar -C "$work" -Scf - udisk.img | nice xz -T4 >"$work/udisk.tar.xz"
cp --sparse=always "$work/udisk.img" "$images/$name-udisk.img"
mv "$work/udisk.tar.xz" "$archives/$name-udisk.tar.xz"

echo "== archive"
sudo find "$tree" -mindepth 1 -printf '%y\n' | sort | uniq -c | xargs
sudo nice tar -C "$tree" --numeric-owner -cf - . | nice xz -T4 >"$work/full.tar.xz"
mv "$work/full.tar.xz" "$archives/$name-fullrootfs.tar.xz"

echo "== disk image"
truncate -s "$size" "$work/rootfs.img"
sudo nice /usr/sbin/mkfs.ext4 -q -L noahroot -d "$tree" "$work/rootfs.img"
/usr/sbin/e2fsck -fn "$work/rootfs.img"
mv "$work/rootfs.img" "$images/$name-rootfs.img"
ls -lsh "$archives/$name"-*.xz "$images/$name"-*.img
