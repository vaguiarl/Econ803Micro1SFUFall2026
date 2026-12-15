import MathEconLib.RevealedPreference.Basic

/-!
# Chapter 10. Welfare with an unrestricted numeraire

The consumer and firm problems are written in their global maximization
form. Feasible alternatives may waste either good. Price payments cancel
at a clearing allocation, and ownership shares distribute all profits.
-/

noncomputable section

namespace Textbook.Quasilinear

variable {I J : Type*} [Fintype I] [Fintype J]
  {B : I → ℝ → ℝ} {C : J → ℝ → ℝ} {θ : I → J → ℝ}
  {p : ℝ} {x m ω : I → ℝ} {q : J → ℝ}

def surplus (B : I → ℝ → ℝ) (C : J → ℝ → ℝ) (x : I → ℝ) (q : J → ℝ) : ℝ :=
  (∑ i, B i (x i)) - ∑ j, C j (q j)

def GoodsFeasible (x : I → ℝ) (q : J → ℝ) : Prop :=
  (∀ i, 0 ≤ x i) ∧ (∀ j, 0 ≤ q j) ∧ ∑ i, x i ≤ ∑ j, q j

def Feasible (C : J → ℝ → ℝ) (ω m x : I → ℝ) (q : J → ℝ) : Prop :=
  GoodsFeasible x q ∧ ∑ i, m i ≤ (∑ i, ω i) - ∑ j, C j (q j)

/-- Only the market good has a nonnegativity constraint. -/
structure Competitive (B : I → ℝ → ℝ) (C : J → ℝ → ℝ)
    (p : ℝ) (x : I → ℝ) (q : J → ℝ) : Prop where
  positive : 0 < p
  demand : ∀ i, 0 ≤ x i
  supply : ∀ j, 0 ≤ q j
  consumer : ∀ i t, 0 ≤ t → B i t - p * t ≤ B i (x i) - p * x i
  firm : ∀ j t, 0 ≤ t → p * t - C j t ≤ p * q j - C j (q j)
  clears : ∑ i, x i = ∑ j, q j

def dividend (θ : I → J → ℝ) (C : J → ℝ → ℝ) (p : ℝ) (q : J → ℝ) (i : I) : ℝ :=
  ∑ j, θ i j * (p * q j - C j (q j))

def Budgets (θ : I → J → ℝ) (C : J → ℝ → ℝ) (p : ℝ)
    (ω m x : I → ℝ) (q : J → ℝ) : Prop :=
  ∀ i, m i + p * x i = ω i + dividend θ C p q i

def ParetoEfficient (B : I → ℝ → ℝ) (C : J → ℝ → ℝ)
    (ω m x : I → ℝ) (q : J → ℝ) : Prop :=
  Feasible C ω m x q ∧ ¬ ∃ n y r, Feasible C ω n y r ∧
    (∀ i, m i + B i (x i) ≤ n i + B i (y i)) ∧
    ∃ i, m i + B i (x i) < n i + B i (y i)

/-- Consumer net benefits plus profits equal surplus plus the value of
unconsumed output. -/
theorem net_benefits_identity (B : I → ℝ → ℝ) (C : J → ℝ → ℝ)
    (p : ℝ) (x : I → ℝ) (q : J → ℝ) :
    (∑ i, (B i (x i) - p * x i)) + (∑ j, (p * q j - C j (q j))) =
      surplus B C x q + p * ((∑ j, q j) - ∑ i, x i) := by
  simp only [surplus, Finset.sum_sub_distrib, ← Finset.mul_sum]
  ring

/-- Summing individual optimization inequalities proves planner optimality,
including against alternatives with slack in the goods constraint. -/
theorem competitive_maximizes_surplus (h : Competitive B C p x q)
    {y : I → ℝ} {r : J → ℝ} (hf : GoodsFeasible y r) :
    surplus B C y r ≤ surplus B C x q := by
  have hs := add_le_add
    (Finset.sum_le_sum (s := Finset.univ) fun i _ => h.consumer i (y i) (hf.1 i))
    (Finset.sum_le_sum (s := Finset.univ) fun j _ => h.firm j (r j) (hf.2.1 j))
  rw [net_benefits_identity, net_benefits_identity, h.clears, sub_self, mul_zero, add_zero] at hs
  exact (le_add_of_nonneg_right (mul_nonneg h.positive.le (sub_nonneg.mpr hf.2.2))).trans hs

/-- Complete profit distribution is sufficient for aggregate accounting. -/
theorem dividends_sum (hθ : ∀ j, ∑ i, θ i j = 1) (C : J → ℝ → ℝ) (p : ℝ) (q : J → ℝ) :
    ∑ i, dividend θ C p q i = p * (∑ j, q j) - ∑ j, C j (q j) := by
  unfold dividend
  rw [Finset.sum_comm]
  simp only [← Finset.sum_mul, hθ, one_mul, Finset.sum_sub_distrib, Finset.mul_sum]

theorem numeraire_clears (hθ : ∀ j, ∑ i, θ i j = 1)
    (hc : ∑ i, x i = ∑ j, q j) (hb : Budgets θ C p ω m x q) :
    ∑ i, m i = (∑ i, ω i) - ∑ j, C j (q j) := by
  have hs := Finset.sum_congr (s₁ := Finset.univ) rfl (fun i _ => hb i)
  rw [Finset.sum_add_distrib, Finset.sum_add_distrib, ← Finset.mul_sum, hc,
    dividends_sum hθ] at hs
  linarith

