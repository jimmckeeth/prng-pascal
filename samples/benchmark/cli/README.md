# PRNG benchmark

`prng_bench` times every generator in `Holon.PRNG.*` and `Holon.CSPRNG.*` (ISAAC and
ISAAC-64) next to the compiler's built-in `Random`, and optionally next to [pcg-pascal](https://github.com/jimmckeeth/pcg-pascal).
It builds with Free Pascal and Delphi, on Windows and Linux.

## Building

From the repository root (FPC never creates its own output folders):

```sh
mkdir -p out/units

# FPC, native target. -O3 matters: FPC exposes no way to detect the
# optimization level, so the report says "unknown" and the command is the record.
fpc -O3 -Fu./src -FE./out -FU./out/units ./samples/benchmark/cli/prng_bench.dpr && ./out/prng_bench

# FPC, with pcg-pascal checked out next to this repository
fpc -O3 -dBENCH_PCG_PASCAL -Fu./src -Fu../pcg-pascal/src -FE./out -FU./out/units \
    ./samples/benchmark/cli/prng_bench.dpr
```

Delphi: open `samples/benchmark/cli/prng_bench.dproj` (Win32, Win64 and Linux64; **Release** is
the default configuration, since unoptimized numbers mean little), or

```sh
msbuild samples/benchmark/cli/prng_bench.dproj /p:Config=Release /p:Platform=Win64
```

Output lands in `out/<Platform>/<Config>/`. Lazarus: `lazbuild samples/benchmark/cli/prng_bench.lpi`.

### Including pcg-pascal

Either remove the dot in `{.$DEFINE BENCH_PCG_PASCAL}` at the top of
[`Holon.PRNG.Bench.inc`](Holon.PRNG.Bench.inc), or define it on the command line
(`fpc -dBENCH_PCG_PASCAL`, or `DCC_Define` in the `.dproj`). The `.dproj` and `.lpi`
already search `../../../../pcg-pascal/src` relative to `samples/benchmark/cli/`, i.e. a `pcg-pascal`
checkout beside this repository.

That adds six pcg-pascal variants (`pcg32`, `pcg32_oneseq`, `pcg32_fast`,
`pcg32si`, `pcg64si`, and the 64-bit-output `setseq64 xsl_rr_rr_64`). Its `pcg32`
is the same algorithm as this library's `TPCG32`, but as a record with direct
calls, so the pair shows what the class wrapper costs.

## Running

```
prng_bench                    # default selection, 5 samples x 100 ms
prng_bench -q                 # quick: 3 x 20 ms
prng_bench --thorough         # 9 x 250 ms, for numbers you intend to publish
prng_bench --all              # every variant: all 22 LCG presets, xorshift 32/64/128, ...
prng_bench -o lcg -k next32   # only matching subjects, only one kind
prng_bench -l --all           # list what would run
prng_bench --md > results.md  # the whole report as Markdown
prng_bench --md-file r.md --csv r.csv --json r.json
```

`--help` lists every option. The exit code is 0 on success, 1 if any
measurement failed, 2 for a bad command line.

### Markdown output

`--md` prints the report as Markdown instead of aligned text: an environment
list, one table per kind with a Note column, a short legend, and the totals.
Progress lines and "written to" notices go to stderr, so redirecting stdout
captures a clean document that pastes straight into an issue or a README. With
`--list`, `--md` renders the subject list as a table too.

`--md-file FILE` writes the same report to a file and leaves the console output
as it is; both can be combined with `--csv` and `--json`.

## Reading the results

### What one operation is

| Kind | One operation |
|---|---|
| `next32` | one 32-bit draw: `TCustomPRNG.Next`, `Random(MaxInt)`, a pcg-pascal `_Random` call |
| `next64` | one 64-bit draw, for generators that have `Next64` |
| `init` | construct + seed + first draw + free (for the RTL and pcg-pascal records: seed + first draw) |

Every measurement is calibrated so one sample lasts about `--time` ms (the
calibration doubles as warm-up), then timed `--samples` times. Each output is
folded into a checksum (the `sink` printed at the end) so the compiler cannot
discard the loop.

### The columns

