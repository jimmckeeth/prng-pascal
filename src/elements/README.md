# Elements (Island) build

The same sources as the Free Pascal and Delphi builds, compiled by RemObjects
Elements' **Island** back end (LLVM, native code, no .NET). Nothing in `src/`
or `tests/` was changed for it; the differences live entirely in this folder.

Needs `ebuild` (the Elements zip distro, which also supplies the LLVM/lld
toolchain) and, for Windows targets, Elements on a Windows machine. Run test
binaries from the repo root: `Holon.TestData.pas` here finds `tests/data` by
walking up from the working directory.

## Build and run

`./test-all.sh` builds and runs every test project on Linux64 and fails if any
does not pass (`test_prng_all`, `_provider`, `_streams`, `_optimizations`,
`test_isaac`, `_isaac64`, `_vandercorput`, `_halton`). By hand:

```sh
cd src/elements
python3 dpr2unit.py ../../tests/test_prng_provider.dpr gen/test_prng_provider.pas gen/Main_test_prng_provider.pas
ebuild test_prng_provider.elements --output-folder:../../out
cd ../.. && ./out/Ubuntu/x86_64/test_prng_provider
```

`test_prng_all` needs no conversion step (it builds from the `.dpr` directly);
everything else needs `dpr2unit.py` first. `gen/` is git-ignored. `mkproj.sh name
guid-suffix files...` writes a `.elements` project. Not ported: `test_prng_bench`
(the `Holon.PRNG.Bench.*` units) and `test_prng_trace`.

For Windows, change `SubMode` to `Windows` and add `<Architecture>i386</Architecture>`
or `<Architecture>x86_64</Architecture>`; build on the Windows machine.

## What the shims are

`SysUtils.pas` and `Classes.pas` here shadow the Delphi/FPC units of the same
name and supply only what this repo uses: `TInterfacedObject` (over Island's
`InterfacedObject`), `TThread.GetTickCount64`, `Exception.CreateFmt`, `Format`
(`%d`/`%s` only), `TStringList`, `IntToStr`/`UIntToStr`/`IntToHex`,
`StrToUInt64`/`StrToInt`/`StrToFloat`, `Copy`, `SameText`, `FillChar` (the two
ISAAC seed shapes), `Halt`, `Free`, `ClassName`, `TArray<T>`, and a few
`Writeln` overloads. `Holon.TestData.pas` replaces `tests/Holon.TestData.pas`.
`DelphiCompatibility=True` handles the syntax (`var` arguments, `= nil`
initialisers, `NativeUInt(Self)` casts). When upstream starts using another RTL
routine in `src/` or the test runners, the build fails with `Unknown identifier`;
add it to the shim.

## Things that behave differently on Island

- **Program bodies.** An Island `program` does not recognise routines with a
  local `var` section as having a body. `dpr2unit.py` moves a test's
  declarations into a unit and its main block into `Run`, called from a generated
  `Main`. A unit's `initialization` is not used: Island only runs it for units
  something references. It also drops `{$APPTYPE}`.
- **`ParamStr(0)`** is reported as `<cwd>/out/program`: Island has no reliable
  path to the running executable (`Environment.GetCommandLine` crashes).
- **Lifetime.** Island is garbage-collected, so `.Free` is a no-op and the
  interface refcounting in `Holon.PRNG` is not what frees objects there.
- **`TStringList.LoadFromFile`** must not return an empty last line after a final
  newline; `test_prng_streams` counts lines and caught this.
- **`ToLowerInvariant`** pulls in an unlinked locale table, so `SameText` folds
  ASCII by hand. Inline `array of record` constants fail to link on Windows
  (`undefined symbol __rtti_..._$anon$`); use a named record type.
- **Interface calls are slow** (below).

## Benchmark

`samples/algos/bench_prng.dpr` times `Next` on every registered generator through
`IPRNG` (the provider's type), at least 300 ms each, and prints a checksum of the
first 100,000 draws; `samples/algos/bench_calls.dpr` isolates the call cost.
(`samples/benchmark/cli/prng_bench` is the full cross-compiler benchmark; it has
not been ported to Elements.)

The Windows VM and the dev laptop have different CPUs, so the table below uses
the Linux host `mint-elite` (Ryzen 5 3600), which is the same CPU as the VM. Each
figure is one run in ns per draw, so differences under about 20% are noise.
The checksums are identical in all six builds for all 26 generators.

| geometric mean of time ratios | ratio |
|---|---|
| Island / FPC, Linux64 | 1.84 (FPC faster) |
| Island / Delphi 13, Win64 | 1.86 (Delphi faster) |
| Island / Delphi 13, Win32 | 0.44 (Island faster) |
| Island Win32 / Win64 | 1.10 |
| Delphi Win32 / Win64 | 4.64 |

Island is a constant 6.9 ns on Linux for every cheap generator (FPC: 2.4–3.9 ns)
and 7.5–11 ns on Win64, but ahead where the algorithm itself costs something:
LFSR 36 vs 51 ns, RCB 21.5 vs 24.7, ACORN 9.2 vs 9.8 (Linux). On Win32 Delphi is slow
on every 64-bit generator (no native 64-bit multiply; LEHMER 24 ns against
Island's 8), so Island is more than twice as fast there.

### Why Island's cheap generators bottom out at about 7 ns

It is the interface call, not the generator and not Windows. `bench_calls` runs
xorshift32 three ways on the same CPU (Linux, ns per draw):

| path | FPC | Island |
|---|---|---|
| inline in the loop | 1.55 | 1.54 |
| class-typed reference (virtual call) | 3.22 | 3.23 |
| `IPRNG` reference | 3.22 | 7.21 |

FPC's interface call costs the same as a virtual call. Island's costs about 4 ns
more. Disassembling the loop shows why: every interface call is an indirect call
to a generated per-class dispatcher, passing the method's hash, the interface's
RTTI pointer and the object. The dispatcher computes `hash % 7` with a real
32-bit `div`, compares the interface RTTI pointer (and its GUID, with an SSE
`ptest`), and jumps to a per-interface stub that makes the final vtable call.
Delphi and FPC index a fixed interface-table slot instead.

The same pattern shows on Win64 (Island `IPRNG` call 8–10 ns, Delphi 3.7). Every
Windows build, Delphi included, pays 4–5 ns for a virtual call on that VM, so the
Windows floor sits higher than Linux's, but only Island adds the dispatch.

What follows from this: generators held as `IPRNG` (everything from
`CreatePRNG`) pay about 4 ns per draw on Island that class-typed ones do not, and
the cost is per call. If it matters, hold the class-typed generator in hot loops,
or add a bulk method such as a `Fill` over a buffer to `IPRNG` so one dispatch
covers many draws. That is a change to the shared interface, not made here.
