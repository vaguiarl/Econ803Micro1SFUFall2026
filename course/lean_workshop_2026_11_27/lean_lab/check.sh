#!/usr/bin/env bash
set -euo pipefail
lab_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
mode="${1:---setup}"
if [[ "$mode" != "--setup" && "$mode" != "--submission" && "$mode" != "--lindahl-garp-submission" && "$mode" != "--boundary-submission" ]]; then
  echo "Usage: ./check.sh [--setup|--submission|--boundary-submission|--lindahl-garp-submission]" >&2
  exit 2
fi
env_dir="${WORKSHOP_LAKE_ENV:-$lab_dir}"
course_env="$lab_dir/../../../formal"
if [[ -z "${WORKSHOP_LAKE_ENV:-}" && ! -d "$lab_dir/.lake/packages/matheconlib" && -f "$course_env/lean-toolchain" ]]; then
  if cmp -s "$lab_dir/lean-toolchain" "$course_env/lean-toolchain" && [[ -d "$course_env/.lake/packages/matheconlib" ]]; then
    env_dir="$(cd "$course_env" && pwd)"
  fi
fi
if ! cmp -s "$lab_dir/lean-toolchain" "$env_dir/lean-toolchain"; then
  echo "The selected Lake environment uses a different Lean toolchain." >&2
  exit 1
fi
python3 - "$lab_dir" "$env_dir" <<'PY'
import json, pathlib, re, sys
root = pathlib.Path(sys.argv[1])
manifest = json.loads((pathlib.Path(sys.argv[2]) / 'lake-manifest.json').read_text())
pins = {p['name']: p.get('rev') for p in manifest['packages']}
if pins.get('matheconlib') != 'e32922f1c700f7a0f2571e6cf13a1be5fd5adbe5':
    raise SystemExit('The selected environment has a different MathEconLib revision.')
for p in sorted(root.glob('*.lean')):
    if re.search(r'\b(sorry|admit|axiom)\b', p.read_text()):
        raise SystemExit(f'Forbidden proof placeholder or custom axiom in {p.name}')
PY
cd "$env_dir"
build_dir="$lab_dir/.lake/workshop-check"
mkdir -p "$build_dir"
run_lean() {
  lake env bash -c 'export LEAN_PATH="$1:${LEAN_PATH:-}"; shift; exec lean "$@"' _ "$build_dir" --root="$lab_dir" "$@"
}
run_lean -o "$build_dir/HouseholdSupplied.olean" "$lab_dir/HouseholdSupplied.lean"
run_lean -o "$build_dir/LindahlDemo.olean" "$lab_dir/LindahlDemo.lean"
run_lean "$lab_dir/LindahlExercise.lean"
run_lean -o "$build_dir/LindahlGarp.olean" "$lab_dir/LindahlGarp.lean"
run_lean -o "$build_dir/LindahlSearchExercise.olean" "$lab_dir/LindahlSearchExercise.lean"
if [[ "$mode" == "--lindahl-garp-submission" ]]; then
  cat > "$build_dir/LindahlGarpSubmission.lean" <<'LEAN'
import LindahlSearchExercise
open LindahlSearchExercise
example : LindahlGarp.BothGARP priceA1 priceA2 := found_split
example : ∃ x y : ℝ, LindahlGarp.BothGARP x y := ⟨priceA1, priceA2, found_split⟩
#print axioms LindahlSearchExercise.found_split
LEAN
  run_lean "$build_dir/LindahlGarpSubmission.lean"
  echo "Verified the student's concrete prices and both member GARP conditions."
  exit 0
fi
run_lean -o "$build_dir/CollectiveStarter.olean" "$lab_dir/CollectiveStarter.lean"
run_lean -o "$build_dir/BoundarySupplied.olean" "$lab_dir/BoundarySupplied.lean"
run_lean -o "$build_dir/BargainingBoundaryStarter.olean" "$lab_dir/BargainingBoundaryStarter.lean"
run_lean "$lab_dir/AfriatDemo.lean"
run_lean "$lab_dir/FirstProof.lean"
run_lean "$lab_dir/MatchingDemo.lean"
if [[ "$mode" == "--submission" ]]; then
  run_lean "$lab_dir/SubmissionCheck.lean"
  echo "Submission theorem types and printed dependencies checked."
elif [[ "$mode" == "--boundary-submission" ]]; then
  cat > "$build_dir/BoundarySubmissionCheck.lean" <<'LEAN'
import BargainingBoundaryStarter
set_option autoImplicit false
open MathEconLib.RevealedPreference HouseholdBoundary

example {e : ℝ} (he : 0 < e) :
    PositiveMultipliers (lamA e) ∧ PositiveMultipliers (lamB e) :=
  positive_multipliers he
example {e : ℝ} (he : 0 < e) (he1 : e ≤ 1) :
    AfriatInequalities (uA e) (lamA e) price xA := certificateA he he1
example {e : ℝ} (he : 0 < e) :
    AfriatInequalities (uB e) (lamB e) price xB := certificateB he
example {e : ℝ} (he : 0 < e) :
    (∀ t, 1 ≤ lamB e t / lamA e t ∧ lamB e t / lamA e t ≤ 1+e) ∧
    lamB e 0 / lamA e 0 = 1+e ∧ lamB e 1 / lamA e 1 = 1 :=
  exact_ratio_endpoints he
example (UA UB a b : Fin 3 → ℝ) (k : ℝ) (hk : 0 < k)
    (ha : PositiveMultipliers a)
    (hA : AfriatInequalities UA a price xA)
    (hB : AfriatInequalities UB b price xB)
    (hprop : ∀ t, b t = k*a t) : False :=
  no_constant_proportional_certificates UA UB a b k hk ha hA hB hprop
example {R : ℝ} (hR : 1 < R) : BoundedCertificate R :=
  feasible_at_every_R_above_one hR
example {R : ℝ} (hR : 1 ≤ R) : BoundedCertificate R ↔ 1 < R :=
  bounded_certificate_iff hR
example : ¬ BoundedCertificate 1 := by
  intro h
  exact (lt_irrefl (1 : ℝ)) ((bounded_certificate_iff le_rfl).mp h)

#print axioms positive_multipliers
#print axioms certificateA
#print axioms certificateB
#print axioms exact_ratio_endpoints
#print axioms no_constant_proportional_certificates
#print axioms feasible_at_every_R_above_one
#print axioms bounded_certificate_iff
LEAN
  run_lean "$build_dir/BoundarySubmissionCheck.lean"
  echo "Boundary submission theorem types, excluded endpoint, and printed dependencies checked."
else
  echo "Setup passed. Use --lindahl-garp-submission to verify the price split found in the search. The optional private goods and boundary labs use --submission and --boundary-submission."
fi
