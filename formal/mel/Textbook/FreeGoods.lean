import Textbook.Prices
import Textbook.Duality

/-!
# Positive prices and endowment income

Utility is compared only on the consumption set. A small increase in one
good proves local nonsatiation. The same improvement rules out an optimum
when the extra units of that good cost nothing or reduce expenditure.
-/

namespace Textbook

open MathEconLib.RevealedPreference

variable {L : ℕ}

private theorem improve_one_good {u : Utility L} {x : Bundle L}
    (hm : StrictMonoOn u {z | Nonnegative z}) (hx : Nonnegative x)
    (i : Fin L) {t : ℝ} (ht : 0 < t) :
    Nonnegative (x + t • (Pi.single i 1 : Bundle L)) ∧
    u x < u (x + t • (Pi.single i 1 : Bundle L)) := by
  have hinc : x ≤ x + t • (Pi.single i 1 : Bundle L) := by
    intro j
    by_cases he : j = i
    · simpa [he] using ht.le
    · simp [he]
  have hy : Nonnegative (x + t • (Pi.single i 1 : Bundle L)) :=
    fun j => (hx j).trans (hinc j)
  refine ⟨hy, hm hx hy (strictDominates_iff_lt.mp ⟨hinc, ?_⟩)⟩
  intro he
  have h : x i + t = x i := by simpa using congrFun he i
  exact (lt_add_of_pos_right (x i) ht).ne h.symm

/-- Strict increase on the orthant suffices, even at a boundary bundle. -/
theorem orthant_lns [NeZero L] {u : Utility L}
    (hm : StrictMonoOn u {x | Nonnegative x}) : LocallyNonsatiated u := by
  intro x hx V hV hxV
  let d : Bundle L := Pi.single 0 1
  let f : ℝ → Bundle L := fun t => x + t • d
  have hf : Continuous f :=
    continuous_pi fun j => continuous_const.add (continuous_id.mul (continuous_const (y := d j)))
  have hz : (0 : ℝ) ∈ f ⁻¹' V := by simpa [f] using hxV
  obtain ⟨δ, hδ, hb⟩ := Metric.isOpen_iff.mp (hV.preimage hf) 0 hz
  have ht : 0 < δ / 2 := half_pos hδ
  refine ⟨f (δ / 2), hb ?_, improve_one_good hm hx 0 ht⟩
  rw [Metric.mem_ball, Real.dist_eq, sub_zero, abs_of_pos ht]
  linarith

/-- At a Marshallian optimum every good has a strictly positive price. -/
theorem no_free_goods {u : Utility L} {x p : Bundle L} {w : ℝ}
    (hm : StrictMonoOn u {x | Nonnegative x}) (hx : Marshallian u p w x) :
    ∀ i, 0 < p i := by
  intro i
  by_contra! hi
  obtain ⟨hy, hbetter⟩ := improve_one_good hm hx.1 i zero_lt_one
  apply hbetter.not_ge
  apply hx.2.2 _ hy
  rw [one_smul, dot, dotProduct_add, dotProduct_single, mul_one]
  exact (add_le_of_nonpos_right hi).trans hx.2.1

/-- Even on the boundary of the price simplex a strictly positive endowment
has positive value. This step does not use the existence of consumer demand. -/
theorem endowment_income_pos {ω p : Bundle L}
    (hp : InPriceSimplex p) (hw : ∀ i, 0 < ω i) : 0 < dot p ω := by
  have hn : p ≠ 0 := by
    intro he
    have hs := hp.2
    simp [he] at hs
  have h := dot_strictlyIncreasing_of_pos hw (x := p) (z := 0) ⟨hp.1, hn⟩
  rw [dot_zero_right, dot, dotProduct_comm] at h
  exact h

end Textbook
