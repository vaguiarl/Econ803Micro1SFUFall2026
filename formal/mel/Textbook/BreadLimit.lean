import Textbook.Bakery

/-! Ana's bread purchase. Bread costs r, the other good costs one,
wealth is w, and the shop allows at most k kilos per customer. -/

namespace Textbook.BreadLimit

/-- The lower of the purchase limit and unrestricted bread demand. -/
noncomputable def quantity (r w k : ℝ) : ℝ := min k (w / (2 * r))

def Feasible (r w k x₁ x₂ : ℝ) : Prop :=
  0 ≤ x₁ ∧ 0 ≤ x₂ ∧ r * x₁ + x₂ ≤ w ∧ x₁ ≤ k

/-- Compare the proposed bundle with every feasible alternative. -/
def Optimal (r w k x₁ x₂ : ℝ) : Prop :=
  Feasible r w k x₁ x₂ ∧
    ∀ y₁ y₂, Feasible r w k y₁ y₂ → y₁ * y₂ ≤ x₁ * x₂

theorem bread_limit_feasible (r w k : ℝ) (hr : 0 < r) (hw : 0 < w) (hk : 0 ≤ k) :
    Feasible r w k (quantity r w k) (w - r * quantity r w k) := by
  obtain ⟨h₁, h₂, hcost⟩ := Bakery.household_candidate_feasible r w hr hw
  unfold quantity
  refine ⟨le_min hk h₁, ?_, by linarith, min_le_left _ _⟩
  have hprice := mul_le_mul_of_nonneg_left (min_le_right k (w / (2 * r))) hr.le
  linarith only [hprice, h₂, hcost]

/-- When the shelf limit binds, the loss from buying less bread is at least
r times the square of the shortfall. Any unspent wealth only adds to it. -/
theorem bread_limit_gap (r w k x₁ x₂ : ℝ) (hr : 0 < r) (hcap : k ≤ w / (2 * r))
    (hf : Feasible r w k x₁ x₂) :
    r * (k - x₁)^2 ≤ k * (w - r * k) - x₁ * x₂ := by
  obtain ⟨hx, _, hbudget, hlimit⟩ := hf
  have slope := sub_nonneg.mpr ((le_div_iff₀ (by positivity : 0 < 2 * r)).mp hcap)
  have h₁ := mul_nonneg (sub_nonneg.mpr hlimit) slope
  have h₂ := mul_nonneg hx (sub_nonneg.mpr hbudget)
  linarith only [h₁, h₂]

theorem bread_limit_optimal (r w k : ℝ) (hr : 0 < r) (hw : 0 < w) (hk : 0 ≤ k) :
    Optimal r w k (quantity r w k) (w - r * quantity r w k) := by
  refine ⟨bread_limit_feasible r w k hr hw hk, ?_⟩
  intro x₁ x₂ hf
  unfold quantity
  rcases le_total (w / (2 * r)) k with hu | hc
  · -- The original maximizer remains feasible.
    have hcost := (Bakery.household_candidate_feasible r w hr hw).2.2
    rw [min_eq_right hu, show w - r * (w / (2 * r)) = w / 2 by linarith]
    exact Bakery.household_bound r w x₁ x₂ hr hw hf.1 hf.2.1 hf.2.2.1
  · rw [min_eq_left hc]
    exact sub_nonneg.mp ((mul_nonneg hr.le (sq_nonneg _)).trans
      (bread_limit_gap r w k x₁ x₂ hr hc hf))

theorem bread_limit_unique (r w k x₁ x₂ : ℝ) (hr : 0 < r) (hw : 0 < w) (hk : 0 < k)
    (hopt : Optimal r w k x₁ x₂) :
    x₁ = quantity r w k ∧ x₂ = w - r * quantity r w k := by
  have hmax := hopt.2 _ _ (bread_limit_feasible r w k hr hw hk.le)
  have hf := hopt.1
  unfold quantity at hmax ⊢
  rcases le_total (w / (2 * r)) k with hu | hc
  · have hcost := (Bakery.household_candidate_feasible r w hr hw).2.2
    rw [min_eq_right hu, show w - r * (w / (2 * r)) = w / 2 by linarith] at hmax ⊢
    have heq := le_antisymm
      (Bakery.household_bound r w x₁ x₂ hr hw hf.1 hf.2.1 hf.2.2.1) hmax
    exact Bakery.household_unique r w x₁ x₂ hr hw hf.1 hf.2.1 hf.2.2.1 heq
  · rw [min_eq_left hc] at hmax ⊢
    have hgap := bread_limit_gap r w k x₁ x₂ hr hc hf
    have hx : x₁ = k := by
      by_contra hne
      have hs := mul_pos hr (sq_pos_of_ne_zero (sub_ne_zero.mpr (Ne.symm hne)))
      linarith only [hs, hgap, hmax]
    have hbudget := hf.2.2.1
    rw [hx] at hbudget hmax
    exact ⟨hx, le_antisymm (by linarith only [hbudget]) (le_of_mul_le_mul_left hmax hk)⟩

/-- An empty shelf makes the utility of every feasible bundle zero. -/
theorem zero_limit_iff (r w x₁ x₂ : ℝ) :
    Optimal r w 0 x₁ x₂ ↔ x₁ = 0 ∧ 0 ≤ x₂ ∧ x₂ ≤ w := by
  constructor
  · rintro ⟨⟨hx, hy, hb, hk⟩, _⟩
    have he := le_antisymm hk hx
    exact ⟨he, hy, by simpa [he] using hb⟩
  · rintro ⟨rfl, hy, hb⟩
    refine ⟨⟨le_rfl, hy, by simpa using hb, le_rfl⟩, ?_⟩
    intro y₁ y₂ hf
    simp [le_antisymm hf.2.2.2 hf.1]

/-- Spending nothing and spending everything give distinct optimal bundles. -/
theorem zero_limit_not_unique (r w : ℝ) (hw : 0 < w) :
    Optimal r w 0 0 0 ∧ Optimal r w 0 0 w ∧ ((0, 0) : ℝ × ℝ) ≠ (0, w) := by
  exact ⟨(zero_limit_iff _ _ _ _).2 ⟨rfl, le_rfl, hw.le⟩,
    (zero_limit_iff _ _ _ _).2 ⟨rfl, hw.le, le_rfl⟩,
    fun h => hw.ne (congrArg Prod.snd h)⟩

end Textbook.BreadLimit
