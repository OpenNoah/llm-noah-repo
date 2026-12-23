# Assets

Firmware, disk images, archives and toolchains, none of them in git. As of 2026-12-23.
[assets.tsv](assets.tsv) has size and SHA-256 of the 104 most important files; check them with
`scripts/check-assets.sh`. For the archive on the NAS see [nas.md](nas.md).

Most of it is the vendor's copyrighted material and must not go into a public repository.

## By device

Firmware packages are in `noah-repo/assets/firmware/<model>/`, archives in `noah-repo/assets/rootfs/<model>/`, see
[store.md](store.md).

| Device | Firmware package | Disk image for the real-hardware machine | Root file system for noah-virt | Archives by partition |
|---|---|---|---|---|
| NP1501 | 1.4.0 | `qemu/np1501/nand_base.raw` (NAND), `mmc_base.qcow2` (SD card) | `qemu-virt/np1501/np1501-rootfs.qcow2` | yes |
| NP1380 | 1.7.1 | 1.7.1: `qemu/np1380/nand_upgrade-full-1.7.1_calibrated.qcow2` | `qemu-virt/np1380/np1380-rootfs.qcow2` (1.6.0) | yes (1.6.0) |
| NP2150 | 1.4.55 | only on the NAS | `qemu-virt/np2150/np2150-rootfs.qcow2` | yes |
| NP6800(+) | 1.0.9, 1.0.13 | 1.0.9 and 1.0.13: `qemu-virt/np6800p/upgrade-*.qcow2` | `qemu-virt/np6800p/np6800p-rootfs.qcow2` | yes |
| NP1300 | 1.1.58: `noah-re/np1501/vendor-arch/NP1300-sys-1.1.58/upgrade.bin` | – | – | – |
| NP1500, NP1380 1.7.1 and older models | see [store.md](store.md) | | | |

NP2300+, NP7000(+) and NP8000 are left out: they do not run Linux, see [nas.md](nas.md).

- `NOTES.md` in each `qemu-virt/np*` directory says how the images were made and how to make them again.
- The packages NP6800+ 1.0.9 and NP1501 1.4.0 are needed by the NoahSplit tests. `tests/parity.sh`
  looks for them in `qemu-virt` by default; pass other paths as its argument and in `FW2`.
- NP1380 1.6.0 comes from a device backup, `qemu-user/np1380/backup-1.6.0.tar.bz2`. Its user disk is empty.
- `qemu/np1501/noah-np1501-*.7z` and `mmc-*.7z` are snapshots of the emulated NP1501.

## Extracted root file systems

| Path | Notes |
|---|---|
| `noah-re/np1501/fullrootfs` | in use by the reconstruction's tests, which write to it |
| `noah-qws/run/np1501-root` | run directory of noah-qws, vendor programs partly replaced |
| `qemu-user/np1380/rootfs` | working copy, modified |
| `qemu-user/np1380/rootfs_ref`, `rootfs_upd` | reference copies |
| `qemu-virt/np1380/rootfs`, `np1501/rootfs`, `np2150/rootfs` | owned by root, as on the device |

## Toolchains and sources

| Path | What |
|---|---|
| `noah-re/mipseltools-gcc412-lnx26` | vendor toolchain, GCC 4.1.2, runs on this host |
| `noah-re/build/tc412` | the same rebuilt from source; `ingenic/` has the downloads from Ingenic |
| `noah-re/build/gcc331` | GCC 3.3.1 for MIPS |
| `qemu-user/mipsel-linux-11.2.0-8f6af9284450` | GCC 11.2.0 for MIPS |
| `noah-re/vendor-src/qt-2.3.10` | original Qt 2.3.10 |
| `noah-re/linux-2.6.24.3`, `qemu-user/linux-2.6.24.3` | vendor kernel sources, identical |
| `/opt/mipsel-linux-16.2.0-cd4f2e919`, `/opt/ghidra_12.2_PUBLIC` | GCC 16.2.0 for MIPS, Ghidra |

## Build results and other data

| Path | What |
|---|---|
| `qemu-virt-nx/build/nx/noah-virt.nro` | noah-virt for the Switch |
| `qemu/qemu-switch.nro` | the earlier Switch build |
| `noah-re/np1501/ghidra-work` | Ghidra project |
| `noah-port/assets` | vendor pictures and sounds, and the fonts converted to `.otb` and `.ttf` |
| `noah-qws/run/tts` | speech model (Kokoro) and engine, downloaded by `scripts/fetch-tts.sh` |
| `qemu/OpenNoah.github.io/datasheet` | data sheets of the chips |

## Large and probably disposable

Sizes are what the files use on disk. Ask before deleting: sessions may be using them.

| Path | Size | What |
|---|---|---|
| `noah-re/vm/virt/img` | 26 GB | 17 np1501 images of 1.6 GB, most from tests of 15 and 19 December |
| `noah-re/tmp`, `noah-qws/tmp`, `qemu-virt-nx/tmp` | 9, 3 and 7 GB | scratch files |
| `qemu-virt/run` | 5 GB | overlays and user disks of test VMs |
| `qemu-user/np1501` | 6 GB | copy of `qemu/np1501`; only the overlays were not compared |

## Exact duplicates

Same SHA-256, about 23 GB in total including scratch files. The main ones:

| File | Copies |
|---|---|
| np1501 root file system image (1.6 GB) | `qemu-virt/np1501`, `noah-re/vm/virt/img` |
| np1501 root file system archives (3.2 GB) | `noah-repo/assets/rootfs/np1501`, `noah-re/np1501` |
| np1380 NAND image (1.6 GB) | `qemu/np1380`, `qemu-virt/np1380-sim` |
| np1501 NAND and SD card images and snapshots | `qemu/np1501`, `qemu-user/np1501`; the raw NAND image also in `qemu/np1501/staging` |
| np1501 and np2150 images for the Switch | `qemu-virt/np*`, `qemu-virt-nx/tmp/sd` |
