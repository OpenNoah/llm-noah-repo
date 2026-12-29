# The local store

`assets/` holds vendor files kept in this workspace. It is not in git and must not be published.

| Directory | Contents |
|---|---|
| `assets/firmware/<model>/` | `upgrade.bin` packages from the NAS: `scripts/fetch-firmware.sh`, list in [nas-firmware.tsv](nas-firmware.tsv); np1501, np2150 and np6800p came from `qemu-virt` |
| `assets/rootfs/<model>/` | root file system archives. Unpack with sudo, for owners and device nodes |
| `assets/data/<model>-<version>/` | single files from a firmware that a project needs, see below |
| `assets/images/<model>/` | raw disk images: ext4, label `noahroot`, for the `noah-virt` machine |
| `assets/toolchain/ingenic/` | 22 files of the backup of Ingenic's FTP server: toolchain sources and binaries, Linux 2.6.24.3 with patches, Qt/Embedded 2.3.5, Qtopia 1.6.1. `noah-re` builds `tc412` from them |
| `assets/sources/konqueror/` | the public KDE sources that `noah-apps/konqueror` in `opie` is laid over (its README has the origins): kdenox r643500, kdelibs 3.5.1, kjs 3.5.8. kdenox is also a git clone, `repos/kdenox`, tag `r643500`. Unpack them and pass the directories as `KDENOX`, `KDELIBS` and `KJS`. The kjs archive was packed here from `noah-re`'s export, so its checksum is ours. `scripts/setup-konqueror.sh` of `noah-qws` takes this directory (`KONQ_SOURCES`) and checks all three sums, or the clone (`KDENOX_GIT`): do not rename or repack the archives |
| `assets/sources/busybox/` | the public BusyBox 1.10.3 that `noah-apps/busybox` in `opie` is laid over: pass the archive as `BUSYBOX` |
| `assets/sources/fuser-mmc/`, `ubi-utils/`, `mplayer/` | the same for these three in `noah-apps/`: PSmisc 22.6 (`PSMISC`), mtd-utils 1.2.0 (`MTDUTILS`), MPlayer 1.0rc2 (`MPLAYER`) |
| `assets/community/PokeBox/Konqueror.7z` | from `misc/PokeBox/` on the NAS. Not source: two ipkg packages by a user (packed 2012) that bring the np1501 browser to another Noah model, which one is not stated. `noah-re` compared them with the np1501 firmware on 2026-12-29: 236 of 242 files identical, among them `konqueror` and `libkonqe`, and nothing new for the reconstruction. Vendor binaries, and the packager's name and address are in the control files: do not publish |

The other projects get outside files from here and do not link to the NAS (decided on 2026-12-24): its address should
stay out of what is published, though a link that slipped through is no emergency.

`<model>-fullrootfs.tar.xz` is the complete tree with the other partitions at their mount points; the other
archives are one partition each. Files named with a version come from `scripts/build-rootfs.sh`, those without
came from `qemu-virt`, which has deleted its own since. **For most these are the only local copies** (`noah-re` also has the np1501 ones), and projects use them under
these names: do not delete or rename them without asking. `qemu-virt/np1380/archives` and `np1501/archives` have
symlinks to the `fullrootfs` archives here, the defaults of `mkroot.sh` and `add-vlo.sh` in `noah-qws`.

## Data of 朗文双解 (`longman.bin`)

NP1501 1.4.0 and NP1380 1.7.1 have the program `longman`, but not its data. Compared with the format in `lmec.c`:

| File | Entries | Fits |
|---|---|---|
| `assets/data/np2150-1.4.55/longman.bin` | 25506 | **yes, use this one**: index, sort table and all entry lengths. `longman_mp3_index.bin` beside it is identical to the one of np1501 |
| `assets/data/np1100-3.3.73/longman.bin` | 63854 | no: the header fits, the entries and the sort table do not. Another edition, for older programs |

NP1500 1.4.0 lacks it too. Neither file has been tried with the program yet. 
The NP2150 file is also in the older packages NP1380 1.5.7 and NP1500 1.2.4 (same SHA-256), so it is the data these
programs were made for. NP1501 1.3.4 no longer has it.

## Lab courseware

`assets/data/np1380-1.7.1/理化实验室/` is the lab directory of the NP1380 user disk, with the packages np1501 lacks
(optics above all, see [nas.md](nas.md)).

## State on 2026-12-23

Images without a path are in `assets/images/<model>/`. Each finished build passed `e2fsck` and has its
`-build.log` there. NP1380 1.7.1 has been
booted to the desktop by `qemu-virt`, and so has NP6800+ 1.0.9 (from the archives); the other new images have not been booted yet.

