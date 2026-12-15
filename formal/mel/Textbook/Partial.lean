import Textbook.Decentralization
import Mathlib.Topology.Order.IntermediateValue

/-!
# Chapter 10. Existence and uniqueness in the finite partial equilibrium model

A single inverse marginal schedule covers both sides of the market. For
households its arguments are negative marginal benefit and negative price.
The inverse meets zero continuously at the cutoff. The least initial
marginal cost firm then gives strictness even when other firms are inactive.
-/

noncomputable section

namespace Textbook.Quasilinear

open Set Filter Topology

variable {M : ℝ → ℝ} {p r x y : ℝ}

/-- Quantities off the range of the problem are immaterial. -/
def quantity (M : ℝ → ℝ) (p : ℝ) : ℝ := by
  classical
  exact if h : ∃ x, Response M p x then h.choose else 0

/-- A price at or below the cutoff selects zero. Otherwise the intermediate
value theorem gives a positive quantity. -/
theorem quantity_spec (hc : ContinuousOn M (Ici 0))
    (h : ∃ t, 0 ≤ t ∧ p ≤ M t) : Response M p (quantity M p) := by
  have hex : ∃ x, Response M p x := by
    rcases le_total p (M 0) with hp | hp
    · exact ⟨0, le_rfl, hp, fun h => (lt_irrefl _ h).elim⟩
    obtain ⟨t, ht, hm⟩ := h
    obtain ⟨x, hx, he⟩ := intermediate_value_Icc ht (hc.mono Icc_subset_Ici_self)
      (show p ∈ Icc (M 0) (M t) from ⟨hp, hm⟩)
    exact ⟨x, hx.1, he.ge, fun _ => he.symm⟩
  rw [quantity, dite_eq_left hex]
  exact hex.choose_spec

theorem Response.mono (hx : Response M p x) (hy : Response M r y)
    (hm : StrictMonoOn M (Ici 0)) (hp : p ≤ r) : x ≤ y := by
  by_contra! h
  exact (hm hy.1 hx.1 h).not_ge ((hx.2.2 (hy.1.trans_lt h)).ge.trans (hp.trans hy.2.1))

theorem Response.zero (hx : Response M p x) (hm : StrictMonoOn M (Ici 0))
    (hp : p ≤ M 0) : x = 0 :=
  le_antisymm (hx.mono (p := p) (r := p)
    ⟨le_rfl, hp, fun h => (lt_irrefl _ h).elim⟩ hm le_rfl) hx.1

theorem Response.positive (hx : Response M p x) (hp : M 0 < p) : 0 < x := by
  exact hx.1.lt_of_ne fun e => hp.not_ge (e.symm ▸ hx.2.1)

theorem Response.strict (hx : Response M p x) (hy : Response M r y)
    (hm : StrictMonoOn M (Ici 0)) (hp : M 0 ≤ p) (hr : p < r) : x < y := by
  refine (hx.mono hy hm hr.le).lt_of_ne fun e => ?_
  subst x
  have h := hy.positive (hp.trans_lt hr)
  exact hr.ne ((hx.2.2 h).trans (hy.2.2 h).symm)

/-- A direct order argument includes continuity where the inverse reaches zero. -/
theorem continuous_response {S : Set ℝ} {P X : ℝ → ℝ}
    (hm : StrictMonoOn M (Ici 0)) (hc : ContinuousOn P S)
    (h : ∀ p ∈ S, Response M (P p) (X p)) : ContinuousOn X S := by
  intro p hp
  have hx := h p hp
  refine tendsto_order.mpr ⟨?_, ?_⟩
  · intro a ha
    rcases lt_or_ge a 0 with hn | hn
    · filter_upwards [self_mem_nhdsWithin] with r hr
      exact hn.trans_le (h r hr).1
    have hl := (hm hn hx.1 ha).trans_eq (hx.2.2 (hn.trans_lt ha)).symm
    filter_upwards [self_mem_nhdsWithin, (hc p hp).eventually (lt_mem_nhds hl)] with r hr hpr
    exact lt_of_not_ge fun e => hpr.not_ge
      ((h r hr).2.1.trans (hm.monotoneOn (h r hr).1 hn e))
  · intro a ha
    have hn := hx.1.trans_lt ha
    have hl := hx.2.1.trans_lt (hm hx.1 hn.le ha)
    filter_upwards [self_mem_nhdsWithin, (hc p hp).eventually (gt_mem_nhds hl)] with r hr hpr
    exact lt_of_not_ge fun e => hpr.not_ge
      ((hm.monotoneOn hn.le (h r hr).1 e).trans_eq ((h r hr).2.2 (hn.trans_le e)).symm)

