/- Optional: reconstruct the supplied scalarization proof after the main lab. -/
import MathEconLib.RevealedPreference.AfriatGeometry
import Mathlib.Tactic

set_option autoImplicit false

namespace CollectiveAfriatOptional
open MathEconLib.RevealedPreference
variable {L : ℕ} {T : Type*} [Fintype T] [Nonempty T]

/-- Feasible reallocations of a shared household budget; all goods are private. -/
def HouseholdFeasible (p xA xB yA yB : Bundle L) : Prop :=
  Nonnegative yA ∧ Nonnegative yB ∧ dot p yA + dot p yB ≤ dot p xA + dot p xB

/-- No feasible weak improvement for both members with one strict improvement. -/
def ParetoEfficient (vA vB : Utility L) (p xA xB : Bundle L) : Prop :=
  Nonnegative xA ∧ Nonnegative xB ∧ ¬ ∃ yA yB, HouseholdFeasible p xA xB yA yB ∧
    vA xA ≤ vA yA ∧ vB xB ≤ vB yB ∧ (vA xA < vA yA ∨ vB xB < vB yB)

/-! The imported library already constructs a continuous concave finite envelope.
These two facts are supplied so the exercise focuses on collective choice. -/
theorem envelope_at_observation (U lam : T → ℝ) (p x : T → Bundle L)
    (hA : AfriatInequalities U lam p x) (t : T) :
    globalAfriatUtility U lam p x (x t) = U t := by
  exact globalAfriatUtility_eq_observed U lam p x hA t

theorem envelope_below_support (U lam : T → ℝ) (p x : T → Bundle L)
    (t : T) (y : Bundle L) :
    globalAfriatUtility U lam p x y ≤ U t + lam t * (dot (p t) y - dot (p t) (x t)) := by
  exact globalAfriatUtility_le_support U lam p x t y

/-! Exercise 1: copy the declaration below outside this comment and prove it.
Explain why strict positivity is needed for division.

theorem scaled_gain_bound {v u c d lam : ℝ} (hlam : 0 < lam)
    (hsupport : v ≤ u + lam * (c - d)) :
    v / lam - u / lam ≤ c - d := by
  -- Complete the proof. Useful: sub_div, div_le_iff₀, nlinarith.

Exercise 2: add the two gain bounds and use the shared budget. -/

/-
theorem weighted_sum_bound {vA vB uA uB cA cB dA dB a b : ℝ}
    (ha : 0 < a) (hb : 0 < b)
    (hA : vA ≤ uA + a * (cA - dA))
    (hB : vB ≤ uB + b * (cB - dB))
    (hbudget : cA + cB ≤ dA + dB) :
    vA / a + vB / b ≤ uA / a + uB / b := by
  -- Supply your proof.
-/

/-
theorem collective_weighted_max
    (UA UB lamA lamB : T → ℝ) (p xA xB : T → Bundle L)
    (hA : AfriatInequalities UA lamA p xA)
    (hB : AfriatInequalities UB lamB p xB)
    (hposA : PositiveMultipliers lamA) (hposB : PositiveMultipliers lamB)
    (t : T) (yA yB : Bundle L)
    (hbudget : dot (p t) yA + dot (p t) yB ≤ dot (p t) (xA t) + dot (p t) (xB t)) :
    globalAfriatUtility UA lamA p xA yA / lamA t +
      globalAfriatUtility UB lamB p xB yB / lamB t ≤
    globalAfriatUtility UA lamA p xA (xA t) / lamA t +
      globalAfriatUtility UB lamB p xB (xB t) / lamB t := by
  -- Supply your proof.
-/

/-
theorem pareto_of_weighted_max (vA vB : Utility L) (p xA xB : Bundle L)
    (a b : ℝ) (ha : 0 < a) (hb : 0 < b)
    (hxA : Nonnegative xA) (hxB : Nonnegative xB)
    (hmax : ∀ yA yB, HouseholdFeasible p xA xB yA yB →
      vA yA / a + vB yB / b ≤ vA xA / a + vB xB / b) :
    ParetoEfficient vA vB p xA xB := by
  -- Supply your proof.
-/

/-
theorem collective_pareto
    (UA UB lamA lamB : T → ℝ) (p xA xB : T → Bundle L)
    (hA : AfriatInequalities UA lamA p xA)
    (hB : AfriatInequalities UB lamB p xB)
    (hposA : PositiveMultipliers lamA) (hposB : PositiveMultipliers lamB)
    (t : T) (hxA : Nonnegative (xA t)) (hxB : Nonnegative (xB t)) :
    ParetoEfficient (globalAfriatUtility UA lamA p xA)
      (globalAfriatUtility UB lamB p xB) (p t) (xA t) (xB t) := by
  -- Supply your proof.
-/

/- Exercise 3: explain why the last two results require positive weights.
State exactly which parts are stronger than needed for the algebra.
Exercise 4: verify every numerical premise below, instantiate collective_pareto,
and print its axioms. Do not infer necessity or identify bargaining power. -/

namespace Example
def price : Fin 2 → Bundle 2 := ![![1, 2], ![2, 1]]
def splitA : Fin 2 → Bundle 2 := ![![2, 1], ![1, 2]]
def splitB : Fin 2 → Bundle 2 := ![![4, 2], ![2, 4]]
def level : Fin 2 → ℝ := ![0, 0]
def multiplierA : Fin 2 → ℝ := ![1, 1]
def multiplierB : Fin 2 → ℝ := ![2, 3]


/-
theorem price_positive : ∀ t i, 0 < price t i := by
  -- Supply your proof.
-/

/-
theorem splitA_nonnegative : ∀ t, Nonnegative (splitA t) := by
  -- Supply your proof.
-/

/-
theorem splitB_nonnegative : ∀ t, Nonnegative (splitB t) := by
  -- Supply your proof.
-/

/-
theorem multiplierA_positive : PositiveMultipliers multiplierA := by
  -- Supply your proof.
-/

/-
theorem multiplierB_positive : PositiveMultipliers multiplierB := by
  -- Supply your proof.
-/

/-
theorem certificateA : AfriatInequalities level multiplierA price splitA := by
  -- Supply your proof.
-/

/-
theorem certificateB : AfriatInequalities level multiplierB price splitB := by
  -- Supply your proof.
-/

/-
theorem household_expenditure (t : Fin 2) :
    dot (price t) (splitA t) + dot (price t) (splitB t) = 12 := by
  -- Supply your proof.
-/

/-
theorem observed_allocation_pareto (t : Fin 2) :
    ParetoEfficient (globalAfriatUtility level multiplierA price splitA)
      (globalAfriatUtility level multiplierB price splitB)
      (price t) (splitA t) (splitB t) := by
  -- Supply your proof.
-/

end Example
end CollectiveAfriatOptional
