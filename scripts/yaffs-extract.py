#!/usr/bin/env python3
"""Unpack a YAFFS2 image (2048-byte pages, 64 bytes OOB) as in the NP1000 and
NP1100 firmware packages. Run with sudo to keep owners and device nodes.

Usage: yaffs-extract.py IMAGE DIRECTORY
"""
import collections
import os
import stat
import struct
import sys

PAGE, OOB = 2048, 64
FILE, SYMLINK, DIR, HARDLINK, SPECIAL = 1, 2, 3, 4, 5
ROOT = 1


def main(image, out):
    out = os.fsencode(out)
    objects, data = {}, collections.defaultdict(dict)
    size = os.path.getsize(image)
    if size % (PAGE + OOB):
        sys.exit(f'{image}: not a multiple of {PAGE + OOB} bytes')
    f = open(image, 'rb')
    for page in range(size // (PAGE + OOB)):
        f.seek(page * (PAGE + OOB))
        buf = f.read(PAGE + OOB)
        seq, obj, chunk, count = struct.unpack_from('<4I', buf, PAGE + 2)
        if seq == 0xffffffff:
            continue                            # erased page
        if chunk == 0:
            typ, parent = struct.unpack_from('<2I', buf)
            mode, uid, gid, atime, mtime, _, length, equiv = struct.unpack_from('<8I', buf, 268)
            objects[obj] = dict(typ=typ, parent=parent, name=buf[10:266].split(b'\0')[0], mode=mode,
                                uid=uid, gid=gid, times=(atime, mtime), length=length, equiv=equiv,
                                alias=buf[300:460].split(b'\0')[0], rdev=struct.unpack_from('<I', buf, 460)[0])
        elif count <= PAGE:
            data[obj][chunk] = (page, count)
        else:
            sys.exit(f'page {page}: bad tags (object {obj}, chunk {chunk}, {count} bytes)')

    def path(obj, depth=0):
        if obj == ROOT:
            return out
        o = objects.get(obj)
        if o is None or depth > 100:
            sys.exit(f'object {obj}: no parent directory')
        if o['name'] in (b'', b'.', b'..') or b'/' in o['name']:
            sys.exit(f'object {obj}: bad name {o["name"]!r}')
        return os.path.join(path(o['parent'], depth + 1), o['name'])

    os.makedirs(out, exist_ok=True)
    root = os.geteuid() == 0
    count, short, dirs = collections.Counter(), 0, []
    # directories first and links last, so that nothing is written through a link
    order = {DIR: 0, FILE: 1, SPECIAL: 2, HARDLINK: 3, SYMLINK: 4}
    for obj, o in objects.items():
        if o['typ'] not in order:
            sys.exit(f'object {obj}: unknown type {o["typ"]}')
    todo = [(order[o['typ']], path(obj), obj) for obj, o in objects.items()]
    for _, p, obj in sorted(todo):
        o = objects[obj]
        typ, perm = o['typ'], stat.S_IMODE(o['mode'])
        if typ == DIR:
            os.makedirs(p, exist_ok=True)
            dirs.append((p, o))
        elif typ == FILE:
            with open(p, 'xb') as g:
                for chunk, (page, n) in data[obj].items():
                    f.seek(page * (PAGE + OOB))
                    g.seek((chunk - 1) * PAGE)
                    g.write(f.read(n))
                if g.seek(0, 2) != o['length']:
                    short += 1
                g.truncate(o['length'])
        elif typ == SPECIAL:
            if not root and not stat.S_ISFIFO(o['mode']):
                print('skipped device node', os.fsdecode(p))
                continue
            # old 16-bit device numbers
            os.mknod(p, o['mode'], os.makedev(o['rdev'] >> 8 & 0xff, o['rdev'] & 0xff))
        elif typ == HARDLINK:
            os.link(path(o['equiv']), p, follow_symlinks=False)
        else:
            os.symlink(o['alias'], p)
        count[{1: 'files', 2: 'symlinks', 3: 'dirs', 4: 'hard links', 5: 'special'}[typ]] += 1
        if typ not in (DIR, HARDLINK):
            if root:
                os.lchown(p, o['uid'], o['gid'])
            if typ != SYMLINK:
                os.chmod(p, perm)
            os.utime(p, o['times'], follow_symlinks=False)
    for p, o in sorted(dirs, key=lambda d: d[0], reverse=True):
        if root:
            os.chown(p, o['uid'], o['gid'])
        os.chmod(p, stat.S_IMODE(o['mode']))
        os.utime(p, o['times'])
    print(', '.join(f'{n} {k}' for k, n in sorted(count.items())), f'; {short} files with a size mismatch')
    if set(data) - set(objects):
        print(f'data of {len(set(data) - set(objects))} unknown objects')


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(*sys.argv[1:])
