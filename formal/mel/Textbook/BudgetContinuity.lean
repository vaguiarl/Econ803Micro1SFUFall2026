import Textbook.CappedDemand
import Mathlib.Topology.Semicontinuity.Hemicontinuity

/-! Appendix B. A constant objective makes the entire budget optimal.
This lets one compact graph argument handle both correspondences. -/
namespace Textbook
open MathEconLib.RevealedPreference
open Filter Topology
variable {L : ℕ} {u : Utility L} {ω B : Bundle L}

theorem capped_upper (hu : Continuous u) (hw : ∀ i, 0 < ω i) (hB : Nonnegative B) :
    UpperHemicontinuous (fun p : {p : Bundle L // InPriceSimplex p} =>
      capped u ω B p.val) := by
  let P := {p : Bundle L // InPriceSimplex p}
  let X := Set.Icc 0 B
  let lift : P × X → Bundle L × Bundle L := fun s => (s.1.val,s.2.val)
  have hl : Continuous lift := (continuous_subtype_val.comp continuous_fst).prodMk
    (continuous_subtype_val.comp continuous_snd)
  have cg := (capped_closed hu hw hB).preimage hl
  apply upperHemicontinuous_iff_isClosed_compl_preimage_Iic_compl.mpr
  intro A ha
  have h2 := (ha.preimage (show Continuous (fun x : X => x.val) from continuous_subtype_val))
  have cl := isClosedMap_fst_of_compactSpace _ (cg.inter (isClosed_univ.prod h2))
  convert cl using 1
  ext p
  change (¬ capped u ω B p.val ⊆ Aᶜ) ↔ _
  constructor
  · intro bad
    obtain ⟨x,hx,out⟩ := Set.not_subset.mp bad
    exact ⟨(p,⟨x,hx.1,hx.2.1⟩),⟨⟨p.property,hx⟩,Set.mem_univ _,not_not.mp out⟩,rfl⟩
  · rintro ⟨⟨q,y⟩,⟨⟨_,hy⟩,_,ha'⟩,rfl⟩ sub
    exact sub hy ha'

/-- At a boundary price the endowment still gives strictly positive wealth.
Shrinking a feasible point slightly produces strict slack at nearby prices. -/
theorem compact_budget_continuity (hw : ∀ i, 0 < ω i) (hB : Nonnegative B) :
    let C := fun p : {p : Bundle L // InPriceSimplex p} =>
      {x | Nonnegative x ∧ x ≤ B ∧ dot p.val x ≤ dot p.val ω}
    (∀ p, (C p).Nonempty ∧ IsCompact (C p)) ∧ UpperHemicontinuous C ∧
      LowerHemicontinuous C := by
  intro C
  let P := {p : Bundle L // InPriceSimplex p}
  have eq : C = fun p : P => capped (fun _ => 0) ω B p.val := by
    funext p
    ext
    simp [C,capped]
  refine ⟨?_,?_,?_⟩
  · rw [eq]
    exact fun p => ⟨capped_nonempty continuous_const (fun i => (hw i).le) hB p.property.1,
      capped_compact continuous_const ω B p.val⟩
  · rw [eq]
    exact capped_upper continuous_const hw hB
  · apply lowerHemicontinuous_iff_isOpen_inter_nonempty.mpr
    intro U hU
    rw [isOpen_iff_mem_nhds]
    rintro p ⟨x,⟨hx,hxB,hxw⟩,hxu⟩
    have hc : Continuous (fun t : ℝ => t • x) := by fun_prop
    have near : (fun t : ℝ => t • x) ⁻¹' U ∈ 𝓝 1 :=
      hc.continuousAt.preimage_mem_nhds (hU.mem_nhds (by simpa using hxu))
    obtain ⟨a,ha,seg⟩ := exists_Ioc_subset_of_mem_nhds' near zero_lt_one
    obtain ⟨t,ht,ht1⟩ := exists_between ha.2
    have pos := ha.1.trans_lt ht
    have cheap : dot p.val (t • x) < dot p.val ω := by
      rw [dot, dotProduct_smul, smul_eq_mul]
      exact (mul_le_mul_of_nonneg_left hxw pos.le).trans_lt
        (mul_lt_of_lt_one_left (endowment_income_pos p.property hw) ht1)
    have c (y : Bundle L) : Continuous (fun q : P => dot q.val y) := by
      exact continuous_subtype_val.dotProduct continuous_const
    apply Filter.mem_of_superset ((isOpen_lt (c (t • x)) (c ω)).mem_nhds cheap)
    intro q hq
    exact ⟨t • x,⟨fun i => mul_nonneg pos.le (hx i),
      fun i => (mul_le_of_le_one_left (hx i) ht1.le).trans (hxB i),le_of_lt hq⟩,seg ⟨ht,ht1.le⟩⟩

end Textbook
