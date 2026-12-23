# The NAS

The archive of Noah firmware, device backups and community software: about 175 GB. It has its own
`CATALOG.md`, which describes all of it. This page is about what the projects can use. Paths are
relative to the NAS directory with that file.

Based on `CATALOG.md` and the web listing of 2026-12-23. Unless a content check is mentioned, only
names and sizes are known. Open questions are in [../requests/nas-requests.md](../requests/nas-requests.md).

## Useful to the projects

| On the NAS | Useful for |
|---|---|
| `upgrade.bin/binary/NP1500/upgrade_np1500_HY_1.4.0.bin` (also 1.2.4, 1.3.4) | `qemu-virt`, `qemu-virt-nx`: they have an NP1500 model but no NP1500 disk image. `noah-re`: the sister of np1501 1.4.0, for comparison |
| `upgrade.bin/binary/NP1500/upgrade_np1501_SM_1.2.4.bin`, `..._1.3.4.bin` | `noah-re`: older builds of the binaries it reconstructs |
| `upgrade.bin/binary/NP1380/split/UsrDisk.tar.xz` | `noah-qws`, `noah-re`: lab courseware missing in np1501, see below |
| `upgrade.bin/binary/NP1380/upgrade-full-*.bin` (1.5.7, 1.6.0, 1.7.0, 1.7.1) | complete np1380 firmware; `qemu-virt` built its np1380 image from a 1.6.0 device backup, without a user disk |
| `upgrade.bin/binary/NP1300/` (1.1.61, 2.3.0, unpacked), `NP1300化学实验室v2.1升级包.rar`, `NP1300宠物学园单独模块V1.1.68升级包.rar` | `noah-re`: other builds of the chemistry lab and the pet game |
| `upgrade.bin/binary/NP6800/upgrade-1.0.13.bin` | `qemu-virt`: the original package of version 1.0.13; locally there is only a reassembled image with damaged partitions |
| `qemu/noah-np2150-*.7z` | QEMU 11.0 (`noah-11.0.0`): disk image for a machine it has, but for which there is no image locally |
| `TF Card C4/辞典/用户词典/牛津词典.ox` | `noah-qws`, `noah-re`: data of 牛津词典. Already in use there |
| `Archive/src/opie-source-1.2.0.tar.bz2`, `qt-embedded-2.3.10-free.tar.gz`, `qtopia-free-1.5.0.orig.tar.bz2` | `noah-re`: original sources of the versions the vendor started from (its Opie build tree is named `opie-1.2.0`) |
| `Archive/src/kernel/linux-2.6.24.3-jz-20091224.patch.gz` | kernel patch between the three that are here |
| `NP2150/backup_initial/`, `upgrade.bin/binary/upgrade_loader/backup/` | raw NAND partitions of real devices |
| `jzdump/`, `log/`, `NP1380_u-boot.txt`, `ubi.txt` | register dumps, boot logs, boot loader commands: to check the emulated hardware |
| `JZ4740/usbboot1.4b-tools/`, `upgrade.bin/mainline/` | to boot real devices over USB, or with Linux 4.12.8 |
| `ipkg/`, `Archive/1380hack/`, `misc/PokeBox/` | community programs, for testing emulators |

Firmware for models no project covers yet: NP810, NP890, NP950, NP960, NP970, NP980, NP990, NP1000,
NP1100, NP1200, NP5000, NE350.

### NP2300: kept, but out of scope for now

NP2300 (not NP2300+) runs Linux, but on an ARM processor for which there is no data sheet. Its firmware is worth
keeping (1.2.9 in `assets/firmware/np2300/`, from the [vendor's site](vendor-site.md); a backup and programs in
`NP2300/` on the NAS), but it is not unpacked or emulated.

### Models without Linux: ignored

NP2300+, NP7000, NP7000+ and NP8000 run NOAHOS-V2, the vendor's own system, so the Linux, Opie and
noah-virt work does not apply to them. Sources: the OpenNoah wiki (NP7000-Software); the boot loader in the
NP2300+ package. For NP8000 it is inferred from the package, which has the same format and areas.
Which system the NP8xx and NP9xx models and the NE350 run has not been checked.

## Courseware from the np1380

Compared by name and size, the np1380 user disk has 56 files (190 MB) that the np1501 one lacks.
13 of them belong to the labs in `学习/理化实验室/`:

| Lab | Files |
|---|---|
| Optics (VLO), which np1501 does not have | `光学帮助.nwf` and six packages: 人教 v1.4; 上海科学技术, 通用版, 教育科学, 苏科, 北师大 v1.1 |
| Chemistry (VLC) | 高中人教 v1.12, 初中通用 v1.10, 高中山东科技 v1.22, 初中人教 v1.11 |
| Mechanics (VLM) | 高中人教 v1.17 (np1501 has v1.16) |
| School physics (VLP) | 通用版 v2.5 (np1501 has v2.3) |

`noah-qws` notes that VLO came without courseware packages: these are the missing ones. Its np1380 root
file system came from the device backup, whose user disk is empty.

Most of the rest is maths and English lessons, and `初中作文学习v4.1.ssl` for 语文搜学.

## Data the np1501 firmware lacks

- 朗文双解: `longman.bin` is in the Data partition of NP2150 1.4.55, in the format np1501 reads, and in another
  format in NP1100 3.3.73. See [store.md](store.md).
- 动漫词典 (`动漫词典.bin`): not on the NAS, but on the [vendor's site](vendor-site.md). Nothing in the NAS listing has a matching name; it could be inside an archive
  or a disk image.

## Also here

These local files have a copy on the NAS with the same size and the same contents in 8 sampled places.
The full comparison is still to be done (request 6).

- np1501 1.4.0, np2150 1.4.55 and np6800 1.0.9 firmware
- all np1501 and np1380 root file system archives over 1 MB
- the np1380 backup 1.6.0 (deleted here on 2026-12-23)
- the NAND and SD card snapshots of 2026-12-03 (deleted here on 2026-12-23)
- the two xLab archives, the vendor toolchain and the Linux 2.6.24.3 sources

Not found on the NAS under the same size: the np2150 and np6800 root file system archives, all root file
system images, the calibrated np1380 NAND image, and the np6800 qcow2 images.

## Listing and CATALOG.md differ

`ssl/` and `upgrade.bin/2k/NP2300NAND.txt` are in `CATALOG.md` but cannot be reached over the web.
