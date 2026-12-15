import Mathlib.MeasureTheory.Measure.Prokhorov
import Mathlib.Analysis.Convex.Integral
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.Topology.UnitInterval
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Chapter 5. Borel lotteries have the topology of weak convergence.
To extend a closed mixture property from sure prizes, first match any
finite list of expectations. Compactness then matches all at once. -/
namespace Textbook.WeakLotteries
open MeasureTheory Set Filter
noncomputable section
variable {Z : Type*} [MetricSpace Z] [MeasurableSpace Z] [BorelSpace Z] [CompactSpace Z]
local notation "Lot" => ProbabilityMeasure Z
local notation "Prob" => Set.Icc (0 : ℝ) 1

def sure (z : Z) : Lot := (Measure.dirac z).toProbabilityMeasure

def mix (a : Prob) (p q : Lot) : Lot :=
  ⟨ENNReal.ofReal a.val • p.toMeasure + ENNReal.ofReal (1 - a.val) • q.toMeasure,
    ⟨by simp [Measure.add_apply, Measure.smul_apply, smul_eq_mul,
      ← ENNReal.ofReal_add a.property.1 (sub_nonneg.mpr a.property.2)]⟩⟩

def mean (f : C(Z, ℝ)) (p : Lot) := ∫ z, f z ∂p.toMeasure

theorem mean_continuous (f : C(Z, ℝ)) : Continuous (mean f) :=
  ProbabilityMeasure.continuous_integral_continuousMap f

@[simp] theorem mean_sure (f : C(Z, ℝ)) (z : Z) : mean f (sure z) = f z := by
  change (∫ w, f w ∂Measure.dirac z) = f z
  exact integral_dirac _ _

theorem mean_mix (f : C(Z, ℝ)) (a : Prob) (p q : Lot) :
    mean f (mix a p q) = a.val * mean f p + (1 - a.val) * mean f q := by
  have hf (r : Lot) : Integrable f r.toMeasure :=
    f.continuous.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  unfold mean mix
  rw [ProbabilityMeasure.coe_mk,integral_add_measure
    ((hf p).smul_measure ENNReal.ofReal_ne_top) ((hf q).smul_measure ENNReal.ofReal_ne_top),
    integral_smul_measure, integral_smul_measure, ENNReal.toReal_ofReal a.property.1,
    ENNReal.toReal_ofReal (sub_nonneg.mpr a.property.2), smul_eq_mul, smul_eq_mul]

omit [CompactSpace Z] in
theorem mean_ext {p q : Lot} (h : ∀ f : C(Z, ℝ), mean f p = mean f q) : p = q :=
  ProbabilityMeasure.toMeasure_injective
    (ext_of_forall_integral_eq_of_IsFiniteMeasure fun f => h f.toContinuousMap)

theorem continuous_sure : Continuous (sure (Z := Z)) := by
  apply ProbabilityMeasure.continuous_iff_forall_continuousMap_continuous_integral.mpr
  intro f
  change Continuous fun z => mean f (sure z)
  simp only [mean_sure]
  exact f.continuous

theorem continuous_mix (p q : Lot) : Continuous (fun a : Prob => mix a p q) := by
  apply ProbabilityMeasure.continuous_iff_forall_continuousMap_continuous_integral.mpr
  intro f
  change Continuous fun a : Prob => mean f (mix a p q)
  simp only [mean_mix]
  exact (continuous_subtype_val.mul continuous_const).add
    ((continuous_const.sub continuous_subtype_val).mul continuous_const)

def Affine (U : Lot → ℝ) : Prop :=
  ∀ (a : Prob) (p q : Lot), U (mix a p q) = a.val * U p + (1 - a.val) * U q

/-- A closed set of lotteries containing every sure prize and preserved
by binary mixtures contains every Borel lottery. -/
theorem closed_mixtures {S : Set Lot} (hc : IsClosed S) (hs : ∀ z, sure z ∈ S)
    (hm : ∀ a p q, p ∈ S → q ∈ S → mix a p q ∈ S) (p : Lot) : p ∈ S := by
  classical
  let T := fun f : C(Z, ℝ) => {q : Lot | mean f q = mean f p}
  have cl (f) : IsClosed (T f) := isClosed_eq (mean_continuous f) continuous_const
  have finite (F : Finset C(Z, ℝ)) : (S ∩ ⋂ f ∈ F, T f).Nonempty := by
    let V := fun q : Lot => fun f : F => mean f.val q
    let v := fun z : Z => fun f : F => f.val z
    have cV : Continuous V := continuous_pi fun f => mean_continuous f.val
    have cv : Continuous v := continuous_pi fun f => f.val.continuous
    have closed : IsClosed (V '' S) := (hc.isCompact.image cV).isClosed
    have convex : Convex ℝ (V '' S) := by
      rintro _ ⟨q,hq,rfl⟩ _ ⟨r,hr,rfl⟩ a b ha hb hab
      let t : Prob := ⟨a,ha,by linarith⟩
      refine ⟨mix t q r, hm _ _ _ hq hr, ?_⟩
      funext f
      simp only [V, mean_mix, Pi.add_apply, Pi.smul_apply, smul_eq_mul,t]
      rw [show 1 - a = b by linarith]
    have vi : Integrable v p.toMeasure :=
      cv.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
    have hv (z : Z) : v z ∈ V '' S := by
      refine ⟨sure z, hs z, ?_⟩
      funext f
      exact mean_sure _ _
    obtain ⟨q,hq,eq⟩ := convex.integral_mem closed (Eventually.of_forall hv) vi
    refine ⟨q,hq,mem_iInter₂.mpr fun f hf => ?_⟩
    let i : F := ⟨f,hf⟩
    exact (congrFun eq i).trans ((ContinuousLinearMap.proj i :
      (F → ℝ) →L[ℝ] ℝ).integral_comp_comm vi).symm
  obtain ⟨q,hq,eq⟩ := hc.isCompact.inter_iInter_nonempty T cl finite
  exact (mean_ext (p := q) (q := p) (fun f => mem_iInter.mp eq f)) ▸ hq

/-- A continuous affine score is an expectation of a continuous bounded
index, namely the score of a sure prize. -/
theorem affine_is_mean {U : Lot → ℝ} (hc : Continuous U) (ha : Affine U) :
    ∃ f : C(Z, ℝ), ∀ p, U p = mean f p := by
  let f : C(Z, ℝ) := ⟨U ∘ sure, hc.comp continuous_sure⟩
  refine ⟨f,closed_mixtures (S := {p | U p = mean f p})
    (isClosed_eq hc (mean_continuous f)) (fun z => (mean_sure f z).symm) ?_⟩
  intro a p q hp hq
  change U p = mean f p at hp
  change U q = mean f q at hq
  change U _ = mean f _
  rw [ha,mean_mix,hp,hq]

end
end Textbook.WeakLotteries
