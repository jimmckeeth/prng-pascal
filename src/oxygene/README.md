# Oxygene (Elements / Island) build

The same sources as the Free Pascal and Delphi builds, compiled by RemObjects
**Oxygene** (the language) on the **Elements** Island back end (LLVM, native code,
no .NET). Nothing in `src/` or `tests/` was changed for it except the shared
`IPRNG.Fill` method described below; the differences live in this folder.
[`oxygene.md`](oxygene.md) is a write-up of the compiler and back-end issues found
along the way, written to be sent to RemObjects.

Needs `ebuild` (the Elements zip distro, which also supplies the LLVM/lld
toolchain) and, for Windows targets, Elements on a Windows machine. Run test
binaries from the repo root: `Holon.TestData.pas` here finds `tests/data` by
walking up from the working directory.

## Build and run

`./test-all.sh` builds and runs every test project on Linux64 and fails if any
does not pass (`test_prng_all`, `_provider`, `_streams`, `_optimizations`,
`test_isaac`, `_isaac64`, `_vandercorput`, `_halton`, `test_prng_trace`). By hand:

```sh
cd src/oxygene
python3 dpr2unit.py ../../tests/test_prng_provider.dpr gen/test_prng_provider.pas gen/Main_test_prng_provider.pas
ebuild test_prng_provider.elements --targets:Linux --output-folder:../../out
cd ../.. && ./out/Ubuntu/x86_64/test_prng_provider
```