| Column | Meaning |
|---|---|
| `#` | rank in the current `--sort` order (fastest first by default) |
| `Year` | year the algorithm was published, as in the main README |
| `Group` | `Baseline`, `RTL` (the compiler's own `Random`), `Holon.PRNG` or `Holon.CSPRNG` (this library), or `pcg-pascal` |
| `ns/op` | **median** nanoseconds per operation across the samples. The median, not the mean, so one interrupted sample does not move it |
| `+/-%` | relative standard deviation of the samples. Under ~5 is a steady measurement; above ~10 the samples disagreed (other load, CPU boost or thermal throttling), so rerun with `--thorough` before trusting small differences |
| `M ops/s` | millions of operations per second, `1000 / ns/op` |
| `MB/s` | bytes of output per second: 4 per `next32`, 8 per `next64`. Generators with fewer than 32 significant bits (middle-square, Lehmer, some LCG presets) are still counted as 4 |
| `vs RTL` | how many times faster than `RTL Random (Integer)`, i.e. `Random(MaxInt)`, for the same kind. Above 1 is faster, below 1 slower; `0.5x` means twice as slow. `next64` has no RTL equivalent, so it compares against the RTL's 32-bit figure, which flatters the RTL: it delivers half the bits |

### The yardsticks

- **Baseline (counter)** is a `TCustomPRNG` whose `Next` only increments a
  field. It produces no useful randomness; it exists to measure what every
  library entry pays before doing any work: the timing loop, the virtual call
  to `Next`, and folding the result into the checksum. Subtract its `ns/op`
  from another entry's to estimate the generator's own cost. Its `init` row is
  the cost of creating and freeing an object, which is the floor under every
  library `init` figure. Nothing in the library can beat it on `next32`, and a
  generator within a few tenths of a nanosecond of it is effectively free.
- **RTL Random (Integer)** is `System.Random(MaxInt)` and is the reference for
  `vs RTL`. It is a different generator per compiler: in Delphi a 32-bit LCG
  (`RandSeed * $08088405 + 1`) reached through the `Random32Proc` hook, in FPC
  MT19937. Its `init` row only assigns `RandSeed` in Delphi, so it is nearly
  free; in FPC it rebuilds MT's 624-word table. Library `init` rows include an
  object allocation that the RTL does not have, so compare those against the
  baseline's `init`, not the RTL's.
- **RTL Random (Float)** is `System.Random` returning a float in [0, 1), and
  **RTL Random (Random32Proc)** (Delphi 10.3+) calls the raw 32-bit hook without
  the range scaling. FPC builds show **RTL Random (Int64)** instead: two MT
  draws per call.

### Why Win32 and Win64 rank things differently

The same program on the same CPU gives a different table per target. On a Ryzen
5 3600 with Delphi 13, `next32`, median of 7 samples:

| | Win32 | Win64 |
|---|--:|--:|
| Baseline (counter) | 2.1 ns | 2.1 ns |
| RTL Random (Integer) | 3.0 ns | 3.2 ns |
| RTL Random (Float) | 11.4 ns | 4.1 ns |
| SplitMix | 9.0 ns | 3.1 ns |
| Xoroshiro128+ | 8.5 ns | 3.4 ns |
| LXM (L64X128Mix) | 17.6 ns | 4.5 ns |
| Squares | 19.6 ns | 4.2 ns |
| Middle-square (8 digits) | 163 ns | 21 ns |
| Blum Blum Shub (64-bit M) | 13.7 us | 8.1 us |

The RTL's `Random(MaxInt)` costs about the same on both targets: it is a 32-bit
LCG, and in Delphi both targets reach it the same way (`Random`, then an
indirect call through `Random32Proc`). What moves is the library. Most of its
generators keep 64-bit state or multiply 64-bit values. 32-bit x86 has no 64-bit
registers, so every `UInt64` add, shift and compare becomes a pair of 32-bit
instructions, and every 64-bit multiply, divide and `mod` becomes a call into an
RTL helper. On Win64 each is a single instruction. So on Win32 the RTL outranks
most of the library, and on Win64 most of the library catches up with it or
passes it, which is why the `vs RTL` column looks so different.

The generators that still divide by a 64-bit value at run time (middle-square,
and the LCG presets with a modulus that is not a power of two) take the worst
Win32 penalty. Pure 32-bit generators (Mulberry32, xorshift32, JSF, KISS, MWC)
gain little or nothing from Win64. `RTL Random (Float)` is its own case: Win32
computes it in 80-bit x87 `Extended`, while on Win64 `Extended` is a `Double` in
SSE registers.

Repeated runs of unchanged code move by 10-30% on a busy machine, which is the
size of most of the small differences in a default run. Use `--thorough` before
reading anything into a gap smaller than that.

### Other things to keep in mind

- LFSR and Blum Blum Shub are bit generators: one `Next` is 32 steps. Blum Blum
  Shub with a modulus above 32 bits takes the shift-add `MulMod` path, which is
  why the `--all` list includes a 32-bit-modulus variant.
- ISAAC and ISAAC-64 are seeded through their `UInt64` convenience constructors,
  so their `init` figure includes expanding the seed to 256 words.
- FPC and Delphi produce different machine code from the same source, and FPC's
  `-O` level cannot be detected at run time (the report says `optimization
  unknown`), so build with `-O3` and say so when you publish FPC numbers. A
  Delphi build with optimization off prints a warning above the tables.
- Close other work on the machine, and prefer `--thorough` for numbers you
  intend to publish.

## Architecture (shared with the FireMonkey front end)

The console program is a thin shell. Everything else is UI-free and lives in
five units that a GUI can use as they are:

| Unit | Role |
|---|---|
| `Holon.PRNG.Bench.Platform` | `TBenchClock` (monotonic ticks: `TStopwatch` in Delphi, QPC / `clock_gettime` in FPC) and `GetBenchEnvironment` (compiler, target, OS, CPU). Platform-specific code lives here and in `Holon.CPUInfo`. |
| `Holon.CPUInfo` | `GetCPUInfo`: vendor, brand, family/model/stepping, logical processors and instruction-set flags (SSE2 ... AVX-512F, AES-NI, SHA, RDRAND/RDSEED), plus whether the OS saves AVX state. CPUID on x86/x64 under both compilers, the registry or `/proc/cpuinfo` elsewhere. Has no project dependencies, so other Holon projects can take the file as is. |
| `Holon.PRNG.Bench.Subjects` | `TBenchSubject` and its adapters (any `TCustomPRNG` or `TCustomCSPRNG`, the RTL `Random`, pcg-pascal records); `TBenchCatalog` owns them all, each with an `Enabled` flag and `SelectCanonical` / `SelectAll` / `SelectMatching` presets. |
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
gets its own loop. A `TCustomCSPRNG` is added as a `TCSPRNGSubject` instead. Mark the default configuration canonical and the rest as
variants.

Then run `tests/test_prng_bench` (`fpc -Fu./src -Fu./samples/benchmark/cli ...`). It checks that every
generator the provider knows is in the catalog with exactly one default, and that
the folds match what the generators return; it asserts nothing about speed.
