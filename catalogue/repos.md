# Repositories

As of 2026-12-23. For the present state run `scripts/repo-status.sh`. GitHub repositories are
under `OpenNoah/` unless another owner is given.

## Main repositories

These are where work happens. Everything else is a clone of one of them or a reference copy.

| Checkout | Branch | What it is | Published at |
|---|---|---|---|
| `noah-repo/repos/qemu` | `noah-11.0.0` | QEMU 11.0 with JZ47xx hardware and `noah_np*` machines; Qt display, first Switch build. The checkout in `qemu` (now `qemu-nx`) was deleted, nobody works on it now | `llm-qemu`, `nx-v11.0.0` |
| `qemu-user/qemu` | `user-mode` | QEMU 11.0 user mode for vendor programs: path redirection, Qt/Embedded server, sound | `llm-qemu` |
| `qemu-virt/qemu` | `qt-display` (contains `noah-virt-11.1.4`) | QEMU 11.1.4 with the `noah-virt` machine and Qt display | `llm-qemu` |
| `qemu-virt/linux` | `llm` | Linux 7.3 with the noah-virt configuration and vendor compatibility | `llm-linux-virt` |
| `qemu-virt/kernel` | `main` | initramfs, init and smoke tests for that kernel | `llm-kernel-virt` |
| `qemu-virt/scripts` | `main` | build, run and test scripts for noah-virt, Linux and Windows | **nowhere** |
| `noah-repo/repos/NoahSplit` | `main` | firmware package tools, rewritten in Zig: `mkpkg`, `nimg`, `ubifs`. Worked on here; preferred over the C++ original | `llm-NoahSplit` |
| `noah-repo/repos/bootrom` | `main` | boot ROM for the emulated JZ47xx, in Zig | `llm-bootrom` |
| `qemu-virt-nx` | `main` | noah-virt on the Switch | **nowhere** |
| `noah-re/np1501` | `main` | reverse engineering notes, scripts, tests, decompiler output | **nowhere** |
| `noah-re/opie-vendor` | `noah-libs-work` | reconstructed Opie, Noah libraries and apps; a worktree of `noah-re/opie` | `llm-opie` |
| `noah-re/qt-2.3.10` | `llm` | reconstructed vendor Qt/Embedded 2.3.10 | `llm-qt-2.3.10-re` |
| `noah-re/build/tc412` | `main` | rebuild of the vendor toolchain (GCC 4.1.2, glibc 2.3.6) | **nowhere** |
| `noah-qws` | `main` (contains `windows`) | native Qt/Embedded 2 desktop, patches for the three clones below | **nowhere** |
| `noah-port` | `main` | Qt 6 ports; deprecated in favour of `noah-qws`. A repository of its own: a rewrite, not a branch of `opie` | `llm-noah-port` |

`llm-qemu` serves three separate lines of work, one per checkout; its default branch `llm` is the
same commit as `qt-display`.

## Derived clones

Copies of a main repository with changes on a branch, which is pulled into `repos/`, see
[unified.md](unified.md). `noah-qws` also keeps its commits as patch files and was asked to drop them.

| Checkout | Branch | Cloned from | Base | Kept as |
|---|---|---|---|---|
| `qemu-virt-nx/qemu` | `noah-virt-nx` | `qemu-virt/qemu` | head of `qt-display` | branch only; merged into `qt-display` |
| `noah-qws/qemu` | `noah-qws` | `qemu-user/qemu` | `005325efea` | `noah-qws/patches/qemu` (3) |
| `noah-qws/qt-2.3.10` | `noah-qws` | `noah-re/qt-2.3.10` | `f45604c` | `noah-qws/patches/qt-2.3.10` (14) |
| `noah-qws/opie-vendor` | `noah-qws` | `noah-re/opie` | `b6c308258` | `noah-qws/patches/opie-vendor` (46) |
| `noah-re/vm/virt/src/qemu` | detached | `qemu-virt/qemu` | `8c4b4fd9fd` | unchanged, published in `llm-qemu` |

The `noah-qws` clones also have branches named `noah-qws-<base>` and `noah-qws-old`: the same
patches on earlier bases.

## Reference copies

Unmodified apart from local build changes. All can be cloned again.

| Repository | Checkouts |
|---|---|
| `OpenNoah.github.io` (website, data sheets) | `qemu-user`, `noah-re` |
| `OpenNoah.github.io.wiki` | `qemu-user`, `qemu-virt`, `noah-re` |
| `NoahSplit` (the C++ original) | `qemu-user` |
| `mipseltools-gcc412-lnx26` (vendor toolchain) | `qemu-user`, `noah-re` |
| `llm-opie`, branch `llm` (Opie with the 2019 build patches) | `qemu-user/opie` |
| `opieproject/opie` | `noah-re/opie` |
| `bootrom` | `qemu-virt` |
| `NoahGet` (lists and downloads official firmware) | `qemu-virt` |
| `linux` (vendor 2.6.24.3) | `qemu-virt/linux-2.6` |
| `mtd-utils` (with `unubirefimg`) | `qemu-virt` |
| `qemu`, branch `ingenic-v11.0.0` | `qemu-virt/opennoah-qemu` |
| `nlitsme/ubidump` | `qemu-virt` |

Two of these have local changes:

- `noah-re/mipseltools-gcc412-lnx26`: 35 host programs patched to run without a system-wide 32-bit
  libc. Originals in `noah-re/build/toolchain-hostbin-backup.tar`.
- `noah-re/opie`: 24 files changed or deleted on `master`, a trimmed tree from 2020.

## Remotes that point elsewhere

In these checkouts the configured remote is not where the branch is published, so a plain `git push`
or `git status` misleads:

| Checkout | Configured `origin` | Published at |
|---|---|---|
| `noah-re/opie`, `noah-re/opie-vendor` | `opieproject/opie` (upstream) | `llm-opie` |
| `noah-re/qt-2.3.10` | a personal repository | also `llm-qt-2.3.10-re`; same commit in both |
| `qemu-virt/kernel`, `noah-port` | none | `llm-kernel-virt`, `llm-noah-port` |

## Files outside any repository

- `qemu-nx` (deprecated): `README.md`, `doc/`, `switch-notes/` (debugging log and scripts of the first Switch build), `vnc-control/`, `rdp/`, and the scripts in `np1501/` and
  `np1501-qt-scale-jump/`
- `qemu-user`: `doc/`, `scripts/`, and `vle/` (Qt 6 rewrite of VLE, with sources and analysis)
- `qemu-virt`: `PLAN.md`, and the `NOTES.md` and `RESEARCH.md` files in the `np*` directories
- `noah-re/vm/virt`: `run-virt.sh` and the `sender/` test tools

## Related GitHub repositories without a checkout here

`llm-toolchain` and `toolchain` (GCC build scripts), `jzdump`, `usbboot`, `u-boot`, `nandboot`,
`linux-new`, `virtualnoah`, `upgrade_loader`, `password-decoder`, `noah_ssl_unpacker` and
`noah_bin_unpacker` (dictionary formats), and the `ingenic-*` mirrors of the Ingenic FTP server.