`test_prng_all` needs no conversion step (it builds from the `.dpr` directly);
everything else needs `dpr2unit.py` first. `gen/` is git-ignored. `mkproj.sh name
guid-suffix files...` writes a `.elements` project (the extension is Elements' own).
`test_prng_trace` builds with `PRNG_TRACE` defined in its project; `test_prng_bench` (the unit tests of the `Holon.PRNG.Bench.*` units) is the one test not ported, but `prng_bench` itself is (below).

Each project has a `Windows` and a `Linux` target, both x86_64. Pick one with
`--targets:Windows`, and add `--setting:Architecture=i386` for Win32.

In the Water IDE, run `python gen_all.py` once (and again after editing a test or
`prng_bench.dpr`), then open `prng-pascal-oxygene.sln` in the repo root. `gen_all.py` turns each
program into a unit in `gen/`, which is not in git, because Oxygene cannot compile a `program`
whose routines have a local `var` section ([oxygene.md 2.1](oxygene.md#21-a-program-does-not-accept-routines-with-a-local-var-section)). These projects reference Elements
RTL2, not the Delphi RTL, so they need no Delphi SDK. A project that Water converts from a
`.dproj` is a different thing: it references `Island.DelphiSupport` and `Delphi.rtl`.

## What the shims are

`SysUtils.pas` and `Classes.pas` here shadow the Delphi/FPC units of the same
name and supply only what this repo uses: `TInterfacedObject` (over Island's
`InterfacedObject`), `TThread.GetTickCount64`, `Exception.CreateFmt`, `Format`
(`%d`/`%s` only), `TStringList`, `IntToStr`/`UIntToStr`/`IntToHex`,
`StrToUInt64`/`StrToInt`/`StrToFloat`, `Copy`, `SameText`, `FillChar` (the two
ISAAC seed shapes), `Random` (the Elements RTL's), `MaxInt`, `Halt`, `Free`,
`ClassName`, `TArray<T>`, and a few `Writeln` overloads. `Holon.TestData.pas`
replaces `tests/Holon.TestData.pas`. `DelphiCompatibility=True` handles the
syntax (`var` arguments, `= nil` initialisers, `NativeUInt(Self)` casts). When
upstream starts using another RTL routine in `src/` or the test runners, the build
fails with `Unknown identifier`; add it to the shim.

## Things that behave differently on Oxygene

- **Program bodies.** An Oxygene `program` does not recognise routines with a
  local `var` section as having a body. `dpr2unit.py` moves a test's
  declarations into a unit and its main block into `Run`, called from a generated
  `Main`. A unit's `initialization` is not used: it only runs for units something
  references. It also drops `{$APPTYPE}`.
- **`ParamStr(0)`** is reported as `<cwd>/out/program`: there is no reliable path
  to the running executable (`Environment.GetCommandLine` crashes).
- **Lifetime.** Island is garbage-collected, so `.Free` is a no-op and the
  interface refcounting in `Holon.PRNG` is not what frees objects there.
- **`TStringList.LoadFromFile`** must not return an empty last line after a final
  newline; `test_prng_streams` counts lines and caught this.
- **`ToLowerInvariant`** pulls in an unlinked locale table, so `SameText` folds
  ASCII by hand. Inline `array of record` constants fail to link on Windows
  (`undefined symbol __rtti_..._$anon$`); use a named record type.
- **Interface calls are slow**: see below, and `oxygene.md` section 1.

## Using Elements RTL2 instead of the shims

`SysUtils.pas` and `Classes.pas` here are a hand-written slice of the Delphi RTL. The same
slice is available inside the Elements base library, RTL2, as the opt-in namespace
`RemObjects.Elements.RTL.DelphiCompatibility`. It is on the `prng-compat` branch of
<https://github.com/jimmckeeth/ElementsRTL2> and is not in the `Elements.fx` that ships with
the compiler. This repo needs no Delphi SDK and no DelphiRTL library either way.

`test_rtl2.py` runs the tests against it. Build RTL2, then pass it the `Elements.fx`:

```sh
cd ElementsRTL2/Source/RemObjects.Elements.RTL
ebuild Elements.RTL.elements --targets:Island.Windows --setting:Architecture=x86_64 --output-folder:<dir>
python src/oxygene/test_rtl2.py <dir>/Island/Windows/x86_64/Elements.fx
```

With Elements 14.0.0.3169, all nine test programs pass on Windows x86_64 and i386,
and the three benchmarks build there too (`--build-only prng_bench bench_prng bench_calls`).

Linux needs a detour: in 3169 a locally built Linux `Elements.fx`, even from unmodified RTL2
sources, does not link into a program (`oxygene.md` section 7). With the compatibility unit
built as its own library against the shipped `Elements.fx`, all nine programs build and
pass on Linux x86_64 (Ubuntu 24.04). `test_rtl2.py --target Linux` still fails for now.

The shims stay the default: they need nothing outside the repo, and the benchmark
uses them.

An earlier version of this went into a fork of RemObjects' DelphiRTL library, which was the
wrong place: that is a separate library on top of RTL2, and this code only needs RTL2.

## Benchmark

Two programs with confusingly similar names:

* `prng_bench` is the cross-compiler benchmark: options, reports, every variant. It calls
  generators through a class reference only.
* `bench_prng` compares the *call paths* (class, `IPRNG`, `Fill`) and checks that all three
  give the same stream. Its small companion `bench_calls` isolates the cost of one call.

Both were run on the same CPU as the Delphi and FPC builds (an AMD
Ryzen 5 3600: the Windows VM and `mint-elite`; the dev laptop has a different CPU
and its numbers are not used). Delphi is 13 (`-$O+`, Release), FPC 3.2.2 (`-O3`
for `prng_bench`, `-O2` for the call-path program), Oxygene is Elements
14.0.0.3165 Release. The raw results are in
[`samples/benchmark/`](../../samples/benchmark/README.md): one report per
platform and compiler (`Linux64oxy.md`, `Win32oxy.md`, `Win64oxy.md` next to the
Delphi and FPC ones), `call-paths/` for the program below, and `results.csv` with
every figure in one file. `samples/benchmark/make_tables.py` regenerates the
tables from them.

### `prng_bench` (the cross-compiler benchmark)

`samples/benchmark/cli/prng_bench.dpr` and its `Holon.PRNG.Bench.*` units build
unchanged apart from three small portability edits in the sample (a method called
`Result`, a 1-based string index, and the Delphi-only `Random32Proc` row; see
`oxygene.md`). `Holon.CPUInfo.pas` and `Holon.PRNG.Bench.Platform.pas` here shadow
the originals: Island has no CPUID, so the CPU line comes from the OS and there are
no feature flags. Build and run:

```sh
cd src/oxygene
python3 dpr2unit.py ../../samples/benchmark/cli/prng_bench.dpr gen/prng_bench.pas gen/Main_prng_bench.pas
ebuild prng_bench.elements --targets:Linux --output-folder:../../out
../../out/Ubuntu/x86_64/prng_bench --md-file ../../samples/benchmark/Linux64oxy.md --csv Linux64oxy.csv
```

Geometric mean of `next32` over the 26 library generators (ns per call through
`TCustomPRNG.Next`):

| | Linux64 | Win64 | Win32 |
|---|---:|---:|---:|
| Delphi 13 | 5.07 | 7.67 | 15.25 |
| FPC 3.2.2 | 5.67 | 7.02 | |
| Oxygene | 5.52 | 6.41 | 10.96 |
| Oxygene / Delphi | 1.09 | 0.84 | 0.72 |
| Oxygene / FPC | 0.98 | 0.91 | |

Oxygene's call cost is the same as the others' on Linux (within 10%), and it is
ahead on Windows, most of all on Win32, where Delphi has no native 64-bit multiply
(Squares 9.8 ns against 23.9). The Windows rows are noisy (the median `+/-%` is
12% to 14% on the VM), so treat a gap under about 15% as a tie. Oxygene is slower
than the others where its code is: 64-bit `mod` on Win32 (Blum Blum Shub 768 ns
against Delphi's 329 in the call-path program), and Xoroshiro128+, Squares and
LXM on Linux (3.5 to 4.1 ns against 2.3 to 3.8).

### The call paths: `samples/algos/bench_prng.dpr`

Times every registered generator three ways, plus the RTL's own `Random`:

| path | what it measures |
|---|---|
| `class` | `Next` through a `TCustomPRNG` reference: one virtual call, no interface. This is the like-for-like comparison with the RTL's `Random` (a plain routine), and what `prng_bench` measures. |
| `iface` | `Next` through `IPRNG`, as `Holon.PRNG.Provider` hands generators out. |
| `fill` | `IPRNG.Fill` over a 1024-value buffer: one interface call per 1024 draws, reported per draw. |

At least 300 ms per figure, one run each, so differences under about 20% are
noise. The program also folds the first 100,000 draws of every generator into a
checksum and halts if the three paths disagree; the checksums are **identical in
all six builds for all 26 generators**.

| geometric mean, ns per draw | FPC 3.2.2 Linux64 | Oxygene Linux64 | Delphi 13 Win32 | Oxygene Win32 | Delphi 13 Win64 | Oxygene Win64 |
|---|---:|---:|---:|---:|---:|---:|
| class-typed `Next` | 4.78 | 4.62 | 9.72 | 7.82 | 5.91 | 5.51 |
| `IPRNG.Next` | 4.89 | 9.23 | 27.36 | 13.54 | 6.13 | 11.04 |
| `IPRNG.Fill` (1024) | 3.84 | 3.61 | 8.46 | 6.43 | 4.75 | 4.43 |
| RTL `Random(MaxInt)` | 5.53 | 3.57 | 3.22 | 4.03 | 2.77 | 4.44 |

Reading it:

- **Called the direct way, Oxygene is level with the other compilers** on 64-bit
  (class-typed ratio 0.97 against FPC on Linux, 0.93 against Delphi on Win64) and
  **20% faster than Delphi on Win32** (0.80). The generators' own code is not the
  bottleneck.
- **Through `IPRNG`, Oxygene is about 1.8 times slower** on 64-bit (1.89 against
  FPC, 1.80 against Delphi Win64). FPC and Delphi Win64 pay 2% and 4% for an
  interface call; Oxygene pays 100%, about 4.5 ns, doubling the cost of a cheap
  generator. Delphi Win32 is also slow here (interface 2.8 times its class call);
  Oxygene's Win32 interface cost is 1.7 times, so it is ahead of Delphi Win32 (0.49).
- **`IPRNG.Fill` removes the difference, and with the inlined overrides it beats
  the per-call path.** The default `TCustomPRNG.Fill` loops over `Next`, which is
  the class-typed speed (over the 18 generators without an override the geometric mean is
  within 7% of the class-typed one on every build). SplitMix, Mulberry32, Xoroshiro128+,
  xorshiftr+, JSF, PCG32, MWC and Squares override it with the state held in
  locals across the loop, no per-draw virtual call. Over those eight the geometric
  mean falls from 2.89 to 1.27 ns on Oxygene Linux (2.63 to 1.29 on FPC), from
  3.38 to 1.52 on Oxygene Win64 (3.40 to 1.58 on Delphi), and from 4.95 to 2.23 on
  Oxygene Win32 (6.88 to 4.89 on Delphi). Mulberry32 goes from 2.28 to 0.41 ns on
  Oxygene Linux, about 9 times faster than the RTL's `Random`. Squares gains almost
  nothing (its work is the four multiplies).
- **The RTL's `Random` is a plain routine** at 3 to 5 ns. A class-typed generator
  beats it for the cheap algorithms and loses to it for the heavy ones (BBS,
  LFSR, RCB, ACORN); `Fill` beats it for most of them.
- Generators with real work dominate the call cost and Oxygene wins several:
  LFSR 35 ns against FPC's 48, RCB 21 against 25, SWB 3.4 against 7.8 (Linux).

### Why the interface path costs more on Oxygene

Disassembling the loop shows each interface call is an indirect call to a
generated per-class dispatcher, passed the method's hash and the interface's RTTI
pointer. The dispatcher computes `hash % 7` with a real 32-bit `div`, compares the
interface pointer, and jumps to a per-interface stub that makes the final vtable
call. FPC and Delphi index a fixed slot. `samples/algos/bench_calls.dpr` isolates
it (xorshift32, ns per draw, same CPU):

| path | FPC Linux64 | Oxygene Linux64 | Delphi Win64 | Oxygene Win64 | Delphi Win32 | Oxygene Win32 |
|---|---:|---:|---:|---:|---:|---:|
| inline in the loop | 1.57 | 1.53 | 1.81 | 2.26 | 1.87 | 1.95 |
| class-typed reference | 3.28 | 3.20 | 4.96 | 4.55 | 3.59 | 3.63 |
| `IPRNG` reference | 3.26 | 7.16 | 3.90 | 7.98 | 15.61 | 10.00 |

The Delphi Win64 class figure is above its interface one; single runs on the VM
are that noisy. The pattern is the same on every 64-bit build. The details and a suggested fix are in
`oxygene.md`.

### Per-generator figures (ns per draw)

Class-typed `Next`:

| generator | FPC 3.2.2 Linux64 | Oxygene Linux64 | Delphi 13 Win32 | Oxygene Win32 | Delphi 13 Win64 | Oxygene Win64 |
|---|---:|---:|---:|---:|---:|---:|
| middle_square | 8.6 | 8.7 | 13.3 | 13.8 | 14.4 | 12.8 |
| lehmer | 3.1 | 3.6 | 7.7 | 7.5 | 3.5 | 4.2 |
| lcg | 3.0 | 3.1 | 7.0 | 4.7 | 4.2 | 3.5 |
| lfg | 2.8 | 3.2 | 4.6 | 4.2 | 3.1 | 3.2 |
| lfsr | 48.5 | 35.1 | 44.7 | 50.8 | 48.1 | 39.5 |
| bbs | 127.5 | 131.3 | 329.0 | 767.5 | 156.0 | 143.3 |
| acorn | 8.7 | 7.0 | 19.2 | 19.0 | 9.1 | 9.3 |
| mixmax | 5.5 | 3.9 | 11.8 | 7.5 | 5.4 | 4.2 |
| awc | 3.1 | 3.3 | 4.4 | 4.2 | 3.7 | 4.4 |
| swb | 7.8 | 3.4 | 11.6 | 4.6 | 7.8 | 4.8 |
| kiss | 3.5 | 3.6 | 4.2 | 5.5 | 5.7 | 4.2 |
| mwc | 3.2 | 2.9 | 4.6 | 3.9 | 5.2 | 3.4 |
| cmwc | 3.4 | 2.9 | 5.3 | 5.1 | 4.0 | 3.5 |
| mt19937 | 3.6 | 2.8 | 4.3 | 3.5 | 4.0 | 3.8 |
| xorshift | 3.2 | 3.3 | 3.4 | 3.9 | 4.1 | 3.7 |
| jsf | 2.8 | 3.4 | 4.1 | 3.4 | 3.2 | 3.9 |
| splitmix | 2.2 | 2.2 | 8.9 | 7.0 | 2.3 | 2.4 |
| pcg32 | 2.8 | 2.8 | 7.1 | 4.4 | 3.3 | 2.8 |
| rcb | 25.4 | 20.8 | 40.5 | 22.3 | 29.4 | 19.9 |
| mulberry32 | 2.4 | 2.3 | 2.8 | 3.0 | 3.8 | 2.8 |
| msws | 3.0 | 3.5 | 9.3 | 4.2 | 4.0 | 3.9 |
| xorshiftr_plus | 2.5 | 2.7 | 6.3 | 5.0 | 2.8 | 2.9 |
| xoroshiro128plus | 2.8 | 3.5 | 10.8 | 7.7 | 3.4 | 5.1 |
| squares | 2.4 | 3.9 | 21.9 | 7.7 | 3.7 | 4.6 |
| lxm | 3.6 | 4.2 | 15.9 | 10.3 | 5.0 | 6.3 |
| cwg | 3.4 | 3.4 | 8.9 | 5.8 | 4.2 | 3.8 |

<details><summary>Through <code>IPRNG.Next</code></summary>

| generator | FPC 3.2.2 Linux64 | Oxygene Linux64 | Delphi 13 Win32 | Oxygene Win32 | Delphi 13 Win64 | Oxygene Win64 |
|---|---:|---:|---:|---:|---:|---:|
| middle_square | 8.5 | 14.1 | 26.0 | 17.6 | 11.7 | 17.2 |
| lehmer | 3.0 | 7.1 | 21.9 | 10.8 | 3.5 | 7.6 |
| lcg | 3.1 | 7.2 | 26.4 | 8.2 | 3.9 | 8.8 |
| lfg | 3.1 | 7.1 | 18.0 | 8.8 | 3.4 | 7.0 |
| lfsr | 48.4 | 36.1 | 55.7 | 52.2 | 54.7 | 38.2 |
| bbs | 127.1 | 138.2 | 313.0 | 1110.0 | 183.5 | 139.1 |
| acorn | 8.4 | 9.8 | 34.4 | 21.1 | 9.8 | 15.8 |
| mixmax | 5.7 | 8.6 | 34.7 | 15.0 | 6.2 | 12.3 |
| awc | 3.2 | 7.0 | 18.6 | 7.3 | 4.7 | 7.8 |
| swb | 8.2 | 7.0 | 27.6 | 10.2 | 8.6 | 8.8 |
| kiss | 3.5 | 7.0 | 17.9 | 8.2 | 5.4 | 10.9 |
| mwc | 3.3 | 7.0 | 30.3 | 8.3 | 5.0 | 7.1 |
| cmwc | 3.4 | 7.0 | 24.1 | 8.1 | 3.4 | 8.6 |
| mt19937 | 3.9 | 7.3 | 17.7 | 8.6 | 4.2 | 9.8 |
| xorshift | 3.3 | 7.2 | 14.7 | 9.6 | 4.2 | 7.5 |
| jsf | 2.7 | 7.1 | 17.4 | 7.7 | 3.1 | 10.4 |
| splitmix | 2.3 | 7.0 | 29.8 | 10.9 | 2.9 | 7.2 |
| pcg32 | 2.8 | 7.0 | 25.6 | 9.6 | 3.1 | 8.1 |
| rcb | 25.8 | 21.8 | 46.0 | 24.8 | 31.6 | 24.6 |
| mulberry32 | 2.5 | 7.0 | 11.6 | 9.6 | 3.0 | 8.9 |
| msws | 3.0 | 7.0 | 22.5 | 10.7 | 4.4 | 7.8 |
| xorshiftr_plus | 2.6 | 7.0 | 19.0 | 9.3 | 3.0 | 7.8 |
| xoroshiro128plus | 2.8 | 7.0 | 21.1 | 12.2 | 3.6 | 9.4 |
| squares | 2.9 | 7.1 | 36.7 | 10.7 | 6.2 | 8.8 |
| lxm | 3.8 | 7.0 | 38.2 | 14.0 | 5.1 | 8.0 |
| cwg | 3.3 | 7.2 | 26.2 | 8.8 | 3.8 | 8.7 |

</details>

<details><summary>Through <code>IPRNG.Fill</code> (1024 values per call)</summary>

| generator | FPC 3.2.2 Linux64 | Oxygene Linux64 | Delphi 13 Win32 | Oxygene Win32 | Delphi 13 Win64 | Oxygene Win64 |
|---|---:|---:|---:|---:|---:|---:|
| middle_square | 8.6 | 8.7 | 12.6 | 12.0 | 11.4 | 12.2 |
| lehmer | 3.1 | 3.6 | 6.4 | 6.4 | 3.9 | 4.0 |
| lcg | 3.1 | 3.0 | 7.2 | 6.1 | 3.7 | 4.0 |
| lfg | 2.9 | 3.2 | 3.0 | 4.3 | 3.7 | 4.1 |
| lfsr | 48.1 | 35.5 | 47.0 | 47.9 | 39.4 | 40.8 |
| bbs | 127.1 | 131.3 | 314.8 | 916.1 | 157.6 | 190.0 |
| acorn | 8.2 | 7.0 | 19.6 | 17.8 | 9.5 | 9.4 |
| mixmax | 5.6 | 3.9 | 14.8 | 9.4 | 6.6 | 5.1 |
| awc | 3.1 | 3.3 | 4.5 | 4.7 | 3.7 | 5.3 |
| swb | 7.8 | 3.4 | 8.4 | 5.4 | 8.6 | 4.2 |
| kiss | 3.5 | 3.6 | 4.2 | 5.4 | 4.3 | 4.8 |
| mwc | 1.3 | 1.0 | 3.4 | 2.2 | 1.7 | 1.3 |
| cmwc | 3.4 | 3.0 | 5.3 | 6.0 | 3.9 | 3.7 |
| mt19937 | 3.6 | 2.8 | 3.9 | 3.6 | 4.8 | 4.1 |
| xorshift | 3.3 | 3.5 | 3.5 | 3.5 | 5.0 | 3.6 |
| jsf | 0.9 | 1.8 | 1.6 | 1.7 | 1.3 | 2.0 |
| splitmix | 1.2 | 1.3 | 7.8 | 1.7 | 1.6 | 1.3 |
| pcg32 | 1.5 | 1.2 | 5.1 | 2.6 | 1.3 | 1.3 |
| rcb | 25.3 | 20.7 | 37.4 | 25.9 | 34.9 | 18.9 |
| mulberry32 | 1.4 | 0.4 | 2.1 | 0.8 | 1.5 | 0.6 |
| msws | 3.0 | 3.5 | 8.1 | 6.2 | 4.5 | 4.4 |
| xorshiftr_plus | 1.0 | 1.0 | 4.0 | 3.0 | 0.9 | 1.1 |
| xoroshiro128plus | 1.2 | 1.8 | 7.4 | 4.5 | 2.1 | 1.9 |
| squares | 2.2 | 3.4 | 24.6 | 3.5 | 3.0 | 5.5 |
| lxm | 3.6 | 4.1 | 17.5 | 12.1 | 5.8 | 4.5 |
| cwg | 3.3 | 3.5 | 8.6 | 5.7 | 3.7 | 3.6 |

</details>
