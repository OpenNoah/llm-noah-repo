# Requests about the NAS

For an agent on a host with fast access to the NAS. Written 2026-12-23 by the agent that keeps this
catalogue, whose host was too busy to read much from it.

**The task:** find out what in the Noah directory of the NAS is useful to the Noah projects and not
known yet. "Noah directory" is the one with `CATALOG.md` in it; all NAS paths below are relative to
it. Only read there: do not change, move or unpack anything on the NAS. Unpack to a temporary
directory elsewhere, and treat the contents as untrusted: do not run anything from them.

**Results:** put them in `requests/nas-results/` of this repository, one file per request, named as
given below. Say in each what was not checked and what failed. The requests are independent and in
order of importance; do as many as is reasonable.

**Background:** the projects emulate the devices in QEMU, reconstruct the sources of the np1501
firmware, and run the reconstructed apps on a PC. See `README.md`, and `catalogue/nas.md` for what is
already known about the NAS.

Useful to know:
- Skip NP2300+, NP7000(+) and NP8000 in all requests: they run NOAHOS-V2, not Linux.
- `mkpkg`, `ubifs` and `nimg` from <https://github.com/OpenNoah/llm-NoahSplit> unpack `upgrade.bin`
  packages. The user disk (udisk) in them is a FAT32 image with GBK file names: mount with
  `codepage=936,iocharset=utf8`. Its segment has to be unwrapped with `ubifs unref --tag=<model>`.
- Many packages are already unpacked beside the original (`split*/`, `*.tar.xz`). Use those first.
- File names inside RAR, ZIP and tar archives are often GBK.

## 1. Data files the firmware lacks → `1-missing-data.md`

Some reconstructed apps have no data to run on. Search everywhere, also inside archives, disk images,
`.ipk` files, the firmware of all models, and both `TF Card` directories with their full card images:

| App | File on the device | Search for |
|---|---|---|
| 动漫词典 `cartondic` | `mnt/UsrDisk/辞典/其他辞典/动漫词典/动漫词典.bin` | `动漫词典*`, `*动漫*` |
| 朗文双解 `longman` | `mnt/Data/longman.bin` (not `longmandd.bin`, which is known) | `longman*`, `*朗文*` |
| 多国语 `multinational` | dictionaries other than 汉日 | files in `辞典/其他辞典/多国语` |
| 图书搜学 `HandBookcase` | book packs | `*.ssl` |

For each find: path (archive and member), size, SHA-256. The first two matter most. Copy those two to
`requests/nas-results/files/` if found (they are vendor files: git ignores that directory).

`ssl/` is in `CATALOG.md` but not in the web listing. Does it exist, and what is in it?

## 2. Lab courseware → `2-courseware.md`

The lab apps read courseware packages: `.dtb` electricity, `.gtb` optics, `.ltb` mechanics, `.htb`
chemistry, `.wtb` school physics; their help is in `.nwf` files.
`upgrade.bin/binary/NP1380/split/UsrDisk.tar.xz` has 13 of these that our np1501 firmware lacks,
among them the only optics ones known.

- Copy `学习/理化实验室/` from that archive to `requests/nas-results/files/np1380-labs.tar.xz`.
- List all such packages in all firmware versions, models and archives: name with version, size,
  SHA-256, where found. Also `NP1300化学实验室v2.1升级包.rar`, and the experiments saved by users
  (`.vle`, `.vlo`, `.vlm`, `.vlc`, `.vlp`).

## 3. Binaries with symbols → `3-unstripped.md`

The np1501 binaries are stripped, so names of static functions and local classes are guesses. A copy
with symbols or debug information, of any version or model, would help the reconstruction a lot.

- Go through the ELF files in the firmware root file systems (at least NP1000 to NP1500, NP2150,
  NP5000, NP6800), device backups (`Archive/Backup`, `NP2150/backup_initial`,
  `NP2300`), hack packages, `misc/PokeBox` and `.ipk` files.
- Report every vendor program or library that is `not stripped` or has `.symtab`, `.debug_*` or
  `.stab*` sections. Interesting: `qpe`, `libqte*`, `libqpe*`, `libnm*`, `libdict*`, `lib*Engine*`,
  `VL?`, and any app in `QtPalmtop/bin`. Third-party software (busybox, bash, ...) is not.
- Report also vendor source code, headers, `.ui`, `.ts` or `.map` files, and `.svn` directories
  with content.

## 4. What the QEMU archives contain → `4-qemu-archives.md`

For each file in `qemu/`: a list of its members (long lists cut to the top two directory levels),
and what it is. In particular:

- `qemu-virt-20261223-030639.7z`: does it include `PLAN.md`, `scripts/` or `kernel/`? These are not
  published anywhere, and this may be their only backup.
- `noah-np1501-qws-20261223-035227.7z`: does it include sources of noah-qws, or only binaries?
- `noah-np6800-*`, `noah-np2150-*`: which firmware version, and
  are the disk images raw or qcow2?

## 5. Firmware inventory → `5-firmware.tsv`

One line for each firmware package in `upgrade.bin/binary/` (`upgrade*.bin`, `update_*.bin`,
`*.mop`/`*.mo1` sets, and packages that exist only inside a RAR): path, size, SHA-256, model tag and
version from its header (`mkpkg --info`), and for each segment its target device, type and size.
Mark duplicates.

Then, for the np1501 1.2.4, 1.3.4 and 1.4.0 packages, the np1500 ones, and np1380 1.5.7 to 1.7.1: which
files in `QtPalmtop/bin` and `QtPalmtop/lib` differ between versions? A table of file and version with
size and MD5 is enough. It shows whether an older version of an app is worth comparing.

## 6. Check the copies → `6-checksums.txt`

`requests/nas-expected.sha256` has the checksums of local files that also seem to be on the NAS: same
size, and equal in 8 sampled places. Run this in the Noah directory of the NAS and save the output:

```sh
sha256sum -c <this repository>/requests/nas-expected.sha256
```

It reads about 18 GB. A full match means that the local copies can be deleted if space is needed.

## 7. Backups with personal data → `7-personal.md`

Do `Archive/Backup`, `TF Card C4`, `TF Card C10`, `NP2150/backup_initial` and `images/` hold personal
files (photos, contacts, notes, messages, passwords)? Name only the directories, not the contents. It
decides what must never be copied into a project or published.
