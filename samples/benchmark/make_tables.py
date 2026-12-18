#!/usr/bin/env python3
"""Builds results.csv and README.md's "Side by side" tables from the saved reports.

The Markdown reports (Win32dcc.md, Linux64oxy.md, ...) written by `prng_bench --md-file`
are the source data; call-paths/*.csv hold the raw output of samples/algos/bench_prng.dpr
and bench_calls.dpr. Nothing here measures anything.

    python3 samples/benchmark/make_tables.py            # rewrite results.csv and README.md
    python3 samples/benchmark/make_tables.py --check    # fail if either would change

To add a run, save its report next to the others, add a line to REPORTS and run this.
"""
import csv
import math
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))

# label, report file, compiler, target, OS, optimization, samples, column title
REPORTS = [
    ('Win32dcc',   'Delphi 13 (37.0)',   'i386-Win',    'Windows 11 25H2', 'on',  '9 x 250 ms', 'Delphi Win32'),
    ('Win32oxy',   'Oxygene (Elements)', 'i386-Win',    'Windows 11 25H2', 'on',  '9 x 250 ms', 'Oxygene Win32'),
    ('Win64dcc',   'Delphi 13 (37.0)',   'x86_64-Win',  'Windows 11 25H2', 'on',  '9 x 250 ms', 'Delphi Win64'),
    ('Win64fpc',   'Free Pascal 3.2.2',  'x86_64-Win',  'Windows 11 25H2', '-O3', '9 x 250 ms', 'FPC Win64'),
    ('Win64oxy',   'Oxygene (Elements)', 'x86_64-Win',  'Windows 11 25H2', 'on',  '9 x 250 ms', 'Oxygene Win64'),
    ('Linux64dcc', 'Delphi 13 (37.0)',   'x86_64-Linux', 'Linux Kernel 6.8', 'on',  '5 x 100 ms', 'Delphi Linux64'),
    ('Linux64fpc', 'Free Pascal 3.2.2',  'x86_64-Linux', 'Linux Kernel 6.8', '-O3', '5 x 100 ms', 'FPC Linux64'),
    ('Linux64oxy', 'Oxygene (Elements)', 'x86_64-Linux', 'Linux Kernel 6.8', 'on',  '5 x 100 ms', 'Oxygene Linux64'),
]
SECTIONS = {'Next (32-bit)': 'next32', 'Next64 (64-bit)': 'next64',
            'Init (create+seed+draw+free)': 'init'}
CALL_PATHS = {'iface_ns_x100': 'interface', 'class_ns_x100': 'class', 'fill_ns_x100': 'fill'}


def split_row(line):
    cells = re.split(r'(?<!\\)\|', line.strip())[1:-1]
    return [c.strip().replace('\\|', '|') for c in cells]


def parse_report(label):
    """-> list of dicts, one per table row."""
    rows, kind = [], None
    for line in open(os.path.join(HERE, label + '.md'), encoding='utf-8-sig'):
        m = re.match(r'## (.+)', line)
        if m:
            kind = SECTIONS.get(m.group(1).strip())
            continue
        if kind and line.startswith('|') and not line.startswith('|--') and '| # |' not in line:
            c = split_row(line)
            head = ['rank', 'year', 'generator', 'group', 'ns', 'sd', 'mops']
            r = dict(zip(head, c[:7]))
            rest = c[7:]
            if kind != 'init':
                r['mbps'], rest = rest[0], rest[1:]
            else:
                r['mbps'] = ''
            r['vs_rtl'] = rest[0].rstrip('x') if rest else ''
            r['note'] = rest[1] if len(rest) > 1 else ''
            r['kind'] = kind
            rows.append(r)
    return rows


def fmt(v):
    """Three significant digits; thousands separators from 1,000 up."""
    if v >= 100:
        return f'{round(v):,}'
    if v >= 10:
        return f'{v:.1f}'
    return f'{v:.2f}'


