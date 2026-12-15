import MathEconLib.RevealedPreference.Basic

/-! Finite comparisons in Chapters 3, 8 and 9. The Gorman step takes Roy's
identity as input. The firm theorem concerns an arbitrary finite number of
firms, with a common price vector, and no convexity assumptions. -/
namespace Textbook
open MathEconLib.RevealedPreference
variable {L : ℕ} {I : Type*}

/-- WARP at two distinct purchases. At compensated wealth the old purchase
is affordable at the second observation, so WARP rules out the reverse. -/
theorem compensatedStrict {p q x y : Bundle L} {w v : ℝ}
    (hx : dot p x = w) (hy : dot q y = v) (hc : v = dot q x) (hd : x ≠ y)
    (hwarp : y ≠ x → dot q x ≤ v → w < dot p y) :
    dot (q - p) (y - x) < 0 := by
  have h := hwarp hd.symm hc.ge
  rw [show dot (q - p) (y - x) = dot q (y - x) - dot p (y - x)
        from sub_dotProduct _ _ _, dot_sub, dot_sub]
  linarith

/-- A single utility in a single coalition gives ordinary maximization. -/
theorem singletonComparison {X : Type*} (A : Set X) (u : X → ℝ) (x : X) :
    (x ∈ A ∧ ∀ y ∈ A, 0 ≤ u x - u y) ↔ (x ∈ A ∧ ∀ y ∈ A, u y ≤ u x) := by
  simp only [sub_nonneg]

variable [Fintype I]

/-- Given the individual Roy equations in Gorman form, the allocation of W
across households drops out. Here a and b are the price gradients, d is the
common positive wealth coefficient. -/
theorem gorman (x a : I → Bundle L) (b : Bundle L) (d W : ℝ) (w : I → ℝ)
    (hW : ∑ i, w i = W)
    (hroy : ∀ i j, x i j = -(a i j + w i * b j) / d) (j : Fin L) :
    ∑ i, x i j = -(∑ i, a i j) / d + (-b j / d) * W := by
  simp_rw [hroy]
  simp only [div_eq_mul_inv]
  rw [← Finset.sum_mul, Finset.sum_neg_distrib, Finset.sum_add_distrib,
      ← Finset.sum_mul, hW]
  ring

/-- A finite sum of individual plans is profit maximizing precisely when
every component is. The aggregate technology is the image of the feasible
profiles under summation. -/
theorem profitAggregation (p : Bundle L) (Y : I → Set (Bundle L)) (y : I → Bundle L)
    (hy : ∀ i, y i ∈ Y i) :
    (∀ z : I → Bundle L, (∀ i, z i ∈ Y i) → dot p (∑ i, z i) ≤ dot p (∑ i, y i)) ↔
    (∀ i, ∀ z ∈ Y i, dot p z ≤ dot p (y i)) := by
  classical
  have val (z : I → Bundle L) : dot p (∑ i, z i) = ∑ i, dot p (z i) := by
    simp only [dot, dotProduct, Finset.sum_apply, Finset.mul_sum]
    exact Finset.sum_comm
  constructor
  · intro h i a ha
    let z := Function.update y i a
    have hz : ∀ j, z j ∈ Y j := by
      intro j
      by_cases hj : j = i
      · subst j; simpa [z] using ha
      · simpa [z, hj] using hy j
    have hval := h z hz
    rw [val, val, ← Finset.add_sum_erase _ _ (Finset.mem_univ i),
        ← Finset.add_sum_erase Finset.univ (fun j => dot p (y j)) (Finset.mem_univ i)] at hval
    have rest : ∑ j ∈ Finset.univ.erase i, dot p (z j) =
        ∑ j ∈ Finset.univ.erase i, dot p (y j) := by
      apply Finset.sum_congr rfl
      intro j hj
      simp [z, (Finset.mem_erase.mp hj).1]
    rw [rest, add_le_add_iff_right] at hval
    simpa [z] using hval
  · intro h z hz
    rw [val, val]
    exact Finset.sum_le_sum fun i _ => h i (z i) (hz i)

end Textbook
