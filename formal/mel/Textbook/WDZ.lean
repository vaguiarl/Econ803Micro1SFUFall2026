import Textbook.Stochastic
import Textbook.Envelope
import Mathlib.MeasureTheory.Integral.DominatedConvergence

/-!
# Chapter 6. Williams–Daly–Zachary

A finite menu uses one coordinate per alternative. Strict rankings at a
fixed vector persist under small perturbations of that vector. Dominated
convergence therefore gives continuity of the winning probabilities.
Reusing the catalogue inequality at both vectors bounds the error in
the linear approximation to expected maximum utility.
-/

noncomputable section

namespace Textbook.Stochastic

open Set Filter Topology MathEconLib.RevealedPreference MeasureTheory Envelope

variable {L : ℕ} [NeZero L] {Ω : Type*} [MeasurableSpace Ω]
  {μ : Measure Ω} [IsProbabilityMeasure μ] {ξ : Fin L → Ω → ℝ}

def Wins (ξ : Fin L → Ω → ℝ) (v : Bundle L) (s : Ω) (i : Fin L) : Prop :=
  ∀ j, j ≠ i → v j + ξ j s < v i + ξ i s

/-- The exceptional null set may depend on the vector of means. -/
def NoTies (μ : Measure Ω) (ξ : Fin L → Ω → ℝ) : Prop :=
  ∀ v : Bundle L, ∀ᵐ s ∂μ, ∃ i, Wins ξ v s i

def probability (μ : Measure Ω) (ξ : Fin L → Ω → ℝ) (v : Bundle L) : Bundle L :=
  fun i => μ.real {s | Wins ξ v s i}

def expectedMax (μ : Measure Ω) (ξ : Fin L → Ω → ℝ) (v : Bundle L) : ℝ :=
  ∫ s, Finset.univ.sup' Finset.univ_nonempty (fun i => v i + ξ i s) ∂μ

omit [NeZero L] [MeasurableSpace Ω] in
private theorem Wins.unique {v : Bundle L} {s : Ω} {i j : Fin L}
    (hi : Wins ξ v s i) (hj : Wins ξ v s j) : i = j :=
  Classical.byContradiction fun h => (hi j (Ne.symm h)).not_ge (hj i h).le

omit [NeZero L] in
private theorem measurable_wins (hm : ∀ i, Measurable (ξ i)) (v : Bundle L) (i : Fin L) :
    MeasurableSet {s | Wins ξ v s i} := by
  simp only [Wins, Set.ofPred_forall]
  refine MeasurableSet.iInter fun j => MeasurableSet.iInter fun _ => ?_
  exact measurableSet_lt (measurable_const.add (hm j)) (measurable_const.add (hm i))

omit [NeZero L] [MeasurableSpace Ω] in
private theorem Wins.stable {v : Bundle L} {s : Ω} {i : Fin L} (hi : Wins ξ v s i) :
    ∀ᶠ u in 𝓝 v, Wins ξ u s i := by
  apply eventually_all.mpr
  intro j
  by_cases hj : j = i
  · exact Eventually.of_forall fun _ h => (h hj).elim
  have hlt : Continuous (fun u : Bundle L => u j + ξ j s) :=
    (continuous_apply j).add continuous_const
  have hgt : Continuous (fun u : Bundle L => u i + ξ i s) :=
    (continuous_apply i).add continuous_const
  exact (isOpen_lt hlt hgt |>.eventually_mem (hi j hj)).mono fun _ h _ => h

omit [NeZero L] in
/-- Integrate the strict winner indicator, bounded by one. At each point
of continuity only the no-tie hypothesis at that point is needed. -/
theorem continuous_probability (hm : ∀ i, Measurable (ξ i))
    (hn : NoTies μ ξ) : Continuous (probability μ ξ) := by
  apply continuous_pi
  intro i
  let F (v : Bundle L) := {s | Wins ξ v s i}.indicator (1 : Ω → ℝ)
  have eq (v : Bundle L) : probability μ ξ v i = ∫ s, F v s ∂μ :=
    (integral_indicator_one (μ := μ) (measurable_wins hm v i)).symm
  simp_rw [eq]
  apply continuous_iff_continuousAt.mpr
  intro v
  apply tendsto_integral_filter_of_dominated_convergence (fun _ => 1)
  · exact Eventually.of_forall fun u =>
      (measurable_const.indicator (measurable_wins hm u i)).aestronglyMeasurable
  · refine Eventually.of_forall fun u => ae_of_all _ fun s => ?_
    simp only [F, Set.indicator, Pi.one_apply]
    split <;> norm_num
  · exact integrable_const _
  · filter_upwards [hn v] with s hs
    obtain ⟨j, hj⟩ := hs
    apply tendsto_const_nhds.congr'
    filter_upwards [hj.stable] with u hu
    have iff (p : Bundle L) (h : Wins ξ p s j) : Wins ξ p s i ↔ i = j :=
      ⟨fun hi => hi.unique h, fun e => e.symm ▸ h⟩
    simp only [F, Set.indicator, Set.mem_ofPred_eq, iff v hj, iff u hu]

