import MathEconLib.RevealedPreference.Basic
import Mathlib.Analysis.Calculus.ImplicitContDiff

/-! The budget is valued at true prices. Only the tangency map receives
perceived prices. Keeping the linear part arbitrary covers diagonal
attention weights as well as linear cross effects. -/
namespace Textbook.Perception
open MathEconLib.RevealedPreference Filter Topology
noncomputable section
variable {L : ℕ}

theorem scalar_regular (K : ℝ →L[ℝ] ℝ) (h : K 1 ≠ 0) : K.IsInvertible := by
  have val (x : ℝ) : K x = x * K 1 := by simpa using K.map_smul x (1 : ℝ)
  apply ContinuousLinearMap.IsInvertible.of_inverse
    (g := (K 1)⁻¹ • ContinuousLinearMap.id ℝ ℝ)
  · apply ContinuousLinearMap.ext; intro x
    change K ((K 1)⁻¹ * x) = x
    rw [val]; field_simp
  · apply ContinuousLinearMap.ext; intro x
    change (K 1)⁻¹ * K x = x
    rw [val x]; field_simp

abbrev State (L : ℕ) := Bundle L × ℝ
def account (A : Bundle L →L[ℝ] Bundle L) (d : Bundle L) (r : State L → Bundle L)
    (z : State L × ℝ) := dot z.1.1 (r (A z.1.1 + d, z.2)) - z.1.2

def demand (A : Bundle L →L[ℝ] Bundle L) (d : Bundle L) (r : State L → Bundle L)
    (s : State L → ℝ) (z : State L) := r (A z.1 + d, s z)

/-- The multiplier is locally unique. The two displayed derivatives are the
price block applied to an arbitrary price change and the income column. -/
theorem sparse_price_effects (A : Bundle L →L[ℝ] Bundle L) (d : Bundle L)
    (r : State L → Bundle L) (p : Bundle L) (w l : ℝ)
    (hr : ContDiffAt ℝ 1 r (A p + d, l))
    (hb : dot p (r (A p + d, l)) = w)
    (hn : dot p (fderiv ℝ r (A p + d, l) (0,1)) ≠ 0) :
    ∃ s : State L → ℝ, s (p,w) = l ∧ ContDiffAt ℝ 1 s (p,w) ∧
      (∀ᶠ z in 𝓝 (p,w), dot z.1 (demand A d r s z) = z.2) ∧
      (∀ᶠ v in 𝓝 ((p,w),l), account A d r v = 0 ↔ s v.1 = v.2) ∧
      DifferentiableAt ℝ (demand A d r s) (p,w) ∧
      (∀ a, fderiv ℝ (demand A d r s) (p,w) (a,0) =
        fderiv ℝ r (A p + d,l) (A a,0) +
        fderiv ℝ s (p,w) (a,0) • fderiv ℝ r (A p + d,l) (0,1)) ∧
      fderiv ℝ (demand A d r s) (p,w) (0,1) =
        fderiv ℝ s (p,w) (0,1) • fderiv ℝ r (A p + d,l) (0,1) := by
  let u := ((p,w),l)
  let F := account A d r
  have hf : ContDiffAt ℝ 1 F u := by
    have hR : ContDiffAt ℝ 1 (fun z : State L × ℝ => r (A z.1.1 + d, z.2)) u :=
      hr.comp u (f := fun z => (A z.1.1 + d,z.2)) (by fun_prop)
    apply ContDiffAt.sub _ (by fun_prop : ContDiffAt ℝ 1 (fun z : State L × ℝ => z.1.2) u)
    apply ContDiffAt.sum (f := fun i (z : State L × ℝ) => z.1.1 i * r (A z.1.1+d,z.2) i)
    intro i _
    exact (by fun_prop : ContDiffAt ℝ 1 (fun z : State L × ℝ => z.1.1 i) u).mul
      ((ContinuousLinearMap.proj i : Bundle L →L[ℝ] ℝ).contDiff.contDiffAt.comp u hR)
  have hzero : F u = 0 := sub_eq_zero.mpr hb
  have inv : (fderiv ℝ F u ∘L .inr ℝ (State L) ℝ).IsInvertible := by
    let bill : Bundle L →L[ℝ] ℝ :=
      { toFun := dot p
        map_add' := fun a b => dotProduct_add p a b
        map_smul' := fun a b => dotProduct_smul a p b
        cont := continuous_dot p }
    have der := (hr.differentiableAt one_ne_zero).hasFDerivAt
    have lhs := (hf.differentiableAt one_ne_zero).hasFDerivAt.comp l
      ((hasFDerivAt_const (𝕜 := ℝ) (p,w) l).prodMk (hasFDerivAt_id (𝕜 := ℝ) l))
    have rhs := (bill.hasFDerivAt.comp l (der.comp l
      ((hasFDerivAt_const (𝕜 := ℝ) (A p+d) l).prodMk (hasFDerivAt_id (𝕜 := ℝ) l)))).sub_const w
    apply scalar_regular
    exact (congrArg (fun k : ℝ →L[ℝ] ℝ => k 1) (lhs.unique rhs)).symm ▸ hn
  let s := hf.implicitFunction one_ne_zero inv
  have hs : s (p,w) = l := hf.implicitFunction_apply_self one_ne_zero inv
  have ds : ContDiffAt ℝ 1 s (p,w) := hf.contDiffAt_implicitFunction one_ne_zero inv
  refine ⟨s,hs,ds,?_,?_,?_⟩
  · filter_upwards [hf.eventually_apply_implicitFunction one_ne_zero inv] with z hz
    exact sub_eq_zero.mp (hz.trans hzero)
  · exact hzero ▸ hf.eventually_apply_eq_iff_implicitFunction one_ne_zero inv
  · have H : ContDiffAt ℝ 1 r (A p+d,s (p,w)) := hs.symm ▸ hr
    have D := ((H.differentiableAt one_ne_zero).hasFDerivAt.comp (p,w)
      (((A.hasFDerivAt.comp (p,w) (hasFDerivAt_fst (𝕜 := ℝ))).add_const d).prodMk
        (ds.differentiableAt one_ne_zero).hasFDerivAt))
    have eq (a : Bundle L) (t : ℝ) : fderiv ℝ (demand A d r s) (p,w) (a,t) =
        fderiv ℝ r (A p+d,l) (A a,fderiv ℝ s (p,w) (a,t)) := by
      exact (congrArg (fun k : State L →L[ℝ] Bundle L => k (a,t)) D.fderiv).trans
        (by change fderiv ℝ r (A p+d,s (p,w)) (A a,fderiv ℝ s (p,w) (a,t)) = _; rw [hs])
    refine ⟨D.differentiableAt, fun a => ?_, ?_⟩
    · rw [eq,← map_smul,← map_add]
      simp
    · rw [eq,← map_smul]
      simp

end
end Textbook.Perception
