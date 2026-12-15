import Textbook.Envelope
import Textbook.Tangents

/-!
# Chapter 9. Conditional input demand and marginal cost

Read the Hicksian problem with production in place of utility. The
price envelope then applies verbatim. In output space, the tangent to
cost gives a multiplier. Conversely any multiplier supports cost near
the target, which pins down its value at differentiability points.
-/

namespace Textbook.Cost

open Set Filter Topology MathEconLib.RevealedPreference Consumer Envelope

variable {L : ℕ} {f : Utility L} {w x : Bundle L} {q r : ℝ}

def outputs (f : Utility L) : Set ℝ := {t | 0 < t ∧ (target f t).Nonempty}

/-- Price curvature, with attainment only at the input prices considered. -/
theorem price_properties (ha : ∀ p : Bundle L, (∀ i, 0 < p i) → ∃ z, Hicksian f p q z) :
    ConcaveOn ℝ {p : Bundle L | ∀ i, 0 < p i} (expenditure f q) ∧
    ∀ p : Bundle L, (∀ i, 0 < p i) → ∀ a : ℝ, 0 < a →
      expenditure f q (a • p) = a * expenditure f q p := by
  have hpos : Convex ℝ {p : Bundle L | ∀ i, 0 < p i} := by
    intro p hp v hv a b ha hb he i
    change 0 < a * p i + b * v i
    rcases ha.eq_or_lt with e | h
    · exact add_pos_of_nonneg_of_pos (mul_nonneg ha (hp i).le)
        (mul_pos (by linarith) (hv i))
    · exact add_pos_of_pos_of_nonneg (mul_pos h (hp i)) (mul_nonneg hb (hv i).le)
  refine ⟨⟨hpos, ?_⟩, ?_⟩
  · intro p hp v hv a b h1 h2 he
    obtain ⟨z, hz⟩ := ha _ (hpos hp hv h1 h2 he)
    rw [show expenditure f q _ = _ from outlay_eq hz]
    simp only [dot, add_dotProduct, smul_dotProduct, smul_eq_mul]
    exact add_le_add (mul_le_mul_of_nonneg_left (expenditure_le hp hz.1 hz.2.1) h1)
      (mul_le_mul_of_nonneg_left (expenditure_le hv hz.1 hz.2.1) h2)
  · intro p hp a h
    obtain ⟨z, hz⟩ := ha p hp
    have hz' : Hicksian f (a • p) q z := (Set.ext_iff.mp (hicksian_scale f p q h) z).mpr hz
    simp only [Envelope.expenditure, outlay_eq hz', outlay_eq hz, dot, smul_dotProduct, smul_eq_mul]

theorem output_monotone (hw : ∀ i, 0 < w i) (hx : Hicksian f w r x) (h : q ≤ r) :
    outlay f w q ≤ outlay f w r := by
  rw [outlay_eq hx]
  exact expenditure_le hw hx.1 (h.trans hx.2.1)

/-- Mix two plans to meet the mixed output target. -/
theorem output_convex (hw : ∀ i, 0 < w i) (hf : ConcaveOn ℝ {x | Nonnegative x} f)
    (ha : ∀ t ∈ outputs f, ∃ z, Hicksian f w t z) :
    ConvexOn ℝ (outputs f) (outlay f w) := by
  have mix {t s : ℝ} {z y : Bundle L} (hz : Hicksian f w t z) (hy : Hicksian f w s y)
      {a b : ℝ} (h1 : 0 ≤ a) (h2 : 0 ≤ b) (he : a + b = 1) :
      a • z + b • y ∈ target f (a • t + b • s) :=
    ⟨hf.1 hz.1 hy.1 h1 h2 he,
      (add_le_add (mul_le_mul_of_nonneg_left hz.2.1 h1)
        (mul_le_mul_of_nonneg_left hy.2.1 h2)).trans (hf.2 hz.1 hy.1 h1 h2 he)⟩
  constructor
  · intro t ht s hs a b h1 h2 he
    obtain ⟨z, hz⟩ := ha _ ht
    obtain ⟨y, hy⟩ := ha _ hs
    exact ⟨(convex_Ioi (0 : ℝ)) ht.1 hs.1 h1 h2 he, _, mix hz hy h1 h2 he⟩
  · intro t ht s hs a b h1 h2 he
    obtain ⟨z, hz⟩ := ha _ ht
    obtain ⟨y, hy⟩ := ha _ hs
    have hm := mix hz hy h1 h2 he
    rw [outlay_eq hz, outlay_eq hy]
    apply (expenditure_le hw hm.1 hm.2).trans
    simp only [dot, dotProduct_add, dotProduct_smul, le_refl]

variable {d : Bundle L →L[ℝ] ℝ}

/-- The output multiplier and the nonnegative-input first order conditions.
The last inequality tests all feasible changes of inputs, including moves
in either direction at a positive coordinate. -/
def OutputMultiplier (f : Utility L) (w : Bundle L) (q : ℝ) (x : Bundle L)
    (d : Bundle L →L[ℝ] ℝ) (μ : ℝ) : Prop :=
  0 ≤ μ ∧ μ * (f x - q) = 0 ∧
    ∀ y, Nonnegative y → μ * d (y - x) ≤ dot w (y - x)

/-- The variational inequality is exactly stationarity and complementary
slackness for the individual nonnegative inputs. -/
theorem input_conditions (hx : Nonnegative x) (w : Bundle L) (d : Bundle L →L[ℝ] ℝ) (μ : ℝ) :
    (∀ y, Nonnegative y → μ * d (y - x) ≤ dot w (y - x)) ↔
      ∀ i, 0 ≤ w i - μ * coordinates d i ∧ x i * (w i - μ * coordinates d i) = 0 := by
  let v := w - μ • coordinates d
  have hdot (a : Bundle L) : dot a v = dot w a - μ * d a := by
    unfold v dot
    rw [dotProduct_sub, dotProduct_smul, smul_eq_mul, dotProduct_comm a w, ← coordinates_dot d a]
  have he (y : Bundle L) : μ * d (y - x) ≤ dot w (y - x) ↔ dot x v ≤ dot y v := by
    rw [← sub_nonneg, ← hdot, dot, sub_dotProduct, sub_nonneg]
  simp_rw [he]
  change _ ↔ ∀ i, 0 ≤ v i ∧ x i * v i = 0
  constructor
  · intro h
    have hv (i : Fin L) : 0 ≤ v i := by
      have hi := h (x + Pi.single i 1) fun k => add_nonneg (hx k)
        (by simp [Pi.single_apply]; split <;> norm_num)
      simpa [dot, add_dotProduct] using hi
    have hz := h 0 (fun _ => le_rfl)
    simp only [dot, zero_dotProduct] at hz
    exact fun i => ⟨hv i, le_antisymm ((Finset.single_le_sum (f := fun k => x k * v k)
      (fun k _ => mul_nonneg (hx k) (hv k)) (Finset.mem_univ i)).trans hz)
      (mul_nonneg (hx i) (hv i))⟩
  · intro h y hy
    exact Finset.sum_le_sum fun i _ => (h i).2.le.trans (mul_nonneg (hy i) (h i).1)

/-- The derivative of cost with respect to output exists by hypothesis.
It is a multiplier, and every multiplier equals it. Strict feasibility
keeps nearby higher targets in the attainable domain. -/
theorem marginal_cost (hw : ∀ i, 0 < w i) (hq : 0 < q) (hx : Hicksian f w q x)
    (hf : ConcaveOn ℝ {z | Nonnegative z} f)
    (hd : HasFDerivWithinAt f d {z | Nonnegative z} x)
    (ha : ∀ t ∈ outputs f, ∃ z, Hicksian f w t z)
    (hs : ∃ z, Nonnegative z ∧ q < f z) (hc : HasDerivAt (outlay f w) r q) :
    ∀ μ, OutputMultiplier f w q x d μ ↔ μ = r := by
  have hq' : q ∈ outputs f := ⟨hq, x, hx.1, hx.2.1⟩
  have htan := fun {t : ℝ} (ht : t ∈ outputs f) =>
    cost_tangent (output_convex hw hf ha) hc.hasDerivWithinAt hq' ht
  intro μ
  constructor
  · rintro ⟨hμ, he, hi⟩
    obtain ⟨z, hz, hs⟩ := hs
    have hmin : IsLocalMin (fun t => outlay f w t - μ * t) q := by
      filter_upwards [Ioo_mem_nhds hq hs] with t ht
      obtain ⟨y, hy⟩ := ha t ⟨ht.1, z, hz, ht.2.le⟩
      change outlay f w q - μ * q ≤ outlay f w t - μ * t
      rw [outlay_eq hx, outlay_eq hy]
      have hb := mul_le_mul_of_nonneg_left hy.2.1 hμ
      have h := hi y hy.1
      rw [dot, dotProduct_sub] at h
      have ht' := mul_le_mul_of_nonneg_left (concave_tangent hf hd hx.1 hy.1) hμ
      unfold dot
      linarith
    have heq := hmin.hasDerivAt_eq_zero (hc.sub ((hasDerivAt_id' q).const_mul μ))
    linarith
  · rintro rfl
    have hn : 0 ≤ μ := by
      have ht := htan (t := q / 2) ⟨half_pos hq, x, hx.1, (half_le_self hq.le).trans hx.2.1⟩
      have low := output_monotone hw hx (half_le_self hq.le)
      by_contra! neg
      exact (not_lt_of_ge (ht.trans (sub_nonpos.mpr low)))
        (mul_pos_of_neg_of_neg neg (by linarith))
    have he : μ * (f x - q) = 0 := by
      have ht := htan (t := f x) ⟨hq.trans_le hx.2.1, x, hx.1, le_rfl⟩
      rw [outlay_eq hx] at ht
      exact le_antisymm (ht.trans (sub_nonpos.mpr (expenditure_le hw hx.1 le_rfl)))
        (mul_nonneg hn (sub_nonneg.mpr hx.2.1))
    refine ⟨hn, he, fun y hy => ?_⟩
    let price : Bundle L →L[ℝ] ℝ := {
      toFun := dot w
      map_add' := dotProduct_add w
      map_smul' := fun a z => dotProduct_smul a w z
      cont := continuous_dot w }
    have hmin : IsLocalMinOn (fun z => price z - μ * f z) {z | Nonnegative z} x := by
      filter_upwards [self_mem_nhdsWithin,
        hd.continuousWithinAt.eventually (lt_mem_nhds (hq.trans_le hx.2.1))] with z hz hp
      have ht := htan (t := f z) ⟨hp, z, hz, le_rfl⟩
      rw [outlay_eq hx] at ht
      have hh : outlay f w (f z) ≤ dot w z := expenditure_le hw hz le_rfl
      change dot w x - μ * f x ≤ dot w z - μ * f z
      linarith
    have hder := price.hasFDerivAt.hasFDerivWithinAt.sub (hd.const_mul μ)
    have h := hmin.hasFDerivWithinAt_nonneg hder
      (sub_mem_posTangentConeAt_of_segment_subset (hf.1.segment_subset hx.1 hy))
    exact sub_nonneg.mp h

end Textbook.Cost