/-- The first welfare theorem for the partial equilibrium model. -/
theorem first_welfare (h : Competitive B C p x q) (hθ : ∀ j, ∑ i, θ i j = 1)
    (hb : Budgets θ C p ω m x q) : ParetoEfficient B C ω m x q := by
  have hm := numeraire_clears hθ h.clears hb
  refine ⟨⟨⟨h.demand, h.supply, h.clears.le⟩, hm.le⟩, ?_⟩
  rintro ⟨n, y, r, hf, hweak, i, hi⟩
  have hs : (∑ k, (m k + B k (x k))) < ∑ k, (n k + B k (y k)) :=
    Finset.sum_lt_sum (fun k _ => hweak k) ⟨i, Finset.mem_univ i, hi⟩
  rw [Finset.sum_add_distrib, Finset.sum_add_distrib] at hs
  have hmax := competitive_maximizes_surplus h hf.1
  unfold surplus at hmax
  linarith [hf.2]

/-- At a supporting price, any resource-exhausting distribution of the
numeraire is implemented by the book's balanced lump-sum transfers. -/
theorem balanced_transfers (hθ : ∀ j, ∑ i, θ i j = 1)
    (h : Competitive B C p x q) (hm : ∑ i, m i = (∑ i, ω i) - ∑ j, C j (q j)) :
    ∃ T : I → ℝ, (∑ i, T i) = 0 ∧ Budgets θ C p (ω + T) m x q := by
  let T := fun i => m i + p * x i - ω i - dividend θ C p q i
  have hb : Budgets θ C p (ω + T) m x q := by
    intro i
    simp only [Pi.add_apply, T]
    ring
  have ht := numeraire_clears hθ h.clears hb
  simp only [Pi.add_apply, Finset.sum_add_distrib] at ht
  exact ⟨T, by linarith, hb⟩

/-- For a separable objective on a product, a profitable change in one
coordinate would strictly increase the whole sum. -/
private theorem component_maximizes (f : I → ℝ → ℝ) (hx : ∀ i, 0 ≤ x i)
    (h : ∀ y : I → ℝ, (∀ i, 0 ≤ y i) → (∑ i, f i (y i)) ≤ ∑ i, f i (x i))
    (i : I) (t : ℝ) (ht : 0 ≤ t) : f i t ≤ f i (x i) := by
  classical
  by_contra! hlt
  let y := fun k => if k = i then t else x k
  have hy : ∀ k, 0 ≤ y k := fun k => by
    dsimp [y]
    split
    · exact ht
    · exact hx k
  apply (h y hy).not_gt
  apply Finset.sum_lt_sum
  · intro k _
    by_cases hk : k = i
    · subst k
      simpa [y] using hlt.le
    · simp [y, hk]
  · exact ⟨i, Finset.mem_univ i, by simpa [y] using hlt⟩

/-- A nonnegative resource multiplier gives a global Lagrangian upper bound
equal to the surplus at the proposed feasible solution. This is the saddle
point formulation, with no goods constraint on the comparison quantities. -/
def IsResourceMultiplier (B : I → ℝ → ℝ) (C : J → ℝ → ℝ)
    (p : ℝ) (x : I → ℝ) (q : J → ℝ) : Prop :=
  0 ≤ p ∧ ∀ (y : I → ℝ) (r : J → ℝ), (∀ i, 0 ≤ y i) → (∀ j, 0 ≤ r j) →
    surplus B C y r + p * ((∑ j, r j) - ∑ i, y i) ≤ surplus B C x q

/-- The second welfare theorem, conditional on the planner's resource
multiplier. Strictly increasing benefits force a positive supporting price. -/
theorem second_welfare [Nonempty I] (hf : GoodsFeasible x q)
    (hμ : IsResourceMultiplier B C p x q)
    (hinc : ∀ i, StrictMonoOn (B i) (Set.Ici 0))
    (hθ : ∀ j, ∑ i, θ i j = 1) (hm : ∑ i, m i = (∑ i, ω i) - ∑ j, C j (q j)) :
    Competitive B C p x q ∧
      ∃ T : I → ℝ, (∑ i, T i) = 0 ∧ Budgets θ C p (ω + T) m x q := by
  have hs : ∀ (y : I → ℝ) (r : J → ℝ), (∀ i, 0 ≤ y i) → (∀ j, 0 ≤ r j) →
      (∑ i, (B i (y i) - p * y i)) + (∑ j, (p * r j - C j (r j))) ≤
      (∑ i, (B i (x i) - p * x i)) + (∑ j, (p * q j - C j (q j))) := by
    intro y r hy hr
    rw [net_benefits_identity, net_benefits_identity]
    exact (hμ.2 y r hy hr).trans
      (le_add_of_nonneg_right (mul_nonneg hμ.1 (sub_nonneg.mpr hf.2.2)))
  have hc := component_maximizes (fun i t => B i t - p * t) hf.1
    (fun y hy => le_of_add_le_add_right (hs y q hy hf.2.1))
  have hd := component_maximizes (fun j t => p * t - C j t) hf.2.1
    (fun r hr => le_of_add_le_add_left (hs x r hf.1 hr))
  have hp : 0 < p := by
    obtain ⟨i⟩ := ‹Nonempty I›
    have hlt : x i < x i + 1 := lt_add_one _
    have ht := (hf.1 i).trans hlt.le
    have hb := hinc i (hf.1 i) ht hlt
    by_contra! hn
    have hi := hc i _ ht
    rw [le_antisymm hn hμ.1] at hi
    linarith
  have hclear : ∑ i, x i = ∑ j, q j := by
    refine le_antisymm hf.2.2 (le_of_not_gt ?_)
    intro hslack
    exact (hμ.2 x q hf.1 hf.2.1).not_gt
      (lt_add_of_pos_right _ (mul_pos hp (sub_pos.mpr hslack)))
  have h : Competitive B C p x q := ⟨hp, hf.1, hf.2.1, hc, hd, hclear⟩
  exact ⟨h, balanced_transfers hθ h hm⟩

end Textbook.Quasilinear
