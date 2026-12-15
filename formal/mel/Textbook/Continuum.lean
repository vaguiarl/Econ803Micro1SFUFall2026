import Textbook.Diversion
import Mathlib.Analysis.Normed.Module.WeakDual
import Mathlib.Topology.ContinuousMap.Compact
import Mathlib.Analysis.Convex.Function
import Mathlib.Topology.Order.Lattice

/-! Chapter 12. Bundles are positive elements of the weak dual of C(G,ℝ),
the book's dual formulation of finite positive Radon measures. Evaluation
at a fixed continuous schedule is expenditure. No finite grid of products
is introduced. -/
namespace Textbook.Continuum
open Textbook.Expenditure
variable {G : Type*} [TopologicalSpace G] [CompactSpace G]
abbrev Basket (G : Type*) [TopologicalSpace G] [CompactSpace G] := WeakDual ℝ C(G,ℝ)

def Positive (x : Basket G) := ∀ f : C(G,ℝ), (∀ g, 0 ≤ f g) → 0 ≤ x f
def StrictPrice (p : C(G,ℝ)) := ∀ g, 0 < p g

private theorem floor_price {p : C(G,ℝ)} (hp : StrictPrice p) :
    ∃ a : ℝ, 0 < a ∧ ∀ g, a ≤ p g := by
  cases isEmpty_or_nonempty G with
  | inl h => exact ⟨1,one_pos,fun g => isEmptyElim g⟩
  | inr h =>
    obtain ⟨g,_,hg⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty p.continuous.continuousOn
    exact ⟨p g,hp g,fun _ => hg (Set.mem_univ _)⟩

/-- Bound every test function, not just total mass, using a single price
floor. This also proves that a nonzero positive increment costs money. -/
theorem dual_bound {p : C(G,ℝ)} {a : ℝ} (ha : 0 < a) (hp : ∀ g, a ≤ p g)
    {x : Basket G} (hx : Positive x) (f : C(G,ℝ)) :
    |x f| * a ≤ ‖f‖ * x p := by
  have c (g) : a * ‖f‖ ≤ ‖f‖ * p g :=
    (mul_comm _ _).trans_le (mul_le_mul_of_nonneg_left (hp g) (norm_nonneg _))
  have h₁ := hx (‖f‖ • p - a • f) (fun g => sub_nonneg.mpr
    ((mul_le_mul_of_nonneg_left (f.apply_le_norm g) ha.le).trans (c g)))
  have h₂ := hx (‖f‖ • p + a • f) (fun g => by
    change 0 ≤ ‖f‖ * p g + a * f g
    linarith only [c g,mul_le_mul_of_nonneg_left (f.neg_norm_le_apply g) ha.le])
  simp only [map_sub,map_add,map_smul,smul_eq_mul] at h₁ h₂
  rcases le_total 0 (x f) with h|h
  · rw [abs_of_nonneg h,mul_comm]; exact sub_nonneg.mp h₁
  · rw [abs_of_nonpos h,mul_comm]; linarith

theorem price_strict {p : C(G,ℝ)} (hp : StrictPrice p) {x y : Basket G}
    (hy : Positive (y - x)) (hne : x ≠ y) : x p < y p := by
  by_contra! le
  obtain ⟨a,ha,floor⟩ := floor_price hp
  apply hne
  apply DFunLike.ext
  intro f
  have h : |y f - x f| * a ≤ 0 := (dual_bound ha floor hy f).trans
    (mul_nonpos_of_nonneg_of_nonpos (norm_nonneg _) (sub_nonpos.mpr le))
  exact (sub_eq_zero.mp (abs_nonpos_iff.mp (nonpos_of_mul_nonpos_left h ha))).symm

