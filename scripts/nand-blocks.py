#!/usr/bin/env python3
"""Put the blocks of a block-mapped NAND segment back in order: the user disk of
NP1100 and all volumes of NP1200. The OOB area of each page (2048 + 64 bytes) has
the logical number of its 256 KiB block. Blocks that are not in the segment
become zeros.

Usage: nand-blocks.py SEGMENT IMAGE
"""
import collections
import os
import struct
import sys

PAGE, OOB, PAGES = 2048, 64, 128


def main(segment, image):
    size = os.path.getsize(segment)
    step = (PAGE + OOB) * PAGES
    if size % step:
        sys.exit(f'{segment}: not a multiple of {step} bytes')
    seen = set()
    with open(segment, 'rb') as f, open(image, 'wb') as g:
        for n in range(size // step):
            buf = f.read(step)
            pages = [buf[i:i + PAGE + OOB] for i in range(0, step, PAGE + OOB)]
            tags = [struct.unpack_from('<2I', p, PAGE + 2) for p in pages]
            # the number is there twice in every page; single bits can be wrong, as
            # the vendor read some packages from a device's NAND
            block, votes = collections.Counter(t for p in tags for t in p).most_common(1)[0]
            if votes < PAGES or block in seen or block >= 1 << 16:
                sys.exit(f'block {n}: no usable logical number, {tags[0]}')
            for i, t in enumerate(tags):
                if t != (block, block):
                    print(f'block {n} (logical {block}), page {i}: number damaged, {t[0]:#x} {t[1]:#x}')
            seen.add(block)
            g.seek(block * PAGE * PAGES)
            g.write(b''.join(p[:PAGE] for p in pages))
    print(f'{len(seen)} blocks, highest {max(seen)}')


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(*sys.argv[1:])
