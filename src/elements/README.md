# Elements (Island) build

The same sources as the Free Pascal and Delphi builds, compiled by RemObjects
Elements' **Island** back end (LLVM, native code, no .NET). Nothing in `src/`
or `tests/` was changed for it; the differences live entirely in this folder.

Needs `ebuild` (the Elements zip distro) and, for Windows targets, Elements on a
Windows machine. Run everything from the repo root's perspective: the test
runners find `tests/data` through `../tests/data` relative to `out/`.

## Build and run

```sh
cd src/elements
python3 dpr2unit.py ../../tests/test_prng_provider.dpr gen/test_prng_provider.pas gen/Main_test_prng_provider.pas
ebuild test_prng_provider.elements --output-folder:../../out
cd ../.. && ./out/Ubuntu/x86_64/test_prng_provider
```

`test_prng_all` needs no conversion step (it is built from the `.dpr` directly).
The other projects need `dpr2unit.py` run first, as above; `gen/` is git-ignored.
`mkproj.sh name guid-suffix files...` writes a `.elements` project.

Projects: `test_prng_all` (all 26 fixtures), `test_prng_provider`, `test_isaac`,
`test_isaac64`, `test_vandercorput`, `test_halton`, `bench_prng`.
For Windows, change `SubMode` to `Windows` and add `<Architecture>i386</Architecture>`
or `<Architecture>x86_64</Architecture>`.

## What the shims are

`SysUtils.pas` and `Classes.pas` here shadow the Delphi/FPC units of the same
name and supply only what this repo uses: `TInterfacedObject` (over Island's
`InterfacedObject`), `TThread.GetTickCount64`, `Exception.CreateFmt`, `Format`
(`%d`/`%s` only), `TStringList`, `StrToUInt64`/`StrToInt`/`StrToFloat`, `Copy`,
`SameText`, `FillChar` (the two ISAAC seed shapes), `Halt`, `Free`, `ClassName`,
`TArray<T>`, and a few `Writeln` overloads. `DelphiCompatibility=True` handles
the syntax (`var` arguments, `= nil` initialisers, `NativeUInt(Self)` casts).

## Things that behave differently on Island

- **Program bodies.** An Island `program` does not recognise routines with a
  local `var` section as having a body. `dpr2unit.py` moves a test's
  declarations into a unit and its main block into `Run`, called from a generated
  `Main`. A unit's `initialization` is not used: Island only runs it for units
  something references.
- **`ParamStr(0)`** is reported as `<cwd>/out/program`: Island has no reliable
  path to the running executable, so run binaries from the repo root.
- **Lifetime.** Island is garbage-collected, so `.Free` is a no-op and the
  interface refcounting in `Holon.PRNG` is not what frees objects there.
- **`ToLowerInvariant`** pulls in an unlinked locale table, so `SameText` folds
  ASCII by hand. Inline `array of record` constants fail to link on Windows
  (`undefined symbol __rtti_..._$anon$`); use a named record type.

## Benchmark (`samples/bench_prng.dpr`)

ns per `Next`, through `IPRNG` from the provider, ≥300 ms per generator, one run
each. Linux ran on the dev machine, Windows on a separate VM, so compare within
an OS, not across. The checksum of the first 100,000 draws is identical in all
six builds for all 26 generators.

| geometric mean of time ratios | ratio |
|---|---|
| Island / FPC, Linux64 | 0.79 (Island faster) |
| Island / Delphi 13, Win64 | 1.46 (Delphi faster) |
| Island / Delphi 13, Win32 | 0.39 (Island faster) |
| Island Win32 / Win64 | 1.21 |
| Delphi Win32 / Win64 | 4.51 |

Island's heavy generators (MT19937, MIXMAX, RCB, SWB, LXM, ACORN) beat FPC on Linux;
its lightest ones sit at about 3 ns, level with FPC. On Windows, Island has a
floor of roughly 8-9 ns per call that the simple generators hit (Delphi Win64
manages 3-4 ns), which looks like per-call overhead rather than the algorithms,
and is the first thing to investigate. Delphi Win32 is slow on every 64-bit
generator, since it has no native 64-bit multiply; Island's i386 code handles that
better.
