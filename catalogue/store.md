# The local store

`assets/` holds vendor files kept in this workspace. It is not in git and must not be published.

| Directory | Contents |
|---|---|
| `assets/firmware/<model>/` | `upgrade.bin` packages from the NAS: `scripts/fetch-firmware.sh`, list in [nas-firmware.tsv](nas-firmware.tsv) |
| `assets/rootfs/<model>/` | root file system archives. Unpack with sudo, for owners and device nodes |
| `assets/images/<model>/` | raw disk images: ext4, label `noahroot`, for the `noah-virt` machine |

`<model>-fullrootfs.tar.xz` is the complete tree with the other partitions at their mount points; the other
archives are one partition each. Files named with a version come from `scripts/build-rootfs.sh`, those without
are copies from `qemu-virt/np*/archives` (np6800p: also `qemu-virt/np6800p/np6800p-rootfs.tar.xz`).

## State on 2026-12-23

| Model | Firmware | Archives | Raw image |
|---|---|---|---|
| NP1380 | 1.7.1 full | 1.6.0, no user disk | `qemu-virt/np1380/np1380-rootfs.img` (1.6.0) |
| NP1500 | 1.4.0 | to be built | to be built |
| NP1501 | 1.4.0 in `qemu-virt/np1501` | 1.4.0 | `qemu-virt/np1501/np1501-rootfs.img` |
| NP2150 | 1.4.55 in `qemu-virt/np2150` | 1.4.55 | `qemu-virt/np2150/np2150-rootfs.img` |
| NP6800+ | 1.0.9 in `qemu-virt/np6800p` | see `NOTES.md` there | `qemu-virt/np6800p/np6800p-rootfs.img` |
| NP6800 | 1.0.13: downloading | – | – |
| NP1300, NP5000 | 2.3.0, 1.3.55 | – | – |
| NP1000, NP1100, NP1200 | 1.4.85, 3.3.73 (3.3.74 queued), 1.2.43 | – | – |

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
| NP1200 | 1.2.43, the only one | Settings, UsrFS, user disk | nowhere |
| NP5000 | 1.3.55, the only one | user disk | nowhere |

NP6800 is not in the table: its segments are disk partitions and were not checked.

`build-rootfs.sh` handles packages with UBIFS volumes. NP1100 has YAFFS2 and NP6800 disk partitions; both need
more work. The script is being tested by building NP1501 1.4.0 and comparing it with the existing archive.
