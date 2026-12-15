import WGARP.TheoremOne
import Mathlib.Analysis.Convex.SpecificFunctions.Basic

/-!
# Strictly concave two-budget interpolation

At an observed choice c we use the smooth utility with coordinate terms
1 - exp(cᵢ - xᵢ), weighted by prices. Its value is zero at c and is bounded
above by the change in expenditure. A nonnegative multiple of that change
can be added without losing the support property. WARP lets us adjust the
coefficient at one of two observations so that the minimum of the two
translated supports touches at both choices.
-/

set_option autoImplicit false

noncomputable section
open WGARP Set

namespace Econ803.Consumer.CMU

variable {L : ℕ} {T : Type*}

/-- Mutual affordability of distinct purchases is excluded, including ties. -/
def WARP (D : Dataset L T) : Prop :=
  ∀ s t, D.choice s ≠ D.choice t → 0 ≤ expenditureGap D t s → expenditureGap D s t < 0

private def bend (c x : ℝ) : ℝ := 1 - Real.exp (c - x)

private theorem bend_increasing (c : ℝ) : StrictMono (bend c) := by
  intro x y hxy
  exact sub_lt_sub_left (Real.exp_lt_exp.mpr (sub_lt_sub_left hxy c)) 1

private theorem bend_strictConcave (c : ℝ) : StrictConcaveOn ℝ univ (bend c) := by
  refine ⟨convex_univ, ?_⟩
  intro x _ y _ hxy a b ha hb hab
  have h := strictConvexOn_exp.2 (mem_univ (c - x)) (mem_univ (c - y))
    (by intro h; exact hxy (by linarith)) ha hb hab
  simp only [smul_eq_mul] at h
  have heq : c - (a * x + b * y) = a * (c - x) + b * (c - y) := by
    nlinarith [congrArg (fun r => r * c) hab]
  simp only [bend, smul_eq_mul, heq]
  linarith

private def curve (c x : Bundle L) : Bundle L := fun i => bend (c i) (x i)

private theorem curve_strictConcave {p : Bundle L} (hp : ∀ i, 0 < p i) (c : Bundle L) :
    StrictConcaveOn ℝ univ (fun x => dot p (curve c x)) := by
  refine ⟨convex_univ, ?_⟩
  intro x _ y _ hxy a b ha hb hab
  rw [smul_eq_mul, smul_eq_mul, ← dot_add_smul]
  apply dot_strictlyIncreasing_of_pos hp
  constructor
  · intro i
    exact (bend_strictConcave (c i)).concaveOn.2
      (mem_univ (x i)) (mem_univ (y i)) ha.le hb.le hab
  · intro heq
    apply hxy
    funext i
    by_contra h
    have hlt := (bend_strictConcave (c i)).2
      (mem_univ (x i)) (mem_univ (y i)) h ha hb hab
    exact hlt.ne (congrFun heq i).symm

private def support (D : Dataset L T) (s : T) (k : ℝ) (x : Bundle L) : ℝ :=
  dot (D.price s) (curve (D.choice s) x) + k * (expenditure D s x - wealth D s)

private theorem support_continuous (D : Dataset L T) (s : T) (k : ℝ) :
    Continuous (support D s k) := by
  unfold support expenditure
  refine ((continuous_dot _).comp ?_).add
    (continuous_const.mul ((continuous_dot _).sub continuous_const))
  unfold curve bend
  fun_prop

private theorem support_strictConcave (D : Dataset L T) (s : T) (k : ℝ) :
    StrictConcaveOn ℝ univ (support D s k) := by
  apply (curve_strictConcave (D.price_pos s) (D.choice s)).add_concaveOn
    (g := fun x => k * (expenditure D s x - wealth D s))
  refine ⟨convex_univ, ?_⟩
  intro x _ y _ a b _ _ hab
  simp only [smul_eq_mul, expenditure, dot_add_smul]
  apply le_of_eq
  calc
    _ = k * (a * dot (D.price s) x + b * dot (D.price s) y - (a+b) * wealth D s) := by ring
    _ = _ := by rw [hab, one_mul]

private theorem support_increasing (D : Dataset L T) (s : T) {k : ℝ} (hk : 0 ≤ k) :
    StrictlyIncreasing (support D s k) := by
  intro x z hxz
  have hdom : StrictDominates (curve (D.choice s) x) (curve (D.choice s) z) := by
    refine ⟨fun i => (bend_increasing _).monotone (hxz.1 i), ?_⟩
    intro heq
    exact hxz.2 (funext fun i => (bend_increasing (D.choice s i)).injective (congrFun heq i))
  exact add_lt_add_of_lt_of_le (dot_strictlyIncreasing_of_pos (D.price_pos s) hdom)
    (mul_le_mul_of_nonneg_left
      (sub_le_sub (expenditure_strictlyIncreasing D s hxz).le le_rfl) hk)

@[simp] private theorem support_self (D : Dataset L T) (s : T) (k : ℝ) :
    support D s k (D.choice s) = 0 := by
  simp [support, curve, dot, bend, wealth]

