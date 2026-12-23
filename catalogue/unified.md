# The unified clones

`repos/` has one clone of every repository the Noah sessions work on. The list is
[clones.tsv](clones.tsv); `scripts/pull-repos.sh` updates the clones and shows what is not merged yet.
The clones are not in git, and other sessions only fetch from them.

## Repositories that several projects change

| Clone | Branch | Contents |
|---|---|---|
| `opie`, `qt-2.3.10` | `main` | only the vendor code as reconstructed by `noah-re` |
| | `noah-qws` | the changes of `noah-qws` on top; that session rebases it when `main` moves |
| `qemu` | `noah-11.1.4` | QEMU 11.1.4: `noah-virt` from `qemu-virt`, plus the Switch port of `qemu-virt-nx` |
| | `noah-11.0.0` | QEMU 11.0.0: the real-hardware machines and first Switch port of `qemu`, plus the linux-user work of `qemu-user` and `noah-qws` |

Both QEMU versions have a Switch port, so they are not merged with each other.

Not merged on purpose, kept as remote branches: `qemu-user/llm` in `opie` (one commit on the Opie of 2014, the
others start from 2005) and the `windows` branches of `noah-qws` (they look superseded; not yet confirmed).

`noah-port` is a rewrite for Qt 6 without shared history, so it is a clone of its own. It is deprecated
in favour of `noah-qws`. Its last sources for VLE (commit `fe8bbfd`, 38 files) are a record only: not in the
build, and none of the `.cpp` files compiles with Qt 6.

## State on 2026-12-23

| Merge | State |
|---|---|
| `opie`, `qt-2.3.10`: `noah-qws` | on top of the current `main` |
| `qemu` `noah-11.1.4`: `qemu-virt-nx` | merged by that session (its branch `noah-main`), its report and the pull are pending |
| `qemu` `noah-11.0.0`: `noah-qws` | merged by that session (its branch `noah-main`), being built, the pull is pending |