/-- Bounded benefit rules out a marginal benefit above a positive price at
every quantity. The supporting tangent at a large quantity proves this. -/
theorem demand_reaches_price {B b : ℝ → ℝ} (hc : ConcaveOn ℝ (Ici 0) B)
    (hd : ∀ t ∈ Ici (0 : ℝ), HasDerivWithinAt B (b t) (Ici 0) t)
    (hb : BddAbove (B '' Ici 0)) (hp : 0 < p) : ∃ t, 0 ≤ t ∧ -p ≤ (-b) t := by
  obtain ⟨A, hA⟩ := hb
  obtain ⟨t, ht⟩ := exists_gt (max 0 ((A - B 0) / p))
  obtain ⟨ht0, htp⟩ := max_lt_iff.mp ht
  have h1 := (div_lt_iff₀ hp).mp htp
  have h2 := benefit_tangent hc (hd t ht0.le) ht0.le (show (0 : ℝ) ∈ Ici 0 by simp)
  have h3 : B t ≤ A := hA ⟨t, ht0.le, rfl⟩
  refine ⟨t, ht0.le, neg_le_neg ?_⟩
  by_contra! h
  linarith [mul_lt_mul_of_pos_right h ht0]

variable {I J : Type*} [Fintype I] [Fintype J]
  {B b : I → ℝ → ℝ} {C c : J → ℝ → ℝ} {lo hi : ℝ}

def purchases (b : I → ℝ → ℝ) (p : ℝ) (i : I) := quantity (-(b i)) (-p)
def sales (c : J → ℝ → ℝ) (p : ℝ) (j : J) := quantity (c j) p

def excessDemand (b : I → ℝ → ℝ) (c : J → ℝ → ℝ) (p : ℝ) :=
  (∑ i, purchases b p i) - ∑ j, sales c p j

/-- Uniqueness of the individual choices also covers the zero cutoffs. -/
theorem competitive_choices {x : I → ℝ} {q : J → ℝ}
    (hb : ∀ i, StrictConcaveOn ℝ (Ici 0) (B i)) (hc : ∀ j, StrictConvexOn ℝ (Ici 0) (C j))
    (db : ∀ i t, t ∈ Ici (0 : ℝ) → HasDerivWithinAt (B i) (b i t) (Ici 0) t)
    (dc : ∀ j t, t ∈ Ici (0 : ℝ) → HasDerivWithinAt (C j) (c j t) (Ici 0) t)
    (hx : ∀ i, Response (-(b i)) (-p) (purchases b p i))
    (hq : ∀ j, Response (c j) p (sales c p j))
    (he : Competitive B C p x q) : x = purchases b p ∧ q = sales c p := by
  have hlin : ConvexOn ℝ (Ici 0) (fun t => p * t) ∧
      ConcaveOn ℝ (Ici 0) (fun t => p * t) := by
    constructor <;> refine ⟨convex_Ici _, ?_⟩ <;>
      intro a _ b _ s t _ _ _ <;> simp only [smul_eq_mul] <;> exact le_of_eq (by ring)
  constructor
  · funext i
    apply ((hb i).sub_convexOn hlin.1).eq_of_isMaxOn _ _ (he.demand i) (hx i).1
    · exact fun t ht => he.consumer i t ht
    · exact fun t ht => demand_optimal (hb i).concaveOn (db i _ (hx i).1) (hx i) t ht
  · funext j
    apply (hlin.2.sub_strictConvexOn (hc j)).eq_of_isMaxOn _ _ (he.supply j) (hq j).1
    · exact fun t ht => he.firm j t ht
    · exact fun t ht => response_optimal (hc j).convexOn (dc j _ (hq j).1) (hq j) t ht

