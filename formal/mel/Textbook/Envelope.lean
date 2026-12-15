import Textbook.Hicksian
import Mathlib.Analysis.Calculus.LocalExtr.LineDeriv
import Mathlib.Analysis.Calculus.FDeriv.Symmetric
import Mathlib.Analysis.Calculus.Deriv.Mul

/-!
# Price derivatives of optimal values

A fixed feasible plan gives a linear price schedule. It touches the value
from above for expenditure and from below for profit. The same derivative
argument applies to either side. The expenditure results use the book's
Hicksian predicate and allow utility to be continuous only on the orthant.
-/

namespace Textbook.Envelope

open Filter Topology MathEconLib.RevealedPreference Textbook.Consumer

variable {L : ℕ} {u : Utility L} {p q x y : Bundle L} {v : ℝ}

noncomputable def coordinates : (Bundle L →L[ℝ] ℝ) →L[ℝ] Bundle L :=
  ContinuousLinearMap.pi (fun i => ContinuousLinearMap.apply ℝ ℝ (Pi.single i 1 : Bundle L))

/-- The vector of partial derivatives, in commodity order. -/
noncomputable def gradient (f : Utility L) (p : Bundle L) : Bundle L :=
  coordinates (fderiv ℝ f p)

theorem coordinates_dot (d : Bundle L →L[ℝ] ℝ) (a : Bundle L) :
    dot a (coordinates d) = d a := by
  have h : ∑ i, a i • (Pi.single i 1 : Bundle L) = a := by
    funext j
    simp [Finset.sum_apply, Pi.single_apply]
  calc
    dot a (coordinates d) = d (∑ i, a i • (Pi.single i 1 : Bundle L)) := by
      rw [map_sum]
      simp only [map_smul, smul_eq_mul]
      rfl
    _ = d a := congrArg d h

