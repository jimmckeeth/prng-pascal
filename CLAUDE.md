# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

A collection of PseudoRandom Number Generators in Object Pascal, written to compile under **both Free Pascal and Delphi** from the same sources. `README.md` holds the master table of all 26 generators ordered by year, maps each to its unit and class, documents the 22 LCG presets, and lists what is still missing. `GENERATORS.md` describes each algorithm and how it was validated — read it before touching a generator.

**Reference material lives in `/home/jim/git/randomness/docs/`** (outside this repo): the source papers, a `wikipedia/` folder of algorithm pages, `LCG consts.csv` (the preset table), and `mixmax_release_200beta/`, which is Savvidy's actual C release. Check there before implementing from memory — it settled two generators that were wrong.

When a spec is not local, fetch it rather than reconstructing from memory. A JDK is installed, so `RandomGeneratorFactory` generates authoritative LXM vectors directly; `gh api` locates OpenJDK sources; and a reference C implementation can usually be compiled and diffed. That is how LXM, RCB and MIXMAX are pinned. PCG32's fixture was generated the same way but from a sibling repo instead of a fresh compile: `/home/jim/git/pcg-pascal` is a separate, standalone, spec-exact port of the full PCG family, already verified byte-exact against O'Neill's reference C/C++ — its own `TPCG32` is what this repo's `tests/data/pcg32.csv` was generated from. That sibling repo stays untouched by this one; there is no build dependency between them.

## Build & test (Free Pascal — the toolchain installed here)

There is no makefile or build script; invoke `fpc` directly from the repo root:

```sh
mkdir -p out    # fpc does not create its own output directory

# build + run one test (exit code 1 on failure). -Fu./tests picks up the shared runner.
fpc -Fu./src -Fu./tests -FE./out -FU./out ./tests/test_mt19937.dpr && ./out/test_mt19937

# the whole suite
for f in tests/test_*.dpr; do n=$(basename $f .dpr); \
  fpc -Fu./src -Fu./tests -FE./out -FU./out $f >/dev/null && ./out/$n; done

# every generator side by side
fpc -Fu./src -FE./out -FU./out ./samples/sample_all.dpr && ./out/sample_all
```

`-FE./out` matters: the test runner resolves fixtures as `ExtractFilePath(ParamStr(0)) + '../tests/data/<name>.csv'`, so the binary must live exactly one directory below the repo root. Anything that builds a program — including the Lazarus `.lpi` files, whose `<Target>` is set to `../out/<name>` for this reason — must keep that depth.

Lazarus project files exist for some samples (`lazbuild samples/sample_bbs.lpi`), but the `fpc` command line above is the reliable path since not every program has one. An `.lpi` needs `<OtherUnitFiles Value="../src"/>` to resolve `Holon.PRNG.Core`.

## Benchmark (`bench/`)

`bench/prng_bench.dpr` is a console benchmark; `bench/README.md` documents it. The measuring code is split into UI-free `Holon.PRNG.Bench.*` units (Platform, Subjects, Engine, Report) because a FireMonkey front end is planned to reuse them unchanged — keep console I/O in the `.dpr` only. A new generator needs one factory plus one `Lib(...)` line in `RegisterAllSubjects`. `BENCH_PCG_PASCAL` (in `bench/Holon.PRNG.Bench.inc`, or `-d`) pulls in `../pcg-pascal/src/PCG.Variants`. Unlike the tests, `bench/prng_bench.dproj` targets Win32/Win64/Linux64 with Release as the default and writes to `out/<Platform>/<Config>/`. FPC has no way to report its `-O` level, so build the bench with `-O3` explicitly.

## Delphi

Each program also carries a hand-maintained `.dproj` (Win32/Debug, `DCC_ExeOutput=..\out`, `DCC_UnitSearchPath=..\src`). These list only `MainSource` and rely on the search path, so adding a unit under `src/` or `tests/` needs no `.dproj` edit. No Delphi compiler is present in this environment, but the `delphi-remote-build` skill compiles any `.dproj` on a real Delphi install over SSH — use it to verify `.dproj` changes rather than leaving them untested. When adding a program, still copy an existing `.dproj` and update the project name and GUID rather than generating one.

Keep `{$IFDEF FPC}{$MODE DELPHI}{$ENDIF}` at the top of every unit and program; that header is what makes the FPC build accept Delphi syntax. Generator units follow it with `{$Q-}{$R-}`: nearly all of these algorithms rely on unsigned wraparound being silent, and a Delphi Debug configuration with overflow checking on would turn correct behaviour into exceptions. Source directives override project settings, which is why they belong in the unit.

