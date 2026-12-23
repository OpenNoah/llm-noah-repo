#!/bin/bash
# Like build-rootfs.sh, for the packages without UBIFS: NP1000 and NP1100
# (YAFFS2) and NP1200 (ext2). Makes the same files in assets/.
#
# Usage: scripts/build-rootfs-nand.sh MODEL VERSION upgrade.bin [older upgrade.bin]
# Segments that the package lacks, such as the user disk, come from the older one.
# Needs sudo for owners and device nodes, and to mount images (read-only).
set -euo pipefail
[ $# -ge 3 ] || { sed -n '2,8p' "$0"; exit 2; }
root=$(cd "$(dirname "$0")/.." && pwd)
model=$1 name=$1-$2
rootfs=$root/assets/rootfs/$model images=$root/assets/images/$model
mkdir -p "$root/tmp" "$rootfs" "$images"
work=$(mktemp -d "$root/tmp/rootfs-$model.XXXXXX")
cleanup() {
    mountpoint -q "$work/mnt" && sudo umount "$work/mnt"
    sudo rm -rf --one-file-system "$work"
}
trap cleanup EXIT
exec > >(tee "$images/$name-build.log") 2>&1
tree=$work/tree
mkdir "$work/mnt" "$tree"

for i in 1 2; do
    pkg=${*:$((i + 2)):1}
    [ -n "$pkg" ] || continue
    echo "== unpack $(basename "$pkg")"
    mkdir "$work/$i"
    python3 -I "$root/scripts/split-nand-package.py" "$pkg" "$work/$i"
done

mount_ro() { sudo mount -o "loop,ro,nodev,nosuid,noexec$2" "$1" "$work/mnt"; }
# are these blocks with logical numbers (see nand-blocks.py), not YAFFS2 pages?
blocks() {
    [ $(($(stat -c %s "$1") % 270336)) -eq 0 ] &&
        [ "$(od -An -tx4 -j2050 -N4 "$1")" = "$(od -An -tx4 -j2054 -N4 "$1")" ]
}
n=3
for dir in / /mnt/Settings /mnt/ProgFS /mnt/Data /mnt/UsrFS; do
    n=$((n + 1))
    seg=
    for i in 1 2; do
        [ -n "$seg" ] || [ ! -f "$work/$i/segment0$n.bin" ] || seg=$work/$i/segment0$n.bin
    done
    [ -n "$seg" ] || { echo "== $dir: not in the packages"; continue; }
    echo "== $dir from ${seg#"$work"/}"
    sudo mkdir -p "$tree$dir"
    if blocks "$seg"; then
        python3 -I "$root/scripts/nand-blocks.py" "$seg" "$work/vol.img"
        /usr/sbin/e2fsck -fn "$work/vol.img" 2>/dev/null | tail -1
        mount_ro "$work/vol.img" ""
        sudo cp -a "$work/mnt/." "$tree$dir/"
        sudo umount "$work/mnt"
        sudo rmdir "$tree$dir/lost+found" 2>/dev/null || true
    else
        sudo python3 -I "$root/scripts/yaffs-extract.py" "$seg" "$tree$dir"
    fi
done
sudo chown 0:0 "$tree"; sudo chmod 755 "$tree"
echo "== fstab"; grep -v '^#' "$tree/etc/fstab"

seg=
for i in 1 2; do
    [ -n "$seg" ] || [ ! -f "$work/$i/segment09.bin" ] || seg=$work/$i/segment09.bin
done
if [ -n "$seg" ]; then
    echo "== user disk from ${seg#"$work"/}"
    if [ "$model" != np1000 ]; then
        python3 -I "$root/scripts/nand-blocks.py" "$seg" "$work/udisk.img"
    else
        cp "$seg" "$work/udisk.img"         # NP1000: a plain FAT image
    fi
    /usr/sbin/fsck.vfat -n "$work/udisk.img" || echo "fsck.vfat: exit code $?"
    mount_ro "$work/udisk.img" ",codepage=936,iocharset=utf8,dmask=022,fmask=022"
    sudo mkdir -p "$tree/mnt/UsrDisk"
    sudo cp -a "$work/mnt/." "$tree/mnt/UsrDisk/"
    sudo umount "$work/mnt"
    cp --sparse=always "$work/udisk.img" "$images/$name-udisk.img"
    nice tar -C "$work" -cf - udisk.img | nice xz -T4 >"$work/udisk.tar.xz"
    mv "$work/udisk.tar.xz" "$rootfs/$name-udisk.tar.xz"
fi

echo "== archive"
sudo find "$tree" -mindepth 1 -printf '%y\n' | sort | uniq -c | xargs
sudo nice tar -C "$tree" --numeric-owner -cf - . | nice xz -T4 >"$work/full.tar.xz"
mv "$work/full.tar.xz" "$rootfs/$name-fullrootfs.tar.xz"

echo "== disk image"
truncate -s 4G "$work/rootfs.img"
sudo nice /usr/sbin/mkfs.ext4 -q -L noahroot -d "$tree" "$work/rootfs.img"
/usr/sbin/e2fsck -fn "$work/rootfs.img"
mv "$work/rootfs.img" "$images/$name-rootfs.img"
ls -lsh "$rootfs/$name"-*.xz "$images/$name"-*.img
