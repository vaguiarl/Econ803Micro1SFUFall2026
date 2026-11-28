import Mathlib.Basic.Real.Basic
import Mathlib.Logic.Relation
import Mathlib.Tactic.Linarith

/-!
# Comparisons at observed price thresholds

Affordability at a pair of dates gives a strict and a weak threshold
implication. A feasible assignment of their truth values exists precisely
when truth cannot imply falsehood along a path.
-/

set_option autoImplicit false
namespace ThresholdCore

/-- Tie-aware two-date affordability consistency at an increasing public
quantity. The threshold k represents (c_t-c_s)/(Q_s-Q_t). -/
theorem member_pair_iff_upward (a_t a_s k d : ℝ) (hd : 0 < d) :
    (((a_t - k) * d ≤ 0 → ¬ (k - a_s) * d < 0) ∧
      ((a_t - k) * d < 0 → ¬ (k - a_s) * d ≤ 0)) ↔
    ((k < a_s → k < a_t) ∧ (k ≤ a_s → k ≤ a_t)) := by
  have hn : ¬ d ≤ 0 := not_le.mpr hd
  simp only [mul_nonpos_iff, mul_neg_iff, hd, hd.le, hn,
    not_lt.mpr hd.le, and_true, and_false,
    false_or, sub_nonpos, sub_neg, not_lt, not_le]
  constructor
  · rintro ⟨hweak, hstrict⟩
    constructor
    · intro h
      by_contra hn
      exact (not_le.mpr h) (hweak (not_lt.mp hn))
    · intro h
      by_contra hn
      exact (not_lt.mpr h) (hstrict (not_le.mp hn))
  · rintro ⟨hstrict, hweak⟩
    constructor
    · intro h
      by_contra hn
      exact (not_lt.mpr h) (hstrict (not_le.mp hn))
    · intro h
      by_contra hn
      exact (not_le.mpr h) (hweak (not_lt.mp hn))

/-- The same equivalence for the actual expenditure differences, under the
threshold identity. This avoids any hidden normalization of observed data. -/
theorem raw_member_pair_iff_upward (c_t c_s q_t q_s a_t a_s k : ℝ)
    (hq : q_t < q_s) (hk : c_t - c_s = k * (q_s - q_t)) :
    ((c_s - c_t + a_t * (q_s - q_t) ≤ 0 →
        ¬ c_t - c_s + a_s * (q_t - q_s) < 0) ∧
      (c_s - c_t + a_t * (q_s - q_t) < 0 →
        ¬ c_t - c_s + a_s * (q_t - q_s) ≤ 0)) ↔
    ((k < a_s → k < a_t) ∧ (k ≤ a_s → k ≤ a_t)) := by
  have hf : c_s - c_t + a_t * (q_s - q_t) = (a_t - k) * (q_s - q_t) := by
    nlinarith [hk]
  have hr : c_t - c_s + a_s * (q_t - q_s) = (k - a_s) * (q_s - q_t) := by
    nlinarith [hk]
  rw [hf, hr]
  exact member_pair_iff_upward a_t a_s k (q_s - q_t) (sub_pos.mpr hq)

/-- Residual prices P-x reverse the orientation of both cutoff implications. -/
theorem residual_upward_iff (x_t x_s p_t p_s k : ℝ) :
    ((k < p_s - x_s → k < p_t - x_t) ∧
      (k ≤ p_s - x_s → k ≤ p_t - x_t)) ↔
    ((p_t - k < x_t → p_s - k < x_s) ∧
      (p_t - k ≤ x_t → p_s - k ≤ x_s)) := by
  constructor
  · rintro ⟨hs, hw⟩
    constructor
    · intro h
      by_contra hn
      have hh : k ≤ p_s - x_s := by linarith
      have := hw hh
      linarith
    · intro h
      by_contra hn
      have hh : k < p_s - x_s := by linarith
      have := hs hh
      linarith
  · rintro ⟨hs, hw⟩
    constructor
    · intro h
      by_contra hn
      have hh : p_t - k ≤ x_t := by linarith
      have := hw hh
      linarith
    · intro h
      by_contra hn
      have hh : p_t - k < x_t := by linarith
      have := hs hh
      linarith

/-- Equal public quantities cannot create a two-date weak/strict reversal. -/
theorem equal_quantity_pair (c_t c_s : ℝ) :
    (c_s - c_t ≤ 0 → ¬ c_t - c_s < 0) ∧
    (c_s - c_t < 0 → ¬ c_t - c_s ≤ 0) := by
  constructor <;> intro h hn <;> linarith

/-- Pure implication graphs with fixed true and false vertices are satisfiable
exactly when there is no directed path from true to false. No finiteness or
decidability assumption is needed for this logical characterization. -/
theorem implication_labeling_iff_no_path {V : Type*}
    (edge : V → V → Prop) (truth falsity : V) :
    (∃ label : V → Prop, label truth ∧ ¬ label falsity ∧
      ∀ u v, edge u v → label u → label v) ↔
    ¬ Relation.ReflTransGen edge truth falsity := by
  constructor
  · rintro ⟨label, ht, hf, preserves⟩ path
    have reaches_label : ∀ {v}, Relation.ReflTransGen edge truth v → label v := by
      intro v hv
      induction hv with
      | refl => exact ht
      | @tail u v path huv ih => exact preserves u v huv ih
    exact hf (reaches_label path)
  · intro h
    refine ⟨Relation.ReflTransGen edge truth, .refl, h, ?_⟩
    intro u v huv hu
    exact hu.tail huv


end ThresholdCore