Hot paths follow a few rules, because the benchmark showed each one costing real time (`bench/README.md` has the figures). Never `mod`/`div` by a field or a 64-bit power of two: use a mask, a compare-and-reset index, or a reduction such as Lehmer's Mersenne fold, because each 64-bit division is a runtime-helper call on 32-bit x86. Work on locals and store fields once, because Delphi does not keep fields in registers. Replace branches on random bits with masks (`UInt32(-Int32(X and 1))`). Small helpers are `inline`, but Delphi rejects (E2441) an interface-declared inline method that uses an implementation-section constant or function, so such constants live in the class (`TPCG32.PCG_MULTIPLIER_64`) or the method stays out-of-line. An optimisation must not change a single output: diff long output streams from the old and new sources under both compilers, not just the fixtures.

Only 64-bit FPC gets exercised here, so watch for constructs that pass locally and fail elsewhere: a pointer cast must go through `NativeUInt` (`UInt64(NativeUInt(Self))`), and inline declarations (`for var i := ...`) are Delphi 10.3+ only — FPC rejects them. ## Architecture

`src/Holon.PRNG.Core.pas` defines the two base classes every generator derives from:

- `TCustomPRNG` — a plain `TObject`. Subclasses override the protected `SetSeed` and the public `Next: UInt32`. The inherited `Randomize` seeds from `TThread.GetTickCount64 xor UInt64(NativeUInt(Self))`.
- `TBitPRNG` — for generators whose native output is one bit. Descendants implement `NextBit: Byte`; the inherited `Next` packs 32 of them, LSB first. `TBlumBlumShub` and `TLFSR` use this.