/-- The default index matters only on a null set. -/
private def winner (ξ : Fin L → Ω → ℝ) (v : Bundle L) (s : Ω) : Fin L := by
  classical
  exact if h : ∃ i, Wins ξ v s i then h.choose else 0

omit [MeasurableSpace Ω] in
private theorem winner_eq {v : Bundle L} {s : Ω} {i : Fin L} (h : Wins ξ v s i) :
    winner ξ v s = i := by
  have he : ∃ j, Wins ξ v s j := ⟨i, h⟩
  rw [winner, dite_eq_left he]
  exact Wins.unique he.choose_spec h

private theorem measurable_winner (hm : ∀ i, Measurable (ξ i)) (v : Bundle L) (i : Fin L) :
    MeasurableSet {s | winner ξ v s = i} := by
  have he : {s | winner ξ v s = i} =
      {s | Wins ξ v s i} ∪ ((⋃ j, {s | Wins ξ v s j})ᶜ ∩ {_s : Ω | (0 : Fin L) = i}) := by
    ext s
    simp only [Set.mem_ofPred_eq, Set.mem_union, Set.mem_inter_iff, Set.mem_compl_iff,
      Set.mem_iUnion]
    by_cases h : ∃ j, Wins ξ v s j
    · rw [winner, dite_eq_left h]
      exact ⟨fun e => Or.inl (e ▸ h.choose_spec), fun h' => h'.elim
        (fun hi => Wins.unique h.choose_spec hi) (fun hf => (hf.1 h).elim)⟩
    · rw [winner, dite_eq_right h]
      exact ⟨fun e => Or.inr ⟨h, e⟩, fun h' => h'.elim (fun hi => (h ⟨i, hi⟩).elim) And.right⟩
  rw [he]
  exact (measurable_wins hm v i).union
    ((MeasurableSet.iUnion (measurable_wins hm v)).compl.inter (by by_cases h : (0 : Fin L) = i <;>
      simp [h]))

/-- A negative unit vector in the catalogue adds the alternative's own
mean to the shock. -/
private def units (i : Fin L) : Bundle L := Pi.single i (-1)

omit [NeZero L] [MeasurableSpace Ω] in
private theorem payoff (v : Bundle L) (s : Ω) (i : Fin L) :
    ξ i s - dot v (units i) = v i + ξ i s := by
  simp [units, dot, dotProduct_single, add_comm]

