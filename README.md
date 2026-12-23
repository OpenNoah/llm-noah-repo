# noah-repo

Catalogue of the local repositories and assets of the Noah projects: emulating, reverse
engineering and porting the software of the Noah (诺亚舟) learning devices (NP1380, NP1500/NP1501,
NP2150, NP6800, ...; Ingenic JZ47xx, Linux 2.6.24.3, Qt/Embedded 2.3.10 with Opie).

This repository describes the other workspaces. Clones of their code (`repos/`) and vendor files
(`assets/`) are kept beside it, but are not in git. All paths are relative to the home directory.

- [catalogue/repos.md](catalogue/repos.md): every git checkout, what it is for, where it is published
- [catalogue/unified.md](catalogue/unified.md): one clone of each repository in `repos/`, and how the projects' branches fit together
- [catalogue/store.md](catalogue/store.md): firmware, root file system archives and disk images kept in `assets/`
- [catalogue/assets.md](catalogue/assets.md): firmware, disk images, archives, toolchains
- [catalogue/nas.md](catalogue/nas.md): what the archive on the NAS has for the projects
- [catalogue/vendor-site.md](catalogue/vendor-site.md): what the vendor still offers for download
- [catalogue/todo.md](catalogue/todo.md): what is not backed up, duplicated or in need of a decision
- [requests/nas-requests.md](requests/nas-requests.md): investigations for a host with fast access to the NAS

## Workspaces

| Workspace | Purpose | Own git repository | Start reading at |
|---|---|---|---|
| `qemu-nx` (was `qemu`) | **Deprecated, replaced by `qemu-virt-nx`.** Emulated the real hardware: QEMU 11.0 with `noah_np*` machines, booting vendor NAND/SD images; first Switch build. Repositories and disk images were deleted on 2026-12-23 (the repositories are in `repos/`); notes and scripts are left, with their old paths | no | `qemu-nx/README.md` |
| `qemu-user` | Runs single vendor programs with `qemu-mipsel` on the host, no device emulated. Also an early Qt 6 rewrite of VLE | no | `qemu-user/doc/` |
| `qemu-virt` | The vendor desktop on a `noah-virt` machine: QEMU 11.1.4 and Linux 7.3. Also root file system images | no, only its parts | `qemu-virt/PLAN.md` |
| `qemu-virt-nx` | `noah-virt` as a Nintendo Switch application | yes | `qemu-virt-nx/README.md` |
| `noah-re` | Reconstructs the np1501 vendor sources (Qt, Opie, Noah libraries and apps) until they compile to matching binaries | no, only its parts | `noah-re/np1501/notes/README.md` |
| `noah-qws` | Runs the reconstructed apps natively on Linux and Windows, on a native Qt/Embedded 2 | yes | `noah-qws/README.md` |
| `noah-port` | **Deprecated in favour of `noah-qws`.** Ports of apps to Qt 6: SciCal, rmanager, VLE (unfinished) | yes | `noah-port/README.md` |

## How they depend on each other

| Workspace | Takes | From |
|---|---|---|
| `qemu-virt` | np1380 backup | `qemu-user/np1380` |
| `qemu-virt-nx` | QEMU (cloned, own branch), kernel, initramfs, disk images | `qemu-virt` |
| `noah-re` | np1501 root file system, QEMU and kernel for its test VM | `qemu-virt` |
| `noah-re` | `qemu-mipsel`, run in place | `qemu-user/qemu/build-mipsel` |
| `noah-qws` | QEMU at a fixed commit, plus patches | `qemu-user/qemu` |
| `noah-qws` | Qt and Opie at fixed commits, plus patches; the host `uic` | `noah-re` |
| `noah-qws` | np1501 root file system archive | `noah-repo/assets/rootfs/np1501`, by a symlink in `qemu-virt/np1501/archives` |
| `noah-port` | reconstructed sources, vendor pictures, sounds and fonts | `noah-re`, an np1501 root file system |

Moving or renaming a workspace breaks more than these: the overlays in `qemu-virt/run` and
`noah-re/vm/virt/img` store the absolute path of their base image, and so do several clones'
`origin` remotes.

## Keeping the catalogue current

```sh
scripts/repo-status.sh             # compare all checkouts with GitHub (--offline: do not ask it)
scripts/check-assets.sh            # are the catalogued assets there, with the right size?
scripts/check-assets.sh --hash     # also compare SHA-256; reads everything
scripts/pull-repos.sh              # update the clones, show what is not merged
scripts/fetch-firmware.sh          # download missing firmware from the NAS (needs local.env)
scripts/build-rootfs.sh            # upgrade.bin to root file system archive and disk image
scripts/build-rootfs-nand.sh       # the same for NP1000, NP1100 and NP1200
```

They never write to the other workspaces. The lists behind them are the `.tsv` files in `catalogue/`.
