import Econ803.Consumer.MatrixCoalitions
import Econ803.Consumer.StrictPairUtilities
import Mathlib.Topology.UniformSpace.Closeds

/-!
# Full WGARP and WARP characterizations with compact coalitions

These are the six statements of Appendix C.1 and the four statements of
Appendix C.2. All preference-function conditions are imposed only on the
nonnegative orthant. The construction supplies numerical skew symmetry;
the converse for arbitrary coherent families uses sign asymmetry alone.
-/

set_option autoImplicit false

noncomputable section

open WGARP

namespace Econ803.Consumer

variable {L : ℕ} {T : Type*}

namespace CMU

section Hyperspace

attribute [local instance] UniformSpace.hausdorff

/-- Forgetting the bundled proofs gives exactly a compact collection of
sets of continuous utilities in the Hausdorff topology. The underlying
uniformity on C(X, ℝ) is uniform convergence on compact subsets. -/
theorem hausdorff_compact (Ω : Family L) :
    IsCompact ((fun U : Coalition L => (U : Set C(X L, ℝ))) '' (Ω : Set (Coalition L))) :=
  Ω.isCompact.image TopologicalSpace.NonemptyCompacts.uniformContinuous_coe.continuous

end Hyperspace

/-- Rationalization by a continuous asymmetric preference satisfying P. -/
def PreferenceForm (D : Dataset L T) (P : Score L → Prop) : Prop :=
  ∃ r : Score L, Continuous (Function.uncurry r) ∧ Asym r ∧ P r ∧ Rationalizes D r

/-- Rationalization by a coherent continuous CMU satisfying P. -/
def CoherentForm (D : Dataset L T) (P : Score L → Prop) : Prop :=
  ∃ Ω : Family L, Coherence Ω ∧ Continuous (Function.uncurry (value Ω)) ∧
    P (value Ω) ∧ Rationalizes D (value Ω)

/-- A skew-symmetric, coherent, continuous CMU with increasing agents
satisfying the stated curvature restriction. -/
def SkewForm (D : Dataset L T) (Q : C(X L, ℝ) → Prop) : Prop :=
  ∃ Ω : Family L, Coherence Ω ∧ Continuous (Function.uncurry (value Ω)) ∧
    Skew (value Ω) ∧ Members Ω UtilityIncreasing ∧ Members Ω Q ∧ Rationalizes D (value Ω)

variable {D : Dataset L T}

theorem preference_of_coherent {P : Score L → Prop} (h : CoherentForm D P) :
    PreferenceForm D P := by
  obtain ⟨Ω, hΩ, hc, hp, hr⟩ := h
  exact ⟨value Ω, hc, asymmetric hΩ, hp, hr⟩

theorem coherent_of_concave (h : SkewForm D UtilityConcave) :
    CoherentForm D Increasing := by
  obtain ⟨Ω, hΩ, hc, _, hi, _, hr⟩ := h
  exact ⟨Ω, hΩ, hc, increasing hi, hr⟩

theorem coherent_of_strictConcave (h : SkewForm D UtilityStrictConcave) :
    CoherentForm D StrictStarConcave := by
  obtain ⟨Ω, hΩ, hc, _, _, hsc, hr⟩ := h
  exact ⟨Ω, hΩ, hc, strictStarConcave hsc, hr⟩

private theorem affordable_of_gap {s t : T} (h : 0 ≤ expenditureGap D t s) :
    Affordable D t (purchase D s).val := by
  rw [expenditureGap_eq] at h
  exact ⟨D.choice_nonneg s, sub_nonneg.mp h⟩