omit [IsProbabilityMeasure μ] in
private theorem represented (hm : ∀ i, Measurable (ξ i)) (hn : NoTies μ ξ) (v : Bundle L) :
    Chooses μ ξ units v (winner ξ v) ∧
    expectedMax μ ξ v = (∫ s, net ξ units (winner ξ v) v s ∂μ) ∧
    demand μ units (winner ξ v) = -probability μ ξ v := by
  refine ⟨⟨measurable_winner hm v, ?_⟩, ?_, ?_⟩
  · filter_upwards [hn v] with s hs
    obtain ⟨i, hi⟩ := hs
    intro j
    rw [net, winner_eq hi, payoff, payoff]
    exact (eq_or_ne j i).elim (fun e => e ▸ le_rfl) fun ne => (hi j ne).le
  · apply integral_congr_ae
    filter_upwards [hn v] with s hs
    obtain ⟨i, hi⟩ := hs
    rw [net, winner_eq hi, payoff]
    refine le_antisymm (Finset.sup'_le _ _ fun j _ => ?_)
      (Finset.le_sup' (fun j => v j + ξ j s) (Finset.mem_univ i))
    exact (eq_or_ne j i).elim (fun e => e ▸ le_rfl) fun ne => (hi j ne).le
  · funext i
    have he : μ.real {s | winner ξ v s = i} = probability μ ξ v i := by
      apply measureReal_congr
      filter_upwards [hn v] with s hs
      obtain ⟨j, hj⟩ := hs
      exact propext ⟨fun e => (winner_eq hj).symm.trans e ▸ hj, fun h => winner_eq h⟩
    simp [demand, Finset.sum_apply, units, Pi.single_apply, he]

theorem mean_support (hm : ∀ i, Measurable (ξ i)) (hv : ∀ i, Integrable (ξ i) μ)
    (hn : NoTies μ ξ) (v u : Bundle L) :
    dot (probability μ ξ v) (u - v) ≤ expectedMax μ ξ u - expectedMax μ ξ v := by
  obtain ⟨h1, e1, d1⟩ := represented hm hn v
  obtain ⟨h2, e2, _⟩ := represented hm hn u
  have h := surplus_support hv h1 h2
  rw [d1, dot, dotProduct_neg, dotProduct_comm] at h
  rw [e1, e2, dot]
  linarith

section Envelope

omit [NeZero L]

/-- Turn a vector of marginal values into the corresponding linear functional. -/
def pairing : Bundle L →L[ℝ] Bundle L →L[ℝ] ℝ :=
  ∑ i : Fin L, (ContinuousLinearMap.proj i : Bundle L →L[ℝ] ℝ).smulRight
    (ContinuousLinearMap.proj i : Bundle L →L[ℝ] ℝ)

theorem pairing_apply (x y : Bundle L) : pairing x y = dot x y := by
  simp [pairing, _root_.sum_apply, ContinuousLinearMap.smulRight_apply, dot, dotProduct]

variable {V : Utility L} {P : Bundle L → Bundle L}

/-- A continuous selection of supporting linear functionals identifies
the derivative. The two supports bound the remainder by the change in the
functional times the length of the displacement. -/
theorem derivative_of_support (hs : ∀ v u, dot (P v) (u - v) ≤ V u - V v)
    (hc : Continuous P) (v : Bundle L) : HasFDerivAt V (pairing (P v)) v := by
  let D (w : Bundle L) := pairing (P w)
  have hD : Continuous D := pairing.continuous.comp hc
  apply HasFDerivAt.of_isLittleO
  apply Asymptotics.isLittleO_iff.mpr
  intro ε hε
  have hnear : ∀ᶠ u in 𝓝 v, ‖D u - D v‖ < ε :=
    by simpa only [Metric.mem_ball, dist_eq_norm] using
      (hD.tendsto v).eventually (Metric.ball_mem_nhds (D v) hε)
  filter_upwards [hnear] with u hu
  have hl := hs v u
  have hr := hs u v
  rw [← pairing_apply, ← neg_sub u v, map_neg] at hr
  rw [← pairing_apply] at hl
  rw [Real.norm_eq_abs, abs_of_nonneg (sub_nonneg.mpr hl)]
  calc
    _ ≤ (D u - D v) (u - v) := by
      rw [_root_.sub_apply]
      unfold D
      linarith only [hr]
    _ ≤ ‖(D u - D v) (u - v)‖ := le_abs_self _
    _ ≤ ‖D u - D v‖ * ‖u - v‖ := (D u - D v).le_opNorm _
    _ ≤ ε * ‖u - v‖ := mul_le_mul_of_nonneg_right hu.le (norm_nonneg _)

theorem convex_of_support (hs : ∀ v u, dot (P v) (u - v) ≤ V u - V v) :
    ConvexOn ℝ univ V := by
  refine ⟨convex_univ, ?_⟩
  intro v _ u _ a b ha hb hab
  let z := a • v + b • u
  have eq : a * dot (P z) (v - z) + b * dot (P z) (u - z) = 0 := by
    have h : a • (v - z) + b • (u - z) = 0 := by
      rw [smul_sub, smul_sub, sub_add_sub_comm, ← add_smul, hab, one_smul]
      exact sub_self _
    simpa only [dot, dotProduct_add, dotProduct_smul, smul_eq_mul, dotProduct_zero] using
      congrArg (dot (P z)) h
  have h := add_le_add (mul_le_mul_of_nonneg_left (hs z v) ha)
    (mul_le_mul_of_nonneg_left (hs z u) hb)
  rw [eq] at h
  change V z ≤ a * V v + b * V u
  linarith only [h, congrArg (fun t => t * V z) hab]

end Envelope

/-- The expected maximum is convex with the probability vector as gradient. -/
theorem wdz (hm : ∀ i, Measurable (ξ i)) (hv : ∀ i, Integrable (ξ i) μ)
    (hn : NoTies μ ξ) :
    ConvexOn ℝ univ (expectedMax μ ξ) ∧ Differentiable ℝ (expectedMax μ ξ) ∧
    gradient (expectedMax μ ξ) = probability μ ξ := by
  have hs := mean_support hm hv hn
  have hd := derivative_of_support hs (continuous_probability hm hn)
  refine ⟨convex_of_support hs, fun v => (hd v).differentiableAt, ?_⟩
  funext v i
  unfold gradient
  rw [(hd v).fderiv]
  change pairing (probability μ ξ v) (Pi.single i 1) = _
  simp [pairing_apply, dot, dotProduct_single]

omit [NeZero L] in
theorem probability_shift (μ : Measure Ω) (ξ : Fin L → Ω → ℝ) (v : Bundle L) (t : ℝ) :
    probability μ ξ (v + t • (1 : Bundle L)) = probability μ ξ v := by
  funext i
  unfold probability
  congr 1
  ext s
  simp only [Set.mem_ofPred_eq, Wins, Pi.add_apply, Pi.smul_apply, Pi.one_apply, smul_eq_mul,
    mul_one]
  exact forall_congr' fun j => forall_congr' fun _ => by constructor <;> intro h <;> linarith

/-- At a differentiability point of the probabilities, only a pointwise
second derivative is needed. The operator identities give zero row and
column sums in the coordinate basis. -/
theorem wdz_jacobian (hm : ∀ i, Measurable (ξ i)) (hv : ∀ i, Integrable (ξ i) μ)
    (hn : NoTies μ ξ) {v : Bundle L} (hd : DifferentiableAt ℝ (probability μ ξ) v) :
    let H := hessian (expectedMax μ ξ) v
    HasFDerivAt (probability μ ξ) H v ∧ (∀ a b, dot a (H b) = dot b (H a)) ∧
    (∀ a, 0 ≤ dot a (H a)) ∧ H 1 = 0 ∧ (∀ a, ∑ i, H a i = 0) := by
  let P := probability μ ξ
  let V := expectedMax μ ξ
  let H := hessian V v
  have hs := mean_support hm hv hn
  have hV := derivative_of_support hs (continuous_probability hm hn)
  have hdV : fderiv ℝ V = pairing ∘ P := funext fun u => (hV u).fderiv
  have hdd : DifferentiableAt ℝ (fderiv ℝ V) v := by
    rw [hdV]
    exact pairing.differentiableAt.comp v hd
  have hH : HasFDerivAt P H v := by
    rw [show P = gradient V from (wdz hm hv hn).2.2.symm]
    exact coordinates.hasFDerivAt.comp v hdd.hasFDerivAt
  have symm (a b : Bundle L) : dot a (H b) = dot b (H a) := by
    simp only [H, hessian, ContinuousLinearMap.comp_apply, coordinates_dot]
    exact second_derivative_symmetric (fun u => (hV u).differentiableAt.hasFDerivAt)
      hdd.hasFDerivAt b a
  have shift : H 1 = 0 := by
    apply (hH.hasLineDerivAt 1).unique
    change HasDerivAt (fun t : ℝ => P (v + t • (1 : Bundle L))) 0 0
    simp only [P, probability_shift]
    exact hasDerivAt_const 0 _
  refine ⟨hH, symm, fun a => ?_, shift, fun a => ?_⟩
  · have h := (hH.hasLineDerivAt a).tendsto_slope_zero_right
    apply ge_of_tendsto (((continuous_dot a).tendsto _).comp h)
    filter_upwards [self_mem_nhdsWithin] with t ht
    change 0 < t at ht
    have hl := hs v (v + t • a)
    have hr := hs (v + t • a) v
    rw [add_sub_cancel_left, dot, dotProduct_smul, smul_eq_mul, dotProduct_comm] at hl
    rw [← neg_sub, add_sub_cancel_left, dot, dotProduct_neg, dotProduct_smul, smul_eq_mul,
      dotProduct_comm] at hr
    change 0 ≤ dot a (t⁻¹ • (P (v + t • a) - P v))
    rw [dot, dotProduct_smul, smul_eq_mul, dotProduct_sub]
    apply mul_nonneg (inv_nonneg.mpr ht.le)
    apply nonneg_of_mul_nonneg_right _ ht
    unfold P
    linarith
  · have h := symm 1 a
    rw [shift, dot_zero_right] at h
    simpa [dot, dotProduct] using h

end Textbook.Stochastic
