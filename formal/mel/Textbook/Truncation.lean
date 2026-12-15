import Textbook.Duality
import Mathlib.Analysis.Convex.Quasiconvex

/-! Appendix B. Removing an artificial bound on consumption.
The construction works for any open neighborhood of the proposed optimum. -/
namespace Textbook
open MathEconLib.RevealedPreference
open scoped Topology
variable {L : ℕ} {p x : Bundle L} {u : Utility L} {w : ℝ}

/-- An affordable improvement can be made strictly affordable, then mixed
with the original purchase. Local nonsatiation resolves a possible tie.
The contraction is exactly the one used for consumer duality. -/
theorem local_budget_global (hu : ContinuousOn u {a | Nonnegative a})
    (hq : QuasiconcaveOn ℝ {a | Nonnegative a} u) (hn : LocallyNonsatiated u)
    (hw : 0 < w) (hx : Nonnegative x) (hb : dot p x ≤ w)
    {V : Set (Bundle L)} (hop : IsOpen V) (hv : x ∈ V)
    (opt : ∀ a ∈ V, Nonnegative a → dot p a ≤ w → u a ≤ u x) :
    Marshallian u p w x ∧ dot p x = w := by
  suffices best : Marshallian u p w x from ⟨best,(marshallian_to_hicksian hn best).2⟩
  refine ⟨hx,hb,?_⟩
  intro y hy hyb
  by_contra! better
  obtain ⟨c,hc,hc1,good⟩ := contract_above_target hu hy better
  have cheap : dot p (c • y) < w := by
    rw [dot, dotProduct_smul, smul_eq_mul]
    exact (mul_le_mul_of_nonneg_left hyb hc.le).trans_lt (mul_lt_of_lt_one_left hw hc1)
  let m : ℝ → Bundle L := fun t => (1-t) • x + t • (c • y)
  have cont : Continuous m := by unfold m; fun_prop
  have near : m ⁻¹' V ∈ 𝓝 (0 : ℝ) := cont.continuousAt.preimage_mem_nhds
    (hop.mem_nhds (by simpa [m] using hv))
  obtain ⟨δ,hδ,hseg⟩ := exists_Ico_subset_of_mem_nhds' near zero_lt_one
  obtain ⟨t,ht,htδ⟩ := exists_between hδ.1
  have ht1 := htδ.trans_le hδ.2
  have hv' : m t ∈ V := hseg ⟨ht.le,htδ⟩
  have hmix : Nonnegative (m t) ∧ u x ≤ u (m t) :=
    hq (u x) ⟨hx,le_rfl⟩ ⟨fun i => mul_nonneg hc.le (hy i),good.le⟩
      (sub_nonneg.mpr ht1.le) ht.le (sub_add_cancel 1 t)
  have cost : dot p (m t) < w := by
    unfold m dot
    rw [dotProduct_add, dotProduct_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul]
    have h := add_lt_add_of_le_of_lt (mul_le_mul_of_nonneg_left hb (sub_nonneg.mpr ht1.le))
      (mul_lt_mul_of_pos_left cheap ht)
    unfold dot at h
    linarith
  obtain ⟨z,⟨zv,zc⟩,zn,zu⟩ := hn (m t) hmix.1 _
    (hop.inter (isOpen_lt (continuous_dot p) (continuous_const (y := w)))) ⟨hv',cost⟩
  exact (not_lt_of_ge (opt z zv zn (le_of_lt zc))) (hmix.2.trans_lt zu)

/-- A feasible individual allocation lies strictly below twice the total supply. -/
theorem remove_cap {Ω : Bundle L} (pos : ∀ i, 0 < Ω i) (feas : x ≤ Ω)
    (hu : ContinuousOn u {a | Nonnegative a}) (hq : QuasiconcaveOn ℝ {a | Nonnegative a} u)
    (hn : LocallyNonsatiated u) (hw : 0 < w) (hx : Nonnegative x) (hb : dot p x ≤ w)
    (opt : ∀ a, Nonnegative a → a ≤ (2:ℝ) • Ω → dot p a ≤ w → u a ≤ u x) :
    Marshallian u p w x ∧ dot p x = w := by
  let V := ⋂ i, {a : Bundle L | a i < 2 * Ω i}
  have op : IsOpen V := isOpen_iInter_of_finite fun i =>
    isOpen_lt (continuous_apply i) continuous_const
  have inside : x ∈ V := Set.mem_iInter.mpr fun i =>
    show x i < 2 * Ω i by linarith [feas i, pos i]
  apply local_budget_global hu hq hn hw hx hb op inside
  intro a ha hna
  exact opt a hna fun i => le_of_lt (Set.mem_iInter.mp ha i)

end Textbook
