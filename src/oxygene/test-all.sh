#!/bin/bash
# Builds and runs the Elements test projects on Linux64 (extra project names may
# be passed as arguments). Test programs are converted to units first; see
# dpr2unit.py. Binaries are run from the repo root, where TestDataPath looks.
set -u -o pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
cd "$here" && mkdir -p gen
fail=0
for p in test_prng_all test_prng_provider test_prng_streams test_prng_optimizations \
         test_isaac test_isaac64 test_vandercorput test_halton test_prng_trace "$@"; do
  [ "$p" != test_prng_all ] && python3 dpr2unit.py "$root/tests/$p.dpr" "gen/$p.pas" "gen/Main_$p.pas"
  bin="$root/out/Ubuntu/x86_64/$p"
  rm -f "$bin"
  ebuild "$p.elements" --targets:Linux --output-folder:"$root/out" 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -E "^E:|failed"
  if [ -x "$bin" ] && (cd "$root" && "$bin" | tail -2); then echo "[ok] $p"; else echo "[FAIL] $p"; fail=1; fi
done
exit $fail
