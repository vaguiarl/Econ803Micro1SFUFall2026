import MathEconLib.RevealedPreference.Afriat
import Mathlib.Tactic

set_option autoImplicit false

namespace CollectiveAfriat
open MathEconLib.RevealedPreference
variable {L : ℕ} {T : Type*} [Fintype T] [Nonempty T]

/-- Feasible reallocations of a shared household budget; all goods are private. -/
def HouseholdFeasible (p xA xB yA yB : Bundle L) : Prop :=
  Nonnegative yA ∧ Nonnegative yB ∧ dot p yA + dot p yB ≤ dot p xA + dot p xB

/-- No feasible weak improvement for both members with one strict improvement. -/
def ParetoEfficient (vA vB : Utility L) (p xA xB : Bundle L) : Prop :=
  Nonnegative xA ∧ Nonnegative xB ∧ ¬ ∃ yA yB, HouseholdFeasible p xA xB yA yB ∧
    vA xA ≤ vA yA ∧ vB xB ≤ vB yB ∧ (vA xA < vA yA ∨ vB xB < vB yB)

/-- Supporting planes bound utility gains in expenditure units. -/
theorem scaled_gain_bound {v u c d lam : ℝ} (hlam : 0 < lam)
    (hsupport : v ≤ u + lam * (c - d)) :
    v / lam - u / lam ≤ c - d := by
  rw [← sub_div, div_le_iff₀ hlam]
  nlinarith

/-- The main scalarization step only needs support bounds and a shared budget. -/
theorem weighted_sum_bound {vA vB uA uB cA cB dA dB a b : ℝ}
    (ha : 0 < a) (hb : 0 < b)
    (hA : vA ≤ uA + a * (cA - dA))
    (hB : vB ≤ uB + b * (cB - dB))
    (hbudget : cA + cB ≤ dA + dB) :
    vA / a + vB / b ≤ uA / a + uB / b := by
  have h1 := scaled_gain_bound ha hA
  have h2 := scaled_gain_bound hb hB
  linarith

/-- Observed-split, separable, private-goods collective sufficiency. -/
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
  rw [globalAfriatUtility_eq_observed UA lamA p xA hA t,
      globalAfriatUtility_eq_observed UB lamB p xB hB t]
  exact weighted_sum_bound (hposA t) (hposB t)
    (globalAfriatUtility_le_support UA lamA p xA t yA)
    (globalAfriatUtility_le_support UB lamB p xB t yB) hbudget

/-- Strictly positive weights rule out a Pareto improvement. -/
theorem pareto_of_weighted_max (vA vB : Utility L) (p xA xB : Bundle L)
    (a b : ℝ) (ha : 0 < a) (hb : 0 < b)
    (hxA : Nonnegative xA) (hxB : Nonnegative xB)
    (hmax : ∀ yA yB, HouseholdFeasible p xA xB yA yB →
      vA yA / a + vB yB / b ≤ vA xA / a + vB xB / b) :
    ParetoEfficient vA vB p xA xB := by
  refine ⟨hxA, hxB, ?_⟩
  rintro ⟨yA, yB, hfeas, hA, hB, hstrict⟩
  have hmax' := hmax yA yB hfeas
  have hA' := (div_le_div_iff_of_pos_right ha).2 hA
  have hB' := (div_le_div_iff_of_pos_right hb).2 hB
  rcases hstrict with hAstrict | hBstrict
  · have hAs := (div_lt_div_iff_of_pos_right ha).2 hAstrict
    linarith
  · have hBs := (div_lt_div_iff_of_pos_right hb).2 hBstrict
    linarith

theorem collective_pareto
    (UA UB lamA lamB : T → ℝ) (p xA xB : T → Bundle L)
    (hA : AfriatInequalities UA lamA p xA)
    (hB : AfriatInequalities UB lamB p xB)
    (hposA : PositiveMultipliers lamA) (hposB : PositiveMultipliers lamB)
    (t : T) (hxA : Nonnegative (xA t)) (hxB : Nonnegative (xB t)) :
    ParetoEfficient (globalAfriatUtility UA lamA p xA)
      (globalAfriatUtility UB lamB p xB) (p t) (xA t) (xB t) := by
  apply pareto_of_weighted_max _ _ _ _ _ (lamA t) (lamB t) (hposA t) (hposB t) hxA hxB
  intro yA yB hy
  exact collective_weighted_max UA UB lamA lamB p xA xB hA hB hposA hposB t yA yB hy.2.2

/-- Economic regularity is supplied by the envelope, separately from scalarization. -/
theorem envelope_regular (U lam : T → ℝ) (p x : T → Bundle L)
    (hp : ∀ t i, 0 < p t i) (hpos : PositiveMultipliers lam) :
    Continuous (globalAfriatUtility U lam p x) ∧
    ConcaveOn ℝ Set.univ (globalAfriatUtility U lam p x) ∧
    StrictlyIncreasing (globalAfriatUtility U lam p x) := by
  exact ⟨globalAfriatUtility_continuous U lam p x,
    globalAfriatUtility_concaveOn U lam p x,
    globalAfriatUtility_strictlyIncreasing U lam p x hp hpos⟩

/-- Regular, separable private-consumption utilities rationalizing every observed split. -/
def HouseholdRegularRationalization (p xA xB : T → Bundle L) : Prop :=
  ∃ vA vB : Utility L,
    Continuous vA ∧ ConcaveOn ℝ Set.univ vA ∧ StrictlyIncreasing vA ∧
    Continuous vB ∧ ConcaveOn ℝ Set.univ vB ∧ StrictlyIncreasing vB ∧
    ∀ t, ParetoEfficient vA vB (p t) (xA t) (xB t)

/-- Supplied sufficient direction: two ordinary Afriat certificates and scalarization. -/
theorem household_of_member_GARP
    (DA DB : Dataset L T) (hprice : DA.price = DB.price)
    (hGA : GARP DA) (hGB : GARP DB) :
    HouseholdRegularRationalization DA.price DA.choice DB.choice := by
  obtain ⟨UA, lamA, hposA, hA⟩ := (garp_iff_exists_afriatInequalities DA).1 hGA
  obtain ⟨UB, lamB, hposB, hB⟩ := (garp_iff_exists_afriatInequalities DB).1 hGB
  have hB' : AfriatInequalities UB lamB DA.price DB.choice := by simpa [hprice] using hB
  refine ⟨globalAfriatUtility UA lamA DA.price DA.choice,
    globalAfriatUtility UB lamB DA.price DB.choice,
    globalAfriatUtility_continuous _ _ _ _, globalAfriatUtility_concaveOn _ _ _ _,
    globalAfriatUtility_strictlyIncreasing _ _ _ _ DA.price_pos hposA,
    globalAfriatUtility_continuous _ _ _ _, globalAfriatUtility_concaveOn _ _ _ _,
    globalAfriatUtility_strictlyIncreasing _ _ _ _ DA.price_pos hposB, ?_⟩
  intro t
  exact collective_pareto UA UB lamA lamB DA.price DA.choice DB.choice
    hA hB' hposA hposB t (DA.choice_nonneg t) (DB.choice_nonneg t)


end CollectiveAfriat