/-- An interior reverse comparison admits a strictly better affordable bundle. -/
theorem wgarp_of_preference (h : PreferenceForm D Increasing) : WGARP.WGARP D := by
  obtain ⟨r, _, ha, hi, hr⟩ := h
  intro s t hts
  apply le_of_not_gt
  intro hst
  obtain ⟨z, hz, hb⟩ := exists_strictDominating_affordable D s t hst
  let z' : X L := ⟨z, hb.1⟩
  have hweak := hr t (purchase D s) (affordable_of_gap hts)
  have hpos := hweak.trans_lt (hi z' (purchase D t) (purchase D s) hz)
  exact (ha z' (purchase D s)).2 hpos |>.not_ge (hr s z' hb)

/-- The midpoint of two distinct, mutually affordable purchases gives
the strict contradiction. This needs no monotonicity assumption. -/
theorem warp_of_preference (h : PreferenceForm D StrictStarConcave) : WARP D := by
  obtain ⟨r, _, ha, hsc, hr⟩ := h
  intro s t hne hts
  apply lt_of_not_ge
  intro hst
  have hx := hr s (purchase D s) (affordable_choice D s)
  have hy := hr t (purchase D s) (affordable_of_gap hts)
  have hhalf : (0 : ℝ) < 1 / 2 := by norm_num
  let z := mix (purchase D s) (purchase D t) hhalf.le hhalf.le
  have hz : Affordable D s z.val := by
    refine ⟨z.property, ?_⟩
    change dot (D.price s) ((1/2 : ℝ) • D.choice s + (1/2 : ℝ) • D.choice t) ≤
      dot (D.price s) (D.choice s)
    rw [dot_add_smul]
    rw [expenditureGap_eq] at hst
    unfold expenditure at hst
    linarith
  have hpos : 0 < r z (purchase D s) :=
    (add_nonneg (mul_nonneg hhalf.le hx) (mul_nonneg hhalf.le hy)).trans_lt
      (hsc (purchase D s) (purchase D t) (fun e => hne (congrArg Subtype.val e))
        hhalf hhalf (by norm_num))
  exact (ha z (purchase D s)).2 hpos |>.not_ge (hr s z hz)

private theorem skew_of_wgarp_nonempty [Fintype T] [Nonempty T] (h : WGARP.WGARP D) :
    SkewForm D UtilityConcave := by
  obtain ⟨M⟩ := hasMatrixCMURationalization_of_wgarp D h
  let hc := M.entry_continuous
  exact ⟨matrixFamily hc, matrixFamily_coherence hc M.symmetric,
    matrixFamily_continuous hc, matrixFamily_skew hc M.symmetric,
    matrixFamily_members hc (fun _ hp _ hq => agent_increasing hc M.entry_strictlyIncreasing hp hq),
    matrixFamily_members hc (fun _ hp _ hq => agent_concave hc M.entry_concave hp hq),
    matrixFamily_rationalizes hc M.rationalizes⟩

private theorem skew_of_warp_nonempty [Fintype T] [Nonempty T] (h : WARP D) :
    SkewForm D UtilityStrictConcave := by
  obtain ⟨u, hs, hc, hi, hsc, hr⟩ := strict_matrix D h
  exact ⟨matrixFamily hc, matrixFamily_coherence hc hs, matrixFamily_continuous hc,
    matrixFamily_skew hc hs,
    matrixFamily_members hc (fun _ hp _ hq => agent_increasing hc hi hp hq),
    matrixFamily_members hc (fun _ hp _ hq => agent_strictConcave hc hsc hp hq),
    matrixFamily_rationalizes hc (matrixCMU_rationalizes D hc hr)⟩

/-- If no purchases are recorded, the family constructed for one arbitrary
observation rationalizes the empty dataset vacuously. -/
private def oneObservation (D : Dataset L T) : Dataset L Unit where
  price := fun _ _ => 1
  choice := fun _ _ => 1
  goods_two_le := D.goods_two_le
  price_pos := fun _ _ => zero_lt_one
  choice_nonneg := fun _ _ => zero_le_one
  choice_ne_zero := by
    intro _ heq
    have h := congrFun heq ⟨0, by have := D.goods_two_le; omega⟩
    exact one_ne_zero h

private theorem skew_empty [IsEmpty T] {Q : C(X L, ℝ) → Prop}
    (h : SkewForm (oneObservation D) Q) : SkewForm D Q := by
  obtain ⟨Ω, hΩ, hc, hs, hi, hQ, _⟩ := h
  exact ⟨Ω, hΩ, hc, hs, hi, hQ, fun s => isEmptyElim s⟩

theorem skew_of_wgarp [Fintype T] (h : WGARP.WGARP D) : SkewForm D UtilityConcave := by
  cases isEmpty_or_nonempty T with
  | inl _ =>
    exact skew_empty (skew_of_wgarp_nonempty (wgarp_of_subsingleton (oneObservation D)))
  | inr _ => exact skew_of_wgarp_nonempty h

theorem skew_of_warp [Fintype T] (h : WARP D) : SkewForm D UtilityStrictConcave := by
  cases isEmpty_or_nonempty T with
  | inl _ =>
    apply skew_empty
    apply skew_of_warp_nonempty
    intro s t hne
    exact (hne (congrArg (oneObservation D).choice (Subsingleton.elim s t))).elim
  | inr _ => exact skew_of_warp_nonempty h

end CMU

open CMU

/-- Appendix C.1, covering the reader theorem on WGARP and coherent CMU. -/
theorem full_wgarp_cmu_characterization [Fintype T] (D : Dataset L T) :
    (PreferenceForm D Increasing ↔ CoherentForm D Increasing) ∧
    (CoherentForm D Increasing ↔ SkewForm D UtilityConcave) ∧
    (SkewForm D UtilityConcave ↔ WGARP.WGARP D) ∧
    (WGARP.WGARP D ↔ HasPairwiseAfriat D) ∧
    (HasPairwiseAfriat D ↔ HasPairwiseVarian D) := by
  have h₁ : PreferenceForm D Increasing ↔ WGARP.WGARP D :=
    ⟨wgarp_of_preference, fun h => preference_of_coherent (coherent_of_concave (skew_of_wgarp h))⟩
  have h₂ : CoherentForm D Increasing ↔ WGARP.WGARP D :=
    ⟨fun h => h₁.mp (preference_of_coherent h), fun h => coherent_of_concave (skew_of_wgarp h)⟩
  have h₃ : SkewForm D UtilityConcave ↔ WGARP.WGARP D :=
    ⟨fun h => h₂.mp (coherent_of_concave h), skew_of_wgarp⟩
  exact ⟨h₁.trans h₂.symm, h₂.trans h₃.symm, h₃, wgarp_iff_pairwiseAfriat D,
    (wgarp_iff_pairwiseAfriat D).symm.trans (wgarp_iff_pairwiseVarian D)⟩

/-- Appendix C.2, covering the reader theorem on WARP and strict coherent CMU. -/
theorem full_warp_cmu_characterization [Fintype T] (D : Dataset L T) :
    (WARP D ↔ PreferenceForm D StrictStarConcave) ∧
    (PreferenceForm D StrictStarConcave ↔ CoherentForm D StrictStarConcave) ∧
    (CoherentForm D StrictStarConcave ↔ SkewForm D UtilityStrictConcave) := by
  have h₁ : WARP D ↔ PreferenceForm D StrictStarConcave :=
    ⟨fun h => preference_of_coherent (coherent_of_strictConcave (skew_of_warp h)),
      warp_of_preference⟩
  have h₂ : PreferenceForm D StrictStarConcave ↔ CoherentForm D StrictStarConcave :=
    ⟨fun h => coherent_of_strictConcave (skew_of_warp (h₁.mpr h)), preference_of_coherent⟩
  exact ⟨h₁, h₂, fun h => skew_of_warp (h₁.mpr (h₂.mpr h)), coherent_of_strictConcave⟩

/-- Reader statement in the main chapter, with the numerical tests omitted. -/
theorem wgarp_and_coherent_cmu [Fintype T] (D : Dataset L T) :
    (WGARP.WGARP D ↔ PreferenceForm D Increasing) ∧
    (WGARP.WGARP D ↔ CoherentForm D Increasing) ∧
    (WGARP.WGARP D ↔ SkewForm D UtilityConcave) := by
  obtain ⟨h₁, h₂, h₃, _⟩ := full_wgarp_cmu_characterization D
  exact ⟨(h₁.trans (h₂.trans h₃)).symm, (h₂.trans h₃).symm, h₃.symm⟩

/-- Reader statement in the main chapter for distinct-purchase WARP. -/
theorem warp_and_strict_coherent_cmu [Fintype T] (D : Dataset L T) :
    (WARP D ↔ PreferenceForm D StrictStarConcave) ∧
    (WARP D ↔ CoherentForm D StrictStarConcave) ∧
    (WARP D ↔ SkewForm D UtilityStrictConcave) := by
  obtain ⟨h₁, h₂, h₃⟩ := full_warp_cmu_characterization D
  exact ⟨h₁, h₁.trans h₂, h₁.trans (h₂.trans h₃)⟩

end Econ803.Consumer
