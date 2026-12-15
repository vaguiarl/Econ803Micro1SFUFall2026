import Textbook.Tangents
import Mathlib.Analysis.Calculus.Deriv.Prod
import Mathlib.Analysis.Calculus.Deriv.Comp

/-!
# Chapter 11. Leisure, production and a single owner

The wage is per unit of labor. The owner receives profit and may choose
any leisure and consumption pair on the resulting budget.
-/

namespace Textbook.OneOwner

open Set Filter Topology

variable {N p w l c z : ℝ} {u : ℝ × ℝ → ℝ} {f : ℝ → ℝ}

def consumptionSet (N : ℝ) := Icc 0 N ×ˢ Ici (0 : ℝ)

structure Planner (u : ℝ × ℝ → ℝ) (f : ℝ → ℝ) (N l c : ℝ) : Prop where
  mem : (l, c) ∈ consumptionSet N
  feasible : c ≤ f (N - l)
  optimal : ∀ a b, (a, b) ∈ consumptionSet N → b ≤ f (N - a) → u (a, b) ≤ u (l, c)

structure Equilibrium (u : ℝ × ℝ → ℝ) (f : ℝ → ℝ) (N p w l c z : ℝ) : Prop where
  price : 0 < p
  wage : 0 < w
  labor : 0 ≤ z
  profit : ∀ t, 0 ≤ t → p * f t - w * t ≤ p * f z - w * z
  mem : (l, c) ∈ consumptionSet N
  budget : p * c ≤ w * (N - l) + (p * f z - w * z)
  optimal : ∀ a b, (a, b) ∈ consumptionSet N →
    p * b ≤ w * (N - a) + (p * f z - w * z) → u (a, b) ≤ u (l, c)
  labor_clears : z = N - l
  goods_clear : c = f z

/-- Profit maximization makes every technologically feasible bundle affordable. -/
theorem equilibrium_planner (h : Equilibrium u f N p w l c z) : Planner u f N l c := by
  refine ⟨h.mem, by rw [h.goods_clear, h.labor_clears], fun a b hab hf => ?_⟩
  apply h.optimal a b hab
  have hs := h.profit (N - a) (sub_nonneg.mpr hab.1.2)
  linarith [mul_le_mul_of_nonneg_left hf h.price.le]

variable {d : ℝ × ℝ →L[ℝ] ℝ}

/-- Slack would give an unconstrained local optimum in consumption alone. -/
theorem output_binds (h : Planner u f N l c) (hc : 0 < c)
    (hu : HasFDerivAt u d (l, c)) (hm : 0 < d (0, 1)) :
    c = f (N - l) := by
  refine le_antisymm h.feasible (le_of_not_gt fun hs => ?_)
  have hmax : IsLocalMax (fun b => u (l, b)) c := by
    filter_upwards [Ioo_mem_nhds hc hs] with b hb
    exact h.optimal l b ⟨h.mem.1, hb.1.le⟩ hb.2.le
  have hd := (hasDerivAt_const c l).prodMk (hasDerivAt_id' c)
  exact hm.ne' (hmax.hasDerivAt_eq_zero (hu.comp_hasDerivAt c hd))

/-- Differentiate along the actual frontier. No tangency condition is
assumed. Only the marginal utility of consumption needs to be positive. -/
theorem planner_equilibrium (h : Planner u f N l c) (hl : 0 < l) (hn : l < N) (hc : 0 < c)
    (hcu : ConcaveOn ℝ (consumptionSet N) u) (hu : HasFDerivAt u d (l, c))
    (hm : 0 < d (0, 1)) (hcf : ConcaveOn ℝ (Ici 0) f)
    (hf : HasDerivAt f w (N - l)) (hw : 0 < w) :
    Equilibrium u f N 1 w l c (N - l) := by
  have he := output_binds h hc hu hm
  have hder : HasDerivAt (fun a => f (N - a)) (-w) l := by
    simpa only [Function.comp_def, mul_neg, mul_one] using
      hf.comp l ((hasDerivAt_id' l).const_sub N)
  have hmax : IsLocalMax (fun a => u (a, f (N - a))) l := by
    have hpos : 0 < f (N - l) := he ▸ hc
    filter_upwards [Ioo_mem_nhds hl hn, hder.continuousAt.eventually (lt_mem_nhds hpos)]
      with a ha hfa
    exact (h.optimal a _ ⟨⟨ha.1.le, ha.2.le⟩, hfa.le⟩ le_rfl).trans_eq
      (congrArg (fun b => u (l, b)) he)
  have ht : d (1, -w) = 0 := by
    rw [he] at hu
    exact hmax.hasDerivAt_eq_zero (hu.comp_hasDerivAt l ((hasDerivAt_id' l).prodMk hder))
  have hz := sub_nonneg.mpr hn.le
  refine ⟨zero_lt_one, hw, hz, fun t ht' => ?_, h.mem, by rw [he]; linarith,
    fun a b hab hbudget => ?_, rfl, he⟩
  · linarith [benefit_tangent hcf hf.hasDerivWithinAt hz ht']
  · have hbill : b - c + w * (a - l) ≤ 0 := by rw [he]; linarith
    have hdec : (a, b) - (l, c) =
        (a - l) • ((1, -w) : ℝ × ℝ) + (b - c + w * (a - l)) • ((0, 1) : ℝ × ℝ) := by
      ext <;> simp
      ring
    have hbound := concave_tangent hcu hu.hasFDerivWithinAt h.mem hab
    rw [hdec, map_add, map_smul, map_smul, ht, smul_zero, zero_add, smul_eq_mul] at hbound
    exact sub_nonpos.mp (hbound.trans (mul_nonpos_of_nonpos_of_nonneg hbill hm.le))

end Textbook.OneOwner
