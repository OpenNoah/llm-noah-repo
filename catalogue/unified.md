# The unified clones

`repos/` has one clone of every repository the Noah sessions work on. The list is
[clones.tsv](clones.tsv); `scripts/pull-repos.sh` updates the clones and shows what is not merged yet.
The clones are not in git, and other sessions only fetch from them. The user publishes them: `origin` in each is its
GitHub repository, and the branches have the same names there.

The sessions work in their own local clones (decided on 2026-12-23; one shared clone would save about 3 GB for
QEMU, but tie them together). Each builds from the head of its own branch, not from a pinned commit; `qemu-virt-nx`
and `noah-qws` do so since 2026-12-23. **`noah-qws` sets up its trees from the clones here** (`qemu` `noah-11.0.0`,
`opie` and `qt-2.3.10` `noah-qws`), so pull when it has new commits, or a fresh setup may not build. From time to time the sessions are asked to merge each other's changes, which are then pulled
here.

The Windows machine works on `noah-qws` too: it pushes its commits here as branches `windows-*` in `noah-qws`, `opie` and
`qt-2.3.10`; the `noah-qws` session merges them and they come back with the next pull. The branches are
deleted here once they are merged (last on 2026-12-28); the next push makes them again.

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
| `qemu` `noah-11.0.0`: `noah-qws` | pulled (last on 2026-12-28, `7f9165e51c`): vendor programs with LinuxThreads threads now run in `mipsel-linux-user`, as that session tested. `mipsel-softmmu` needs a build option, see [todo.md](todo.md) |
| `qemu` `noah-11.1.4`: `qemu-virt-nx` | merged and tested by both sessions; merge commit `2ef09c12c9`. Since then `qt-display` went on (NP6800+ video, faster IPU, key layouts) and is pulled; `noah-virt-nx` and `noah-re` do not have that yet (2026-12-23). On Linux with GCC: NP1380 1.7.1, NP1501, NP2150 and NP6800 boot to the desktop in the Qt window (on Xvfb), with input, resizing and recorded sound working. Switch build: NP1501 boots in a simulator. Not tested: a real Switch, a real desktop session, sound devices and network use, Clang, `make check` |

## Translation engines

The two translation engines of `translate` (中软译星, a commercial product) are not part of `opie`. `noah-re` removed
them from the history on 2026-12-23 at the user's request; `noah-qws` and `main` here followed the same day. Do not
merge anything that contains commit `afd2c65e3`. `noah-qws` had pieces of them in a patch file and rewrote its `main`
without it on the same day: do not merge its old commit `1639c90` either. `make ENGINEDIR=dir` builds `translate` with sources kept outside git.

## Rewritten histories

`np1501-re` and `tc412` were rewritten and force-pushed on 2026-12-24. Clone older copies again, or reset them; do not
merge them, that brings the old history back.

## Vendor's fixed values

The master password and the serial number key of the vendor's programs are in the source of `opie` as constants. They are
well known, and the user agreed to publish them (2026-12-24).
The same goes for the key tables of the lesson videos and the study books (`libvideodecryptkey`, `libnoahbookdecode`):
they are in the vendor's firmware, which is public (decided on 2026-12-27).