`Holon.PRNG.Core` also holds the primitives the generators share: `RotL32` / `RotL64`, `SplitMix64` (expands one seed into a wider state — feeding a counter straight into xoroshiro or MIXMAX starts them in a low-entropy corner), and `SeedStep32` (fills the lagged generators' tables).

### Low-discrepancy sequences (`Holon.LowDiscSeq.*`)

A separate, structurally different family — see `LOWDISCSEQ.md` for the algorithms themselves. These are deterministic, index-driven sequences (van der Corput, Halton, and eventually Sobol/Hammersley) rather than seeded pseudorandom streams, and they deliberately use **reference-counted, interface-based** lifetime instead of `Holon.PRNG.*`'s manual `Create`/`.Free`: every concrete class descends from `TInterfacedObject`, is built only through a factory function returning an interface type (`IQuasiRandomSequence` / `IQuasiRandomPointStream`, both in `Holon.LowDiscSeq.Interfaces.pas`), and is never `.Free`d anywhere in this codebase.

This is not a reversal of the "lifetime is manual and explicit" decision above, which was learned the hard way (see the `TInterfacedObject` incident noted there) and still applies to every `Holon.PRNG.*` generator. The precise rule that incident taught, and that this new family follows via a different route: **a single instance must never be reachable through both a `.Free`-able class-typed reference and a refcounted interface reference at the same time.** `Holon.PRNG.*` avoids that by never implementing an interface at all; `Holon.LowDiscSeq.*` avoids it by never exposing a `.Free`-able path — every constructor call is typed as the interface from the start. Converting the existing PRNG family to this same interface-based model would be legitimate but separate, higher-risk work (touches 26 already-working, fixture-validated generators plus every test and sample) — not undertaken here.

`Holon.LowDiscSeq.Core.pas` holds the one piece of shared machinery: `TQuasiRandomPointStream`, a generic composite over an array of `IQuasiRandomSequence` axes, built via `NewPointStream`. Halton uses it now; a future Sobol composite reuses it unchanged, handing it `TSobolAxis` instances instead of `TVanDerCorput` ones.

Every generator takes `(seed, param)` — the param being a variant, order, polynomial, multiplier or key — which is why one fixture shape and one test template cover all of them. 64-bit generators add `Next64`, with `Next` returning its high 32 bits (the low bits of an additive output are the weak ones). `TMiddleSquare` and `TLehmer` span less than the full 32-bit range by construction, so a uniformity check that assumes `2^32` will misreport them.

### Seed and range invariants

`SetSeed` is the chokepoint for these, because `Randomize` calls it with a full 64-bit value, not just the constructor with a tidy one:

- `TMiddleSquare.SetSeed` reduces `mod FModulo`. The constructor's `ADigits <= 8` cap is what keeps `FState * FState` inside a `UInt64`; an unreduced seed walks straight around that cap.
- `TBlumBlumShub.SetSeed` reduces `mod FM`, then advances to the next residue that is `>= 2` and coprime to `M`. 0 and 1 are fixed points and a seed sharing a factor with `M` collapses onto a short cycle. It advances rather than raising so `Randomize` cannot fail on an unlucky draw; this terminates because `M - 1` is always coprime to `M`.
- `TACORN.SetSeed` gives every ladder level its own `SplitMix64` value. Filling the ladder with one small seed leaves the low levels near zero, and since level m advances by level m-1, the top level barely moves for thousands of steps and emits repeated values.
- `TBlumBlumShub.MulMod` has two paths: a single multiply when `M` fits in 32 bits (exact, and ~25x faster on x64 — this covers every modulus from the `Create(Seed, P, Q)` overload), and the shift-add fallback above that, which reduces by a masked conditional subtraction instead of `mod`. The constructor rejects `M > 2^63-1`, where the fallback's own `Res + A` and `A shl 1` would overflow.

## Tests

`tests/Holon.PRNG.TestRunner.pas` holds the whole harness; the per-generator `.dpr` files just supply a factory and call `RunFixture`. There is no test framework — a mismatch is a `Writeln` plus `Halt(1)`, and an empty fixture is treated as a failure so a missing CSV can't report success.

**Fixture provenance.** Expected values come from independent implementations, never from this Pascal — regenerating a fixture from the code under test throws the whole point away. `GENERATORS.md` records which of four kinds of evidence each generator has; the strongest available ones are published vectors (Lehmer, LCG, MT19937, SplitMix, msws) and a reference implementation actually run (MIXMAX against Savvidy's C at N=17, LXM against OpenJDK, RCB against Cookman's C).

**Fixtures alone are not enough, and this has bitten twice.** They prove agreement with a source, not soundness, and cannot catch a shared misreading of a spec. A separate statistical check — mean, per-bit balance and repeated consecutive outputs over 200k draws — found both: ACORN seeded every ladder level identically, so the top level barely moved for thousands of steps; and xorshiftr+ was built from all-right shifts, a singular matrix where bits only migrate downward until some output bits stick at 0 forever. Both had passing fixtures. Two further errors were found only by consulting the source material: MIXMAX at N=17 needs `SPECIALMUL = 36` (the rotate term), and the R in xorshiftR+ means *reduced*, not *right*. Run the statistical check on anything new, and prefer a reference implementation to a plausible reading.

Fixtures in `tests/data/<generator>.csv` share one shape: a header row that is skipped, a seed column, the generator's parameter column, then one expected value per step (any number of them; rows with fewer than 3 columns are ignored). `RunFixture` takes an optional sampler — `SampleNext` (the default) reads `Next`, `SampleBit` reads `NextBit` from a `TBitPRNG`. **Add coverage by appending rows to the CSV**, not by editing the test program. Several rows exist specifically to pin the seed invariants above (a middle-square seed exceeding its digit domain; BBS seeds that reduce to 0 or share a factor with `M`).

`Holon.LowDiscSeq.*` (see above) has its own harness, `tests/Holon.LowDiscSeq.TestRunner.pas`, since it has no seed and compares `Double`s within an epsilon rather than integers exactly — `RunAxisFixture` for a single-axis generator (`tests/data/vandercorput.csv`: a parameter column, then one value per step) and `RunPointStreamFixture` for a composite (`tests/data/halton.csv`: a dimension-count column, then that many coordinate columns per point). See `LOWDISCSEQ.md` for its own fixture-provenance notes.

## Adding a generator

1. `src/Holon.PRNG.<Name>.pas` — subclass `TCustomPRNG`, or `TBitPRNG` if it produces one bit at a time. Constructor is `Create(ASeed: UInt64; AParam: UInt64 = <default>)`, which keeps it compatible with the shared test template.
2. `tests/data/<name>.csv` — generate from an independent implementation, not from the new Pascal. Use published vectors as rows if the algorithm has any.
3. `tests/test_<name>.dpr` + `.dproj` — copy an existing pair; the body is a factory function plus one `RunFixture` call.
4. Add it to `samples/sample_all.dpr`.
5. Run the statistical check before believing it — fixtures cannot see a degenerate generator.
6. Record it in `GENERATORS.md` with what its validation actually is.
7. Tick the ✅ in the `README.md` table and add the unit/class row.

Two units have no upstream reference *run* to diff against, because no published output sequence exists: `TXorshiftRPlus` (pinned to the paper, variation 3 §5.6) and `TCollatzWeyl` (expressions transcribed verbatim from the paper). Both rest on the paper plus the statistical checks. Everything else is matched to published vectors, to a reference implementation, or to hand-computed arithmetic.

`TRandomCycleBit` carries a different caveat: its reference writes three state-mutating passes into one C expression, whose operand evaluation order C leaves unspecified. This unit fixes it left to right, matching GCC. A different compiler could legitimately yield a different generator.