/-- Any supporting plan equals the gradient where the value is differentiable.
The extremum may be a minimum or a maximum. -/
theorem support_gradient {f : Utility L} (hd : DifferentiableAt ℝ f p)
    (hs : IsLocalExtr (fun q => dot q x - f q) p) : gradient f p = x := by
  funext i
  let a : Bundle L := Pi.single i 1
  have hl : HasDerivAt (fun t : ℝ => dot (p + t • a) x) (dot a x) 0 := by
    simpa only [dot, add_dotProduct, smul_dotProduct, smul_eq_mul, one_mul] using
      (((hasDerivAt_id' (0 : ℝ)).mul_const (dot a x)).const_add (dot p x))
  have hf : HasDerivAt (fun t : ℝ => f (p + t • a)) (fderiv ℝ f p a) 0 :=
    hd.hasFDerivAt.hasLineDerivAt a
  have he : HasLineDerivAt ℝ (fun q => dot q x - f q) (dot a x - fderiv ℝ f p a) p a :=
    hl.sub hf
  have h := (sub_eq_zero.mp (hs.hasLineDerivAt_eq_zero he)).symm
  change fderiv ℝ f p a = x i
  simpa only [a, dot, single_dotProduct, one_mul] using h

private theorem positive_near (hp : ∀ i, 0 < p i) :
    ∀ᶠ q : Bundle L in 𝓝 p, ∀ i, 0 < q i :=
  Filter.eventually_all.mpr fun i =>
    ((continuous_apply i).tendsto p).eventually (lt_mem_nhds (hp i))

/-- Expenditure is used only for attainable targets and positive prices. -/
noncomputable def expenditure (u : Utility L) (v : ℝ) (p : Bundle L) : ℝ :=
  outlay u p v

theorem expenditure_le (hp : ∀ i, 0 < p i) (hx : Nonnegative x) (hv : v ≤ u x) :
    expenditure u v p ≤ dot p x := by
  refine csInf_le ⟨0, ?_⟩ ⟨x, ⟨hx, hv⟩, rfl⟩
  rintro _ ⟨z, hz, rfl⟩
  exact Finset.sum_nonneg fun i _ => mul_nonneg (hp i).le (hz.1 i)

/-- Reprice the same feasible bundle. This global support inequality does
not require differentiability or uniqueness. -/
theorem hicksian_support (hx : Hicksian u p v x)
    (hq : ∀ i, 0 < q i) :
    expenditure u v q ≤ expenditure u v p + dot (q - p) x := by
  have h : dot (q - p) x = dot q x - dot p x := sub_dotProduct _ _ _
  rw [show expenditure u v p = dot p x from outlay_eq hx, h]
  linarith [expenditure_le hq hx.1 hx.2.1]

theorem shephard (hp : ∀ i, 0 < p i) (hd : DifferentiableAt ℝ (expenditure u v) p)
    (hx : Hicksian u p v x) : gradient (expenditure u v) p = x := by
  apply support_gradient hd
  left
  filter_upwards [positive_near hp] with q hq
  change dot p x - expenditure u v p ≤ dot q x - expenditure u v q
  rw [show expenditure u v p = dot p x from outlay_eq hx, sub_self]
  exact sub_nonneg.mpr (expenditure_le hq hx.1 hx.2.1)

/-- Shephard's lemma requires attainment, allowing discontinuous production. -/
theorem shephard_unique_of_attainment (ha : ∃ x, Hicksian u p v x)
    (hp : ∀ i, 0 < p i)
    (hd : DifferentiableAt ℝ (expenditure u v) p) :
    ∀ x, Hicksian u p v x ↔ x = gradient (expenditure u v) p := by
  obtain ⟨y, hy⟩ := ha
  exact fun x => ⟨fun hx => (shephard hp hd hx).symm, fun he => by
    rw [he, shephard hp hd hy]
    exact hy⟩

/-- Shephard's lemma, including existence and uniqueness of the optimizer. -/
theorem shephard_unique (hu : ContinuousOn u {z | Nonnegative z})
    (hp : ∀ i, 0 < p i) (ht : (target u v).Nonempty)
    (hd : DifferentiableAt ℝ (expenditure u v) p) :
    ∀ x, Hicksian u p v x ↔ x = gradient (expenditure u v) p :=
  shephard_unique_of_attainment (hicksian_existence hu hp ht).1 hp hd

/-- Hotelling's identity on any open region where the real profit value
is finite. The feasible production set need not be convex. -/
theorem hotelling {Y : Set (Bundle L)} {profit : Utility L}
    (hv : ∀ᶠ q in 𝓝 p, IsLUB (dot q '' Y) (profit q))
    (hd : DifferentiableAt ℝ profit p)
    (hy : y ∈ Y ∧ ∀ z ∈ Y, dot p z ≤ dot p y) : gradient profit p = y := by
  have h : profit p ≤ dot p y := by
    apply hv.self_of_nhds.2
    rintro _ ⟨z, hz, rfl⟩
    exact hy.2 z hz
  apply support_gradient hd
  right
  filter_upwards [hv] with q hq
  exact (sub_nonpos.mpr (hq.1 ⟨y, hy.1, rfl⟩)).trans (sub_nonneg.mpr h)

/-- Represent the second differential as the matrix acting on price directions. -/
noncomputable def hessian (f : Utility L) (p : Bundle L) : Bundle L →L[ℝ] Bundle L :=
  coordinates.comp (fderiv ℝ (fderiv ℝ f) p)

theorem gradient_derivative {f : Utility L} (hc : ContDiffAt ℝ 2 f p) :
    HasFDerivAt (gradient f) (hessian f p) p := by
  have h : ContDiffAt ℝ 1 (fderiv ℝ f) p := hc.fderiv_right (le_of_eq one_add_one_eq_two)
  exact coordinates.hasFDerivAt.comp p (h.differentiableAt one_ne_zero).hasFDerivAt

theorem hessian_symmetric {f : Utility L} (hc : ContDiffAt ℝ 2 f p) (a b : Bundle L) :
    dot a (hessian f p b) = dot b (hessian f p a) := by
  simp only [hessian, ContinuousLinearMap.comp_apply, coordinates_dot]
  exact hc.isSymmSndFDerivAt (by simp) b a

/-- Two cost comparisons suffice for the finite compensated law. -/
theorem hicksian_law (hx : Hicksian u p v x) (hy : Hicksian u q v y) :
    dot (q - p) (y - x) ≤ 0 := by
  have hp := hx.2.2 y hy.1 hy.2.1
  have hq := hy.2.2 x hx.1 hx.2.1
  rw [dot, sub_dotProduct, dotProduct_sub, dotProduct_sub]
  unfold dot at hp hq
  linarith

/-- Shephard identifies demand near the reference price. Differentiate this
identity, take limits in the finite law, and use invariance to rescaling. -/
theorem compensated_price_effects_of_attainment
    (ha : ∀ q : Bundle L, (∀ i, 0 < q i) → ∃ x, Hicksian u q v x)
    (hp : ∀ i, 0 < p i)
    (hc : ContDiffAt ℝ 2 (expenditure u v) p) :
    let h := gradient (expenditure u v)
    let H := hessian (expenditure u v) p
    (∀ᶠ q in 𝓝 p, ∀ x, Hicksian u q v x ↔ x = h q) ∧
    HasFDerivAt h H p ∧ (∀ a b, dot a (H b) = dot b (H a)) ∧
    (∀ a, dot a (H a) ≤ 0) ∧ H p = 0 := by
  let h := gradient (expenditure u v)
  let H := hessian (expenditure u v) p
  have he : ∀ᶠ q in 𝓝 p, ∀ x, Hicksian u q v x ↔ x = h q := by
    filter_upwards [positive_near hp, hc.eventually (by simp)] with q hq hdiff
    exact shephard_unique_of_attainment (ha q hq) hq (hdiff.differentiableAt two_ne_zero)
  have hx : Hicksian u p v (h p) := (he.self_of_nhds _).mpr rfl
  have hd : HasFDerivAt h H p := gradient_derivative hc
  have near (a : Bundle L) :
      ∀ᶠ t : ℝ in 𝓝 0, ∀ x, Hicksian u (p + t • a) v x ↔ x = h (p + t • a) := by
    have hcont : Continuous (fun t : ℝ => p + t • a) :=
      continuous_const.add (continuous_id.smul continuous_const)
    exact (hcont.tendsto' 0 p (by simp)).eventually he
  refine ⟨he, hd, hessian_symmetric hc, fun a => ?_, ?_⟩
  · have hs := (hd.hasLineDerivAt a).tendsto_slope_zero_right
    apply le_of_tendsto (((continuous_dot a).tendsto _).comp hs)
    have hn := (near a).filter_mono (nhdsWithin_le_nhds (s := Set.Ioi 0))
    filter_upwards [hn, self_mem_nhdsWithin] with t hq ht'
    change 0 < t at ht'
    have hy : Hicksian u (p + t • a) v (h (p + t • a)) := (hq _).mpr rfl
    have hle := hicksian_law hx hy
    rw [add_sub_cancel_left, dot, smul_dotProduct, smul_eq_mul] at hle
    change dot a (t⁻¹ • (h (p + t • a) - h p)) ≤ 0
    rw [dot, dotProduct_smul, smul_eq_mul]
    exact mul_nonpos_of_nonneg_of_nonpos (inv_nonneg.mpr ht'.le)
      (nonpos_of_mul_nonpos_right hle ht')
  · apply (hd.hasLineDerivAt p).unique
    change HasDerivAt (fun t : ℝ => h (p + t • p)) 0 0
    apply (hasDerivAt_const (0 : ℝ) (h p)).congr_of_eventuallyEq
    filter_upwards [near p, Ioi_mem_nhds (show (-1 : ℝ) < 0 by norm_num)] with t hq ht'
    apply ((hq (h p)).mp ?_).symm
    rw [show p + t • p = (1 + t) • p by rw [add_smul, one_smul]]
    exact (Set.ext_iff.mp (hicksian_scale u p v (show 0 < 1 + t by
      linarith [show -1 < t from ht'])) (h p)).mpr hx

/-- Continuous utility gives the required attainment on a compact budget. -/
theorem compensated_price_effects (hu : ContinuousOn u {z | Nonnegative z})
    (hp : ∀ i, 0 < p i) (ht : (target u v).Nonempty)
    (hc : ContDiffAt ℝ 2 (expenditure u v) p) :
    let h := gradient (expenditure u v)
    let H := hessian (expenditure u v) p
    (∀ᶠ q in 𝓝 p, ∀ x, Hicksian u q v x ↔ x = h q) ∧
    HasFDerivAt h H p ∧ (∀ a b, dot a (H b) = dot b (H a)) ∧
    (∀ a, dot a (H a) ≤ 0) ∧ H p = 0 :=
  compensated_price_effects_of_attainment (fun _ hq => (hicksian_existence hu hq ht).1) hp hc

end Textbook.Envelope
