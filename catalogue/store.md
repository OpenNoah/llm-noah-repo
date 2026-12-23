# The local store

`assets/` holds vendor files kept in this workspace. It is not in git and must not be published.

| Directory | Contents |
|---|---|
| `assets/firmware/<model>/` | `upgrade.bin` packages from the NAS: `scripts/fetch-firmware.sh`, list in [nas-firmware.tsv](nas-firmware.tsv) |
| `assets/rootfs/<model>/` | root file system archives. Unpack with sudo, for owners and device nodes |
| `assets/data/<model>-<version>/` | single files from a firmware that a project needs. `np1100-3.3.73/longman.bin` (with `longman_index.bin`, `longman_hy.bin`): the data of 朗文双解 (`longman`), which np1501 lacks. Its title is 《朗文双解活用词典》 and the header and index fit the format in `lmec.c` (63854 entries), but the entries do not start with a length as described there, and the sort table has only 26284 numbers. So it may be an older version of the format. Not tried with the app |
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
| NP6800 | 1.0.13 | – | – |
| NP1300, NP5000 | 2.3.0, 1.3.55 | to be built | to be built |
| NP1000, NP1100, NP1200 | 1.4.85, 3.3.73 and 3.3.74, 1.2.43 | – | – |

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

`build-rootfs.sh` handles packages with UBIFS volumes. NP1501 1.4.0 (to compare it with the existing archive) and
NP1380 1.7.1 (asked for by `qemu-virt`) are being built; NP1500, NP1300 and NP5000 are queued.
`yaffs-extract.py` unpacks the YAFFS2 segments of NP1100 (tested on 3.3.73). Still to do: the NP1100 user disk and
the NP1200 segments, which are not YAFFS2 pages but blocks with a logical number in the OOB area, and NP6800.
