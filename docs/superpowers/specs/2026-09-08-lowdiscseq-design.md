# Low-discrepancy sequences (van der Corput + Halton) — design

## Context

The user asked to add quasirandom / low-discrepancy sequence generators —
"Halton, Hammersley, Sobol, Poisson, van der Corput, etc." — to prng-pascal,
alongside its existing 26 `Holon.PRNG.*` pseudorandom generators.

**"Poisson" is out of scope for this work.** It doesn't belong to the
low-discrepancy sequence family at all (Halton/Hammersley/Sobol/van der Corput
are; Poisson-disk sampling and Poisson-process arrival sampling are different
technique families entirely, built on top of a randomness source rather than
being deterministic index-driven sequences). Dropped per the user's own
decision, to be revisited separately if still wanted.

Low-discrepancy sequences are structurally unlike this repo's existing
generators: deterministic by construction (the nth term of a sequence, not a
seeded stream), designed for even space-filling rather than statistical
randomness, and naturally real-valued in [0, 1) rather than spanning a 32-bit
unsigned range. They do not fit `TCustomPRNG`'s `Create(ASeed, AParam)` /
`Next: UInt32` contract, and this document's design deliberately does not try
to force that fit.

## Scope for this pass

**Van der Corput and Halton only.** Both have simple, well-known,
hand-verifiable reference values and need no embedded data tables.

**Explicitly deferred, not designed here:**
- **Sobol** — needs an embedded Joe & Kuo (2008) direction-number table and
  its own axis-generation primitive (XOR/direction-numbers, not radix
  inversion). The architecture below is deliberately shaped so Sobol's
  eventual composite point stream reuses `Holon.LowDiscSeq.Core.pas`'s
  `TQuasiRandomPointStream` unchanged — only a new `TSobolAxis` primitive
  needs writing when that work happens.
- **Hammersley** — its first coordinate is `i/N`, which requires a total
  point count `N` up front and produces a *fixed-size* point set. That is a
  structurally different shape from "call `NextPoint` forever," inherent to
  Hammersley's own definition, not an artifact of how Halton is built here.
  It will need its own class, though it can still reuse the `TVanDerCorput`
  primitive for its non-`i/N` coordinates.
- Scrambled / randomized QMC variants of any of the above.
- Converting the existing 26 `Holon.PRNG.*` generators to the lifetime model
  described below — see "Lifetime model" for why that's a separate project.

## Namespace: `Holon.LowDiscSeq.*`

Not `Holon.QRNG.*` — "QRNG" collides with "Quantum Random Number Generation"
in the wider field, a real ambiguity worth avoiding in a public namespace.
`LowDiscSeq` names the mathematical category directly, the same way `PRNG`
names its own category.

## Lifetime model: interfaces, scoped to this new family only

This family uses disciplined interface-based, reference-counted lifetime —
deliberately different from `Holon.PRNG.*`'s manual `Create`/`.Free` model.
This is **not** a reversal of the existing PRNG family's design (documented in
CLAUDE.md after a prior incident there): it applies only to this new,
separate class hierarchy, which never shares an instance with any
`TCustomPRNG`-derived type.

**The rule, stated precisely (the user's own formulation, which is more exact
than "avoid interfaces"):** a single object instance must never be reachable
through both a class-typed reference that gets `.Free`d and a refcounted
interface reference at the same time. A plain, wholly manual object with no
interface involved is fine; an interface-based, `TInterfacedObject`-descended
object accessed only through its interface type is fine; mixing the two
access paths on the *same instance* is the failure mode (a dangling-interface
bug: manually freeing the object leaves live interface references whose
eventual `_Release` fires against freed memory).

For this family: every concrete class (`TVanDerCorput`,
`TQuasiRandomPointStream`) descends from `TInterfacedObject`, is constructed
only via a factory function returning the interface type
(`IQuasiRandomSequence` / `IQuasiRandomPointStream`), and is never `.Free`d
anywhere in this codebase. The classes are declared normally in each unit's
`interface` section (not hidden in `implementation`) — enforcement is by
discipline (every call site types its variable as the interface), not by
making the concrete type inaccessible.

Converting the existing 26 PRNG generators to this same model is real,
separate, higher-risk work (regression risk across already-working,
fixture-validated code; touches every generator unit, test, and sample) and
is explicitly **not** part of this spec. It would apply the same precise rule
above, decided as its own design when undertaken.

