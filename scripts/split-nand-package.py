#!/usr/bin/env python3
"""Split an upgrade.bin of NP1000, NP1100 or NP1200 into segmentNN.bin.
NoahSplit does that too, but stops at NP1200 1.2.42: the checksum of its "yaffs"
segments covers the page data without the OOB areas. Here either one is accepted.

Usage: split-nand-package.py upgrade.bin DIRECTORY    (needs NoahSplit's conv)
"""
import os
import struct
import subprocess
import sys
import zlib

PAGE, OOB = 2048, 64
CONV = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../repos/NoahSplit/zig-out/bin/conv')
TYPES = {0: 'none', 1: 'msdos', 3: 'yaffs', 4: 'nand', 6: 'raw', 7: 'nor'}


def main(package, out):
    with open(package, 'rb') as f:
        head = subprocess.run([CONV], input=f.read(2048), stdout=subprocess.PIPE, check=True).stdout
        for i in range(1, 32):
            size, offset, _, typ, want = struct.unpack_from('<5I', head, 64 * i)
            if size == 0:
                continue
            f.seek(offset)
            whole = data = 0xffffffff
            left = size
            with open(f'{out}/segment{i:02d}.bin', 'wb') as g:
                while left:
                    page = f.read(min(left, PAGE + OOB))
                    if not page:
                        sys.exit(f'segment {i}: the package is too short')
                    whole = zlib.crc32(page, whole)
                    data = zlib.crc32(page[:PAGE], data)
                    left -= len(page)
                    g.write(page)
            # the vendor's CRC-32 starts at 0 and is not inverted at the end
            kind = {whole ^ 0xffffffff: 'checksum ok', data ^ 0xffffffff: 'checksum ok (page data)'}.get(want)
            dev = head[64 * i + 20:64 * i + 64].split(b'\0')[0].decode()
            print(f'segment {i}: {size} bytes, {dev}, {TYPES.get(typ, typ)}, {kind or "CHECKSUM WRONG"}')
            if not kind:
                sys.exit(1)


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(*sys.argv[1:])