def side_by_side(data):
    cols = [r[0] for r in REPORTS]
    titles = {r[0]: r[6] for r in REPORTS}
    out = []
    for kind in ('next32', 'next64', 'init'):
        table = {}
        year = {}
        for lab in cols:
            for r in data[lab]:
                if r['kind'] != kind:
                    continue
                try:
                    table.setdefault(r['generator'], {})[lab] = float(r['ns'].replace(',', ''))
                except ValueError:
                    continue
                year.setdefault(r['generator'], r['year'])
        def gm(name):
            v = list(table[name].values())
            return math.exp(sum(math.log(x) for x in v) / len(v))
        names = sorted(table, key=lambda n: ('Baseline' not in n, gm(n)))
        best = {}
        for lab in cols:
            vals = [table[n][lab] for n in names if lab in table[n] and 'Baseline' not in n]
            best[lab] = min(vals) if vals else None
        head = '| Generator | Year | ' + ' | '.join(
            f'[{titles[l]}]({l}.md)' for l in cols) + ' |'
        sep = '|---|--:|' + '--:|' * len(cols)
        lines = [head, sep]
        for n in names:
            cells = []
            for lab in cols:
                v = table[n].get(lab)
                if v is None:
                    cells.append('')
                    continue
                s = fmt(v)
                if best[lab] is not None and v == best[lab] and 'Baseline' not in n:
                    s = f'**{s}**'
                cells.append(s)
            lines.append(f'| {n} | {year[n]} | ' + ' | '.join(cells) + ' |')
        out.append(lines)
    return out


def readme_section(tables):
    n32, n64, ini = tables
    return '\n'.join([
        '## Side by side',
        '',
        'Median nanoseconds per call (lower is faster). Rows are ordered by the geometric mean across '
        'the eight runs. **Bold** marks the fastest entry in each column, not counting the baseline. '
        'The Oxygene columns are the same library built with RemObjects Oxygene on the Elements '
        'Island back end; see [`src/oxygene`](../../src/oxygene/README.md).',
        '',
        '### `next32` (ns per call)',
        '', *n32, '',
        'The RTL rows are a different generator per compiler: Delphi\'s is a 32-bit LCG, FPC\'s is '
        'MT19937, and Oxygene\'s is the Elements RTL `Random` class.',
        '',
        '### `next64` (ns per call)',
        '', *n64, '',
        '### `init`: create, seed, draw once, free (ns)',
        '',
        '<details>',
        '<summary>All generators</summary>',
        '', *ini, '',
        'The Delphi RTL row only assigns `RandSeed` and allocates nothing, so compare library rows '
        'against',
        '*Baseline (counter)*, which pays the same object allocation they do.',
        '',
        '</details>',
        '', ''])


def build_csv(data):
    path = os.path.join(HERE, 'results.csv')
    meta = {r[0]: r for r in REPORTS}
    cols = ['benchmark', 'report', 'compiler', 'target', 'os', 'optimization', 'samples', 'kind',
            'rank', 'year', 'generator', 'group', 'ns_per_op', 'rel_stddev_pct', 'mops_per_s',
            'mb_per_s', 'vs_rtl', 'note']
    rows = []
    for lab in meta:
        _, comp, tgt, osn, opt, smp, _t = meta[lab]
        for r in data[lab]:
            rows.append(['prng_bench', lab, comp, tgt, osn, opt, smp, r['kind'], r['rank'], r['year'],
                         r['generator'], r['group'], r['ns'].replace(',', ''), r['sd'],
                         r['mops'].replace(',', ''), r['mbps'].replace(',', ''), r['vs_rtl'],
                         r['note']])
    # Raw call-path output of samples/algos/bench_prng.dpr and bench_calls.dpr.
    for lab in meta:
        _, comp, tgt, osn, opt, smp, _t = meta[lab]
        f = os.path.join(HERE, 'call-paths', lab + '.csv')
        if os.path.exists(f):
            for r in csv.DictReader(open(f)):
                if r['name'] == 'rtl_random':
                    # The RTL's Random is a plain routine: only the class column is filled in.
                    rows.append(['bench_prng', lab, comp, tgt, osn, opt, 'single run', 'rtl', '', '',
                                 'RTL Random(MaxInt)', 'RTL', f'{int(r["class_ns_x100"]) / 100:.2f}',
                                 '', '', '', '', 'checksum ' + r['checksum']])
                    continue
                for key, kind in CALL_PATHS.items():
                    rows.append(['bench_prng', lab, comp, tgt, osn, opt, 'single run', kind, '', '',
                                 r['name'], 'Holon.PRNG', f'{int(r[key]) / 100:.2f}', '', '', '', '',
                                 'checksum ' + r['checksum']])
        f = os.path.join(HERE, 'call-paths', lab + '-calls.csv')
        if os.path.exists(f):
            for r in csv.DictReader(open(f)):
                rows.append(['bench_calls', lab, comp, tgt, osn, opt, 'single run', r['path'], '', '',
                             'xorshift32', 'Holon.PRNG', f'{int(r["ns_per_draw_x100"]) / 100:.2f}',
                             '', '', '', '', 'checksum ' + r['sink']])
    with open(path + '.new', 'w', newline='', encoding='utf-8') as fh:
        w = csv.writer(fh, lineterminator='\n')
        w.writerow(cols)
        w.writerows(rows)
    return path, len(rows)