## File layout

Mirrors DelphiCSPRNG's own `Interfaces` / `Provider.Base` / per-implementation
split:

- **`src/Holon.LowDiscSeq.Interfaces.pas`** — the only two interface types:
  - `IQuasiRandomSequence`: `function NextSample: Double;`,
    `property Index: UInt64 read GetIndex;` (how many samples produced so
    far / the n about to be produced — introspection, mirroring how other
    generators expose `State`).
  - `IQuasiRandomPointStream`: `function NextPoint: TQuasiRandomPoint;`
  - `TQuasiRandomPoint = array of Double;`
  - Both interfaces carry a GUID.
- **`src/Holon.LowDiscSeq.Core.pas`** — `TQuasiRandomPointStream` (implements
  `IQuasiRandomPointStream`; holds an array of `IQuasiRandomSequence`; each
  `NextPoint` call pulls one `NextSample` from every axis) and its factory,
  `function NewPointStream(const AAxes: array of IQuasiRandomSequence):
  IQuasiRandomPointStream;`. Not Halton-specific — this is what Sobol's
  future composite reuses unchanged.
- **`src/Holon.LowDiscSeq.VanDerCorput.pas`** — `TVanDerCorput` (implements
  `IQuasiRandomSequence`) and `function NewVanDerCorput(ABase: Integer = 2):
  IQuasiRandomSequence;`. Radix-inverts the index in `ABase`. Index starts at
  1 (n = 0 degenerates to 0.0, which QMC convention excludes).
- **`src/Holon.LowDiscSeq.Halton.pas`** — `function NewHaltonSequence(
  ADimensions: Integer): IQuasiRandomPointStream;`, backed by an embedded
  table of the first 100 primes (raises `Exception` if `ADimensions` exceeds
  the table), building one `NewVanDerCorput` axis per prime and handing them
  to `NewPointStream`.

None of these units need `{$Q-}{$R-}` — unlike the bitwise PRNG algorithms,
nothing here relies on silent unsigned wraparound. They do keep the standard
`{$IFDEF FPC}{$MODE DELPHI}{$ENDIF}` header for cross-compiler syntax.

## Fixture provenance and validation

Van der Corput base 2 and base 3 have universally known, exactly
hand-computable low-order terms (base 2: 0.5, 0.25, 0.75, 0.125, 0.625, ...;
base 3: 1/3, 2/3, 1/9, 4/9, ...) — published-vectors tier, the strongest this
repo's methodology recognizes. Halton's fixture is an integration check built
from those same values, since its first two axes literally *are* base-2 and
base-3 van der Corput — there is no independent math in the composite to
mis-validate.

**Fixture comparison uses a small epsilon, not exact equality.** Only base-2
values are exact in binary floating point; base-3 (and other non-power-of-2
bases) are not, the same way 1/3 is not exact in decimal.

## Testing

`tests/Holon.LowDiscSeq.TestRunner.pas` — a new harness, separate from
`tests/Holon.PRNG.TestRunner.pas`: no seed parameter (these are indexed, not
seeded), and epsilon-based comparison. `tests/test_vandercorput.dpr`/`.dproj`
and `tests/test_halton.dpr`/`.dproj` follow the existing per-generator
factory-function-plus-one-call shape. Fixtures at
`tests/data/vandercorput.csv` and `tests/data/halton.csv`.

## Samples

A new `samples/sample_lowdiscseq.dpr`, not folded into
`samples/sample_all.dpr` — that program's design assumes a uniform
`Next: UInt32` loop across every row, which this family doesn't share.

## Documentation

A new `LOWDISCSEQ.md`, mirroring `GENERATORS.md`'s structure (a summary
table, a validation-methodology section, per-sequence detail sections) rather
than folding into `GENERATORS.md`/`README.md`'s PRNG-specific tables — these
are not pseudorandom generators and a table framed around "First proponents"
of PRNGs isn't the right home for them. `README.md` gets a short pointer
section, not full integration into its existing master table.

## Out of scope (explicit)

- Sobol, Hammersley, any Poisson-family technique.
- Scrambled/randomized QMC variants.
- Converting `Holon.PRNG.*`'s existing 26 generators to interface-based
  lifetime.
