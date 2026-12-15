import Textbook.Envelope
import Textbook.Slutsky
import Mathlib.Analysis.Calculus.FDeriv.Prod

/-! Chapter 2. Why a utility maximizer satisfies the Slutsky restrictions.
Combine the two demand problems by differentiating their exact identity. -/

namespace Textbook.Slutsky
open Filter Topology MathEconLib.RevealedPreference Textbook.Consumer Textbook.Envelope

variable {L : ℕ} {x : Demand L} {u : Utility L} {p : Bundle L} {w : ℝ}
    {D : Differential L}

/-- Along the compensating expenditure path, the joint derivative of
Marshallian demand is the price Hessian of expenditure. The global
budget identities require no differentiability. -/
theorem slutsky_restrictions (hu : ContinuousOn u {y | Nonnegative y})
    (hn : LocallyNonsatiated u)
    (choice : ∀ b : Budget L, Positive b → ∀ y, Marshallian u b.1 b.2 y ↔ y = x b)
    (hp : ∀ i, 0 < p i) (hw : 0 < w)
    (hd : HasFDerivAt x D (p,w))
    (hc : ContDiffAt ℝ 2 (expenditure u (u (x (p,w)))) p) :
    Walras x ∧ HD0 x ∧
    (∀ a, S D (x (p,w)) a = hessian (expenditure u (u (x (p,w)))) p a) ∧
    (∀ a b, dot a (S D (x (p,w)) b) = dot b (S D (x (p,w)) a)) ∧
    (∀ a, dot a (S D (x (p,w)) a) ≤ 0) ∧ S D (x (p,w)) p = 0 := by
  have best (b : Budget L) (hb : Positive b) := (choice b hb _).mpr rfl
  have wal : Walras x := fun b hb => (marshallian_to_hicksian hn (best b hb)).2
  have scale : HD0 x := by
    intro b hb t ht
    apply (choice b hb _).mp
    apply (Set.ext_iff.mp (marshallian_scale u b.1 b.2 ht) _).mp
    exact best (t • b) ⟨fun i => mul_pos ht (hb.1 i),mul_pos ht hb.2⟩
  let v := u (x (p,w))
  let e := expenditure u v
  have hx : Marshallian u p w (x (p,w)) := best _ ⟨hp,hw⟩
  have ht : (target u v).Nonempty := ⟨_,hx.1,le_rfl⟩
  have hv : u 0 < v := by
    obtain ⟨a,ha,ha0,hu'⟩ := hn 0 (fun _ => le_rfl) _
      (isOpen_lt (continuous_dot p) (continuous_const (y := w))) (by simpa using hw)
    exact hu'.trans_le (hx.2.2 a ha0 (le_of_lt ha))
  obtain ⟨hicks,bind⟩ := marshallian_to_hicksian hn hx
  have ew : e p = w := (outlay_eq hicks).trans bind
  obtain ⟨near,dh,sym,neg,null⟩ := compensated_price_effects hu hp ht hc
  have ident : (fun q => x (q,e q)) =ᶠ[𝓝 p] gradient e := by
    have pos : ∀ᶠ q : Bundle L in 𝓝 p, ∀ i, 0 < q i :=
      Filter.eventually_all.mpr fun i =>
        ((continuous_apply i).tendsto p).eventually (lt_mem_nhds (hp i))
    filter_upwards [pos,near] with q hq h
    obtain ⟨_,eq,_,_,hpos⟩ := consumer_duality hu hn hq hw ht hv
    exact (h _).mp ((Set.ext_iff.mp eq _).mp (best (q,e q) ⟨hq,hpos⟩))
  have de := (hc.differentiableAt two_ne_zero).hasFDerivAt
  have dx : HasFDerivAt x D (p,e p) := by rw [ew]; exact hd
  have comp := dx.comp p ((hasFDerivAt_id (𝕜 := ℝ) p).prodMk de)
  have eq := (comp.congr_of_eventuallyEq ident.symm).unique dh
  have he : gradient e p = x (p,w) := shephard hp (hc.differentiableAt two_ne_zero) hicks
  have formula (a : Bundle L) : S D (x (p,w)) a = hessian e p a := by
    have h := DFunLike.congr_fun eq a
    change D (a, fderiv ℝ e p a) = hessian e p a at h
    rw [← coordinates_dot, show coordinates (fderiv ℝ e p) = x (p,w) from he] at h
    exact (compensated_derivative hd (x (p,w)) a).unique (hd.hasLineDerivAt _)
      |>.trans h
  refine ⟨wal,scale,formula,?_,?_,?_⟩
  · intro a b; rw [formula,formula]; exact sym a b
  · intro a; rw [formula]; exact neg a
  · rw [formula]; exact null

end Textbook.Slutsky
