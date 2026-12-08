# PRNG benchmark

`prng_bench` times every generator in `Holon.PRNG.*` next to the compiler's
built-in `Random`, and optionally next to [pcg-pascal](https://github.com/jimmckeeth/pcg-pascal).
It builds with Free Pascal and Delphi, on Windows and Linux.

## Building

From the repository root (FPC never creates its own output folders):

```sh
mkdir -p out/units

# FPC, native target. -O3 matters: FPC exposes no way to detect the
# optimization level, so the report says "unknown" and the command is the record.
fpc -O3 -Fu./src -FE./out -FU./out/units ./bench/prng_bench.dpr && ./out/prng_bench

# FPC, with pcg-pascal checked out next to this repository
fpc -O3 -dBENCH_PCG_PASCAL -Fu./src -Fu../pcg-pascal/src -FE./out -FU./out/units \
    ./bench/prng_bench.dpr
```

Delphi: open `bench/prng_bench.dproj` (Win32, Win64 and Linux64; **Release** is
the default configuration, since unoptimized numbers mean little), or

```sh
msbuild bench/prng_bench.dproj /p:Config=Release /p:Platform=Win64
```

Output lands in `out/<Platform>/<Config>/`. Lazarus: `lazbuild bench/prng_bench.lpi`.

### Including pcg-pascal

Either remove the dot in `{.$DEFINE BENCH_PCG_PASCAL}` at the top of
[`Holon.PRNG.Bench.inc`](Holon.PRNG.Bench.inc), or define it on the command line
(`fpc -dBENCH_PCG_PASCAL`, or `DCC_Define` in the `.dproj`). The `.dproj` and `.lpi`
already search `../../pcg-pascal/src` relative to `bench/`, i.e. a `pcg-pascal`
checkout beside this repository.

That adds six pcg-pascal variants (`pcg32`, `pcg32_oneseq`, `pcg32_fast`,
`pcg32si`, `pcg64si`, and the 64-bit-output `setseq64 xsl_rr_rr_64`). Its `pcg32`
is the same algorithm as this library's `TPCG32`, but as a record with direct
calls, so the pair shows what the class wrapper costs.

## Running

```
prng_bench                    # default selection, 5 samples x 100 ms
prng_bench -q                 # quick: 3 x 20 ms
prng_bench --all              # every variant: all 22 LCG presets, xorshift 32/64/128, ...
prng_bench -o lcg -k next32   # only matching subjects, only one kind
prng_bench -l --all           # list what would run
prng_bench --md r.md --csv r.csv --json r.json
```

`--help` lists every option. The exit code is 0 on success, 1 if any
measurement failed, 2 for a bad command line.

### What is measured

| Kind | One operation |
|---|---|
| `next32` | one 32-bit draw: `TCustomPRNG.Next`, `Random(MaxInt)`, a pcg-pascal `_Random` call |
| `next64` | one 64-bit draw, for generators that have `Next64` |
| `init` | construct + seed + first draw + free (for the RTL and pcg-pascal records: seed + first draw) |

Every measurement is calibrated so one sample lasts about `--time` ms (the
calibration doubles as warm-up), then timed `--samples` times. Tables show the
**median** in ns per operation, the spread between samples (`+/-%`, relative
standard deviation), throughput, and **vs RTL**: how many times faster than
`Random(MaxInt)` the same kind of operation is (>1 is faster).

Things to keep in mind when reading the numbers:

- **Baseline (counter)** is a `TCustomPRNG` that only increments. Its `next32`
  figure is the cost of the harness loop plus one virtual call, the floor under
  every `Holon.PRNG` entry.
- The RTL `Random` is a different generator per compiler: a 32-bit LCG in Delphi,
  MT19937 in FPC. Its `init` is nearly free in Delphi and rebuilds MT's 624-word
  table in FPC.
- LFSR and Blum Blum Shub are bit generators: one `Next` is 32 steps. Blum Blum
  Shub with a modulus above 32 bits takes the shift-add `MulMod` path, which is
  why the `--all` list includes a 32-bit-modulus variant.
- Middle-square, Lehmer and some LCG presets emit fewer than 32 significant bits;
  MB/s counts 4 bytes per `next32` regardless. The `--md` report carries a note
  column for these.
- Close a noisy machine's other work, and prefer `--thorough` for numbers you
  intend to publish; a `+/-%` above ~10 means the samples disagreed.

## Architecture (shared with the FireMonkey front end)

The console program is a thin shell. Everything else is UI-free and lives in
five units that a GUI can use as they are:

| Unit | Role |
|---|---|
| `Holon.PRNG.Bench.Platform` | `TBenchClock` (monotonic ticks: `TStopwatch` in Delphi, QPC / `clock_gettime` in FPC) and `GetBenchEnvironment` (compiler, target, OS, CPU). Platform-specific code lives here and in `Holon.CPUInfo`. |
| `Holon.CPUInfo` | `GetCPUInfo`: vendor, brand, family/model/stepping, logical processors and instruction-set flags (SSE2 ... AVX-512F, AES-NI, SHA, RDRAND/RDSEED), plus whether the OS saves AVX state. CPUID on x86/x64 under both compilers, the registry or `/proc/cpuinfo` elsewhere. Has no project dependencies, so other Holon projects can take the file as is. |
| `Holon.PRNG.Bench.Subjects` | `TBenchSubject` and its adapters (any `TCustomPRNG`, the RTL `Random`, pcg-pascal records); `TBenchCatalog` owns them all, each with an `Enabled` flag and `SelectCanonical` / `SelectAll` / `SelectMatching` presets. |
| `Holon.PRNG.Bench.Engine` | `TBenchSettings`, `TBenchResult`, and `TBenchRunner`: synchronous `Run`, thread-safe `Cancel`, `OnProgress` / `OnResult` events (`of object`, so FPC and Delphi both accept them). |
| `Holon.PRNG.Bench.Report` | Results to text table, CSV, JSON and Markdown, as strings; `SortedIndices` and `SpeedupVsReference` for a grid that wants the same order and figures. |

A GUI binds checkboxes to `Catalog[i].Enabled`, runs `TBenchRunner.Run` on a
worker `TThread`, forwards the events to the main thread with `TThread.Queue`,
and calls `Cancel` from a Stop button. No unit writes to the console or reads
global state other than the RTL `Random` it is measuring.

## Adding a subject

A new `Holon.PRNG` generator needs one factory function and one `Lib(...)` line
in `RegisterAllSubjects` (`Holon.PRNG.Bench.Subjects.pas`). If it has a
`Next64`, add a `Loop64...` function too — `Next64` is not virtual, so each class
gets its own loop. Mark the default configuration canonical and the rest as
variants.
