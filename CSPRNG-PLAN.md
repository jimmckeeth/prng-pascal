# Add Salsa20, ChaCha20, efiix, Trivium, HC-256, ISAAC + CSPRNG sibling hierarchy + Delphi Win64 rollout

## Context

The repo's `Holon.PRNG.*` family (26 generators) is built around one convention: every
generator derives from `TCustomPRNG`, seeds from a single `UInt64`, and takes at most one
more `UInt64` parameter — a shape baked into the constructor convention
(`Create(ASeed: UInt64; AParam: UInt64 = <default>)`) and into the shared test harness
(`TPRNGFactory = function(ASeed, AParam: UInt64): TCustomPRNG` in
`tests/Holon.PRNG.TestRunner.pas`).

The six generators requested here don't fit that shape — they're cryptographic
primitives with keys/IVs from 160 bits (Trivium) up to 512 bits (HC-256's key+IV), not
single 64-bit seeds:

- **Salsa20** (Bernstein) — 128- or 256-bit key + 64-bit nonce, 16-word block cipher core.
- **ChaCha20** (Bernstein / RFC 7539) — 256-bit key + 96-bit (IETF) or 64-bit (original) nonce, same block shape as Salsa20.
- **Trivium** (eSTREAM) — 80-bit key + 80-bit IV, three interlocking NLFSRs, bit-at-a-time output.
- **HC-256** (Wu, FSE 2004) — 256-bit key + 256-bit IV, two 1024-word S-box-like tables, word-at-a-time output.
- **ISAAC** (Bob Jenkins) — a 256-word (8192-bit) seed block, 256-word output block per cycle.
- **efiix** — **not actually a Bob Jenkins algorithm**, despite the name association; it's PractRand author Chris Doty-Humphrey's design (public domain, no formal paper — only his C++ source). Seeded from four `UInt64` words.

Asked how to reconcile this, you chose the architectural fix over a workaround: *"Add an
additional RNG layer of abstraction, and make CSPRNG and PRNG both siblings. Refactor as
needed. Also move Blum Blum Shub into the new CSPRNG namespace."* This is also consistent
with wording already in `README.md` ("a few **C**ryptographically **S**ecure PRNGs...")
and with Blum Blum Shub being the one existing generator that's cryptographic in origin —
it's just never had a real home for that distinction until now.

You also confirmed: Win64 gets added **repo-wide** (all 32+ existing `.dproj`, not just
the 6 new ones), Delphi-Linux64 verification is **skipped** for now (the
`delphi-remote-build` skill only drives MSBuild on a Windows box — no PAServer hookup
exists anywhere for Delphi's Linux64 target, and this repo has never actually targeted
it), and reference material gets **fetched from the web** and saved under
`/home/jim/git/randomness/docs/` (the existing external reference stash, per CLAUDE.md's
split of reference material outside this repo). Additionally: **for any fetched source
that's redistributable under a permissive license** (e.g. Doty-Humphrey's public-domain
`efiix.cpp`, Jenkins' public-domain ISAAC reference C, Bernstein's public-domain Salsa20
reference code), also copy it into a `docs/` folder inside this repo itself, so the
project carries its own copy of what it was validated against rather than depending on
`randomness/docs/` staying available. Non-redistributable material (journal PDFs, RFCs
under IETF's own terms, papers under conference/publisher copyright) stays only in
`randomness/docs/`, cited by URL from `GENERATORS.md` as the rest of the file already
does.

**One discrepancy worth flagging up front**: `README.md` line 122 already claims
*"Everything is built and tested in FPC 3.2.3 under Linux, and Delphi 13.2 under Win32,
Win64, & Linux64."* Every existing `.dproj` is actually Win32-only
(`<TargetedPlatforms>1</TargetedPlatforms>`, no `<Platforms>` block at all), and nothing
in this session can verify Linux64. If that line reflects testing you've already done
outside this environment, leave it; if not, it should be softened once the Win64 rollout
lands, since after this work it'll be accurate for Win32/Win64 but still unverified for
Linux64. Flagging rather than silently rewriting your existing claim.

## Architecture: `TRNGEngine` → `TCustomPRNG` / `TCustomCSPRNG`

**New unit `src/Holon.RNG.Core.pas`** — the actual new shared ancestor, holding only what
every generator in both families promises regardless of how it's seeded:

```pascal
TRNGEngine = class(TObject)
public
  function Next: UInt32; virtual; abstract;
end;
```

Plain `TObject`, manual lifetime — same discipline as `TCustomPRNG` today, and the same
warning applies: never let a descendant be reachable through both a `.Free`-able
reference and a refcounted interface reference (the incident CLAUDE.md already
documents). This does not touch `Holon.LowDiscSeq.*`, which stays interface-based for
its own, unrelated reasons.

**`src/Holon.PRNG.Core.pas`** — two-line change: add `Holon.RNG.Core` to `uses`, change
`TCustomPRNG = class` to `TCustomPRNG = class(TRNGEngine)`, and delete `TCustomPRNG`'s now-redundant
`function Next: UInt32; virtual; abstract;` (verified present at line 28 of the current
file). Everything else — `SetSeed`, `Randomize`, `TBitPRNG`, `DefaultPRNG`/
`SetDefaultPRNG`/`Randomize`/`RandomNumber`, and the four helpers `RotL32`/`RotL64`/
`SplitMix64`/`SeedStep32` — stays exactly where it is. Also update the `TCustomPRNG`
doc comment ("Base class for every generator in this library") since that's no longer
literally true once `TCustomCSPRNG` exists as a sibling.

This is behavior-preserving for all 25 untouched generators: none reference `TRNGEngine`
by name, none need a `uses` change, `override` still resolves correctly regardless of
how many levels up the abstract declaration now sits. **Verify by re-running the full
FPC suite unmodified** immediately after this change, before touching anything else:

```sh
for f in tests/test_*.dpr; do n=$(basename $f .dpr); \
  fpc -Fu./src -Fu./tests -FE./out -FU./out $f >/dev/null && ./out/$n; done
```

**New unit `src/Holon.CSPRNG.Core.pas`** — the genuine sibling:

```pascal
uses Holon.RNG.Core;

type
  TCustomCSPRNG = class(TRNGEngine)
  end;

  TBitCSPRNG = class(TCustomCSPRNG)
  public
    function NextBit: Byte; virtual; abstract;
    function Next: UInt32; override;   // same 32-bit LSB-first pack as TBitPRNG
  end;
```

No shared `SetSeed` contract on `TCustomCSPRNG` — deliberately. A 256-bit ChaCha20 key,
an 80-bit Trivium key+IV, and four `UInt64` efiix seed words have no common shape to force
through one abstract method without either truncating key material or quietly
re-inventing `TCustomPRNG`'s own contract. Each concrete class validates and stores its
own key/IV in its own constructor(s) instead — same latitude `TBlumBlumShub` already
takes with its two constructor overloads.

`RotL32`/`RotL64`/`SplitMix64`/`SeedStep32` **stay in `Holon.PRNG.Core.pas`** rather than
moving to the new shared unit — moving them would force a one-line `uses` edit onto 12
already-verified generator files (`ACORN`, `AWC`, `CMWC`, `CWG`, `JSF`, `KISS`, `LFG`,
`LXM`, `SWB`, `Xoroshiro128Plus`, `Xorshift`, `XorshiftRPlus`) for zero behavioral gain.
The new CSPRNG units just add `Holon.PRNG.Core` to their own `uses` clause alongside
`Holon.CSPRNG.Core` when they need `RotL32` etc. (all six are ARX/mixing-heavy and will).

## Moving Blum Blum Shub

- `src/Holon.PRNG.BBS.pas` → **`src/Holon.CSPRNG.BBS.pas`**. Class name `TBlumBlumShub`
  unchanged; new ancestor `TBitCSPRNG` instead of `TBitPRNG`. Both constructor overloads,
  `MulMod`, `Gcd`, `NextBit`, `State`/`M` move verbatim.
- `SetSeed` loses its `protected ... override;` (nothing to override on `TCustomCSPRNG`)
  and becomes a plain protected method, called directly from both constructors exactly as
  today (verified: it's already called directly, never via virtual dispatch) — zero
  behavior change.
- **Real, if currently unobserved, narrowing**: BBS loses `Randomize` (tick-count reseed)
  and `SetDefaultPRNG` eligibility. Grep confirms `.Randomize` is called nowhere but
  `Holon.PRNG.Core`'s own plumbing, and `SetDefaultPRNG` is only ever fed
  `TMiddleSquare`/`TXoroshiro128Plus` in this repo — so nothing here regresses in
  practice, but it's worth a line in the commit message.
- **Fixture** `tests/data/bbs.csv` stays byte-for-byte unchanged at its current path — the
  test runner keys fixtures off a name string, not a unit path.
- **Every other file that needs updating** (grepped for `Holon.PRNG.BBS` / `TBlumBlumShub`):
  - `tests/test_bbs.dpr` — `uses` paths, `MakeBlumBlumShub`'s return type.
  - `samples/sample_all.dpr` — `uses` path; **and** `Show`'s parameter type
    (`procedure Show(AYear: Integer; const AName: string; APRNG: TCustomPRNG);` at line 44)
    must widen to `APRNG: TRNGEngine` — verified `Show`'s body only calls `.Next`/`.Free`,
    both on `TRNGEngine`, so this is a safe widening, not an overload. Without it,
    line 72's `Show(1986, 'Blum Blum Shub', TBlumBlumShub.Create(...))` stops compiling
    the moment BBS is no longer a `TCustomPRNG`.
  - `samples/sample_bbs.dpr`/`.dproj`/`.lpi` — unit path only, program body untouched.
  - `README.md` line 63 (unit/class table) and `GENERATORS.md`'s summary table + its
    `## Blum Blum Shub` section (currently says "a `TBitPRNG`" — becomes `TBitCSPRNG`).
  - `CLAUDE.md` — `TBitPRNG` bullet drops `TBlumBlumShub` (leaves only `TLFSR`); add a
    paragraph for `Holon.CSPRNG.*` parallel to the existing `Holon.LowDiscSeq.*` one;
    update the "Seed and range invariants" section's BBS bullets to the new unit path.

**Land this as its own verified step, separate from the hierarchy change**: move the
unit, re-parent, update every reference above, then re-run the full FPC suite again
(`test_bbs` must still pass against the untouched `bbs.csv`; `sample_all`/`sample_bbs`
must still build and run).

## The six new generators

General constructor principle: prefer **fixed-size array types**
(`array[0..31] of Byte`) over runtime-checked `TBytes` wherever the algorithm has one
canonical width, since Pascal enforces the length at compile time. Where an algorithm
genuinely supports more than one width (Salsa20/ChaCha20's key/nonce variants), use
overloaded constructors — the same pattern `TBlumBlumShub` already uses.

| Generator | Base | Shape | Constructor sketch |
| --- | --- | --- | --- |
| **Salsa20** | `TCustomCSPRNG` | MIXMAX-style block buffer (16 words/round) | `Create(const AKey: array[0..31] of Byte; ANonce, ACounter: UInt64)` + a `[0..15]`-key overload for the 128-bit variant |
| **ChaCha20** | `TCustomCSPRNG` | Same block-buffer shape, different quarter-round wiring | `Create(const AKey: array[0..31] of Byte; const ANonce: array[0..11] of Byte; ACounter: UInt32)` (IETF/RFC 7539) + a `(ANonce: UInt64; ACounter: UInt64)` overload for Bernstein's original layout |
| **Trivium** | `TBitCSPRNG` | No buffering — bit-at-a-time, like `TLFSR` | `Create(const AKey, AIV: array[0..9] of Byte)`; three NLFSRs as bit arrays for correctness over speed (mirrors this repo's existing "correctness first" bias); 1152 warm-up clocks discarded before first real output |
| **HC-256** | `TCustomCSPRNG` | No buffering — one word per step natively | `Create(const AKey, AIV: array[0..31] of Byte)`; two `array[0..1023] of UInt32` tables + a 4096-iteration setup pass per Wu's paper |
| **ISAAC** | `TCustomCSPRNG` | MIXMAX-style block buffer (256 words) | `Create(const ASeed: array[0..255] of UInt32)` (exact reference shape, for published-vector fixtures) + `Create(ASeed: UInt64)` convenience overload expanding via `SplitMix64` (statistical-check tier only — flag plainly in `GENERATORS.md` that this overload won't match any published vector) |
| **efiix** | `TCustomCSPRNG` | No buffering — one word per step | `Create(AS1, AS2, AS3, AS4: UInt64)` — four scalar params, matching the reference directly, same idiom as `TBlumBlumShub.Create(ASeed, P, Q)` |

`src/Holon.PRNG.MIXMAX.pas` is the direct template for the three block-buffered members
(Salsa20, ChaCha20, ISAAC): a `FBlock`/`FV`-style array, an `FIndex`/`FCounter`, a private
`GenerateBlock`/`Iterate` that refills it, and `Next` handing out one word at a time,
regenerating on exhaustion.

**Risk to flag plainly**: unlike the existing 26 (mostly hand-verifiable number-theoretic
constructs), these six are algorithmically dense enough that transcribing round wiring,
constants, or setup-pass iteration counts from memory is genuinely risky. Per CLAUDE.md's
own rule and this session's decision, every one of the six gets its spec fetched fresh
(not reconstructed from memory) and, wherever a reference C implementation is reasonably
available, diffed against it — the same discipline that pinned MIXMAX/LXM/RCB/PCG32.
Fetched material (RFC 7539, Bernstein's Salsa20 paper, the eSTREAM Trivium/HC-256
portfolio documents, Jenkins' ISAAC reference C + self-test vectors, Doty-Humphrey's
`efiix.cpp` from `MartyMacGyver/PractRand`) gets saved under
`/home/jim/git/randomness/docs/`.

## CSPRNG test/fixture strategy

**New `tests/Holon.CSPRNG.TestRunner.pas`**, structurally mirroring
`Holon.PRNG.TestRunner.pas` (same skip-header/parse/compare/`Halt(1)`-on-mismatch shape)
but split into a small family of runners grouped by fixture shape, since one universal
`(Seed, Param)` factory can't express these six — similar in spirit to
`Holon.LowDiscSeq.TestRunner.pas` already having two shapes (`RunAxisFixture` /
`RunPointStreamFixture`) for van der Corput vs. Halton:

1. `RunFixture` — `(Seed, Param, Value1..N)`, the existing shape retyped to
   `TCustomCSPRNG`. Covers **BBS** (unchanged fixture) and **ISAAC**'s `UInt64`
   convenience overload.
2. `RunFixture4` — `(S1, S2, S3, S4, Value1..N)`. Covers **efiix**.
3. `RunByteStreamFixture` — `(KeyHex, NonceHex, Counter, Value1..N)`, hex-decoded to
   `TBytes` via a `TBytes`-based convenience constructor overload added specifically for
   the harness. Covers **Salsa20** and **ChaCha20**.
4. `RunByteKeyIVFixture` — `(KeyHex, IVHex, Value1..N)`, no counter column. Covers
   **Trivium** (with `SampleBit`) and **HC-256**.

`SampleNext`/`SampleBit` get re-declared against `TCustomCSPRNG`/`TBitCSPRNG` in this new
unit (procedural types need an exact signature match, so the existing pair can't be
reused as-is). This introduces hex-encoded key/IV columns as new CSV vocabulary for
shapes 3–4, which is a one-time cost per new fixture *shape*, not a violation of "append
rows, don't edit the test program" — adding another published vector to an
already-shaped fixture is still just a new row.

## Delphi Win64 rollout (repo-wide)

Every `.dproj` in the repo (currently `<TargetedPlatforms>1</TargetedPlatforms>`, Win32
only, no `<Platforms>` block) gets Win64 added: `<TargetedPlatforms>3</TargetedPlatforms>`
plus the per-platform `PropertyGroup` blocks Delphi normally generates when a platform is
added via the IDE (`DCC_ExeOutput=..\out`, `DCC_UnitSearchPath=..\src` duplicated under a
`Condition="'$(Platform)'=='Win64'"` group). This applies to all 32+ existing test/sample
`.dproj` files and to every new one created for the six generators + relocated BBS (which
get Win64 declared from the start, not bolted on after).

Verify with the `delphi-remote-build` skill, e.g.:

```sh
remote-delphi-build.sh --config Debug --platform Win64 tests/test_mt19937.dproj
```

run across the whole suite (existing untouched generators first, to confirm the platform
addition itself doesn't break anything, then the new ones). This is mechanical and
independent of the architecture work above — it can proceed in parallel or be batched
separately.

## Delphi Linux — explicitly out of scope for verification

Per your answer: keep the new units strictly portable (same `{$IFDEF FPC}{$MODE DELPHI}
{$ENDIF}` + `{$Q-}{$R-}` discipline as everything else, no OS-specific constructs) so
they're likely to work under Delphi Linux64 later, but don't claim to have verified it —
no PAServer/Linux Delphi target is reachable from this environment or the
`delphi-remote-build` skill as it exists today. FPC-on-Linux (already fully exercised)
remains the actual Linux check this work gets. See the README-discrepancy note under
Context above.

## Rollout order

1. `Holon.RNG.Core.pas` + the two-line `Holon.PRNG.Core.pas` change → full FPC suite must
   pass unmodified.
2. BBS relocation (unit move, re-parent, every reference updated) → full FPC suite must
   pass again, `bbs.csv` untouched.
3. The six new generators, **one at a time**, each its own commit: fetch spec → unit →
   fixture (from the fetched reference, never from the new Pascal) → `.dpr`/`.dproj`
   (Win32+Win64 from the start) → the one new `TestRunner` helper shape it needs (if not
   already added by an earlier generator) → statistical check (mean, per-bit balance,
   repeated-output check, ~200k draws — this specifically matters for Trivium/HC-256/efiix,
   where a subtly wrong setup pass can still pass a short fixture) → `sample_all.dpr` entry
   → `GENERATORS.md` section (following the existing anchor-link pattern) → `README.md`
   rows. Suggested order by risk: **ISAAC** and **efiix** first (self-contained, closest to
   already-understood MIXMAX, no official-vector pressure for efiix), then **Salsa20**/
   **ChaCha20** (well-documented RFCs, easy reference vectors), then **Trivium** and
   **HC-256** last (bit-level NLFSR/S-box setup is the most failure-prone to transcribe).
4. Win64 added repo-wide across all `.dproj` (can interleave with step 3, or run after) →
   verified via `delphi-remote-build` for the existing suite first, then the new units.
5. `CLAUDE.md` gets the `Holon.CSPRNG.*` architecture paragraph, the "Adding a generator"
   checklist gets a note on the CSPRNG path for future additions, and the README
   Linux64 claim gets revisited per the Context note.

## Verification

- After step 1 and step 2: `for f in tests/test_*.dpr; do ...; done` per CLAUDE.md's
  Build & test section — zero regressions in the existing 26 generators.
- After each new generator in step 3: its own `test_<name>.dpr` passes against a
  fixture generated from an independent/reference source, plus the statistical check.
- After step 4: `delphi-remote-build` succeeds for `--platform Win64` across the test
  suite (spot-check a sample of the existing 26 plus all 7 CSPRNG members; full 32+
  sweep before calling the rollout done).
- `samples/sample_all` still builds and runs end-to-end under FPC after every step,
  since it's the one program that touches every generator at once.
