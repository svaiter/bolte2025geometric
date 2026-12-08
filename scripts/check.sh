#!/usr/bin/env bash
# Full check of the formalization: build, forbidden tokens, no assumed-result instance in the conditional layer,
# axioms of the main theorems (conditional and unconditional forms).
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/env.sh
fail() { echo "FAIL: $*"; exit 1; }

echo "== build =="
lake build 2>&1 | grep -E "error|Build completed" || true
lake build >/dev/null 2>&1 || fail "build"
# `lake exe assumed` loads .olean files from the build directories: materialize them (cheap, local modules only).
LAKE_ARTIFACT_CACHE=false lake build >/dev/null 2>&1 || fail "build (materialized)"

echo "== forbidden tokens =="
SRC="Bolte2025Geometric Bolte2025Geometric.lean"
PAT='\b(sorry|admit|native_decide|implemented_by|extern)\b|^\s*(private\s+|protected\s+)?(axiom|unsafe|opaque)\b|set_option\s+debug\.'
SKIP='`[^`]*(sorry|admit|native_decide|axiom|unsafe|implemented_by|extern|opaque)|^[^:]+:[0-9]+:\s*(--|/-|\*)'
if grep -rnE "$PAT" $SRC | grep -vE "$SKIP" | grep -q .; then
  grep -rnE "$PAT" $SRC | grep -vE "$SKIP"; fail "forbidden token"
fi
if grep -rnE '^\s*(@\[[^]]*\]\s*)?(noncomputable\s+)?(scoped\s+|local\s+)?instance\s.*Assumed\.|attribute\s*\[[^]]*instance' $SRC; then
  fail "instance of an assumed result declared in the paper (only SVaiterLib.Assumed.Proofs may)"
fi
echo "none"

echo "== conditional layer: no instance of an assumed result in scope =="
LAKE_ARTIFACT_CACHE=false lake exe assumed --list --import Bolte2025Geometric | python3 -c '
import json, sys
bad = {c: v["instances"] for c, v in json.load(sys.stdin).items() if v["instances"]}
print("\n".join(f"{c}: {i}" for c, i in bad.items()) or "ok")
sys.exit(1 if bad else 0)' || fail "an instance of an assumed result is in scope in the conditional layer"

# check_axioms FILE: every `#print axioms` of FILE must report exactly the three standard axioms.
check_axioms() {
  local file="$1" out n
  out="$(mktemp)"
  # long names make Lean wrap the axiom list: join continuation lines (they start with a space)
  lake lean "$file" 2>/dev/null | awk '/^ /{printf "%s", $0; next} NR>1{print ""} {printf "%s", $0} END{print ""}' | tee "$out"
  n="$(grep -c '^#print axioms' "$file")"
  if grep -vE "depends on axioms: \[propext, Classical.choice, Quot.sound\]|^$" "$out" | grep -q .; then
    fail "unexpected axiom or error in $file"
  fi
  [ "$(grep -c 'depends on axioms' "$out")" = "$n" ] || fail "expected $n axiom reports from $file"
}
echo "== axioms of the main theorems (conditional layer; assumed results are class binders) =="
check_axioms scripts/CheckAxioms.lean
echo "== axioms of the proved assumed results and of the unconditional forms =="
check_axioms scripts/CheckAxiomsUnconditional.lean
for t in $(grep -oE '^theorem [A-Za-z0-9_]+' Bolte2025Geometric/Unconditional/Main.lean | awk '{print $2}'); do
  grep -q "^#print axioms Unconditional.$t\$" scripts/CheckAxiomsUnconditional.lean || fail "$t is not axiom-checked"
done
echo "OK: all listed theorems depend only on propext, Classical.choice, Quot.sound"