| Model | Firmware | Archives | Raw image |
|---|---|---|---|
| NP1380 | 1.7.1 full | 1.7.1; 1.6.0 without user disk | `np1380-1.7.1-rootfs.img`, `-udisk.img`; 1.6.0 in `qemu-virt/np1380` |
| NP1500 | 1.4.0 | 1.4.0 | `np1500-1.4.0-rootfs.img`, `-udisk.img` |
| NP1501 | 1.4.0 | 1.4.0, twice (see below) | `np1501-1.4.0-rootfs.img`; `qemu-virt/np1501/np1501-rootfs.img` |
| NP2150 | 1.4.55 | 1.4.55 | `qemu-virt/np2150/np2150-rootfs.img` |
| NP6800+ | 1.0.9 | 1.0.9 | `np6800p-1.0.9-rootfs.img`, `-udisk.img`; `qemu-virt/np6800p/np6800p-1.0.9-*` |
| NP6800 | 1.0.13 | 1.0.13 | `np6800-1.0.13-rootfs.img`, `-udisk.img` |
| NP1300 | 2.3.0 | 2.3.0 | `np1300-2.3.0-rootfs.img`, `-udisk.img` |
| NP5000 | 1.3.55 | 1.3.55, no user disk | `np5000-1.3.55-rootfs.img` |
| NP1100 | 3.3.74, 3.3.73 | 3.3.74, rest from 3.3.73 | `np1100-3.3.74-rootfs.img`, `-udisk.img` |
| NP1000 | 1.4.85, 1.3.50 | 1.4.85, Settings (empty) from 1.3.50 | `np1000-1.4.85-rootfs.img`, `-udisk.img` |
| NP1200 | 1.2.43, 1.2.42 | 1.2.43, rest from 1.2.42 | `np1200-1.2.43-rootfs.img`, `-udisk.img` |

## Packages with and without user disk

The vendor published full packages and smaller ones without the user disk (`UsrDisk`). Use the newest package;
what it lacks comes from the newest earlier package that has it. From the segment tables of all packages on the NAS:

| Model | Newest package | Lacks | Taken from |
|---|---|---|---|
| NP1380 | 1.7.1, as `upgrade-1.7.1.bin` and `upgrade-full-1.7.1.bin` | nothing in the full one | – |
| NP1500, NP1501, NP2150 | 1.4.0, 1.4.0, 1.4.55 | nothing | – |
| NP1300 | 2.3.0 | nothing, but its user disk is small (48 MB; 1.1.61 has 527 MB) | – |
| NP1100 | 3.3.74, only the root file system and ProgFS | Settings, Data, UsrFS, user disk | 3.3.73 |
| NP1000 | 1.4.85 | Settings | 1.3.50 |
| NP1200 | 1.2.43 | Settings, UsrFS, user disk | 1.2.42, from the [vendor's site](vendor-site.md) (not on the NAS) |
| NP5000 | 1.3.55, the only one | user disk | nowhere |

NP6800 1.0.13 and NP6800+ 1.0.9 lack nothing; their segments are the partitions of an SD/MMC disk.

`build-rootfs.sh` handles packages with UBIFS volumes. As a test it built NP1501 1.4.0 again: names, sizes, owners,
modes and times of all 27970 entries are the same as in the older archive, except the times of the 5 device nodes.
`build-rootfs-nand.sh` does the same for NP1000, NP1100 (YAFFS2, `yaffs-extract.py`) and NP1200 (ext2). The user disk
of NP1100 and the NP1200 volumes are blocks in mixed order, `nand-blocks.py` sorts them. One page of the NP1200 Data
volume has a flipped bit in its block number, so that package was read from a real device's NAND; all its file
systems pass `e2fsck`.

`build-rootfs-mmc.sh` does the same for NP6800 and NP6800+. Its 1.0.13 archive has the same files as the older one made
from a disk image, and 1.0.9 was compared with the partitions of its package.

## NP6800 and NP6800+

Two devices with separate version numbers; **the NP6800+ is the one wanted** (decided on 2026-12-23), it replaced the
NP6800 and adds a touch screen. The app `productinfo` in each package names the device.

| | NP6800 | NP6800+ |
|---|---|---|
| Newest Linux package | 1.0.13 of 2011-11-29 | 1.0.9 of 2012-01-05 |
| Pointer in `/etc/runOpie` | USB mouse, `/dev/ttyS2` | touch panel `/dev/jz_ts`, USB mouse |
| `/var` | symlink to `Settings/var` | a text file `link Settings/var`, a vendor mistake kept in the archive |

`qemu-virt` runs NP6800+ 1.0.9 with touch, sound and user disk, and `/var` as it is. The 海淀视频 lessons (`.avy`)
play in its app: QEMU emulates the motion compensation unit of the JZ4750 and the TCSM. This needs the QEMU, kernel
and initramfs of 2026-12-23 or later together. RealVideo does not play.

Tag `np6800`, boot loader, updater and kernel modules are the same; the kernel in segment 2, Qt, most apps and some data
differ. Until 2026-12-23 the archives of 1.0.13 were kept here as NP6800+ 1.0.9 by mistake. The packages of the NP6800(+) 提升版 on the vendor's site (products 133 and 136) are
`.idx`/`.mo1` files like those of the NOAHOS-V2 models, so probably not Linux; their contents were not looked at.

NoahSplit used to reject two good packages with "Checksum mismatch". Fixed on 2026-12-23 in
`repos/NoahSplit`; `split-package.py` takes both as well:

- NP1200 1.2.42: NP1200's checksums of `yaffs` segments do not cover the OOB areas, those of NP1000 and NP1100 do.
  No header field tells them apart, and NP1200 even has the tag `np1100`. The rule is compiled into the updater
  that each package brings along (segment 3, `/usr/local/bin/upgrade`).
- NP5000 1.3.55: its UBIFS blocks are 504 KiB, not the default 252 KiB. `mkpkg` now reads the size from the
  UBIFS superblock (the user disk takes that of the volumes before it), so new models need no entry in its table.

Extract and create give identical packages for all 14 in the store, NP1000 to NP6800+.