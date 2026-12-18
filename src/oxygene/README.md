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
`test_isaac`, `_isaac64`, `_vandercorput`, `_halton`). By hand:

```sh
cd src/oxygene
python3 dpr2unit.py ../../tests/test_prng_provider.dpr gen/test_prng_provider.pas gen/Main_test_prng_provider.pas
ebuild test_prng_provider.elements --output-folder:../../out
cd ../.. && ./out/Ubuntu/x86_64/test_prng_provider
```

`test_prng_all` needs no conversion step (it builds from the `.dpr` directly);
everything else needs `dpr2unit.py` first. `gen/` is git-ignored. `mkproj.sh name
guid-suffix files...` writes a `.elements` project (the extension is Elements' own).
Not ported: `test_prng_bench` (the `Holon.PRNG.Bench.*` units) and `test_prng_trace`.

For Windows, change `SubMode` to `Windows` and add `<Architecture>i386</Architecture>`
or `<Architecture>x86_64</Architecture>`; build on the Windows machine.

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

## Benchmark

`samples/algos/bench_prng.dpr` times every registered generator three ways, plus
the RTL's own `Random`:

| path | what it measures |
|---|---|
| `class` | `Next` through a `TCustomPRNG` reference: one virtual call, no interface. This is the like-for-like comparison with the RTL's `Random` (a plain routine), and what `samples/benchmark/cli/prng_bench` measures. |
| `iface` | `Next` through `IPRNG`, as `Holon.PRNG.Provider` hands generators out. |
| `fill` | `IPRNG.Fill` over a 1024-value buffer: one interface call per 1024 draws, reported per draw. |

At least 300 ms per figure, one run each, so differences under about 20% are
noise. The program also folds the first 100,000 draws of every generator into a
checksum and halts if the three paths disagree; the checksums are **identical in
all six builds for all 26 generators**. (`samples/benchmark/cli/prng_bench` is the
full cross-compiler benchmark; it has not been ported.)

The Windows VM and the dev laptop have different CPUs, so every number below was
measured on the Linux host `mint-elite` (FPC 3.2.2) or on the Windows VM running
on the same CPU, an AMD Ryzen 5 3600. Delphi is 13 (`-$O+`, Release);
Oxygene is Elements 14.0.0.3165 Release.

| geometric mean, ns per draw | FPC 3.2.2 Linux64 | Oxygene Linux64 | Delphi 13 Win32 | Oxygene Win32 | Delphi 13 Win64 | Oxygene Win64 |
|---|---:|---:|---:|---:|---:|---:|
| class-typed `Next` | 4.69 | 4.60 | 10.12 | 8.34 | 5.81 | 6.04 |
| `IPRNG.Next` | 4.88 | 9.14 | 29.13 | 13.16 | 6.17 | 11.18 |
| `IPRNG.Fill` (1024) | 4.78 | 4.66 | 10.12 | 8.35 | 5.97 | 5.82 |
| RTL `Random(MaxInt)` | 5.31 | 3.51 | 3.25 | 3.89 | 3.06 | 4.38 |

Reading it:

- **Called the direct way, Oxygene is level with the other compilers** on 64-bit
  (class-typed geometric-mean ratio 0.98 against FPC on Linux, 1.04 against Delphi
  on Win64) and **18% faster than Delphi on Win32** (0.82), where Delphi has no
  native 64-bit multiply. The generators' own code is not the bottleneck.
- **Through `IPRNG`, Oxygene is about 1.8× slower** on 64-bit (1.87 against FPC,
  1.81 against Delphi Win64). FPC and Delphi Win64 pay almost nothing for an
  interface call (4% and 6% over a class call); Oxygene pays about 4 ns, roughly
  doubling the cost of a cheap generator. Delphi Win32 is also slow here (interface
  2.9× its class call); Oxygene's Win32 interface cost is 1.6×, so it is still
  ahead of Delphi Win32 (0.45).
- **`IPRNG.Fill` removes the difference completely**: its geometric mean matches
  the class-typed one on every build (within 1-4%). Where an `IPRNG` has to be used,
  `Fill` gets the direct speed back.
- **The RTL's `Random` is a plain routine** at 3-5 ns. A class-typed generator
  beats it for the cheap algorithms (SplitMix 2.2 ns, Mulberry32 2.3, PCG 2.8 on
  Oxygene Linux) and loses to it for the heavy ones (BBS, LFSR, RCB, ACORN).
- Generators with real work dominate the call cost and Oxygene wins several:
  LFSR 35 ns against FPC's 48, RCB 21 against 24, SWB 3.4 against 7.7 (Linux).

### Why the interface path costs more on Oxygene

Disassembling the loop shows each interface call is an indirect call to a
generated per-class dispatcher, passed the method's hash and the interface's RTTI
pointer. The dispatcher computes `hash % 7` with a real 32-bit `div`, compares the
interface pointer, and jumps to a per-interface stub that makes the final vtable
call. FPC and Delphi index a fixed slot. `samples/algos/bench_calls.dpr` isolates
it (xorshift32, ns per draw, same CPU):

| path | FPC | Oxygene |
|---|---|---|
| inline in the loop | 1.55 | 1.54 |
| class-typed reference | 3.22 | 3.23 |
| `IPRNG` reference | 3.22 | 7.21 |

The same pattern shows on Win64. The details and a suggested fix are in
`oxygene.md`.

### Per-generator figures (ns per draw)

Class-typed `Next`:

| generator | FPC 3.2.2 Linux64 | Oxygene Linux64 | Delphi 13 Win32 | Oxygene Win32 | Delphi 13 Win64 | Oxygene Win64 |
|---|---:|---:|---:|---:|---:|---:|
| middle_square | 8.4 | 8.4 | 14.8 | 17.3 | 9.2 | 12.7 |
| lehmer | 3.0 | 3.5 | 8.7 | 8.8 | 3.4 | 5.5 |
| lcg | 3.0 | 3.0 | 9.4 | 6.8 | 3.8 | 4.0 |
| lfg | 2.8 | 3.2 | 4.3 | 5.2 | 3.3 | 4.6 |
| lfsr | 47.9 | 34.9 | 54.0 | 38.5 | 47.4 | 47.9 |
| bbs | 131.7 | 128.3 | 252.3 | 780.0 | 208.0 | 152.8 |
| acorn | 8.2 | 6.8 | 23.3 | 19.7 | 10.1 | 9.8 |
| mixmax | 5.4 | 3.9 | 17.0 | 9.6 | 6.7 | 5.4 |
| awc | 3.1 | 3.2 | 3.7 | 4.0 | 4.2 | 4.2 |
| swb | 7.7 | 3.4 | 11.8 | 4.0 | 7.8 | 4.1 |
| kiss | 3.5 | 3.6 | 5.2 | 5.0 | 4.7 | 3.6 |
| mwc | 3.1 | 2.9 | 6.0 | 4.4 | 3.4 | 4.4 |
| cmwc | 3.4 | 2.9 | 5.6 | 6.5 | 4.1 | 4.7 |
| mt19937 | 3.6 | 2.8 | 5.1 | 4.3 | 4.4 | 3.8 |
| xorshift | 3.2 | 3.2 | 3.7 | 3.7 | 3.3 | 5.0 |
| jsf | 2.7 | 3.3 | 4.8 | 3.9 | 3.5 | 4.1 |
| splitmix | 2.0 | 2.2 | 8.3 | 8.0 | 2.1 | 3.5 |
| pcg32 | 2.7 | 2.8 | 5.9 | 5.4 | 3.6 | 3.7 |
| rcb | 24.1 | 20.8 | 31.8 | 19.5 | 28.7 | 19.7 |
| mulberry32 | 2.3 | 2.3 | 2.6 | 3.2 | 2.8 | 3.5 |
| msws | 3.0 | 3.5 | 7.2 | 4.2 | 4.6 | 4.6 |
| xorshiftr_plus | 2.6 | 2.7 | 6.0 | 6.4 | 3.1 | 3.3 |
| xoroshiro128plus | 2.8 | 3.4 | 9.8 | 5.7 | 3.7 | 3.7 |
| squares | 2.3 | 3.9 | 23.4 | 7.5 | 4.1 | 4.5 |
| lxm | 3.5 | 4.2 | 21.7 | 10.4 | 4.9 | 5.2 |
| cwg | 3.3 | 3.5 | 8.3 | 6.0 | 3.8 | 3.5 |

<details><summary>Through <code>IPRNG.Next</code></summary>

| generator | FPC 3.2.2 Linux64 | Oxygene Linux64 | Delphi 13 Win32 | Oxygene Win32 | Delphi 13 Win64 | Oxygene Win64 |
|---|---:|---:|---:|---:|---:|---:|
| middle_square | 8.4 | 13.8 | 28.6 | 17.1 | 9.4 | 18.5 |
| lehmer | 3.0 | 6.9 | 20.2 | 12.0 | 3.6 | 9.1 |
| lcg | 3.0 | 6.9 | 28.9 | 9.6 | 3.5 | 7.1 |
| lfg | 3.1 | 6.9 | 22.5 | 7.5 | 4.8 | 10.9 |
| lfsr | 48.4 | 35.5 | 62.4 | 60.4 | 51.1 | 41.5 |
| bbs | 126.7 | 135.7 | 252.3 | 765.0 | 164.2 | 179.4 |
| acorn | 9.4 | 9.2 | 29.0 | 22.9 | 10.2 | 11.2 |
| mixmax | 5.7 | 8.4 | 31.2 | 14.7 | 7.0 | 12.8 |
| awc | 3.3 | 7.0 | 22.8 | 8.6 | 4.4 | 7.5 |
| swb | 8.2 | 7.0 | 28.4 | 8.0 | 10.6 | 8.4 |
| kiss | 3.5 | 7.0 | 23.5 | 8.3 | 4.6 | 7.5 |
| mwc | 3.2 | 7.0 | 27.9 | 7.3 | 4.2 | 8.4 |
| cmwc | 3.4 | 7.0 | 23.2 | 8.5 | 4.4 | 8.0 |
| mt19937 | 3.9 | 7.2 | 19.6 | 9.0 | 5.2 | 10.0 |
| xorshift | 3.3 | 7.2 | 19.1 | 8.7 | 4.4 | 9.7 |
| jsf | 2.8 | 7.0 | 24.2 | 8.4 | 3.5 | 8.4 |
| splitmix | 2.3 | 7.0 | 23.7 | 8.8 | 2.4 | 8.7 |
| pcg32 | 2.7 | 7.0 | 25.2 | 8.7 | 3.3 | 8.6 |
| rcb | 24.5 | 21.6 | 65.2 | 29.3 | 25.8 | 24.2 |
| mulberry32 | 2.5 | 7.1 | 18.4 | 8.5 | 3.3 | 8.6 |
| msws | 3.0 | 7.0 | 19.9 | 9.8 | 4.3 | 7.3 |
| xorshiftr_plus | 2.6 | 7.0 | 21.1 | 7.8 | 2.7 | 8.1 |
| xoroshiro128plus | 2.9 | 7.0 | 24.3 | 11.7 | 3.3 | 8.1 |
| squares | 2.7 | 7.1 | 35.0 | 10.5 | 5.9 | 10.8 |
| lxm | 3.8 | 7.1 | 41.2 | 14.5 | 6.4 | 8.5 |
| cwg | 3.2 | 7.0 | 23.6 | 8.9 | 3.3 | 7.2 |

</details>

<details><summary>Through <code>IPRNG.Fill</code> (1024 values per call)</summary>

| generator | FPC 3.2.2 Linux64 | Oxygene Linux64 | Delphi 13 Win32 | Oxygene Win32 | Delphi 13 Win64 | Oxygene Win64 |
|---|---:|---:|---:|---:|---:|---:|
| middle_square | 8.5 | 8.5 | 13.9 | 12.6 | 11.6 | 11.1 |
| lehmer | 3.0 | 3.6 | 6.0 | 8.1 | 3.5 | 4.2 |
| lcg | 3.0 | 3.0 | 9.0 | 4.9 | 3.6 | 4.1 |
| lfg | 2.9 | 3.1 | 3.0 | 4.3 | 3.4 | 4.1 |
| lfsr | 48.7 | 34.8 | 43.2 | 52.6 | 54.3 | 35.2 |
| bbs | 126.7 | 129.2 | 262.6 | 781.2 | 165.3 | 139.6 |
| acorn | 8.2 | 6.9 | 22.1 | 17.6 | 10.0 | 9.9 |
| mixmax | 5.5 | 3.9 | 15.4 | 9.8 | 5.0 | 5.2 |
| awc | 3.1 | 3.3 | 4.6 | 4.4 | 4.2 | 3.9 |
| swb | 7.7 | 3.5 | 10.9 | 4.8 | 10.9 | 3.9 |
| kiss | 3.5 | 3.6 | 4.8 | 4.7 | 3.6 | 4.5 |
| mwc | 3.4 | 3.1 | 4.6 | 4.0 | 4.4 | 3.0 |
| cmwc | 3.4 | 3.0 | 7.1 | 8.3 | 4.5 | 3.5 |
| mt19937 | 3.6 | 2.8 | 4.0 | 4.5 | 5.0 | 3.5 |
| xorshift | 3.2 | 3.4 | 4.1 | 4.7 | 3.5 | 5.8 |
| jsf | 2.7 | 3.4 | 5.0 | 4.2 | 3.6 | 3.9 |
| splitmix | 2.2 | 2.2 | 11.5 | 6.8 | 2.6 | 2.4 |
| pcg32 | 2.8 | 2.8 | 7.2 | 5.1 | 3.5 | 4.8 |
| rcb | 24.4 | 20.6 | 39.3 | 28.5 | 37.5 | 19.6 |
| mulberry32 | 2.4 | 2.3 | 3.0 | 2.8 | 2.4 | 3.0 |
| msws | 3.0 | 3.5 | 6.4 | 4.2 | 3.8 | 4.4 |
| xorshiftr_plus | 2.6 | 2.8 | 9.5 | 4.2 | 2.6 | 4.2 |
| xoroshiro128plus | 2.9 | 3.5 | 11.7 | 7.0 | 3.7 | 5.5 |
| squares | 2.5 | 4.0 | 22.0 | 8.0 | 5.0 | 5.5 |
| lxm | 3.5 | 4.2 | 21.8 | 14.6 | 6.0 | 4.1 |
| cwg | 3.2 | 3.5 | 7.2 | 5.4 | 3.7 | 4.7 |

</details>
