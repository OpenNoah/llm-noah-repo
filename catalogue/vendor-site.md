# The vendor's download site

<https://downloads.youxuepai.com/source/list.shtml> still works (checked 2026-12-23). It has firmware, courseware
and tools for 252 products, with an MD5 for each file. `qemu-virt/NoahGet` (`scripts/noah-get.py MODEL`) lists a
model's files; `upgrade.md` there has the links to the firmware of NP1100 to NP2300+.

## Firmware that is not on the NAS

| Model | Versions |
|---|---|
| NP1200 | 1.2.42, the full package with the user disk. Now in `assets/firmware/np1200/` |
| NP2300 | 1.2.8, 1.2.9. Kept for later only, see [nas.md](nas.md) |
| NP1300真情版 | 2.0.9 to 2.2.8 (the NAS has 2.3.0) |

Compared by version with the NAS listing.

## Data files

`scripts/fetch-vendor-files.py` lists or downloads single categories. Fetched so far, MD5 correct, in
`assets/data/vendor-site/`:

| Files | From | Notes |
|---|---|---|
| `动漫词典.bin` (89406952 bytes) | NP1500 | data that NP1380 1.7.1 and NP1500 1.4.0 lack; in the usual `dict` container. `noah-re` read all 3479 words with the vendor's library and its own, same results; the program itself is still to be tried |
| `动漫词典.rar` | NP1500, NP1100 | an `.ndf` of 2007, presumably for older programs |
| `np1500/*.ltb`, `.dtb`, `.htb`, `.wtb` | NP1500 | lab courseware: 8 mechanics, 8 electricity, 9 chemistry, 5 初中物理 |
| `np1500/图解词典.tjd` | NP1500 | |
| `haidian/` | NP1500/I新春版 | samples of the 海淀名师视频, see below |
| `video/*.nwo` | NP1500 | one 名师考试指导 lesson; format not analysed |

The lists are long: for NP1200, `assets/vendor-site/NP1200.yml` has over 30000 files, mostly lessons and exams. The
lists of the other models were not collected.

## 海淀名师视频: encrypted

2323 files, 139 GB, in category 海淀名师视频 of product 126 (NP1500/I新春版): 1766 `.avy` and 491 `.avx` videos, and
66 `.at?` files that go with them (not encrypted in the header; contents not analysed). The four videos in
`haidian/` start with:

| Offset | |
|---|---|
| 0 | `noahAVX` or `noahAVY`, zero byte |
| 8 | 32-bit number, somewhat smaller than the file; perhaps the length of the video |
| 12 | title in GBK, zero byte |

What follows is evenly random (8.0 bits per byte) in every part of the file, without any video header, so it is
encrypted. On NP1380 1.7.1 `AVTeach` and `AVTeachplayer` play them. They get the key from
`libvideodecryptkey.so.1` (`GetDecryptKey`, `GetVideoFileStartOffset`, `GetVideoFileLength`, `xxtea`), so the cipher is
probably XXTEA, and play with `libvideostudy.so` (MP4 functions). Decryption has not been tried. The user disk of
NP1380 1.7.1 also has one: `视频/数学/人教数学八下_第十六章第一节_分式(一).avx`.
