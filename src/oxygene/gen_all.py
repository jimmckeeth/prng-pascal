#!/usr/bin/env python3
"""Runs dpr2unit.py for every program the .elements projects take from gen/."""
import glob
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
FOLDERS = ['tests', 'samples/benchmark/cli', 'samples/algos']

names = set()
for project in glob.glob(os.path.join(HERE, '*.elements')):
    names.update(re.findall(r'"gen[\\/]Main_(\w+)\.pas"', open(project, encoding='utf-8-sig').read()))
os.makedirs(os.path.join(HERE, 'gen'), exist_ok=True)
for name in sorted(names):
    sources = [p for p in (os.path.join(ROOT, f, name + '.dpr') for f in FOLDERS) if os.path.isfile(p)]
    if len(sources) != 1:
        sys.exit(f'expected one {name}.dpr, found {len(sources)}')
    subprocess.run([sys.executable, os.path.join(HERE, 'dpr2unit.py'), sources[0],
                    os.path.join(HERE, 'gen', name + '.pas'),
                    os.path.join(HERE, 'gen', f'Main_{name}.pas')], check=True)
print(f'{len(names)} programs converted into gen/')
