# FireMonkey PRNG Laboratory

Open **PRNGVisualizer.dproj** in Delphi with FireMonkey installed, select Win32
or Win64, and build/run. The form is created in Object Pascal; no `.fmx` file,
web browser, JavaScript engine, Python installation, or external package is
required. Units are resolved from `../../src`.

The sample follows the four views in `prng.html`, using the 26 generators
from `Holon.PRNG` and the repository's 22 LCG presets. The reference-links
section is intentionally omitted. Browser-only `Math.random` and Web Crypto
are replaced by the repository's reproducible generators. ISAAC and ISAAC-64
belong to the separate CSPRNG hierarchy and are not included in this sample.

- **Scatter:** consecutive pairs, with coordinates scaled to the generator's
  actual output range.
- **Bit Planes:** raw output bits, most significant at left, with per-bit
  frequency bars and a 50% reference line. The number of visible rows is
  limited by the viewport; it never silently resamples the stream.
- **3D Lattice:** consecutive triples. Drag to rotate, use the wheel to zoom,
  toggle auto-rotation, or reset the view. Find Lattice Planes searches small
  integer normals using up to 4,000 points and 256 projection bins. Its
  occupancy score is a visual heuristic, not a spectral or randomness test.
- **Step Trace:** Step / Step x10 execute actual generator statements and show
  their resulting values, plus integer, hexadecimal, binary and normalized
  outputs. The source pane contains Object Pascal extracted from `src`.

Seeds and parameters accept full UInt64 decimal values, `$hex`, or `0xhex`.
Edit the settings and press **Apply / restart sequence**. Selecting a generator
or preset also restarts the sequence. Switching views preserves the samples
and trace position. Reset restarts both from the same seed. Point counts are
limited to 1..60,000 to keep rendering and memory bounded.

The parameter caption explains its meaning for the selected generator. For
LCG, the preset fills the multiplier, increment, modulus, output shift and
output width fields; these displayed fields are authoritative when applying
custom values. For BBS, supply a modulus that is a product of Blum primes;
this sample does not perform primality testing. LFSR uses the repository's
32-bit Galois implementation; xorshift exposes the repository's three variants
rather than the HTML's arbitrary shifts. Algorithms and seeds can therefore
produce different sequences from the JavaScript demonstration.

## Building

The `.dproj` defines `PRNG_TRACE`. Generator observation calls are compiled
only when that symbol is set; ordinary library builds omit them. The observer
is attached only during a trace step. It reports assignments after destination
width truncation, without computing a second version of the algorithm. Loops
can report the same source statement repeatedly. Large batch refills display
the first 160 assignments and an omitted-count notice; the final output is
always shown. History is bounded to the most recent 12,000 lines.

The executable goes to `out/<Platform>/<Config>` with the other programs, and
its DCUs to the `dcu-trace` subfolder, apart from the untraced `dcu` ones. Perform a full Build when changing
`PRNG_TRACE` in other projects, so stale DCUs cannot mask the setting.

Example on the Windows compiler host:

```powershell
C:\tools\DelphiBuildDPROJ.ps1 -ProjectFile <repo>\samples\visualization\PRNGVisualizer.dproj -Config Debug -Platform Win64
```

To refresh source excerpts after editing generator methods, run from the repo:

```sh
python3 samples/visualization/generate_code.py
```

The checked-in `Visualization.Code.inc` makes this unnecessary for normal
Delphi builds.

## Regression checks

`tests/test_prng_trace.dproj` checks known xorshift intermediate values and
compares 5,000 observed and unobserved outputs per generator, including buffer
refill boundaries. It also checks the plotting scales and full UInt64 parsing.
The regular `tests/test_prng_all.dproj` checks independent expected fixtures;
run it both with and without `PRNG_TRACE` when changing observation points.

The model/trace checks also run with Free Pascal on Linux:

```sh
mkdir -p out/trace-dcu
fpc -B -dPRNG_TRACE -Fu./src -Fu./tests \
  -Fu./samples/visualization -FE./out -FU./out/trace-dcu \
  tests/test_prng_trace.dpr
./out/test_prng_trace
```

FireMonkey itself requires Delphi; FPC is used only for these non-UI checks.

For an unattended Windows rendering/interaction smoke check:

```powershell
PRNGVisualizer.exe --smoke-test C:\path\smoke-results.txt
```

This exercises all generators in the three plot modes, Step x10/reset, all LCG
presets, plane search, and input validation, then exits with status 0 on success
or 1 on failure. It writes a text report; it does not open a persistent window.

## Verified build

Verified with Delphi compiler 37.0 on the Windows build host, using
`C:\tools\DelphiBuildDPROJ.ps1`:

- `PRNGVisualizer.dproj`: Debug / Win32 and Debug / Win64, no compiler warnings,
  build exit code 0.
- Both executables passed the unattended smoke check for all 26 generators,
  all four views, trace stepping/reset, 22 LCG presets, plane search and input
  validation (exit code 0).
- `test_prng_trace.dproj`: Debug / Win64, 130,000 observed outputs matched their
  unobserved counterparts; known xorshift intermediate values also passed
  (exit code 0).

The isolated remote build copy is `C:\build\prng-pascal-fmx`. Executables are
under `out\visualization\Win32\Debug` and `out\visualization\Win64\Debug` in
that copy. These are automated rendering checks, not a manual visual review.
