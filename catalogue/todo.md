# Open points

As of 2026-12-24. Nothing here has been changed in the workspaces; each point needs the owner's decision.

## Not published

All clones in `repos/` are on GitHub, with the same branch names, since 2026-12-24. Newer commits: the user pushes from
`repos/`, see [unified.md](unified.md); `scripts/repo-status.sh` shows what is missing.

- `repos/np1501-re` and `repos/tc412` have a rewritten history since 2026-12-24 and wait for a force-push by the user.
  Do not merge older clones of them: that brings the old history back.
- `qemu-user/opie`, branch `llm` (one commit, Opie with the 2019 build patches): no longer on GitHub. Only there and as
  the remote branch `qemu-user/llm` in `repos/opie`.
- Not in git at all: `qemu-virt/PLAN.md` and the `np*/NOTES.md` files, `qemu-user/vle` (sources), and the
  documents and scripts listed under "Files outside any repository" in [repos.md](repos.md).

## Not committed

- `noah-re/opie-vendor`: over 100 changed files; work is going on there. The clones in `repos/` do not have them.

## Smaller things

- QEMU 11.0.0 with only `--target-list=mipsel-softmmu` does not compile here: `ui/qt-guest-frame.cpp` does not find
  `qapi/util.h`. It was so before the merge. `--extra-cxxflags="-iquote <source>/include"` helps; nobody works on that
  version now.
- Several remotes point elsewhere than where the branch is published, see [repos.md](repos.md).
- 9 overlays in `noah-re/vm/virt/img` cannot be used: their base images
  (`np1501-rootfs-audito1223.img`, `np1501-rootfs-auditv1223.img`) are gone.
- Exact duplicates and 40 GB or more of scratch files and test images, see
  [assets.md](assets.md).

## Ideas from the NAS

- Give `noah-qws` the optics courseware from the np1380 user disk.
- Boot the other new images, see [store.md](store.md).
