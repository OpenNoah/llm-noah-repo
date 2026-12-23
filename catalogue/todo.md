# Open points

As of 2026-12-23. Nothing here has been changed in the workspaces; each point needs the owner's decision.

## Work that exists only on this machine

No remote repository was found for these. The NAS may have a backup of some (request 4 in
[../requests/nas-requests.md](../requests/nas-requests.md)).

| Checkout | Commits | Notes |
|---|---|---|
| `noah-re/np1501` | 883 | all reverse engineering notes and scripts; also 2 changed and 18 untracked entries. Contains decompiled vendor code: decide before publishing |
| `noah-qws` | 70 | also holds the patches for its three clones |
| `noah-re/build/tc412` | 6 | |
| `qemu-virt-nx` | 5 | |
| `qemu-virt/scripts` | 3 | |

Not in git at all: `qemu-virt/PLAN.md` and the `np*/NOTES.md` files, `qemu-user/vle` (sources), and the
documents and scripts listed under "Files outside any repository" in [repos.md](repos.md).

## Commits not pushed

| Checkout | Commits | To |
|---|---|---|
| `noah-re/opie-vendor` | 188 | `llm-opie`, `noah-libs-work` |
| `noah-port` | 20 | `llm-noah-port` |
| `qemu-virt/qemu` | 13 | `llm-qemu`, `qt-display` |
| `noah-re/qt-2.3.10` | 6 | `llm-qt-2.3.10-re` |
| `qemu-virt/kernel` | 5 | `llm-kernel-virt` |

## Not committed

- `noah-re/opie-vendor`: 169 changed files and 54 untracked entries. Work was going on during the survey.
- `noah-port` (deprecated, so this only matters for keeping a record): 40 untracked entries, 38 of them sources in `apps/vle`. The others are build results:
  `main.obj` and `deploy-win/`.

## Smaller things

- The wiki on GitHub is newer than all four local clones.
- Several remotes point elsewhere than where the branch is published, see [repos.md](repos.md).
- 9 overlays in `noah-re/vm/virt/img` cannot be used: their base images
  (`np1501-rootfs-audito1223.img`, `np1501-rootfs-auditv1223.img`) are gone.
- About 23 GB of exact duplicates and 40 GB or more of scratch files and test images, see
  [assets.md](assets.md).

## Ideas from the NAS

- Give `noah-qws` the optics courseware from the np1380 user disk.
- Build an NP1500 image for noah-virt from `upgrade_np1500_HY_1.4.0.bin`.
- Build a complete np1380 1.7.1 image with its user disk from `upgrade-full-1.7.1.bin`.
