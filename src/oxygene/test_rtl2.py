#!/usr/bin/env python3
"""Runs the Oxygene tests with the RTL slice supplied by Elements RTL2 itself.

test-all.sh compiles this folder's SysUtils.pas / Classes.pas shims into every test.
This builds the same tests without them, against an Elements.fx that contains
RemObjects.Elements.RTL.DelphiCompatibility, which is on the prng-compat branch of
https://github.com/jimmckeeth/ElementsRTL2. Build that first, e.g. for Windows:

  cd ElementsRTL2/Source/RemObjects.Elements.RTL
  ebuild Elements.RTL.elements --targets:Island.Windows --setting:Architecture=x86_64 --output-folder:<dir>
  python test_rtl2.py <dir>/Island/Windows/x86_64/Elements.fx

usage: test_rtl2.py <Elements.fx> [--target Windows|Linux] [--arch x86_64|i386]
                    [--build-only] [--jobs N] [test ...]
"""
import argparse
import concurrent.futures
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
TESTS = ['test_prng_all', 'test_prng_provider', 'test_prng_streams', 'test_prng_optimizations',
         'test_isaac', 'test_isaac64', 'test_vandercorput', 'test_halton', 'test_prng_trace']

ap = argparse.ArgumentParser()
ap.add_argument('fx')
ap.add_argument('--target', default='Windows' if os.name == 'nt' else 'Linux')
ap.add_argument('--arch', default='x86_64')
ap.add_argument('--build-only', action='store_true')
ap.add_argument('--jobs', type=int, default=3)
ap.add_argument('tests', nargs='*', default=TESTS)
args = ap.parse_args()
fx = os.path.abspath(args.fx)
if not os.path.isfile(fx):
    sys.exit(f'{fx} not found')
out = os.path.join(ROOT, 'out', 'rtl2')


def replace_once(text, old, new):
    if text.count(old) != 1:
        raise ValueError(f'expected one {old!r}')
    return text.replace(old, new)


def make_project(name):
    s = open(os.path.join(HERE, name + '.elements'), encoding='utf-8-sig').read()
    s, n = re.subn(r'<Compile Include="(SysUtils|Classes)\.pas" />',
                   lambda m: f'<Compile Include="rtl2-stubs-{m[1].lower()}.pas" />', s)
    if n != 2:
        raise ValueError('SysUtils.pas / Classes.pas not found')
    s = replace_once(s, '<DelphiCompatibility>True</DelphiCompatibility>',
                     '<DelphiCompatibility>True</DelphiCompatibility>\n    <DefaultUses>'
                     'RemObjects.Elements.RTL.DelphiCompatibility</DefaultUses>')
    s = replace_once(s, '<Reference Include="Elements" />',
                     f'<Reference Include="Elements"><HintPath>{fx}</HintPath></Reference>')
    path = os.path.join(HERE, f'{name}.{args.target}-{args.arch}.rtl2.elements')
    open(path, 'w', encoding='utf-8').write(s)
    return path


def run(name):
    folder = os.path.join(out, f'{args.target}-{args.arch}', name)
    exe = name + ('.exe' if args.target == 'Windows' else '')
    for base, _, files in os.walk(folder):
        if exe in files:
            os.remove(os.path.join(base, exe))
    build = subprocess.run(['ebuild', make_project(name), '--targets:' + args.target,
                            '--setting:Architecture=' + args.arch, '--output-folder:' + folder],
                           stdout=subprocess.PIPE, stderr=subprocess.STDOUT, cwd=HERE)
    text = re.sub(r'\x1b\[[0-9;]*m', '', build.stdout.decode('utf-8', 'replace'))
    if build.returncode:
        return False, '\n'.join(sorted({l for l in text.splitlines() if l.startswith('E:')})) or text[-2000:]
    if fx.lower() not in text.lower():
        return False, f'the build did not use {fx}'
    found = [os.path.join(b, exe) for b, _, f in os.walk(folder) if exe in f]
    if not found:
        return False, 'no executable was built'
    if args.build_only:
        return True, 'built'
    test = subprocess.run([found[0]], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, cwd=ROOT)
    lines = test.stdout.decode('utf-8', 'replace').strip().splitlines()
    if test.returncode or not lines:
        return False, '\n'.join([f'exit code {test.returncode:#x}'] + lines[-15:])
    return True, '\n'.join(lines[-2:])


subprocess.run([sys.executable, os.path.join(HERE, 'gen_all.py')], check=True)
failed = 0
with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
    for name, (ok, text) in zip(args.tests, pool.map(run, args.tests)):
        failed += not ok
        print(f'[{"ok" if ok else "FAIL"}] {name}\n{text}', flush=True)
print(f'{len(args.tests) - failed} of {len(args.tests)} passed')
sys.exit(1 if failed else 0)
