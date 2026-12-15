import Textbook.Duality

/-! Use the same price and expenditure calculus for an ownership economy
(Chapter 10) and an arbitrary selection of exchange demand (Chapter 11). -/
namespace Textbook.Markets
open MathEconLib.RevealedPreference
noncomputable section

variable {L : ℕ} {I J : Type*} [Fintype I] [Fintype J]
    {p : Bundle L} {x ω : I → Bundle L} {y : J → Bundle L} {θ : I → J → ℝ}

def income (p : Bundle L) (ω : I → Bundle L) (θ : I → J → ℝ) (y : J → Bundle L)
    (i : I) : ℝ := dot p (ω i) + ∑ j, θ i j * dot p (y j)

/-- The consumer, firm and market conditions. Consumer preferences need not
have a utility representation for the change of numeraire. -/
def Equilibrium (X : I → Set (Bundle L)) (Y : J → Set (Bundle L))
    (R : I → Bundle L → Bundle L → Prop) (ω : I → Bundle L) (θ : I → J → ℝ)
    (p : Bundle L) (x : I → Bundle L) (y : J → Bundle L) : Prop :=
  Nonnegative p ∧ p ≠ 0 ∧
  (∀ j, y j ∈ Y j ∧ ∀ a ∈ Y j, dot p a ≤ dot p (y j)) ∧
  (∀ i, x i ∈ X i ∧ dot p (x i) ≤ income p ω θ y i ∧
    ∀ a ∈ X i, dot p a ≤ income p ω θ y i → R i (x i) a) ∧
  (∑ i, x i) = (∑ i, ω i) + ∑ j, y j

omit [Fintype I] in
theorem income_scale (c : ℝ) (i : I) :
    income (c • p) ω θ y i = c * income p ω θ y i := by
  simp only [income, dot, smul_dotProduct, smul_eq_mul, mul_add, Finset.mul_sum]
  congr 1
  exact Finset.sum_congr rfl fun _ _ => mul_left_comm _ _ _

theorem equilibrium_scale {X : I → Set (Bundle L)} {Y : J → Set (Bundle L)}
    {R : I → Bundle L → Bundle L → Prop} (h : Equilibrium X Y R ω θ p x y)
    {c : ℝ} (hc : 0 < c) : Equilibrium X Y R ω θ (c • p) x y := by
  obtain ⟨hp, hn, firm, agent, clear⟩ := h
  refine ⟨fun k => mul_nonneg hc.le (hp k), smul_ne_zero hc.ne' hn, ?_, ?_, clear⟩
  · intro j
    simpa only [dot, smul_dotProduct, smul_eq_mul, mul_le_mul_iff_right₀ hc] using firm j
  · intro i
    simpa only [income_scale, dot, smul_dotProduct, smul_eq_mul, mul_le_mul_iff_right₀ hc]
      using agent i

/-- Budget exhaustion, without market clearing or optimality. -/
theorem ownership_walras (share : ∀ j, ∑ i, θ i j = 1)
    (budget : ∀ i, dot p (x i) = income p ω θ y i) :
    dot p ((∑ i, x i) - (∑ i, ω i) - ∑ j, y j) = 0 := by
  have h : ∑ i, dot p (x i) = (∑ i, dot p (ω i)) + ∑ j, dot p (y j) := by
    simp only [budget, income, Finset.sum_add_distrib]
    rw [Finset.sum_comm (f := fun i j => θ i j * dot p (y j))]
    simp only [← Finset.sum_mul, share, one_mul]
  rw [dot_sub, dot_sub]
  simp only [dot, dotProduct_sum] at h ⊢
  linarith

theorem missing_market {z : Bundle L} (balance : dot p z = 0)
    (k : Fin L) (price : 0 < p k) (rest : ∀ i, i ≠ k → z i = 0) : z k = 0 := by
  unfold dot dotProduct at balance
  rw [Finset.sum_eq_single k (fun i _ hi => by rw [rest i hi, mul_zero])
    (fun h => (h (Finset.mem_univ k)).elim)] at balance
  exact (mul_eq_zero.mp balance).resolve_left price.ne'

/-- All possible excess demands. Ties can be resolved differently at every price. -/
def excess (u : I → Utility L) (ω : I → Bundle L) (p : Bundle L) : Set (Bundle L) :=
  {z | ∃ x : I → Bundle L, (∀ i, Marshallian (u i) p (dot p (ω i)) (x i)) ∧
    z = (∑ i, x i) - ∑ i, ω i}

theorem excess_scale (u : I → Utility L) (ω : I → Bundle L) (p : Bundle L)
    {c : ℝ} (hc : 0 < c) : excess u ω (c • p) = excess u ω p := by
  simp only [excess, Marshallian, dot, smul_dotProduct, smul_eq_mul, mul_le_mul_iff_right₀ hc]

theorem excess_budget_and_bound {u : I → Utility L} {z : Bundle L}
    (lns : ∀ i, LocallyNonsatiated (u i)) (hz : z ∈ excess u ω p) :
    dot p z = 0 ∧ -(∑ i, ω i) ≤ z := by
  obtain ⟨a,h,rfl⟩ := hz
  constructor
  · have eq (i : I) := (marshallian_to_hicksian (lns i) (h i)).2
    rw [dot_sub, sub_eq_zero]
    simp only [dot, dotProduct_sum]
    exact Finset.sum_congr rfl fun i _ => eq i
  · intro k
    have g : 0 ≤ (∑ i, a i) k := by
      rw [Finset.sum_apply]
      exact Finset.sum_nonneg fun i _ => (h i).1 k
    rw [Pi.neg_apply, Pi.sub_apply]
    linarith

end
end Textbook.Markets
