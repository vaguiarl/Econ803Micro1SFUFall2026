import Mathlib.Analysis.Convex.Deriv
import Mathlib.Analysis.Calculus.LineDeriv.Basic
import Mathlib.Analysis.Calculus.LocalExtr.Basic

/-!
# Tangent bounds for concave objectives

Only directions along feasible segments matter, including at a boundary.
The same argument applies to utility on a rectangle, production on an
orthant and scalar benefits or costs on a half line.
-/

namespace Textbook

open Set Filter Topology

theorem concave_tangent {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {s : Set E} {f : E → ℝ} {x y : E} {d : E →L[ℝ] ℝ}
    (hf : ConcaveOn ℝ s f) (hd : HasFDerivWithinAt f d s x)
    (hx : x ∈ s) (hy : y ∈ s) :
    f y - f x ≤ d (y - x) := by
  have line (t : ℝ) : x + t • (y - x) = (1 - t) • x + t • y := by
    rw [smul_sub, sub_smul, one_smul]
    abel
  have hseg : ∀ᶠ t : ℝ in 𝓝[>] 0, x + t • (y - x) ∈ s := by
    filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds
      (Iio_mem_nhds (show (0 : ℝ) < 1 by norm_num))] with t ht hlt
    rw [line]
    exact hf.1 hx hy (sub_nonneg.mpr (le_of_lt hlt)) (le_of_lt ht) (sub_add_cancel _ _)
  have h := hd.hasLineDerivWithinAt (y - x)
  unfold HasLineDerivWithinAt at h
  have h' := h.mono_of_mem_nhdsWithin (s := Ioi 0) hseg
  apply ge_of_tendsto ((hasDerivWithinAt_iff_tendsto_slope' self_notMem_Ioi).mp h')
  filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds
    (Iio_mem_nhds (show (0 : ℝ) < 1 by norm_num))] with t ht hlt
  change 0 < t at ht
  have hmix := hf.2 hx hy (sub_nonneg.mpr (le_of_lt hlt)) ht.le (sub_add_cancel _ _)
  simp only [slope_def_field, sub_zero, zero_smul, add_zero, line t, smul_eq_mul] at hmix ⊢
  exact (le_div_iff₀ ht).mpr (by linarith)

theorem benefit_tangent {s : Set ℝ} {f : ℝ → ℝ} {x y b : ℝ}
    (hf : ConcaveOn ℝ s f) (hd : HasDerivWithinAt f b s x) (hx : x ∈ s) (hy : y ∈ s) :
    f y - f x ≤ b * (y - x) := by
  simpa only [ContinuousLinearMap.toSpanSingleton_apply, smul_eq_mul,
    mul_comm] using concave_tangent hf hd.hasFDerivWithinAt hx hy

theorem cost_tangent {s : Set ℝ} {f : ℝ → ℝ} {x y c : ℝ}
    (hf : ConvexOn ℝ s f) (hd : HasDerivWithinAt f c s x) (hx : x ∈ s) (hy : y ∈ s) :
    c * (y - x) ≤ f y - f x := by
  have h := benefit_tangent hf.neg hd.neg hx hy
  simp only [Pi.neg_apply] at h
  linarith

end Textbook
