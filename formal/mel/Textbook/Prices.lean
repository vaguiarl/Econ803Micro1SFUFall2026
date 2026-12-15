import MathEconLib.RevealedPreference.Basic

/-!
# Chapter 11. The normalized price map

Here `z` denotes excess demand evaluated at the current price. The fixed-point
argument uses only aggregate affordability. Exact clearing follows when
prices are positive and consumers exhaust their budgets.
-/

namespace Textbook

open MathEconLib.RevealedPreference

variable {L : ℕ} {p z : Bundle L}

/-- Nonnegative prices with unit sum, including the boundary. -/
def InPriceSimplex (p : Bundle L) : Prop :=
  Nonnegative p ∧ ∑ i, p i = 1

/-- The total positive excess demand at the current price. -/
noncomputable def totalShortage (z : Bundle L) : ℝ :=
  ∑ i, max (z i) 0

/-- Add each shortage to its price weight and renormalize. -/
noncomputable def priceUpdate (p z : Bundle L) : Bundle L :=
  fun i => (p i + max (z i) 0) / (1 + totalShortage z)

private theorem totalShortage_nonneg (z : Bundle L) : 0 ≤ totalShortage z :=
  Finset.sum_nonneg fun _ _ => le_max_right _ _

private theorem priceDenominator_pos (z : Bundle L) : 0 < 1 + totalShortage z :=
  add_pos_of_pos_of_nonneg zero_lt_one (totalShortage_nonneg z)

/-- The map sends the entire closed simplex into itself for any excess demand. -/
theorem priceUpdate_inSimplex (hp : InPriceSimplex p) (z : Bundle L) :
    InPriceSimplex (priceUpdate p z) := by
  constructor
  · intro i
    exact div_nonneg (add_nonneg (hp.1 i) (le_max_right _ _)) (priceDenominator_pos z).le
  · simp only [priceUpdate, div_eq_mul_inv, ← Finset.sum_mul, Finset.sum_add_distrib, hp.2]
    exact mul_inv_cancel₀ (priceDenominator_pos z).ne'

/-- At a fixed point, shortages are proportional to price weights. -/
theorem priceUpdate_fixed_shortage (hfix : priceUpdate p z = p) (i : Fin L) :
    max (z i) 0 = totalShortage z * p i := by
  have hi : (p i + max (z i) 0) / (1 + totalShortage z) = p i := congrFun hfix i
  have h := (div_eq_iff (priceDenominator_pos z).ne').mp hi
  linarith

/-- Multiplying aggregate excess expenditure by the total shortage yields
a sum of squares. This identity also holds when all shortages vanish. -/
theorem priceUpdate_fixed_identity (hfix : priceUpdate p z = p) :
    totalShortage z * dot p z = ∑ i, (max (z i) 0) ^ 2 := by
  unfold dot dotProduct
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← mul_assoc, ← priceUpdate_fixed_shortage hfix i]
  rcases le_total (z i) 0 with hi | hi
  · rw [max_eq_right hi, zero_mul, zero_pow (by decide)]
  · rw [max_eq_left hi, sq]

/-- Aggregate affordability rules out every positive excess demand, including
at a zero price. The fixed-point equation alone suffices for the price step. -/
theorem priceUpdate_fixed_nonpos (hfix : priceUpdate p z = p) (hbudget : dot p z ≤ 0) :
    ∀ i, z i ≤ 0 := by
  have h := mul_nonpos_of_nonneg_of_nonpos (totalShortage_nonneg z) hbudget
  rw [priceUpdate_fixed_identity hfix] at h
  intro i
  have hi : (max (z i) 0) ^ 2 ≤ ∑ j, (max (z j) 0) ^ 2 :=
    Finset.single_le_sum (f := fun j => (max (z j) 0) ^ 2)
      (fun j _ => sq_nonneg _) (Finset.mem_univ i)
  by_contra hpos
  have hstrict : 0 < max (z i) 0 := (lt_of_not_ge hpos).trans_le (le_max_left _ _)
  exact (pow_pos hstrict 2).not_ge (hi.trans h)

/-- With positive prices and Walras' law, every market clears exactly. -/
theorem priceUpdate_fixed_clears (hfix : priceUpdate p z = p) (hp : ∀ i, 0 < p i)
    (hwalras : dot p z = 0) : z = 0 := by
  by_contra hne
  have hlt := dot_strictlyIncreasing_of_pos hp (x := 0) (z := z)
    ⟨priceUpdate_fixed_nonpos hfix hwalras.le, Ne.symm hne⟩
  rw [dot_zero_right, hwalras] at hlt
  exact lt_irrefl _ hlt

end Textbook
