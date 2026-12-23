#!/usr/bin/env python3
"""List or download files from the vendor's site, see catalogue/vendor-site.md.

Usage: fetch-vendor-files.py PRODUCT_ID KEYWORD... [--get DIRECTORY]
Shows the files of the categories whose path contains a KEYWORD; without one, the
categories. --get downloads them and checks the MD5. NP1500 is product 81,
NP1380 80, NP2150 83, NP1300 79, NP1200 78, NP1100 77, NP1000 76, NP5000 69.
"""
import argparse
import hashlib
import json
import os
import sys
import time
import urllib.parse
import urllib.request

API = 'https://resapi.youxuepai.com'
FILES = 'https://files1.youxuepai.com/Upload/'


def fetch(url):
    request = urllib.request.Request(url, headers={'User-Agent': 'np-upgrade-resource-list/1.0'})
    for attempt in range(4):
        try:
            with urllib.request.urlopen(request, timeout=60) as r:
                return r.read()
        except OSError:
            if attempt == 3:
                raise
            time.sleep(3)


def categories(nodes, path=''):
    for n in nodes:
        name = f'{path}/{str(n.get("name")).strip()}'.lstrip('/')
        if n.get('children'):
            yield from categories(n['children'], name)
        else:
            yield n['id'], name


def files(product, category):
    page = pages = 1
    while page <= pages:
        query = urllib.parse.urlencode({'function': category, 'get': 'basic', 'highlighter': 'true',
                                        'pageNo': page, 'pageSize': 100, 'productids': product})
        r = json.loads(fetch(f'{API}/search/api/searchsource?{query}'))
        yield from r.get('keys', [])
        pages = int(r.get('totalPage') or 1)
        page += 1


def main():
    p = argparse.ArgumentParser(usage=__doc__)
    p.add_argument('product', type=int)
    p.add_argument('keyword', nargs='*')
    p.add_argument('--get')
    a = p.parse_args()
    failed, seen = 0, set()
    for category, name in categories(json.loads(fetch(f'{API}/portal/courseware/apcatalogs?pid={a.product}'))):
        if not a.keyword:
            print(name)
        if not any(k in name for k in a.keyword):
            continue
        for f in files(a.product, category):
            source, md5 = f.get('souraddr'), str(f.get('md5Code') or '').lower()
            if not source or source in seen:
                continue
            seen.add(source)
            base = os.path.basename(source)
            print(name, base, int(float(f.get('fileSize') or 0)), md5, sep='\t', end='\t' if a.get else '\n', flush=True)
            if not a.get:
                continue
            out = os.path.join(a.get, base)
            if not os.path.exists(out):
                data = fetch(FILES + urllib.parse.quote(source))
                if hashlib.md5(data).hexdigest() != md5:
                    print('MD5 WRONG')
                    failed = 1
                    continue
                os.makedirs(a.get, exist_ok=True)
                with open(out + '.part', 'wb') as g:
                    g.write(data)
                os.rename(out + '.part', out)
            print('ok')
    sys.exit(failed)


if __name__ == '__main__':
    main()
