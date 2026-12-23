# Open points

As of 2026-12-23. Nothing here has been changed in the workspaces; each point needs the owner's decision.

## Work that exists only on this machine

No remote repository was found for these. The NAS may have a backup of some (request 4 in
[../requests/nas-requests.md](../requests/nas-requests.md)).

| Checkout | Commits | Notes |
|---|---|---|
| `noah-re/np1501` | 883 | all reverse engineering notes and scripts; also 2 changed and 18 untracked entries. Contains decompiled vendor code: decide before publishing |
| `noah-qws` | 80 | its branches of QEMU, Qt and Opie are also only here and in `repos/`, no longer kept as patches |
| `noah-re/build/tc412` | 6 | |
| `qemu-virt-nx` | 9 | |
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
  `qapi/util.h`. It was so before the merge. `--extra-cxxflags="-iquote <source>/include"` helps; nobody works on that
  version now.
- The wiki on GitHub is newer than the clones in the workspaces; `repos/OpenNoah.github.io.wiki` is current.
- Several remotes point elsewhere than where the branch is published, see [repos.md](repos.md).
- 9 overlays in `noah-re/vm/virt/img` cannot be used: their base images
  (`np1501-rootfs-audito1223.img`, `np1501-rootfs-auditv1223.img`) are gone.
- Exact duplicates and 40 GB or more of scratch files and test images, see
  [assets.md](assets.md).

## Ideas from the NAS

- Give `noah-qws` the optics courseware from the np1380 user disk.
- Boot the other new images, see [store.md](store.md).
- `qemu-virt/np6800p/np6800p-rootfs.img` and `.qcow2` (NP6800 1.0.13) can go once `qemu-virt-nx` uses 1.0.9 and the
  user no longer needs the saved VM on them; the user decides.

## Do not push `opie` yet

On 2026-12-23 `noah-re` removed the two translation engines of `translate` (a commercial product, 中软译星) from the
history of `noah-libs-work`, at the user's request. `main` and `noah-qws` in `repos/opie`, and `noah-qws` in
`noah-qws/opie-vendor`, still have them (from commit `afd2c65e3` on). Nothing with them is on GitHub: `noah-libs-work`
there is older. `main` is therefore not updated from `noah-re` until the user decides; `noah-qws` changed some of the
engine files for its native build and would have to take them from outside the repository.
