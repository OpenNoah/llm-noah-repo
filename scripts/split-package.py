#!/usr/bin/env python3
"""Split an upgrade.bin of NP1000 to NP5000 into segmentNN.bin and check it.
NoahSplit does that too; before the fixes of 2026-12-23 it stopped at two good packages:
- NP1200 1.2.42: the checksum of its "yaffs" segments covers the page data without
  the OOB areas. Here either one is accepted.
- NP5000: NoahSplit took a wrong block size. Here it comes from the UBIFS superblock.

Usage: split-package.py upgrade.bin DIRECTORY    (needs NoahSplit's conv)
"""
import os
import struct
import subprocess
import sys
import zlib

PAGE, OOB = 2048, 64
CONV = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../repos/NoahSplit/zig-out/bin/conv')
TYPES = {0: 'none', 1: 'msdos', 3: 'yaffs', 4: 'nand', 6: 'raw', 7: 'nor', 8: 'ubifs'}


def main(package, out):
    with open(package, 'rb') as f:
        head = subprocess.run([CONV], input=f.read(2048), stdout=subprocess.PIPE, check=True).stdout
        print('tag', head[:8].split(b'\0')[0].decode())
        leb = 0
        for i in range(1, 32):
            size, offset, _, typ, want = struct.unpack_from('<5I', head, 64 * i)
            if size == 0:
                continue
            f.seek(offset)
            step = PAGE + OOB
            if typ == 8:        # blocks with their number (4 bytes) in front
                start = f.read(48)
                f.seek(offset)
                if start[4:8] == b'\x31\x18\x10\x06':
                    leb = struct.unpack_from('<I', start, 40)[0]
                step = leb + 4  # the user disk is no UBIFS, its blocks are like the others
            whole = data = 0xffffffff
            left = size
            with open(f'{out}/segment{i:02d}.bin', 'wb') as g:
                while left:
                    part = f.read(min(left, step))
                    if not part:
                        sys.exit(f'segment {i}: the package is too short')
                    if typ != 8:
                        whole = zlib.crc32(part, whole)
                        data = zlib.crc32(part[:PAGE], data)
                    elif part[4:].strip(b'\xff'):    # empty blocks do not count
                        whole = data = zlib.crc32(part[4:], whole)
                    left -= len(part)
                    g.write(part)
            # the vendor's CRC-32 starts at 0 and is not inverted at the end
            kind = {data ^ 0xffffffff: 'checksum ok (page data)', whole ^ 0xffffffff: 'checksum ok'}.get(want)
            dev = head[64 * i + 20:64 * i + 64].split(b'\0')[0].decode()
            print(f'segment {i}: {size} bytes, {dev}, {TYPES.get(typ, typ)}, {kind or "CHECKSUM WRONG"}')
            if not kind:
                sys.exit(1)


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(*sys.argv[1:])