def oxygene_readme(path_csv):
    """The per-generator call-path tables at the end of src/oxygene/README.md."""
    order = [('Linux64fpc', 'FPC 3.2.2 Linux64'), ('Linux64oxy', 'Oxygene Linux64'),
             ('Win32dcc', 'Delphi 13 Win32'), ('Win32oxy', 'Oxygene Win32'),
             ('Win64dcc', 'Delphi 13 Win64'), ('Win64oxy', 'Oxygene Win64')]
    val = {}
    names = []
    for r in csv.DictReader(open(path_csv, encoding='utf-8')):
        if r['benchmark'] == 'bench_prng' and r['kind'] in ('class', 'interface', 'fill'):
            val[(r['generator'], r['kind'], r['report'])] = float(r['ns_per_op'])
            if r['generator'] not in names:
                names.append(r['generator'])
    def table(kind):
        head = '| generator | ' + ' | '.join(t for _, t in order) + ' |'
        lines = [head, '|---|' + '---:|' * len(order)]
        for n in names:
            cells = []
            for lab, _t in order:
                v = val.get((n, kind, lab))
                cells.append('' if v is None else f'{v:.1f}')
            lines.append(f'| {n} | ' + ' | '.join(cells) + ' |')
        return '\n'.join(lines)
    return '\n'.join([
        '### Per-generator figures (ns per draw)', '', 'Class-typed `Next`:', '', table('class'), '',
        '<details><summary>Through <code>IPRNG.Next</code></summary>', '', table('interface'), '',
        '</details>', '',
        '<details><summary>Through <code>IPRNG.Fill</code> (1024 values per call)</summary>', '',
        table('fill'), '', '</details>', ''])


def main():
    check = '--check' in sys.argv
    data = {r[0]: parse_report(r[0]) for r in REPORTS}
    readme_path = os.path.join(HERE, 'README.md')
    readme = open(readme_path, encoding='utf-8').read()
    a = readme.index('## Side by side')
    b = readme.index('## Adding a run')
    new_readme = readme[:a] + readme_section(side_by_side(data)) + readme[b:]
    path, n = build_csv(data)
    new_csv = open(path + '.new', encoding='utf-8').read()
    os.remove(path + '.new')
    old_csv = open(path, encoding='utf-8').read() if os.path.exists(path) else ''
    ox_path = os.path.join(HERE, '..', '..', 'src', 'oxygene', 'README.md')
    ox = open(ox_path, encoding='utf-8').read()
    open(path + '.tmp', 'w', encoding='utf-8').write(new_csv)
    new_ox = ox[:ox.index('### Per-generator figures')] + oxygene_readme(path + '.tmp')
    os.remove(path + '.tmp')
    if check:
        if new_readme != readme or new_csv != old_csv or new_ox != ox:
            sys.exit('results.csv or README.md is out of date: run make_tables.py')
        return
    open(readme_path, 'w', encoding='utf-8', newline='\n').write(new_readme)
    open(path, 'w', encoding='utf-8', newline='\n').write(new_csv)
    open(ox_path, 'w', encoding='utf-8', newline='\n').write(new_ox)
    print(f'results.csv: {n} rows; README side-by-side regenerated')


main()
