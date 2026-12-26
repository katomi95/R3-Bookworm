#!/usr/bin/env python3
"""Verify v3.1 third-party tar members without extracting them. Use a trusted copy of the manifest."""
import csv
import hashlib
from pathlib import Path
import sys
import tarfile

def index(filename):
    with (Path(__file__).parent / filename).open(encoding='utf-8', newline='') as f:
        return list(csv.DictReader(f, delimiter='\t'))

def check(ok, message):
    if not ok:
        raise SystemExit(message)

base = Path(sys.argv[1] if len(sys.argv) > 1 else '.')
rows = index('sources.tsv')
bins = index('packages.tsv')
wanted = {(r['source'], r['source_version']) for r in bins}
wanted.update({('linux', '6.1.195-1'), ('syslinux', '3:6.04~git20190206.bf6db5b4+dfsg1-3.2ubuntu1')})
found = {(r['source'], r['version']) for r in rows if r['path'].endswith('.dsc')}
check(len(bins) == 413 and wanted == found and len(found) == 271, 'Package / version mismatch')
check(len(rows) == len({r['path'] for r in rows}) == 864, 'Inventory mismatch')
for a in sorted({r['archive'] for r in rows}):
    files = {r['path']: r for r in rows if r['archive'] == a}
    with tarfile.open(base / a, mode='r|') as tar:
        for entry in tar:
            check(entry.isfile(), entry.name)
            if entry.name.startswith('indices/') or entry.name in ('sources.tsv','packages.tsv'):
                continue
            r = files.pop(entry.name)
            check(entry.size == int(r['bytes']), entry.name)
            with tar.extractfile(entry) as data:
                h = hashlib.sha256()
                for chunk in iter(lambda: data.read(1024**2), b''):
                    h.update(chunk)
                check(h.hexdigest() == r['sha256'], entry.name)
    check(not files, 'Missing files in ' + a)
    print(a, 'OK')
print('413 packages / 271 source packages / 864 source files verified')
