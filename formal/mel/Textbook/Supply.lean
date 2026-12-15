import Textbook.Technology
import Textbook.Envelope

/-! Chapter 9. Local attainment allows us to differentiate a real profit
function without restricting technology or profit at distant prices. -/

namespace Textbook.Technology
open Filter Topology MathEconLib.RevealedPreference Textbook.Envelope
variable {L : ℕ} {Y : Set (Bundle L)} {p : Bundle L}

noncomputable def realProfit (Y : Set (Bundle L)) (p : Bundle L) : ℝ :=
  (profit Y p).toReal

/-- Every maximizer at a differentiability point is the same plan. -/
theorem hotelling_unique (ha : ∀ᶠ q in 𝓝 p, (supply Y q).Nonempty)
    (hd : DifferentiableAt ℝ (realProfit Y) p) :
    ∀ y, y ∈ supply Y p ↔ y = gradient (realProfit Y) p := by
  have hv : ∀ᶠ q in 𝓝 p, IsLUB (dot q '' Y) (realProfit Y q) := by
    filter_upwards [ha] with q hq
    obtain ⟨z,hz⟩ := hq
    rw [realProfit, profit_of_supply hz, EReal.toReal_coe]
    refine IsGreatest.isLUB ⟨⟨z,hz.1,rfl⟩,?_⟩
    rintro _ ⟨x,hx,rfl⟩
    exact hz.2 x hx
  obtain ⟨z,hz⟩ := ha.self_of_nhds
  exact fun y => ⟨fun hy => (hotelling hv hd hy).symm, fun e => by
    rw [e, hotelling hv hd hz]
    exact hz⟩

/-- The finite law of supply gives the sign of the quadratic form.
The price ray leaves every optimizer unchanged. -/
theorem supply_price_effects (ha : ∀ᶠ q in 𝓝 p, (supply Y q).Nonempty)
    (hc : ContDiffAt ℝ 2 (realProfit Y) p) :
    let y := gradient (realProfit Y)
    let H := hessian (realProfit Y) p
    (∀ᶠ q in 𝓝 p, ∀ z, z ∈ supply Y q ↔ z = y q) ∧
    HasFDerivAt y H p ∧ (∀ a b, dot a (H b) = dot b (H a)) ∧
    (∀ a, 0 ≤ dot a (H a)) ∧ H p = 0 := by
  let y := gradient (realProfit Y)
  have he : ∀ᶠ q in 𝓝 p, ∀ z, z ∈ supply Y q ↔ z = y q := by
    filter_upwards [ha.eventually_nhds, hc.eventually (by simp)] with q hq hdiff
    exact hotelling_unique hq (hdiff.differentiableAt two_ne_zero)
  have hy : y p ∈ supply Y p := (he.self_of_nhds _).mpr rfl
  have hd := gradient_derivative hc
  have near (a : Bundle L) :
      ∀ᶠ t : ℝ in 𝓝 0, ∀ z, z ∈ supply Y (p + t • a) ↔ z = y (p + t • a) := by
    have hcont : Continuous (fun t : ℝ => p + t • a) :=
      continuous_const.add (continuous_id.smul continuous_const)
    exact (hcont.tendsto' 0 p (by simp)).eventually he
  refine ⟨he, hd, hessian_symmetric hc, fun a => ?_, ?_⟩
  · have hs := (hd.hasLineDerivAt a).tendsto_slope_zero_right
    apply ge_of_tendsto (((continuous_dot a).tendsto _).comp hs)
    have hn := (near a).filter_mono (nhdsWithin_le_nhds (s := Set.Ioi 0))
    filter_upwards [hn, self_mem_nhdsWithin] with t hq ht
    change 0 < t at ht
    have h := law_of_supply ((hq _).mpr rfl) hy
    rw [add_sub_cancel_left, dot, smul_dotProduct, smul_eq_mul] at h
    change 0 ≤ dot a (t⁻¹ • (y (p + t • a) - y p))
    rw [dot, dotProduct_smul, smul_eq_mul]
    exact mul_nonneg (inv_nonneg.mpr ht.le) (nonneg_of_mul_nonneg_right h ht)
  · apply (hd.hasLineDerivAt p).unique
    change HasDerivAt (fun t : ℝ => y (p + t • p)) 0 0
    apply (hasDerivAt_const (0 : ℝ) (y p)).congr_of_eventuallyEq
    filter_upwards [near p, Ioi_mem_nhds (show (-1 : ℝ) < 0 by norm_num)] with t hq ht
    apply ((hq (y p)).mp ?_).symm
    rw [show p + t • p = (1 + t) • p by rw [add_smul, one_smul],
      supply_homogeneous Y p (show 0 < 1 + t by linarith [show -1 < t from ht])]
    exact hy

end Textbook.Technology