private theorem support_budget (D : Dataset L T) (s : T) {k : ℝ} (hk : 0 ≤ k)
    {x : Bundle L} (hx : Affordable D s x) : support D s k x ≤ 0 := by
  have hgap : expenditure D s x - wealth D s ≤ 0 := sub_nonpos.mpr hx.2
  have hle : dot (D.price s) (curve (D.choice s) x) ≤ expenditure D s x - wealth D s := by
    unfold wealth expenditure
    rw [← dot_sub]
    apply Finset.sum_le_sum
    intro i _
    apply mul_le_mul_of_nonneg_left _ (D.price_pos s i).le
    simp only [curve, bend, Pi.sub_apply]
    linarith [Real.add_one_le_exp (D.choice s i - x i)]
  exact add_nonpos (hle.trans hgap) (mul_nonpos_of_nonneg_of_nonpos hk hgap)

/-- The pair of translated supporting functions can be made to agree at
the first observation. At the second observation the first support is
weakly above the second one. This includes coincident purchases. -/
private theorem support_cross (D : Dataset L T) (s t : T)
    (h : D.choice s = D.choice t ∨ expenditureGap D s t < 0) :
    ∃ k : ℝ, 0 ≤ k ∧ -support D t 0 (D.choice s) ≤ support D s k (D.choice t) := by
  rcases h with heq | hlt
  · refine ⟨0, le_rfl, ?_⟩
    have ht : support D t 0 (D.choice s) = 0 := by rw [heq, support_self]
    rw [ht, ← heq, support_self, neg_zero]
  · let d := expenditure D s (D.choice t) - wealth D s
    have hd : 0 < d := by
      rw [expenditureGap_eq] at hlt
      exact sub_pos.mpr (sub_neg.mp hlt)
    let target := -support D t 0 (D.choice s) - support D s 0 (D.choice t)
    let k := max 0 (target / d)
    have hk : target ≤ k * d := (div_le_iff₀ hd).mp (le_max_right _ _)
    refine ⟨k, le_max_left _ _, ?_⟩
    have hnew : support D s k (D.choice t) = support D s 0 (D.choice t) + k * d := by
      simp [support, d]
    rw [hnew]
    unfold target at hk
    linarith

private def Optimizes (D : Dataset L T) (s : T) (u : Utility L) : Prop :=
  ∀ x, Affordable D s x → u x ≤ u (D.choice s)

private def PairWitness (D : Dataset L T) (s t : T) (u : Utility L) : Prop :=
  Continuous u ∧ StrictlyIncreasing u ∧ StrictConcaveOn ℝ univ u ∧
    Optimizes D s u ∧ Optimizes D t u

private theorem oriented_pair (D : Dataset L T) (s t : T)
    (h : D.choice s = D.choice t ∨ expenditureGap D s t < 0) :
    ∃ u, PairWitness D s t u := by
  obtain ⟨k, hk, hcross⟩ := support_cross D s t h
  let c := -support D t 0 (D.choice s)
  let u : Utility L := fun x => min (support D s k x) (support D t 0 x + c)
  have hs : u (D.choice s) = 0 := by simp [u, c]
  have ht : u (D.choice t) = c := by
    unfold u
    rw [support_self, zero_add]
    exact min_eq_right hcross
  refine ⟨u, (support_continuous D s k).min
    ((support_continuous D t 0).add continuous_const), ?_,
    (support_strictConcave D s k).inf ((support_strictConcave D t 0).add_const c), ?_, ?_⟩
  · intro x z hxz
    exact min_lt_min (support_increasing D s hk hxz)
      (add_lt_add_of_lt_of_le (support_increasing D t le_rfl hxz) (le_refl c))
  · intro x hx
    rw [hs]
    exact (min_le_left _ _).trans (support_budget D s hk hx)
  · intro x hx
    rw [ht]
    exact (min_le_right _ _).trans (add_le_of_nonpos_left (support_budget D t le_rfl hx))

private theorem strict_pair (D : Dataset L T) (hw : WARP D) (s t : T) :
    ∃ u, PairWitness D s t u := by
  by_cases h : D.choice s = D.choice t ∨ expenditureGap D s t < 0
  · exact oriented_pair D s t h
  push Not at h
  obtain ⟨u, hc, hi, hsc, ht, hs⟩ := oriented_pair D t s (Or.inr (hw t s (Ne.symm h.1) h.2))
  exact ⟨u, hc, hi, hsc, hs, ht⟩

/-- Symmetrizing the pairwise witnesses preserves the strict curvature
and both budget inequalities. No global acyclicity is used here. -/
theorem strict_matrix (D : Dataset L T) (hw : WARP D) :
    ∃ u : T → T → Utility L, SymmetricUtilityMatrix u ∧
      (∀ i j, Continuous (u i j)) ∧ (∀ i j, StrictlyIncreasing (u i j)) ∧
      (∀ i j, StrictConcaveOn ℝ univ (u i j)) ∧ UtilityMatrixRowRationalizes D u := by
  choose f hf using strict_pair D hw
  refine ⟨fun s t => f s t + f t s, fun s t => add_comm _ _,
    fun i j => (hf i j).1.add (hf j i).1, ?_,
    fun i j => (hf i j).2.2.1.add (hf j i).2.2.1, ?_⟩
  · intro i j x z hxz
    exact add_lt_add ((hf i j).2.1 hxz) ((hf j i).2.1 hxz)
  · intro i j y hy
    exact add_le_add ((hf i j).2.2.2.1 y hy) ((hf j i).2.2.2.2 y hy)

end Econ803.Consumer.CMU
