#!/bin/bash
# Same tests as test-all.sh, but with the RTL slice supplied by the DelphiRTL library
# (a fork with Island additions: https://github.com/jimmckeeth/DelphiRTL-oxygene)
# instead of this folder's SysUtils.pas / Classes.pas shims. Needs DRTL_FX, the path
# of the built Delphi.fx, e.g.
#   cd DelphiRTL/Source && ebuild DelphiRTL.elements --targets:Island.Linux \
#     --setting:Architecture=x86_64 --output-folder:/tmp/drtl
#   DRTL_FX=/tmp/drtl/Ubuntu/x86_64/Delphi.fx ./test-all-drtl.sh
set -u -o pipefail
: "${DRTL_FX:?set DRTL_FX to the built Delphi.fx}"
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
cd "$here" && mkdir -p gen
fail=0
for p in test_prng_all test_prng_provider test_prng_streams test_prng_optimizations \
         test_isaac test_isaac64 test_vandercorput test_halton test_prng_trace "$@"; do
  [ "$p" != test_prng_all ] && python3 dpr2unit.py "$root/tests/$p.dpr" "gen/$p.pas" "gen/Main_$p.pas"
  proj="$p.drtl.elements"
  python3 - "$p.elements" "$proj" "$DRTL_FX" "$p" <<'PY'
import sys,re
src,dst,fx,name=sys.argv[1:]
s=open(src).read()
s=re.sub(r'\s*<Compile Include="(SysUtils|Classes)\.pas" />','',s)
s=s.replace('<Compile Include="Holon.TestData.pas" />','<Compile Include="drtl-stubs-sysutils.pas" />\n    <Compile Include="drtl-stubs-classes.pas" />\n    <Compile Include="Holon.TestData.pas" />')
s=s.replace('<DelphiCompatibility>True</DelphiCompatibility>','<DelphiCompatibility>True</DelphiCompatibility>\n    <DefaultUses>RemObjects.Elements.RTL.Delphi</DefaultUses>')
s=s.replace('    <Reference Include="Elements" />','    <Reference Include="Elements" />\n    <Reference Include="Delphi"><HintPath>%s</HintPath></Reference>'%fx)
s=s.replace('<OutputPath>..\\..\\out</OutputPath>','<OutputPath>..\\..\\out\\drtl</OutputPath>')
open(dst,'w').write(s)
PY
  bin="$root/out/drtl/Ubuntu/x86_64/$p"
  rm -f "$bin"
  ebuild "$proj" --output-folder:"$root/out/drtl" 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -E "^E:|failed"
  if [ -x "$bin" ] && (cd "$root" && "$bin" | tail -2); then echo "[ok] $p"; else echo "[FAIL] $p"; fail=1; fi
done
exit $fail
