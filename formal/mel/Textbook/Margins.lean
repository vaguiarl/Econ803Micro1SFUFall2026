import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-! The linear term in each exact change gives the marginal comparison.
The identities hold over the reals. For a feasible trade both the initial
and final consumption and production quantities must be nonnegative. -/

namespace Textbook.Bakery

/-- Ana finances an extra h units of bread at the posted price r. -/
theorem household_utility_change (x y r h : ℝ) :
    (x + h) * (y - r * h) - x * y = h * (y - r * x) - r * h ^ 2 := by
  ring

/-- Luis sells the additional output at the same price. -/
theorem firm_profit_change (q r h : ℝ) :
    (r * (q + h) - (q + h) ^ 2 / 2) - (r * q - q ^ 2 / 2) =
      h * (r - q) - h ^ 2 / 2 := by
  ring

/-- Transferring the exact increase in cost leaves Luis's consumption unchanged. -/
theorem compensated_resource_balance (y z q h : ℝ) :
    (y - q * h - h ^ 2 / 2) + z + (q + h) ^ 2 / 2 =
      y + z + q ^ 2 / 2 := by
  ring

/-- Ana receives the extra bread and covers the full increase in cost. -/
theorem compensated_utility_change (x y q h : ℝ) :
    (x + h) * (y - q * h - h ^ 2 / 2) - x * y =
      h * (y - q * x) - (q + x / 2) * h ^ 2 - h ^ 3 / 2 := by
  ring

/-- At two kilos, making a third improves Ana's utility with Luis still at two. -/
theorem third_kilo_improvement :
    let x : ℝ := 2
    let y : ℝ := 8
    let q : ℝ := 2
    let h : ℝ := 1
    let y' := y - q * h - h ^ 2 / 2
    x + h = 3 ∧ x + h = q + h ∧ y' = 11 / 2 ∧
      y' + 2 + (q + h) ^ 2 / 2 = 12 ∧
      (x + h) * y' = 33 / 2 ∧ x * y < (x + h) * y' := by
  norm_num


/-- At a rate a per additional kilo, each side strictly gains precisely
between the average incremental cost and the buyer's reservation rate. -/
theorem slice_trade_interval (h a : ℝ) (hh : 0 < h) :
    ((2 + h) * (8 - a * h) > 16 ∧
      4 + a * h - (2 + h)^2 / 2 > 2) ↔
    2 + h / 2 < a ∧ a < 8 / (2 + h) := by
  have hp : 0 < 2 + h := by linarith
  rw [lt_div_iff₀ hp]
  have buyer : (2 + h) * (8 - a * h) > 16 ↔ a * (2 + h) < 8 := by
    rw [← mul_lt_mul_iff_right₀ hh]
    constructor <;> intro hx <;> linarith
  have seller : 4 + a * h - (2 + h)^2 / 2 > 2 ↔ 2 + h / 2 < a := by
    rw [← mul_lt_mul_iff_right₀ hh]
    constructor <;> intro hx <;> linarith
  rw [buyer, seller, and_comm]

/-- The open interval is nonempty exactly below the positive cutoff
sqrt(17) minus three. Squaring the two positive sides avoids a radical. -/
theorem slice_trade_cutoff (h : ℝ) (hh : 0 < h) :
    (∃ a : ℝ, (2 + h) * (8 - a * h) > 16 ∧
      4 + a * h - (2 + h)^2 / 2 > 2) ↔ (h + 3)^2 < 17 := by
  have hp : 0 < 2 + h := by linarith
  simp only [slice_trade_interval h _ hh]
  constructor
  · rintro ⟨a, hl, hu⟩
    have hlt := (lt_div_iff₀ hp).mp (lt_trans hl hu)
    linarith
  · intro hk
    have hlt : 2 + h/2 < 8 / (2 + h) := by
      rw [lt_div_iff₀ hp]
      linarith
    exact exists_between hlt

end Textbook.Bakery
