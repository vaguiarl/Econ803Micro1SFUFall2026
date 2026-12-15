import Mathlib.Probability.CDF
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic

/-! Chapter 5. A common uniform draw orders the quantiles of two laws.
Right continuity at atoms is needed for the inverse distribution identity. -/
namespace Textbook.Risk
open MeasureTheory ProbabilityTheory Set Filter
open scoped Topology

noncomputable def quantile (μ : Measure ℝ) (t : ℝ) : ℝ :=
  sInf {x | t ≤ cdf μ x}

theorem quantile_le (μ : Measure ℝ) {t : ℝ} (ht : t ∈ Ioo (0 : ℝ) 1) (x : ℝ) :
    quantile μ t ≤ x ↔ t ≤ cdf μ x := by
  obtain ⟨a, ha⟩ := ((tendsto_cdf_atBot μ).eventually (gt_mem_nhds ht.1)).exists
  obtain ⟨b, hb⟩ := ((tendsto_cdf_atTop μ).eventually (lt_mem_nhds ht.2)).exists
  have ne : {y | t ≤ cdf μ y}.Nonempty := ⟨b, le_of_lt hb⟩
  have low : BddBelow {y | t ≤ cdf μ y} := by
    refine ⟨a, fun y hy => le_of_not_gt fun h => ?_⟩
    exact (not_lt_of_ge (le_trans hy ((monotone_cdf μ) h.le))) ha
  constructor
  · intro h
    rw [← (cdf μ).iInf_Ioi_eq x]
    refine le_ciInf fun y => le_of_not_gt fun hlt => ?_
    have hlow : y.val ≤ quantile μ t := by
      refine le_csInf ne (fun z hz => le_of_not_gt fun hz' => ?_)
      exact hlt.not_ge (le_trans hz ((monotone_cdf μ) hz'.le))
    exact y.property.not_ge (hlow.trans h)
  · exact fun h => csInf_le low h

local notation "U" => (volume.restrict (Ioo (0 : ℝ) 1))
theorem quantile_measurable (μ : Measure ℝ) : AEMeasurable (quantile μ) U := by
  apply aemeasurable_restrict_of_monotoneOn measurableSet_Ioo
  intro a ha b hb h
  exact (quantile_le μ ha _).mpr (h.trans ((quantile_le μ hb _).mp le_rfl))

theorem quantile_law (μ : Measure ℝ) [IsProbabilityMeasure μ] :
    (U).map (quantile μ) = μ := by
  symm
  apply Measure.ext_of_Iic
  intro x
  rw [Measure.map_apply_of_aemeasurable (quantile_measurable μ) measurableSet_Iic]
  have eq : quantile μ ⁻¹' Iic x =ᵐ[U] Iic (cdf μ x) := by
    filter_upwards [ae_restrict_mem (μ := volume) (measurableSet_Ioo
      (a := (0 : ℝ)) (b := 1))] with t ht
    exact propext (quantile_le μ ht x)
  rw [measure_congr eq, Measure.restrict_congr_set Ioo_ae_eq_Ioc,
    Measure.restrict_apply measurableSet_Iic, Iic_inter_Ioc_of_le (cdf_le_one μ x),
    Real.volume_Ioc, sub_zero, ofReal_cdf]

theorem quantile_integral (μ : Measure ℝ) [IsProbabilityMeasure μ]
    {u : ℝ → ℝ} (hu : Integrable u μ) :
    Integrable (u ∘ quantile μ) U ∧ (∫ x, u x ∂μ) = ∫ t, (u ∘ quantile μ) t ∂U := by
  have h : Integrable u ((U).map (quantile μ)) := by rwa [quantile_law]
  refine ⟨h.comp_aemeasurable (quantile_measurable μ), ?_⟩
  exact (congrArg (fun ν : Measure ℝ => ∫ x, u x ∂ν) (quantile_law μ).symm).trans
    (integral_map (quantile_measurable μ) h.aestronglyMeasurable)

/-- First-order stochastic dominance for arbitrary real probability laws.
For strictly increasing utility, equality of expectations forces equality
of the laws. -/
theorem general_fosd {μ ν : Measure ℝ} [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
    (hd : ∀ x, cdf μ x ≤ cdf ν x) {u : ℝ → ℝ} (hm : Monotone u)
    (hμ : Integrable u μ) (hν : Integrable u ν) :
    (∫ x, u x ∂ν) ≤ ∫ x, u x ∂μ ∧
    (StrictMono u → cdf μ ≠ cdf ν → (∫ x, u x ∂ν) < ∫ x, u x ∂μ) := by
  obtain ⟨iμ,eμ⟩ := quantile_integral μ hμ
  obtain ⟨iν,eν⟩ := quantile_integral ν hν
  have hle : u ∘ quantile ν ≤ᵐ[U] u ∘ quantile μ := by
    filter_upwards [ae_restrict_mem (μ := volume) (measurableSet_Ioo
      (a := (0 : ℝ)) (b := 1))] with t ht
    exact hm ((quantile_le ν ht _).mpr (((quantile_le μ ht _).mp le_rfl).trans (hd _)))
  rw [eμ,eν]
  have h := integral_mono_ae iν iμ hle
  refine ⟨h,fun hu hne => h.lt_of_ne (fun eq => ?_)⟩
  have he := (integral_eq_iff_of_ae_le iν iμ hle).mp eq
  have same : quantile ν =ᵐ[U] quantile μ := he.mono fun _ h => hu.injective h
  have laws : (U).map (quantile ν) = (U).map (quantile μ) := Measure.map_congr same
  rw [quantile_law, quantile_law] at laws
  exact hne (congrArg cdf laws.symm)

end Textbook.Risk
