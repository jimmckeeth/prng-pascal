# Oxygene / Elements: findings from porting a Delphi PRNG library

This is a report for RemObjects, written while porting [prng-pascal](../../README.md)
(26 pseudorandom number generators and a name-keyed provider, about 3,600 lines of
Object Pascal that builds unchanged under Free Pascal and Delphi 13) to Oxygene on
the Island back end. The port works: on Linux x86_64 every generator matches its
reference fixtures and 390 pinned long-stream digests, and on Windows x86_64 and Windows i386 all 26 generators produce
the same first 100,000 draws as FPC and Delphi (a checksum compared across all six
builds).
Most of what follows is therefore friction, not blockers, but a few items cost real
time and one is a measurable performance problem.

Unless marked 3169, everything below was reproduced with **Elements 14.0.0.3165 (develop, 20261204)**,
`ebuild` on Fedora Linux x86_64 (Island SDK `Ubuntu 2.19`) and on Windows 10
(Island SDK `Windows 10.0.22000.0`, i386 and x86_64), with
`DelphiCompatibility=True` and `Mode=Island`. Sources referenced are in this
repository; paths are relative to the repo root.

**Which libraries this uses.** Two things to know before trying to reproduce anything:

* **It does not use the Delphi SDK.** The Delphi SDK route (`Island.DelphiSupport`,
  `Delphi.rtl`) does not work for this code; [section 5](#5-the-delphi-dcu-route-island--delphi-rtl)
  says why. Projects that Water converts from a `.dproj` take that route and will not build.
* **It can use a modified Elements RTL2.** The modified version is the `prng-compat` branch of
  <https://github.com/jimmckeeth/ElementsRTL2>, a fork of `remobjects/RTL2`, and
  [section 7](#7-recheck-on-3169-with-rtl2) lists what differs. `test_rtl2.py` builds against it.
  The `.elements` projects here, and all the benchmark figures, use the stock `Elements.fx`
  plus the shim units in this folder instead.

Contents: 

* [1. Performance](#1-performance-interface-calls) 
* [2. Compiler and language issues](#2-compiler-and-language-issues) 
* [3. Library and platform gaps](#3-library-and-platform-gaps) 
* [4. Tooling](#4-tooling-and-packaging) 
* [5. The Delphi-DCU route](#5-the-delphi-dcu-route-island--delphi-rtl) 
* [6. What worked well](#6-what-worked-well)
* [7. Recheck on 3169, with RTL2](#7-recheck-on-3169-with-rtl2)

---

## 1. Performance: interface calls

**This is the one performance finding.** Calling a method through an interface
reference is about 4 ns slower than calling it through a class reference, on the
same CPU, on both Linux and Windows. FPC and Delphi show no difference between
the two.

Reproduce with [`samples/algos/bench_calls.dpr`](../../samples/algos/bench_calls.dpr)
(xorshift32, ns per draw; AMD Ryzen 5 3600; the same program builds under FPC):

| path | FPC 3.2.2 (Linux) | Oxygene (Linux) |
|---|---|---|
| recurrence inline in the loop | 1.55 | 1.54 |
| class-typed reference, virtual call | 3.22 | 3.23 |
| interface reference | 3.22 | **7.21** |

The class-reference call costs the same in both compilers, so code generation of
the generator itself is not the issue; the extra ~4 ns is entirely in how the
interface call is made.

### What the generated code does

Disassembling the timed loop (`objdump -d` on the Linux binary) shows that an
interface call is not a fixed itable slot. Each call is an indirect call into a
generated per-class dispatcher, with the method's hash, the interface's RTTI
pointer and the object as arguments:

```asm
mov   edi, 0xe8278312         ; hash of IPRNG.Next
mov   rsi, <_rtti IPRNG>
mov   rdx, <object>
call  QWORD PTR [r13+0x0]     ; r13 = [vtable + 0x18]: the dispatcher
```

and the dispatcher (`$u6` in this binary) is:

```asm
push  rax
mov   r10, rdx
mov   r11d, 7
mov   eax, edi
xor   edx, edx
div   r11d                    ; hash % 7, a real 32-bit divide
cmp   edx, 5
je    ...
call  __abstract
...
lea   rax, [_rtti IPRNG]
cmp   rsi, rax                ; compare interface RTTI pointer
jne   ...                     ; else: movaps/pxor/ptest of the interface GUID
mov   rdx, r10
pop   rax
jmp   $u8                     ; per-interface stub, which makes the vtable call
```

So each call pays a data-dependent integer `div`, a
chain of compares, and two jumps before the real call.

### Suggestions

- The divisor is a compile-time constant (7) and the dividend is a value already
  known at the call site (the method hash is an immediate). The hash could be
  reduced at compile time, or, if the reduction has to be at run time, it
  should be a multiply-shift rather than `div`. It looks as if these thunks do
  not go through the same LLVM optimization as ordinary code (the divisor is
  loaded into a register and then divided by, which LLVM at `-O1` and above
  would not leave in place).
- Better still, a call through an interface whose static type is a single
  interface could use a direct itable offset, as Delphi and FPC do, keeping the
  hash dispatcher for the cases that need it (interface-to-interface casts,
  `IInvokable`-style dynamic dispatch).
- When the class of the object behind the interface is known (a variable assigned
  from `TFoo.Create` and used before it escapes), the call could be devirtualized.

### How it shows up

The library hands out generators as `IPRNG` (`Holon.PRNG.Provider`). Every call
to `Next` through that interface costs the dispatch above, so on the cheap
generators (xorshift, SplitMix, PCG: 2-4 ns of real work) Oxygene reports about
7 ns where FPC reports about 3 ns. Across all 26 generators on the same CPU
(`samples/algos/bench_prng.dpr`, geometric mean of ns per draw):

| | FPC Linux64 | Oxygene Linux64 | Delphi 13 Win64 | Oxygene Win64 |
|---|---:|---:|---:|---:|
| class-typed `Next` | 4.69 | 4.60 | 5.81 | 6.04 |
| `IPRNG.Next` | 4.88 | 9.14 | 6.17 | 11.18 |
| `IPRNG.Fill` (1024 per call) | 4.78 | 4.66 | 5.97 | 5.82 |

Called through a class, Oxygene is level with FPC and Delphi (ratios 0.98 and
1.04); through an interface it is 1.87 and 1.81 times slower. FPC and Delphi pay
4-6% for an interface call over a class call, Oxygene about 99% (Linux) and 85%
(Win64). The full per-generator tables, and the 32-bit results, are in the
[benchmark section of README.md](README.md#benchmark). For fairness: on Win32
Delphi's interface calls are also slow (2.9 times its class call, against
Oxygene's 1.6), so Oxygene is ahead there.

The three-way comparison also shows that the generators' own code is as good as
FPC's and Delphi's, and better on Win32; the interface dispatch is the single
outlier.

### Workaround used

`IPRNG` gained a bulk method, `Fill(var ABuffer: array of UInt32)`, so that a
caller who wants many values pays one dispatch per buffer instead of one per
value. Its default implementation is a loop over the virtual `Next`, and it
recovers the whole gap: the `Fill` row above is within 4% of the class-typed row
on every platform. It is a fine workaround for this library, but it only helps
callers who want values in bulk; code that holds an interface and calls a method
once per use still pays for the dispatch.

### 64-bit division and remainder on i386

A second, smaller performance gap, on Win32 only. Blum Blum Shub's modular
multiply (`src/Holon.PRNG.BBS.pas`, `MulMod`) uses UInt64 `mod` in its inner loop.
On i386, class-typed `Next`:

| | Delphi 13 Win32 | Oxygene Win32 |
|---|---:|---:|
| BBS (ns per 32-bit draw) | 252 | 780 (3.1x slower) |

Everything else on Win32 is level or better for Oxygene (14 of 26 generators
faster, 7 within 10%, 5 slower; geometric mean 18% faster), so this looks specific
to 64-bit `div`/`mod` on i386, which both compilers have to implement as a runtime
helper. I did not look at the helper itself; it may be worth checking whether it
is a generic division loop where Delphi's uses the hardware `div` for the common
case of a 64-bit dividend that fits a 32-bit quotient. BBS is the only generator
where it dominates. Reproduce with `samples/algos/bench_prng.dpr` (the `bbs` row).

---

## 2. Compiler and language issues

### 2.1 A `program` does not accept routines with a local `var` section

A routine with its own `var` block inside a Delphi-style `program` is not
recognised as having a body:

```pascal
program t;
function F(const S: string): Boolean;
var
  i: Integer;
begin
  i := 1;
  Result := i = 1;
end;
begin
  Writeln(F('a'));
end.
```

```
E: period (.) expected, got semicolon (;)                      (t.pas line 8: the end; of F)
E: Implementation for method "function F(S: string): Boolean" is missing
```

The parser takes `var i: Integer;` after the header for a program-level variable
and the following `begin ... end;` for the main block. The same routine inside a
unit's `implementation` section compiles fine, and so does a program routine with
no local `var`. This affected nearly every test program here (they have helper
routines with locals), so the port converts each `program` into a unit with a
generated `Main` (`src/oxygene/dpr2unit.py`). The second message is
misleading: the implementation is there.

*Expected:* in `DelphiCompatibility` mode, `program` should parse a routine
header followed by `var` and `begin` as a routine with a body, exactly as in
Delphi and FPC.

### 2.2 `{$APPTYPE CONSOLE}` is an error

```
E: Unknown compiler directive "APPTYPE"
```

`{$APPTYPE CONSOLE}` is on nearly every Delphi console program. In
`DelphiCompatibility` mode it could be accepted and ignored (an Island
`Executable` is already a console program). The same applies to other Delphi
directives that have no meaning here; it would be more useful as a warning.

### 2.3 Unit `initialization` sections do not run for unreferenced units

A unit that is in the project's compile list but is not named in any other unit's
`uses` has its `initialization` section silently not run. A test unit whose
`initialization` held the whole test body built cleanly and printed nothing; no
diagnostic. Delphi runs the initialization of every unit in the program, and
programs commonly rely on it for self-registration. Either run them, or warn when
a unit in the project is unreferenced and has an `initialization` section.

### 2.4 Inline `array of record` constant: Windows link error, Linux fine

```pascal
const
  Params: array[0..25] of record
    Name: string;
    Seed: UInt64;
  end = ( (Name: 'a'; Seed: 1), ... );
```

builds and runs on Linux but fails to link on Windows (both i386 and x86_64):

```
E: undefined symbol: __rtti_t6_$anon$        (i386)
E: undefined symbol: _rtti_t6_$anon$         (x86_64)
```

Naming the record type (`TParam = record ... end;`) fixes it. The anonymous
type's RTTI symbol is referenced but not emitted. Same source, different result
per platform, and the failure is at link time rather than compile time.

### 2.5 `Writeln` with several arguments, and a few Delphi routines, are missing in Delphi-compatibility mode

`Writeln('Error: ', E.Message)` and `Writeln(E.ClassName, ': ', E.Message)` fail
with `No overload with N parameters, expected 1`. Delphi's `Writeln` accepts any
number of arguments of any printable type, and `Writeln(a, b)` is very common in
console programs. Likewise `Exception.CreateFmt`, `Free`, `ClassName`, `Format`,
`IntToStr`, `SameText`, `Trim`, `Copy`, `FillChar`, `Halt`, `Abs` on floats, `Low`/`High` with
Delphi casing, `TStringList`, `TInterfacedObject`, `TArray<T>`, `StrToInt` and
`StrToFloat` had to be supplied by a shim unit (`src/oxygene/SysUtils.pas`,
`Classes.pas`). I understand the Delphi RTL is out of scope for the Island
back end, but a small `DelphiCompatibility` shim of exactly these, shipped with
the product, would let a lot of ordinary Delphi code compile as-is.

### 2.6 Case-mismatch warning noise

`DelphiCompatibility` mode accepts Pascal's case-insensitivity but still warns on
every identifier whose case differs from Oxygene's built-ins, 93 warnings for
this codebase alone:

```
W: Case for identifier "Assigned" does not match original case "assigned"
```

In a case-insensitive Pascal dialect this is not a defect, so it is only noise
there. It could be suppressed when `DelphiCompatibility` is on.

Workaround used: `<WarnOnCaseMismatch>False</WarnOnCaseMismatch>` in every project here. With it, and
a few real fixes, the solution builds with no warnings or hints. It should also keep Water from
rewriting the shared sources to match, but that has not been tried in the IDE.

### 2.7 `FillChar` and untyped `var` parameters

Island has no untyped `var` parameters, so `FillChar(LSeed, SizeOf(LSeed), 0)` on a
fixed array cannot be written generically; the shim had to overload it for each
array shape. (An `array` is zero-initialised in Oxygene anyway, so the call is
redundant here.) Noted for completeness; not a request.

---

### 2.8 A long chain of `+` overflows the compiler's stack (3169)

`EBuild` died with `Stack overflow.` and no error message while compiling `ResultsToJSON` in
`samples/benchmark/cli/Holon.PRNG.Bench.Report.pas`, which built its header in one expression
of 86 string `+` operators. The trace repeats `GenerateCallExpression`, `GenerateExpression`
and `CallMethod` once per operator.

- It is intermittent: the same sources built in some runs and crashed in others.
  With `DOTNET_TieredCompilation=0` the one run tried succeeded, so the stack used
  probably depends on how far .NET has optimised the compiler's own code.
- Workaround used: the expression is split into several statements.
- Suggestion: generate a left-leaning chain in a loop, or report an error naming the line.

## 3. Library and platform gaps

### 3.1 No reliable way to find the running executable's path

- `Environment.GetCommandLineArgs` omits `argv[0]` (it holds only the arguments),
  unlike Delphi's `ParamStr(0)`.
- `Environment.GetCommandLine` crashed the process (SIGSEGV, exit 139) on Linux.
- `Environment.ApplicationPath`, `Environment.TickCount` do not exist in Island.
- I also saw `GetCommandLineArgs[0]` succeed with no arguments in one build (a
  `program` entry) and throw `IndexOutOfRangeException ... array is empty` in
  another (a `Main` method), for what looked like the same call. I did not isolate
  the difference.

The test harness locates fixture files relative to the executable, so I ended up
falling back to the working directory. A cross-platform "path of this executable"
would help.

### 3.2 `ToLowerInvariant` on Island: link error

Calling `String.ToLowerInvariant` with `Elements` referenced builds, then fails
to link:

```
E: undefined symbol: mi_t9__1sLocale3__d_np_e_am_1_0_12_p_v_p_u16_p_i32_p_i32_am_1_0_12_p_a___nb
```

An API that compiles but cannot link is unfriendly; the locale code is not in the
default link set for Island, but nothing says so at compile time.

### 3.3 `RemObjects.Elements.System.Random` has no usable members

`new RemObjects.Elements.System.Random` compiles, but `Next`, `NextInt`,
`NextDouble` and several other plausible names are all rejected (`No member ...`).
`RemObjects.Elements.RTL.Random` (`NextInt`, `NextInt(range)`) works. If the first
is internal, it may not need to be visible; if it is meant to be public, it has no
discoverable surface.

---

### 3.4 Smaller surprises met porting the benchmark and trace test

- A method named `Result` clashes with the `result` keyword.
- Strings are 0-based; a unit written with Delphi's 1-based `S[i]` throws
  `IndexOutOfRangeException` at runtime, not at compile time.
- A string field that was never assigned is `nil`, not `''`, so `Excerpt <> ''` or
  `Pos(...)` on it raises a `NullReferenceException`.
- `File.ReadText('/proc/cpuinfo')` returns an empty string (the reported size is 0);
  `FileStream` reads it.
- `NativeInt(obj)` reinterprets the object reference rather than unboxing it; only `as`
  unboxes.
- `Console` has no stderr. `Environment.GetEnvironmentVariable` does not exist (the
  `EnvironmentVariable['X']` indexer does).
- A global with an initializer (`GCached: Boolean := False`) is not initialized if unit
  initialization does not run.
- `{$IF CompilerVersion ...}` fails to parse.
- Internal error "Invalid cast record" in LLVM codegen: in RemObjects' DelphiRTL library (tried before RTL2),
  `result := <implicit String to DelphiString conversion>` inside `UpperCase` crashes
  the compiler. `result := S; result.fData := S.fData.ToUpper;` builds.
- **Open-array parameter that is not the first parameter gets a wrong length (Island,
  `DelphiCompatibility`).** In a library, `function F(const A: Integer; const B: array of Object)`
  sees `length(B)` as garbage (5 for a 2-element array, 9 for 2 or 3) and the elements are
  unusable (a later `ToString` jumps through a null vtable slot, `is`/`as` crash in
  `__isinst`). With the array first, or with a named type (`type TArgList = array of Object;`)
  it is correct. Cost a day: every symptom looked like a boxing or reflection bug. The caller
  and callee both mangle the signature as `..._open_a_o`, so it looks like a disagreement
  over the (pointer, length) pair when other parameters precede it.
- On Windows, `File.WriteText` with an absolute path using forward slashes
  (`prng_bench --json C:/temp/x.json`) ends the process with no message and writes nothing.
  `C:\temp\x.json` and relative paths work.

## 4. Tooling and packaging

- **`EBuild-linux-x64`** and the other native launchers in the zip distro and in the
  Flatpak (`/app/earth`) are not executable (`Permission denied`); only
  `dotnet EBuild.dll` works. `install.sh` creates `/usr/local/bin/ebuild` as
  `dotnet exec .../EBuild.dll`, which then needs a .NET 10 runtime; without one the
  only symptom is `You must install or update .NET to run this application`.
  Stating the required runtime version in the distro's readme would save a step.
- **Flatpak** `com.remobjects.earth` does not put any compiler on `PATH`, and
  `/tmp` inside the sandbox is private, so project files have to live under `$HOME`
  (the `host` filesystem permission covers it, but nothing says so).
- **`--output-folder`** places the binary in `<folder>/Ubuntu/x86_64/` for Linux
  builds. I also saw it produce a flat `<folder>/<name>` once and could not
  reproduce what decided it; a flag documenting the layout (or
  `--output-folder-uses-...` defaults that are explicit in `--help`) would help.
- The error `Could not find a "Main" method in this project` appears when a unit
  is compiled as the only source with no `program`; an `initialization`-only unit
  has no entry point to run it (see 2.3).

---

## 5. The Delphi-DCU route (Island + Delphi RTL)

I also tried building against the real Delphi 13 RTL via `ebuild --import-delphi`
and `Delphi.rtl.fx`, since the sources are Delphi. Notes:

- On a **Linux** host `ebuild --import-delphi rtl.dcp` prints `Importing rtl.dcp
  (Delphi 13 Windows-x86_64)`, exits 0 and writes nothing. On **Windows** it
  writes `Delphi.rtl.fx` beside the `.dcp`. Failing with a message on Linux would be
  clearer than succeeding silently.
- With the import, units appear as `Delphi.System.SysUtils`, `Delphi.System.Classes`,
  `Delphi.System.TInterfacedObject`, so ordinary `uses SysUtils` does not resolve;
  the compiler hints the right name (`did you mean "Delphi.System.TInterfacedObject"?`)
  but nothing maps the Delphi unit names.
- An interface declared with no explicit parent was an Island interface and a
  class descending from the Delphi `TInterfacedObject` was a Delphi class;
  combining them gave `Type "TCustomPRNG" has a different class model than "IPRNG"
  (Delphi vs Island)`. Declaring `IPRNG = interface(IInterface)` with `uses
  Delphi.System` fixed it.
- `raise Exception.Create(...)` with the Delphi `Exception` fails:
  `Type mismatch, cannot assign "Delphi.System.SysUtils.Exception" to "Object"`.
  This made the Delphi-RTL route unusable for any code that raises.
- `'text' + IntToStr(x)` fails (`cannot find operator to evaluate "String" +
  "Delphi.System.UnicodeString"`); `Exception.CreateFmt(fmt, [x])` fails
  (`Parameter 2 is "<array literal>", should be "array of Delphi.System.TVarRec"`),
  with a second error that a type is `defined in an unreferenced assembly (Island)`
  even though `Island` is referenced.

I stopped there and used plain Island with a shim instead.

### 5.1 Projects converted by Water: no Delphi 13 support (3169)

Opening a Delphi `.dproj` in Water produces an `.elements` project with
`<DelphiSDK>Delphi</DelphiSDK>` and references to `Island.DelphiSupport` and `Delphi.rtl`.
`Delphi` there means the newest installed version, here 13, and every project in the group fails:

```
W: Delphi support folder for Delphi 13 was not found at '...\EBuild\Delphi Support\Delphi 13'.
E: Reference 'Island.DelphiSupport' could not be resolved for target 'Windows' (Island Windows i386).
E: Reference 'Island.DelphiSupport' could not be resolved for target 'Linux' (Island Linux x86_64).
```

- At first, support files were installed only for Delphi 10.2, 10.3 and 11.
- Setting `<DelphiSDK>Delphi 11</DelphiSDK>` resolves the references, but the code still does not
  compile: the converted project lacks units it needs (`Holon.PRNG.Interfaces`, for one), and
  there are errors such as `Method has no result`. I did not pursue it further, given the class
  model and `Exception` problems above.
- With a `Delphi 13` support folder installed the references resolve, and the conversion then fails
  on the sources: `equals (=) expected, got open parenthesis` and `period (.) expected` in the
  `.dpr` (see [2.1](#21-a-program-does-not-accept-routines-with-a-local-var-section)), and
  `Unknown namespace "Holon.PRNG.BBS" in uses list` for every unit that Delphi would find through
  the search path, because the converted project lists only the files named in the `.dproj`.
- Water also rewrote the case of identifiers (`Inc` to `inc`) and added a byte order mark in 30 of
  the shared source files. The changes are harmless, but they show up in `git status`.
- The missing folder is only a warning, and the error that follows does not mention the Delphi
  version. An error naming the supported versions would have saved time.

Use `prng-pascal-oxygene.sln` in the repo root instead. Its projects reference no Delphi library.

---

## 6. What worked well

- **Delphi syntax in `DelphiCompatibility` mode** handled this codebase's `unit`/
  `interface`/`implementation`, classes, `var` arguments at call sites, `= nil`
  initializers, `NativeUInt(Self)` casts, constant record arrays and procedural
  types, `{$IFDEF}`/`{$I}` includes, with only the RTL gaps above.
- **Arithmetic is correct and fast.** Unsigned 32- and 64-bit wraparound is silent
  and exact, including on i386 where 64-bit multiply has to be synthesized. All
  26 generators agree with FPC and Delphi on the first 100,000 draws on all three
  platforms, and with 390 independent long-stream digests on Linux.
- **Direct-call speed matches FPC and Delphi.** With class-typed calls the 26
  generators run at 0.98 of FPC's time on Linux64 and 1.04 of Delphi's on Win64.
- **i386 code quality is good.** On Win32 the same figure is 0.82 of Delphi 13's;
  the largest wins are on 64-bit-heavy generators (Squares 7.6 ns against 23,
  SWB 4.0 against 11.8, LXM 10.5 against 21.7), apart from the BBS division case
  above.
- **Cross-platform consistency:** the same project, changing only `SubMode` and
  `Architecture`, built for Linux x86_64, Windows x86_64 and Windows i386.
- The error messages are generally precise and the `did you mean` hints
  were right most of the time.

---

## 7. Recheck on 3169, with RTL2

The shim's Delphi routines were ported into RTL2 (`Elements.fx`) as an opt-in namespace, and
the items above were probed again with **Elements 14.0.0.3169** on Windows 11, for Windows and
Linux x86_64. The small Linux probes for this table were built only, not run.

The modified RTL2 differs from `remobjects/RTL2` in these ways:

- `DelphiCompatibility.pas` is new: the namespace `RemObjects.Elements.RTL.DelphiCompatibility`,
  for Island on Windows and Linux only. It holds `Format`, multi-argument `Writeln`, the
  number and string routines, `TStringList`, `TInterfacedObject`, `Exception.CreateFmt` and the
  rest of what `SysUtils.pas` and `Classes.pas` here supply. Nothing changes for code that does
  not use the namespace.
- `Convert.TryToUInt64` and `Convert.TryToUIntPtr` are fixed (7.3).
- All of it has tests in RTL2's `Test` folder.

They are proposed upstream in [remobjects/RTL2#14](https://github.com/remobjects/RTL2/pull/14).

These changes are not in the `Elements.fx` that ships with the compiler, so `test_rtl2.py` needs
one built from that branch. All nine test programs pass with it on Windows x86_64 and i386.
On Linux x86_64 (Ubuntu 24.04) they pass with the new unit built as its own library against the
stock `Elements.fx`, because of 7.1. The `Convert` fixes were not run there.

| item | 3169 |
|---|---|
| 2.1 `program` routine with a local `var` | still fails |
| 2.2 `{$APPTYPE CONSOLE}` | still an error |
| 2.3 `initialization` of an unreferenced unit | still silently skipped |
| 2.4 inline `array of record` constant | still fails to link on Windows, builds for Linux |
| 2.5 `Writeln` with several arguments | still missing; the RTL2 namespace supplies it |
| 3.1 `GetCommandLineArgs` omits the program | still so; `GetCommandLine` works on Windows, Linux not checked |
| 3.2 `ToLowerInvariant` | still fails to link on Linux; links and works on Windows |
| 3.4 open array that is not the first parameter | not reproduced in a small library and caller on Windows; the named-type workaround is kept |

New in this round:

### 7.1 A locally built Linux `Elements.fx` does not link

Any Linux program that references an `Elements.fx` built from RTL2's own sources, with no
changes, fails with the undefined `Locale` symbol of 3.2. The `Elements.fx` that ships with the
compiler links, so only programs that call the locale-aware routines hit 3.2 there. The effect
is that a change to RTL2 cannot be tested on Linux the normal way.

### 7.2 Untyped one-character constant from a library: internal error on Linux

```pascal
// library
const LB = #10; public;
// program that references the library
var s: String := 'q' + LB + 'z';
```

```
E: Internal error: RemObjects.Elements.Code.VariantException: Type Mismatch
```

`const LB: String = #10` builds, and so does the untyped form when it is in the same project.
On Windows the constant was `#13#10`, which is not affected. This is what stopped `test_prng_trace` from building
for Linux, through `sLineBreak`.

### 7.3 `Convert.TryToUInt64` and `TryToUIntPtr` in RTL2 rejected more than eight digits

They returned `nil` for `123456789`. Both are fixed on the `prng-compat` branch.
