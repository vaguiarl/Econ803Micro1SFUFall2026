import Textbook.Surplus
import Textbook.Tangents

/-!
# Chapter 10. From the planner's differential conditions to competitive trade

We use the one-sided derivative at zero. Prices below the first unit's
marginal cost are consistent with zero supply. Applying the same argument
to negative benefit and negative price gives the demand inequality.
-/

namespace Textbook.Quasilinear

open Set

/-- The scalar optimality conditions for a nonnegative quantity. -/
def Response (M : ℝ → ℝ) (p x : ℝ) : Prop :=
  0 ≤ x ∧ p ≤ M x ∧ (0 < x → p = M x)

theorem response_optimal {C M : ℝ → ℝ} {p x : ℝ} (hc : ConvexOn ℝ (Ici 0) C)
    (hd : HasDerivWithinAt C (M x) (Ici 0) x) (hx : Response M p x)
    (t : ℝ) (ht : 0 ≤ t) : p * t - C t ≤ p * x - C x := by
  have h := cost_tangent hc hd hx.1 ht
  rcases hx.1.eq_or_lt with he | hp
  · subst x
    linarith [mul_le_mul_of_nonneg_right hx.2.1 ht]
  · rw [hx.2.2 hp]
    linarith

theorem demand_optimal {B M : ℝ → ℝ} {p x : ℝ} (hb : ConcaveOn ℝ (Ici 0) B)
    (hd : HasDerivWithinAt B (M x) (Ici 0) x) (hx : Response (-M) (-p) x)
    (t : ℝ) (ht : 0 ≤ t) : B t - p * t ≤ B x - p * x := by
  have h := response_optimal hb.neg hd.neg hx t ht
  simp only [Pi.neg_apply] at h
  linarith

variable {I J : Type*} [Fintype I] [Fintype J]
  {B b : I → ℝ → ℝ} {C c : J → ℝ → ℝ} {θ : I → J → ℝ}
  {p : ℝ} {x m ω : I → ℝ} {q : J → ℝ}

/-- Complementary slackness and the individual marginal conditions give
the global Lagrangian inequality, even at a corner. -/
theorem multiplier_of_marginals
    (hb : ∀ i, ConcaveOn ℝ (Ici 0) (B i)) (hc : ∀ j, ConvexOn ℝ (Ici 0) (C j))
    (db : ∀ i, HasDerivWithinAt (B i) (b i (x i)) (Ici 0) (x i))
    (dc : ∀ j, HasDerivWithinAt (C j) (c j (q j)) (Ici 0) (q j))
    (hx : ∀ i, Response (-(b i)) (-p) (x i)) (hq : ∀ j, Response (c j) p (q j))
    (hp : 0 ≤ p) (hslack : p * ((∑ j, q j) - ∑ i, x i) = 0) :
    IsResourceMultiplier B C p x q := by
  refine ⟨hp, fun y r hy hr => ?_⟩
  have hs := add_le_add
    (Finset.sum_le_sum (s := Finset.univ) fun i _ =>
      demand_optimal (hb i) (db i) (hx i) (y i) (hy i))
    (Finset.sum_le_sum (s := Finset.univ) fun j _ =>
      response_optimal (hc j) (dc j) (hq j) (r j) (hr j))
  rw [net_benefits_identity, net_benefits_identity, hslack, add_zero] at hs
  exact hs

/-- The planner's KKT conditions suffice for decentralization with balanced
transfers. Strict increase forces a positive price and goods clearing. -/
theorem decentralization [Nonempty I]
    (hb : ∀ i, ConcaveOn ℝ (Ici 0) (B i)) (hc : ∀ j, ConvexOn ℝ (Ici 0) (C j))
    (db : ∀ i, HasDerivWithinAt (B i) (b i (x i)) (Ici 0) (x i))
    (dc : ∀ j, HasDerivWithinAt (C j) (c j (q j)) (Ici 0) (q j))
    (hx : ∀ i, Response (-(b i)) (-p) (x i)) (hq : ∀ j, Response (c j) p (q j))
    (hf : (∑ i, x i) ≤ ∑ j, q j)
    (hp : 0 ≤ p) (hslack : p * ((∑ j, q j) - ∑ i, x i) = 0)
    (hinc : ∀ i, StrictMonoOn (B i) (Ici 0))
    (hθ : ∀ j, ∑ i, θ i j = 1) (hm : ∑ i, m i = (∑ i, ω i) - ∑ j, C j (q j)) :
    Competitive B C p x q ∧
      ∃ T : I → ℝ, (∑ i, T i) = 0 ∧ Budgets θ C p (ω + T) m x q :=
  second_welfare ⟨fun i => (hx i).1, fun j => (hq j).1, hf⟩
    (multiplier_of_marginals hb hc db dc hx hq hp hslack) hinc hθ hm

end Textbook.Quasilinear