/-- The first active firm makes the supply increase strict. Below the
lowest cutoff, even one active household rules out clearing. -/
theorem clearing_price
    (hmb : ∀ i, StrictMonoOn (-(b i)) (Ici 0))
    (hmc : ∀ j, StrictMonoOn (c j) (Ici 0))
    (hx : ∀ p, 0 < p → ∀ i, Response (-(b i)) (-p) (purchases b p i))
    (hq : ∀ p, 0 < p → ∀ j, Response (c j) p (sales c p j))
    (hlo : IsLeast (range (fun j => c j 0)) lo)
    (hhi : IsGreatest (range (fun i => b i 0)) hi)
    (hpos : 0 < lo) (hgap : lo < hi) :
    ContinuousOn (excessDemand b c) (Ioi 0) ∧ StrictAntiOn (excessDemand b c) (Ici lo) ∧
    0 < excessDemand b c lo ∧ excessDemand b c hi < 0 ∧
    ∃ p ∈ Ioo lo hi, excessDemand b c p = 0 ∧ ∀ r, 0 < r → excessDemand b c r = 0 → r = p := by
  obtain ⟨i, hi'⟩ := hhi.1
  obtain ⟨j, hj'⟩ := hlo.1
  have hcont : ContinuousOn (excessDemand b c) (Ioi 0) := by
    unfold excessDemand
    exact (continuousOn_finsetSum (f := fun i p => purchases b p i) Finset.univ
      fun i _ => continuous_response (hmb i) continuousOn_id.neg (fun p hp => hx p hp i)).sub
      (continuousOn_finsetSum (f := fun j p => sales c p j) Finset.univ
        fun j _ => continuous_response (hmc j) continuousOn_id (fun p hp => hq p hp j))
  have hs : StrictAntiOn (excessDemand b c) (Ici lo) := by
    intro p hp r hr hpr
    have hp' := hpos.trans_le hp
    have hr' := hpos.trans_le hr
    have hd := Finset.sum_le_sum (s := Finset.univ) fun i _ =>
      (hx r hr' i).mono (hx p hp' i) (hmb i) (neg_le_neg hpr.le)
    have hq' := Finset.sum_lt_sum (s := Finset.univ)
      (fun k _ => (hq p hp' k).mono (hq r hr' k) (hmc k) hpr.le)
      ⟨j, Finset.mem_univ _, (hq p hp' j).strict (hq r hr' j) (hmc j) (hj'.le.trans hp) hpr⟩
    unfold excessDemand
    linarith only [hd, hq']
  have low (r : ℝ) (hr : 0 < r) (hle : r ≤ lo) : 0 < excessDemand b c r := by
    have zero (k : J) := (hq r hr k).zero (hmc k) (hle.trans (hlo.2 ⟨k, rfl⟩))
    have pos := (hx r hr i).positive (neg_lt_neg ((hle.trans_lt hgap).trans_eq hi'.symm))
    simp only [excessDemand, zero, Finset.sum_const_zero, sub_zero]
    exact pos.trans_le (Finset.single_le_sum (f := purchases b r)
      (fun k _ => (hx r hr k).1) (Finset.mem_univ i))
  have high : excessDemand b c hi < 0 := by
    have hh := hpos.trans hgap
    have zero (k : I) := (hx hi hh k).zero (hmb k) (neg_le_neg (hhi.2 ⟨k, rfl⟩))
    have pos := (hq hi hh j).positive (hj'.trans_lt hgap)
    simp only [excessDemand, zero, Finset.sum_const_zero, zero_sub, neg_lt_zero]
    exact pos.trans_le (Finset.single_le_sum (f := sales c hi)
      (fun k _ => (hq hi hh k).1) (Finset.mem_univ j))
  have start := low lo hpos le_rfl
  have hc := hcont.mono (show Icc lo hi ⊆ Ioi 0 from fun _ h => hpos.trans_le h.1)
  obtain ⟨p, hp, he⟩ := intermediate_value_Icc' hgap.le hc
    (show (0 : ℝ) ∈ Icc (excessDemand b c hi) (excessDemand b c lo) from ⟨high.le, start.le⟩)
  have hpl : lo < p := hp.1.lt_of_ne fun h => start.ne' (h.symm ▸ he)
  have hph : p < hi := hp.2.lt_of_ne fun h => high.ne (h ▸ he)
  refine ⟨hcont, hs, start, high, p, ⟨hpl, hph⟩, he, fun r hr hz => ?_⟩
  rcases le_total r lo with h | h
  · exact ((low r hr h).ne' hz).elim
  · exact hs.injOn h hp.1 (hz.trans he.symm)

/-- The economic primitives imply continuous individual schedules and a
unique competitive equilibrium. Continuous marginal functions suffice
in place of twice continuous differentiability. -/
theorem partial_equilibrium
    (hb : ∀ i, StrictConcaveOn ℝ (Ici 0) (B i)) (hc : ∀ j, StrictConvexOn ℝ (Ici 0) (C j))
    (db : ∀ i t, t ∈ Ici (0 : ℝ) → HasDerivWithinAt (B i) (b i t) (Ici 0) t)
    (dc : ∀ j t, t ∈ Ici (0 : ℝ) → HasDerivWithinAt (C j) (c j t) (Ici 0) t)
    (cb : ∀ i, ContinuousOn (b i) (Ici 0)) (cc : ∀ j, ContinuousOn (c j) (Ici 0))
    (bound : ∀ i, BddAbove (B i '' Ici 0)) (growth : ∀ j, Tendsto (c j) atTop atTop)
    (hlo : IsLeast (range (fun j => c j 0)) lo)
    (hhi : IsGreatest (range (fun i => b i 0)) hi)
    (hpos : 0 < lo) (hgap : lo < hi) :
    ContinuousOn (excessDemand b c) (Ioi 0) ∧ StrictAntiOn (excessDemand b c) (Ici lo) ∧
    0 < excessDemand b c lo ∧ excessDemand b c hi < 0 ∧
    ∃ p ∈ Ioo lo hi, Competitive B C p (purchases b p) (sales c p) ∧
      (∀ r, 0 < r → excessDemand b c r = 0 → r = p) ∧
      ∀ r x q, Competitive B C r x q → r = p ∧ x = purchases b p ∧ q = sales c p := by
  have hmb (i : I) : StrictMonoOn (-(b i)) (Ici 0) := by
    intro s hs t ht hst
    exact neg_lt_neg (((hb i).lt_slope_of_hasDerivWithinAt hs ht hst (db i t ht)).trans
      ((hb i).slope_lt_of_hasDerivWithinAt hs ht hst (db i s hs)))
  have hmc (j : J) : StrictMonoOn (c j) (Ici 0) := by
    intro s hs t ht hst
    exact ((hc j).lt_slope_of_hasDerivWithinAt hs ht hst (dc j s hs)).trans
      ((hc j).slope_lt_of_hasDerivWithinAt hs ht hst (dc j t ht))
  have hx (p : ℝ) (hp : 0 < p) (i : I) : Response (-(b i)) (-p) (purchases b p i) :=
    quantity_spec (cb i).neg (demand_reaches_price (hb i).concaveOn (db i) (bound i) hp)
  have hq (p : ℝ) (_hp : 0 < p) (j : J) : Response (c j) p (sales c p j) :=
    quantity_spec (cc j) ((eventually_ge_atTop 0).and
      ((growth j).eventually (eventually_ge_atTop p))).exists
  obtain ⟨hcont, hs, hlow, hhigh, p, hp, hz, hu⟩ :=
    clearing_price hmb hmc hx hq hlo hhi hpos hgap
  have hp' := hpos.trans hp.1
  refine ⟨hcont, hs, hlow, hhigh, p, hp, ?_, hu, ?_⟩
  · exact ⟨hp', fun i => (hx p hp' i).1, fun j => (hq p hp' j).1,
      fun i => demand_optimal (hb i).concaveOn (db i _ (hx p hp' i).1) (hx p hp' i),
      fun j => response_optimal (hc j).convexOn (dc j _ (hq p hp' j).1) (hq p hp' j),
      sub_eq_zero.mp hz⟩
  · intro r x q he
    obtain ⟨rfl, rfl⟩ := competitive_choices hb hc db dc (hx r he.positive) (hq r he.positive) he
    have e := hu r he.positive (sub_eq_zero.mpr he.clears)
    exact ⟨e, congrArg (purchases b) e, congrArg (sales c) e⟩

end Textbook.Quasilinear
