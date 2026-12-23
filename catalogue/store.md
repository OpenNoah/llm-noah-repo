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
| NP1380 | 1.7.1 full: downloading | 1.6.0, no user disk | `qemu-virt/np1380/np1380-rootfs.img` (1.6.0) |
| NP1500 | 1.4.0 | to be built | to be built |
| NP1501 | 1.4.0 in `qemu-virt/np1501` | 1.4.0 | `qemu-virt/np1501/np1501-rootfs.img` |
| NP2150 | 1.4.55 in `qemu-virt/np2150` | 1.4.55 | `qemu-virt/np2150/np2150-rootfs.img` |
| NP6800+ | 1.0.9 in `qemu-virt/np6800p` | see `NOTES.md` there | `qemu-virt/np6800p/np6800p-rootfs.img` |
| NP6800 | 1.0.13: to be downloaded | – | – |
| NP1300, NP5000 | 2.3.0, 1.3.55: to be downloaded | – | – |
| NP1000, NP1100, NP1200 | 1.4.85, 3.3.73, 1.2.43: to be downloaded | – | – |

`build-rootfs.sh` handles packages with UBIFS volumes. NP1100 has YAFFS2 and NP6800 disk partitions; both need
more work. The script is being tested by building NP1501 1.4.0 and comparing it with the existing archive.
