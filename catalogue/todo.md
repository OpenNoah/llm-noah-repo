# Open points

As of 2026-12-23. Nothing here has been changed in the workspaces; each point needs the owner's decision.

## Work that exists only on this machine

No remote repository was found for these. The NAS may have a backup of some (request 4 in
[../requests/nas-requests.md](../requests/nas-requests.md)).

| Checkout | Commits | Notes |
|---|---|---|
| `noah-re/np1501` | 883 | all reverse engineering notes and scripts; also 2 changed and 18 untracked entries. Contains decompiled vendor code: decide before publishing |
| `noah-qws` | 70 | also held the patches for its three clones; moving to branches, see [unified.md](unified.md) |
| `noah-re/build/tc412` | 6 | |
| `qemu-virt-nx` | 5 | |
| `qemu-virt/scripts` | 3 | |

Not in git at all: `qemu-virt/PLAN.md` and the `np*/NOTES.md` files, `qemu-user/vle` (sources), and the
documents and scripts listed under "Files outside any repository" in [repos.md](repos.md).

## Commits not pushed

| Checkout | Commits | To |
|---|---|---|
| `noah-re/opie-vendor` | 195 | `llm-opie`, `noah-libs-work` |
| `noah-port` | 22 | `llm-noah-port` |
| `qemu-virt/qemu` | 13 | `llm-qemu`, `qt-display` |
| `noah-re/qt-2.3.10` | 6 | `llm-qt-2.3.10-re` |
| `qemu-virt/kernel` | 6 | `llm-kernel-virt` |
| `qemu-virt/linux` | 1 | `llm-linux-virt`, `llm` |
| `noah-repo/repos/NoahSplit` | 5 | `llm-NoahSplit`; the only copy of these commits |

## Not committed

- `noah-re/opie-vendor`: 119 changed files and 74 untracked entries; work is going on there. The clones in `repos/` do not have them.

## Smaller things

- QEMU 11.0.0 with only `--target-list=mipsel-softmmu` does not compile here: `ui/qt-guest-frame.cpp` does not find
  `qapi/util.h`. It was so before the merge. `--extra-cxxflags="-iquote <source>/include"` helps; the fix belongs to
  the `qemu` workspace.
- The wiki on GitHub is newer than the clones in the workspaces; `repos/OpenNoah.github.io.wiki` is current.
- Several remotes point elsewhere than where the branch is published, see [repos.md](repos.md).
- 9 overlays in `noah-re/vm/virt/img` cannot be used: their base images
  (`np1501-rootfs-audito1223.img`, `np1501-rootfs-auditv1223.img`) are gone.
- About 23 GB of exact duplicates and 40 GB or more of scratch files and test images, see
  [assets.md](assets.md).

## Ideas from the NAS

- Give `noah-qws` the optics courseware from the np1380 user disk.
- Write a build step for NP6800 1.0.13 (disk partitions). Boot the new images, see [store.md](store.md).
