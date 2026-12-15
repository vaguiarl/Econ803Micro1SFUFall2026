import MathEconLib.RevealedPreference.Basic
import Mathlib.Analysis.Convex.Deriv
import Mathlib.Analysis.Calculus.LocalExtr.Basic
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Tactic.LinearCombination

/-! Chapter 5. One supporting multiplier gives both the smooth portfolio
condition and the price equations at possibly nondifferentiable choices. -/

namespace Textbook.Risk
open MathEconLib.RevealedPreference Set Filter Topology
variable {n : ℕ} {p x π : Bundle n} {w : ℝ} {u : ℝ → ℝ}

/-- Mix an expensive and a cheap plan to spend exactly the budget. Concavity
orders their two utility changes per dollar. The supremum of the expensive
plans' rates supports utility at the optimum. -/
theorem budget_support {D : Set (Bundle n)} {U : Utility n}
    (hU : ConcaveOn ℝ D U) (hx : x ∈ D) (ha : dot p x ≤ w)
    (hopt : ∀ y ∈ D, dot p y ≤ w → U y ≤ U x)
    (hcheap : ∃ z ∈ D, dot p z < w) (hbetter : ∃ y ∈ D, U x < U y) :
    dot p x = w ∧ ∃ l : ℝ, 0 < l ∧ ∀ y ∈ D, U y - U x ≤ l * (dot p y - w) := by
  let A := {r : ℝ | ∃ y ∈ D, w < dot p y ∧ r = (U y - U x) / (dot p y - w)}
  have bound (z) (hz : z ∈ D) (hc : dot p z < w) :
      (U x - U z) / (w - dot p z) ∈ upperBounds A := by
    rintro r ⟨y, hy, he, rfl⟩
    let a := w - dot p z
    let b := dot p y - w
    have ap : 0 < a := sub_pos.mpr hc
    have bp : 0 < b := sub_pos.mpr he
    have ab := add_pos ap bp
    have one : a / (a + b) + b / (a + b) = 1 := by
      rw [← add_div, div_self ab.ne']
    have posA := (div_pos ap ab).le
    have posB := (div_pos bp ab).le
    have h := (hU.2 hy hz posA posB one).trans
      (hopt _ (hU.1 hy hz posA posB one) (by
        rw [dot_add_smul]
        apply le_of_eq
        field_simp
        dsimp [a, b]
        ring))
    simp only [smul_eq_mul] at h
    change (U y - U x) / b ≤ (U x - U z) / a
    rw [div_le_div_iff₀ bp ap]
    field_simp at h
    linarith
  obtain ⟨z,hz,hc⟩ := hcheap
  have hb : BddAbove A := ⟨_, bound z hz hc⟩
  obtain ⟨y,hy,hi⟩ := hbetter
  have he : w < dot p y := lt_of_not_ge fun h => hi.not_ge (hopt y hy h)
  have hm : (U y - U x) / (dot p y - w) ∈ A := ⟨y, hy, he, rfl⟩
  have hl := lt_of_lt_of_le (div_pos (sub_pos.mpr hi) (sub_pos.mpr he)) (le_csSup hb hm)
  have hs (v) (hv : v ∈ D) : U v - U x ≤ sSup A * (dot p v - w) := by
    rcases lt_trichotomy (dot p v) w with h|h|h
    · have b := (le_div_iff₀ (sub_pos.mpr h)).mp
        (csSup_le ⟨_,hm⟩ (bound v hv h))
      linarith
    · rw [h, sub_self, mul_zero]
      exact sub_nonpos.mpr (hopt _ hv h.le)
    · exact (div_le_iff₀ (sub_pos.mpr h)).mp (le_csSup hb ⟨v, hv, h, rfl⟩)
  refine ⟨ha.antisymm (le_of_not_gt fun h => ?_), _, hl, hs⟩
  exact (mul_neg_of_pos_of_neg hl (sub_neg.mpr h)).not_ge (by simpa using hs x hx)

/-- The utility comparison concerns strictly positive contingent plans. -/
def Optimal (π : Bundle n) (u : ℝ → ℝ) (p : Bundle n) (w : ℝ) (x : Bundle n) : Prop :=
  dot p x ≤ w ∧ ∀ y : Bundle n, (∀ i, 0 < y i) → dot p y ≤ w →
    (∑ i, π i * u (y i)) ≤ ∑ i, π i * u (x i)

def Supports (u : ℝ → ℝ) (x b : ℝ) : Prop :=
  ∀ y : ℝ, 0 < y → u y - u x ≤ b * (y - x)

private theorem coordinate_gain (p x : Bundle n) (u : ℝ → ℝ) (i : Fin n) (c : ℝ) :
    (∑ j, p j * u (Function.update x i c j)) - (∑ j, p j * u (x j)) =
      p i * (u c - u (x i)) := by
  rw [← Finset.sum_sub_distrib, Fintype.sum_eq_single i]
  · simp [mul_sub]
  · intro j h
    simp [Function.update_of_ne h]

theorem optimal_support [NeZero n] (hp : ∀ i, 0 < p i) (hπ : ∀ i, 0 < π i)
    (hx : ∀ i, 0 < x i) (hu : ConcaveOn ℝ (Ioi 0) u)
    (hi : StrictMonoOn u (Ioi 0)) (ho : Optimal π u p w x) :
    dot p x = w ∧ ∃ (b : Bundle n) (l : ℝ), 0 < l ∧
      ∀ i, 0 < b i ∧ π i * b i = l * p i ∧ Supports u (x i) (b i) := by
  let D := {y : Bundle n | ∀ i, 0 < y i}
  let U := fun y : Bundle n => ∑ i, π i * u (y i)
  have hU : ConcaveOn ℝ D U := by
    refine ⟨fun y hy z hz a b ha hb hab i => hu.1 (hy i) (hz i) ha hb hab, ?_⟩
    intro y hy z hz a b ha hb hab
    simp only [U, smul_eq_mul, Finset.mul_sum, ← Finset.sum_add_distrib, Pi.add_apply,
      Pi.smul_apply]
    apply Finset.sum_le_sum
    intro i _
    have h := mul_le_mul_of_nonneg_left (hu.2 (hy i) (hz i) ha hb hab) (hπ i).le
    simp only [smul_eq_mul] at h
    linarith
  have cheaper : ∃ z ∈ D, dot p z < w := by
    refine ⟨fun i => x i / 2, fun i => half_pos (hx i), lt_of_lt_of_le
      (dot_strictlyIncreasing_of_pos hp ⟨fun i => (half_lt_self (hx i)).le, ?_⟩) ho.1⟩
    intro e
    exact (half_lt_self (hx 0)).ne (congrFun e 0).symm
  have better : ∃ y ∈ D, U x < U y := by
    refine ⟨fun i => x i + 1, fun i => add_pos (hx i) one_pos, ?_⟩
    exact Finset.sum_lt_sum_of_nonempty Finset.univ_nonempty fun i _ =>
      mul_lt_mul_of_pos_left (hi (hx i) (add_pos (hx i) one_pos) (lt_add_one _)) (hπ i)
  obtain ⟨eq, l, hl, h⟩ := budget_support hU hx ho.1 ho.2 cheaper better
  refine ⟨eq, fun i => l * p i / π i, l, hl, fun i =>
    ⟨div_pos (mul_pos hl (hp i)) (hπ i), mul_div_cancel₀ _ (hπ i).ne', ?_⟩⟩
  intro c hc
  have hmem : Function.update x i c ∈ D := by
    intro j
    by_cases e : j = i
    · simpa [e]
    · simpa [Function.update_of_ne e] using hx j
  have hh := h _ hmem
  rw [← eq, show dot p (Function.update x i c) - dot p x = p i * (c - x i) from
    coordinate_gain p x id i c] at hh
  unfold U at hh
  rw [coordinate_gain] at hh
  rw [div_mul_eq_mul_div, le_div_iff₀ (hπ i)]
  linarith

theorem optimal_of_support {b : Bundle n} {l : ℝ}
    (hπ : ∀ i, 0 < π i) (eq : dot p x = w) (hl : 0 < l)
    (price : ∀ i, π i * b i = l * p i) (hs : ∀ i, Supports u (x i) (b i)) :
    Optimal π u p w x := by
  refine ⟨eq.le, fun y hy ha => ?_⟩
  rw [← sub_nonpos, ← Finset.sum_sub_distrib]
  have h : l * dot p (y - x) ≤ 0 := by
    rw [dot_sub,eq]
    exact mul_nonpos_of_nonneg_of_nonpos hl.le (sub_nonpos.mpr ha)
  refine le_trans ?_ h
  simp only [dot,dotProduct,Pi.sub_apply,Finset.mul_sum]
  apply Finset.sum_le_sum
  intro i _
  rw [← mul_sub, ← mul_assoc, ← price i, mul_assoc]
  exact mul_le_mul_of_nonneg_left (hs i _ (hy i)) (hπ i).le

/-- A supporting slope at a differentiability point is the derivative. -/
theorem support_eq_deriv {c b : ℝ} (hc : 0 < c) (hs : Supports u c b)
    (hd : DifferentiableAt ℝ u c) : deriv u c = b := by
  have h : IsLocalMax (fun z => u z - z * b) c := by
    filter_upwards [lt_mem_nhds hc] with z hz
    change u z - z * b ≤ u c - c * b
    linarith [hs z hz]
  exact sub_eq_zero.mp (h.hasDerivAt_eq_zero (hd.hasDerivAt.sub
    (by simpa using ((hasDerivAt_id' c).mul_const b : HasDerivAt _ (1 * b) c) :
      HasDerivAt (fun z => z * b) b c)))

theorem deriv_support {c : ℝ} (hc : 0 < c) (hu : ConcaveOn ℝ (Ioi 0) u)
    (hd : DifferentiableAt ℝ u c) : Supports u c (deriv u c) := by
  intro y hy
  rcases lt_trichotomy c y with h|h|h
  · have H := hu.slope_le_deriv hc hy h hd
    rwa [slope_def_field, div_le_iff₀ (sub_pos.mpr h)] at H
  · simp [h]
  · have H := hu.deriv_le_slope hy hc h hd
    rw [slope_def_field,le_div_iff₀ (sub_pos.mpr h)] at H
    linarith

/-- Interior portfolio optimality, including budget exhaustion. Positive
derivatives imply differentiability and strict increase on the open ray. -/
theorem portfolio_iff [NeZero n] (hp : ∀ i, 0 < p i) (hπ : ∀ i, 0 < π i)
    (hx : ∀ i, 0 < x i) (hu : ConcaveOn ℝ (Ioi 0) u)
    (hd : ∀ c : ℝ, 0 < c → 0 < deriv u c) :
    Optimal π u p w x ↔ dot p x = w ∧ ∃ l : ℝ, 0 < l ∧
      ∀ i, π i * deriv u (x i) = l * p i := by
  have diff (c) (hc : 0 < c) := differentiableAt_of_deriv_ne_zero (hd c hc).ne'
  constructor
  · intro ho
    have hi := strictMonoOn_of_deriv_pos (convex_Ioi (0 : ℝ))
      (f := u) (fun c hc => (diff c hc).continuousAt.continuousWithinAt)
      (fun c hc => hd c (interior_subset hc))
    obtain ⟨eq,b,l,hl,h⟩ := optimal_support hp hπ hx hu hi ho
    refine ⟨eq,l,hl,fun i => ?_⟩
    rw [support_eq_deriv (hx i) (h i).2.2 (diff _ (hx i))]
    exact (h i).2.1
  · rintro ⟨eq,l,hl,h⟩
    exact optimal_of_support (b := fun i => deriv u (x i)) hπ eq hl h
      (fun i => deriv_support (hx i) hu (diff _ (hx i)))

end Textbook.Risk
