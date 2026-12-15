import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

namespace Textbook.Bakery

theorem household_candidate_feasible (r w : ℝ) (hr : 0 < r) (hw : 0 < w) :
    0 ≤ w / (2 * r) ∧ 0 ≤ w / 2 ∧ r * (w / (2 * r)) + w / 2 = w := by
  constructor
  · positivity
  constructor
  · positivity
  · field_simp
    ring

theorem household_bound (r w x y : ℝ) (hr : 0 < r) (hw : 0 < w)
    (hx : 0 ≤ x) (hy : 0 ≤ y) (hb : r * x + y ≤ w) :
    x * y ≤ (w / (2 * r)) * (w / 2) := by
  have he : r * (w / (2 * r)) = w / 2 := by
    field_simp
  have hs : 0 ≤ (w - (r * x + y)) * (w + (r * x + y)) := by
    apply mul_nonneg <;> nlinarith
  have hg : 4 * r * (x * y) ≤ w ^ 2 := by
    nlinarith [sq_nonneg (r * x - y)]
  have hv : 4 * r * ((w / (2 * r)) * (w / 2)) = w ^ 2 := by
    nlinarith [he]
  nlinarith

theorem household_unique (r w x y : ℝ) (hr : 0 < r) (hw : 0 < w)
    (hx : 0 ≤ x) (hy : 0 ≤ y) (hb : r * x + y ≤ w)
    (heq : x * y = (w / (2 * r)) * (w / 2)) :
    x = w / (2 * r) ∧ y = w / 2 := by
  have he : r * (w / (2 * r)) = w / 2 := by
    field_simp
  have hs : 0 ≤ (w - (r * x + y)) * (w + (r * x + y)) := by
    apply mul_nonneg <;> nlinarith
  have hv : 4 * r * (x * y) = w ^ 2 := by
    rw [heq]
    nlinarith [he]
  have hd : r * x = y := by
    nlinarith [sq_nonneg (r * x - y)]
  have hy' : y = w / 2 := by
    nlinarith [sq_nonneg (w - 2 * y)]
  constructor
  · nlinarith
  · exact hy'

theorem firm_candidate_feasible (r : ℝ) (hr : 0 < r) : 0 ≤ r := le_of_lt hr

theorem firm_profit_bound (r q : ℝ) :
    r * q - q ^ 2 / 2 ≤ r * r - r ^ 2 / 2 := by
  nlinarith [sq_nonneg (q - r)]

theorem firm_profit_unique (r q : ℝ)
    (heq : r * q - q ^ 2 / 2 = r * r - r ^ 2 / 2) : q = r := by
  nlinarith [sq_nonneg (q - r)]

theorem bread_clearing_iff (r w : ℝ) (hr : 0 < r) :
    w / (2 * r) = r ↔ r ^ 2 = w / 2 := by
  have he : r * (w / (2 * r)) = w / 2 := by field_simp
  constructor <;> intro h <;> nlinarith

theorem distribution_accounting (r w : ℝ) (hr : 0 < r) (hw : 0 < w)
    (hw12 : w ≤ 12) (hr2 : r ^ 2 = w / 2) :
    0 ≤ r ∧ 0 ≤ w / 2 ∧ 3 ≤ 12 - 3 * w / 4 ∧
    w / 2 + (12 - 3 * w / 4) + r ^ 2 / 2 = 12 ∧
    r * r + w / 2 = w ∧
    r * r - r ^ 2 / 2 = w / 4 := by
  refine ⟨le_of_lt hr, by positivity, by linarith, ?_, ?_, ?_⟩
  all_goals nlinarith

theorem distribution_pareto_certificate (r w x y q z : ℝ)
    (hr : 0 < r) (hw : 0 < w) (_hw12 : w ≤ 12) (hr2 : r ^ 2 = w / 2)
    (hx : 0 ≤ x) (hy : 0 ≤ y) (_hq : 0 ≤ q) (_hz : 0 ≤ z)
    (hgoods : x ≤ q) (hresource : y + z + q ^ 2 / 2 ≤ 12)
    (hana : r * (w / 2) ≤ x * y) (hluis : 12 - 3 * w / 4 ≤ z) :
    x * y = r * (w / 2) ∧ z = 12 - 3 * w / 4 := by
  have hsupply : r * q - q ^ 2 / 2 ≤ w / 4 := by
    have hprofit := firm_profit_bound r q
    nlinarith
  have hbudget : r * x + y ≤ w := by
    nlinarith
  have hclears : w / (2 * r) = r := (bread_clearing_iff r w hr).2 hr2
  have hupper := household_bound r w x y hr hw hx hy hbudget
  rw [hclears] at hupper
  have heq : x * y = r * (w / 2) := le_antisymm hupper hana
  have hop := household_unique r w x y hr hw hx hy hbudget (by simpa [hclears] using heq)
  have hspend : r * x + y = w := by
    rw [hop.1, hop.2]
    exact (household_candidate_feasible r w hr hw).2.2
  exact ⟨heq, by nlinarith⟩

theorem pareto_certificate (r x y q z : ℝ) (hr : 0 < r) (hr2 : r ^ 2 = 6)
    (hx : 0 ≤ x) (hy : 0 ≤ y) (_hq : 0 ≤ q) (_hz : 0 ≤ z)
    (hgoods : x ≤ q) (hresource : y + z + q ^ 2 / 2 ≤ 12)
    (hana : 6 * r ≤ x * y) (hluis : 3 ≤ z) :
    x * y = 6 * r ∧ z = 3 := by
  have hsupply : r * q - q ^ 2 / 2 ≤ 3 := by
    nlinarith [sq_nonneg (q - r)]
  have hbudget : r * x + y ≤ 12 := by
    nlinarith
  have hvalue : (12 / (2 * r)) * (12 / 2) = 6 * r := by
    have he : r * (12 / (2 * r)) = 6 := by
      field_simp
      norm_num
    have hc : 12 / (2 * r) = r := by nlinarith
    rw [hc]
    ring
  have hupper := household_bound r 12 x y hr (by norm_num) hx hy hbudget
  rw [hvalue] at hupper
  have heq : x * y = 6 * r := le_antisymm hupper hana
  have hop := household_unique r 12 x y hr (by norm_num) hx hy hbudget (heq.trans hvalue.symm)
  have hspend : r * x + y = 12 := by
    rw [hop.1, hop.2]
    exact (household_candidate_feasible r 12 hr (by norm_num)).2.2
  exact ⟨heq, by nlinarith⟩

end Textbook.Bakery
