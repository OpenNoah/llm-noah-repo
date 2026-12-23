# The unified clones

`repos/` has one clone of every repository the Noah sessions work on. The list is
[clones.tsv](clones.tsv); `scripts/pull-repos.sh` updates the clones and shows what is not merged yet.
The clones are not in git, and other sessions only fetch from them.

The sessions work in their own local clones (decided on 2026-12-23; one shared clone would save about 3 GB for
QEMU, but tie them together). Each builds from the head of its own branch, not from a pinned commit; `qemu-virt-nx`
and `noah-qws` were asked on 2026-12-23 to change their setup scripts to that. From time to time the sessions are asked to merge each other's changes, which are then pulled
here.

`NoahSplit` is the exception: `repos/NoahSplit` is the only checkout of the Zig version, so changes are made and
committed there. Its remote is GitHub (`llm-NoahSplit`).

## Repositories that several projects change

| Clone | Branch | Contents |
|---|---|---|
| `opie`, `qt-2.3.10` | `main` | only the vendor code as reconstructed by `noah-re` |
| | `noah-qws` | the changes of `noah-qws` on top; that session rebases it when `main` moves |
| `qemu` | `noah-11.1.4` | QEMU 11.1.4: `noah-virt` from `qemu-virt`, plus the Switch port of `qemu-virt-nx` |
| | `noah-11.0.0` | QEMU 11.0.0: the real-hardware machines and first Switch port of `qemu`, plus the linux-user work of `qemu-user` and `noah-qws` |

Both QEMU versions have a Switch port, so they are not merged with each other.

Not merged on purpose, kept as a remote branch: `qemu-user/llm` in `opie` (one commit on the Opie of 2014, the
others start from 2005). The `windows` branches of `noah-qws`'s Opie and Qt are superseded by its `noah-qws`
branches, as that session confirmed, and are not cloned.

The `noah-qws` branches are for host builds. Nobody has built them for MIPS, and some of their changes are not
behind a condition, so the comparison with the vendor's binaries only holds for `main`.

`noah-port` is a rewrite for Qt 6 without shared history, so it is a clone of its own. It is deprecated
in favour of `noah-qws`. Its last sources for VLE (commit `fe8bbfd`, 38 files) are a record only: not in the
build, and none of the `.cpp` files compiles with Qt 6.

## State on 2026-12-23

| Merge | State |
|---|---|
| `opie`, `qt-2.3.10`: `noah-qws` | on top of the current `main`. The Opie branch builds natively on x86-64; its apps were run on the previous base only |
| `qemu` `noah-11.0.0`: `noah-qws` | pulled (`01830672dd`). `mipsel-linux-user` builds and runs newecdic. `mipsel-softmmu` needs a build option, see [todo.md](todo.md) |
| `qemu` `noah-11.1.4`: `qemu-virt-nx` | merged by that session on its branch `noah-main` (`2ef09c12c9`, no conflicts) and pulled; `qemu-virt` has it in `qt-display` too and is testing it. Its tests on Linux with GCC: the full, minimal and Switch builds pass; NP1501 boots to the desktop in all three (Switch build in a simulator). Not tested: Windows and Clang builds, a real Switch, the visible Qt window, sound, other models, `make check` |