theorem compact_measure_budget {p : C(G,ℝ)} (hp : StrictPrice p) {w : ℝ} (hw : 0 ≤ w) :
    IsCompact {x : Basket G | Positive x ∧ x p ≤ w} := by
  obtain ⟨a,ha,floor⟩ := floor_price hp
  have hc : IsClosed {x : Basket G | Positive x} := by
    simp only [Positive,Set.ofPred_forall]
    exact isClosed_iInter fun f => isClosed_iInter fun _ =>
      isClosed_le continuous_const (WeakDual.eval_continuous f)
  refine (WeakDual.isCompact_closedBall (0 : StrongDual ℝ C(G,ℝ)) (w/a)).of_isClosed_subset
    (hc.inter (isClosed_le (WeakDual.eval_continuous p) continuous_const)) ?_
  intro x hx
  rw [Set.mem_preimage,Metric.mem_closedBall,dist_zero_right]
  apply ContinuousLinearMap.opNorm_le_bound _ (div_nonneg hw ha.le)
  intro f
  rw [WeakDual.toStrongDual_apply,Real.norm_eq_abs,div_mul_eq_mul_div,le_div_iff₀ ha]
  exact (dual_bound ha floor hx.1 f).trans
    ((mul_le_mul_of_nonneg_left hx.2 (norm_nonneg _)).trans_eq (mul_comm _ _))

variable {T : ℕ} [NeZero T]

noncomputable def bill (p : Fin T → C(G,ℝ)) (t : Fin T) (x : Basket G) := x (p t)

/-- Concavity uses linearity of each price schedule. Continuity uses the
weak topology only through the finitely many observed bills. -/
theorem continuum_afriat {p : Fin T → C(G,ℝ)} (hp : ∀ t, StrictPrice (p t))
    (x : Fin T → Basket G) :
    (Garp (bill p) x ↔ ∃ U m, Certificate (bill p) x U m) ∧
    ∀ U m, Certificate (bill p) x U m →
      let V := envelope (bill p) x U m
      Continuous V ∧ ConcaveOn ℝ Set.univ V ∧
      (∀ y z : Basket G, Positive (z-y) → y ≠ z → V y < V z) ∧
      (∀ t, V (x t) = U t ∧ ∀ y : Basket G, y (p t) ≤ (x t) (p t) → V y ≤ V (x t)) ∧
      ∀ (q : C(G,ℝ)) (w : ℝ), StrictPrice q → 0 ≤ w →
        ∃ z : Basket G, (Positive z ∧ z q ≤ w) ∧ ∀ y, Positive y → y q ≤ w → V y ≤ V z := by
  refine ⟨garp_iff_certificate _ _,?_⟩
  intro U m cert V
  let plane := fun t (y : Basket G) => U t + m t * (y (p t) - (x t) (p t))
  have bound (y t) : V y ≤ plane t y := Finset.inf'_le _ (Finset.mem_univ t)
  have cont : Continuous V := by
    apply Continuous.finset_inf'_apply
    intro t _
    exact continuous_const.add (continuous_const.mul
      ((WeakDual.eval_continuous (p t)).sub continuous_const))
  refine ⟨cont,⟨convex_univ,?_⟩,?_,envelope_rationalizes cert,?_⟩
  · intro y _ z _ a b ha hb hab
    apply Finset.le_inf'
    intro t _
    have h := add_le_add (mul_le_mul_of_nonneg_left (bound y t) ha)
      (mul_le_mul_of_nonneg_left (bound z t) hb)
    apply h.trans_eq
    change a * plane t y + b * plane t z =
      U t + m t * ((a * y (p t) + b * z (p t)) - (x t) (p t))
    unfold plane
    linear_combination (U t - m t * (x t) (p t)) * hab
  · intro y z inc ne
    obtain ⟨t,_,eq⟩ := Finset.exists_mem_eq_inf' Finset.univ_nonempty
      (fun t => plane t z)
    exact (bound y t).trans_lt ((add_lt_add_right
      (mul_lt_mul_of_pos_left (sub_lt_sub_right (price_strict (hp t) inc ne) _) (cert.1 t))
      _).trans_eq eq.symm)
  · intro q w hq hw
    obtain ⟨z,hz,top⟩ := (compact_measure_budget hq hw).exists_isMaxOn
      ⟨0,fun _ _ => le_rfl,hw⟩ cont.continuousOn
    exact ⟨z,hz,fun _ hy hy' => top ⟨hy,hy'⟩⟩

end Textbook.Continuum
