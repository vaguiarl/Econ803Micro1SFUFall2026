import HouseholdChains.PlanarHousehold
import HouseholdChains.ThresholdCore
import HouseholdChains.ThresholdRealization

/-! Observable threshold characterization for the actual classroom household.
The price-elimination layer below uses only cutoffs computed from raw data.
No statement here identifies arbitrary Pareto efficiency with decentralization.
-/
set_option autoImplicit false
namespace ObservableHousehold
open MathEconLib.RevealedPreference HouseholdGARP HouseholdProofLab LindahlDemo
noncomputable section
variable {T : Type*} [Fintype T] [Nonempty T]

def cutoff (c q : T → ℝ) (t s : T) : ℝ := (c t - c s) / (q s - q t)

def Pairwise (c q x : T → ℝ) : Prop :=
  ∀ t s, c s + x t * q s ≤ c t + x t * q t →
    ¬ c t + x s * q t < c s + x s * q s

def Upward (c q x : T → ℝ) : Prop :=
  ∀ t s, q t < q s →
    (cutoff c q t s < x s → cutoff c q t s < x t) ∧
    (cutoff c q t s ≤ x s → cutoff c q t s ≤ x t)

theorem arithmetic_pair (ct cs qt qs xt xs : ℝ) (h : qt < qs) :
    ((cs + xt * qs ≤ ct + xt * qt → ¬ ct + xs * qt < cs + xs * qs) ∧
     (ct + xs * qt ≤ cs + xs * qs → ¬ cs + xt * qs < ct + xt * qt)) ↔
    (((ct-cs)/(qs-qt) < xs → (ct-cs)/(qs-qt) < xt) ∧
     ((ct-cs)/(qs-qt) ≤ xs → (ct-cs)/(qs-qt) ≤ xt)) := by
  let k := (ct-cs)/(qs-qt)
  have hd : 0 < qs-qt := sub_pos.mpr h
  have hk : k * (qs-qt) = ct-cs := div_mul_cancel₀ _ (ne_of_gt hd)
  have h1 : cs + xt*qs ≤ ct + xt*qt ↔ (xt-k)*(qs-qt) ≤ 0 := by
    constructor <;> intro hh <;> nlinarith
  have h2 : ct + xs*qt < cs + xs*qs ↔ (k-xs)*(qs-qt) < 0 := by
    constructor <;> intro hh <;> nlinarith
  have h3 : ct + xs*qt ≤ cs + xs*qs ↔ (k-xs)*(qs-qt) ≤ 0 := by
    constructor <;> intro hh <;> nlinarith
  have h4 : cs + xt*qs < ct + xt*qt ↔ (xt-k)*(qs-qt) < 0 := by
    constructor <;> intro hh <;> nlinarith
  rw [h1, h2, h3, h4]
  rw [← ThresholdCore.member_pair_iff_upward xt xs k (qs-qt) hd]
  tauto

theorem pairwise_iff_upward (c q x : T → ℝ) : Pairwise c q x ↔ Upward c q x := by
  constructor
  · intro hp t s hq
    exact (arithmetic_pair _ _ _ _ _ _ hq).1 ⟨hp t s, hp s t⟩
  · intro hu t s hweak hstrict
    rcases lt_trichotomy (q t) (q s) with hq | hq | hq
    · exact ((arithmetic_pair _ _ _ _ _ _ hq).2 (hu t s hq)).1 hweak hstrict
    · have hs := hq
      simp only [hq] at hweak hstrict
      linarith
    · exact ((arithmetic_pair _ _ _ _ _ _ hq).2 (hu s t hq)).2 hweak hstrict

theorem personal_pairwise (c q x : T → ℝ)
    (hc : ∀ t, 0 ≤ c t) (hq : ∀ t, 0 ≤ q t) (hx : ∀ t, 0 < x t) :
    PlanarHousehold.WGARP (personalData c q x hc hq hx).price
      (personalData c q x hc hq hx).choice ↔ Pairwise c q x := by
  simp only [PlanarHousehold.WGARP, PlanarHousehold.DirectWeakRP,
    PlanarHousehold.DirectStrictRP, DirectlyRevealedPreferred, StrictlyCheaperAt,
    personalData, Function.comp_apply, personal_cost, Pairwise]

def ThresholdPrices (R : RawObservations T) (x : T → ℝ) : Prop :=
  (∀ t, 0 < x t ∧ x t < R.market t) ∧
  Upward (fun t => (R.data t).a) (fun t => (R.data t).q) x ∧
  Upward (fun t => (R.data t).b) (fun t => (R.data t).q) (fun t => R.market t-x t)

theorem threshold_prices_iff_pairwise (R : RawObservations T) :
    (∃ x, ThresholdPrices R x) ↔
    ∃ σ : PositiveSplit R,
      PlanarHousehold.WGARP (R.withSplit σ).memberA.price (R.withSplit σ).memberA.choice ∧
      PlanarHousehold.WGARP (R.withSplit σ).memberB.price (R.withSplit σ).memberB.choice := by
  constructor
  · rintro ⟨x, hi, hA, hB⟩
    let σ : PositiveSplit R := ⟨x, (fun t => R.market t-x t),
      (fun t => (hi t).1), (fun t => sub_pos.mpr (hi t).2), (fun t => by ring)⟩
    refine ⟨σ, ?_, ?_⟩
    · exact (personal_pairwise _ _ _ _ _ _).2 ((pairwise_iff_upward _ _ _).2 hA)
    · exact (personal_pairwise _ _ _ _ _ _).2 ((pairwise_iff_upward _ _ _).2 hB)
  · rintro ⟨σ, hA, hB⟩
    refine ⟨σ.pA, ?_, ?_, ?_⟩
    · intro t
      have := σ.positiveB t
      have := σ.sum_market t
      exact ⟨σ.positiveA t, by linarith⟩
    · exact (pairwise_iff_upward _ _ _).1 ((personal_pairwise _ _ _ _ _ _).1 hA)
    · have hb := (pairwise_iff_upward _ _ _).1 ((personal_pairwise _ _ _ _ _ _).1 hB)
      have heq : (fun t => R.market t-σ.pA t) = σ.pB := by
        funext t
        have := σ.sum_market t
        linarith
      simpa only [heq, RawObservations.withSplit] using hb

theorem threshold_prices_iff_supported (R : RawObservations T) :
    (∃ x, ThresholdPrices R x) ↔
    ∃ σ : PositiveSplit R, EfficientRationalization (R.withSplit σ) :=
  (threshold_prices_iff_pairwise R).trans (PlanarHousehold.pairwise_iff_supported R)

def cutA (R : RawObservations T) := cutoff (fun t => (R.data t).a) (fun t => (R.data t).q)
def cutB (R : RawObservations T) := cutoff (fun t => (R.data t).b) (fun t => (R.data t).q)

/-- A finite list computed entirely from observations. Including unused cuts
at additional dates changes neither feasibility nor the theorem. -/
def allCuts (R : RawObservations T) (r : T) : Finset ℝ := by
  classical
  exact (Finset.univ.image (fun ts : T × T => cutA R ts.1 ts.2)) ∪
    (Finset.univ.image (fun ts : T × T => R.market r-cutB R ts.1 ts.2))

def interiorCuts (R : RawObservations T) (r : T) : Finset ℝ := by
  classical
  exact (allCuts R r).filter (fun k => 0 < k ∧ k < R.market r)

theorem cutA_mem (R : RawObservations T) (r t s : T) : cutA R t s ∈ allCuts R r := by
  classical
  apply Finset.mem_union_left
  exact Finset.mem_image.mpr ⟨(t,s), Finset.mem_univ _, rfl⟩

theorem cutB_mem (R : RawObservations T) (r t s : T) :
    R.market r-cutB R t s ∈ allCuts R r := by
  classical
  apply Finset.mem_union_right
  exact Finset.mem_image.mpr ⟨(t,s), Finset.mem_univ _, rfl⟩

/-- Boundary cutoffs are constants, because all candidate prices lie in (0,P). -/
def Eval (P : ℝ) (label : ℝ → Prop) (k : ℝ) : Prop :=
  k ≤ 0 ∨ (0 < k ∧ k < P ∧ label k)

theorem eval_weak {P x k : ℝ} (hi : 0 < x ∧ x < P) (label : ℝ → Prop)
    (heq : 0 < k → k < P → (label k ↔ k ≤ x)) : Eval P label k ↔ k ≤ x := by
  constructor
  · rintro (h | ⟨h0,hP,h⟩)
    · linarith
    · exact (heq h0 hP).1 h
  · intro h
    by_cases h0 : k ≤ 0
    · exact Or.inl h0
    · have hk : 0 < k := lt_of_not_ge h0
      have hP : k < P := lt_of_le_of_lt h hi.2
      exact Or.inr ⟨hk,hP,(heq hk hP).2 h⟩

theorem eval_strict {P x k : ℝ} (hi : 0 < x ∧ x < P) (label : ℝ → Prop)
    (heq : 0 < k → k < P → (label k ↔ k < x)) : Eval P label k ↔ k < x := by
  constructor
  · rintro (h | ⟨h0,hP,h⟩)
    · linarith
    · exact (heq h0 hP).1 h
  · intro h
    by_cases h0 : k ≤ 0
    · exact Or.inl h0
    · have hk : 0 < k := lt_of_not_ge h0
      have hP : k < P := lt_trans h hi.2
      exact Or.inr ⟨hk,hP,(heq hk hP).2 h⟩

/-- Finite Boolean feasibility: order closure and the two economic implications.
Labels outside the listed finite sets are irrelevant by construction. -/
def ClosedCuts (R : RawObservations T) (ge gt : T → ℝ → Prop) : Prop :=
  (∀ r k, k ∈ interiorCuts R r → gt r k → ge r k) ∧
  (∀ r k, k ∈ interiorCuts R r → ∀ l, l ∈ interiorCuts R r →
    k < l → ge r l → gt r k) ∧
  (∀ t s, (R.data t).q < (R.data s).q →
    (Eval (R.market s) (gt s) (cutA R t s) → Eval (R.market t) (gt t) (cutA R t s)) ∧
    (Eval (R.market s) (ge s) (cutA R t s) → Eval (R.market t) (ge t) (cutA R t s))) ∧
  (∀ t s, (R.data t).q < (R.data s).q →
    (Eval (R.market t) (gt t) (R.market t-cutB R t s) →
      Eval (R.market s) (gt s) (R.market s-cutB R t s)) ∧
    (Eval (R.market t) (ge t) (R.market t-cutB R t s) →
      Eval (R.market s) (ge s) (R.market s-cutB R t s)))

theorem closed_cuts_iff_threshold_prices (R : RawObservations T) :
    (∃ ge gt, ClosedCuts R ge gt) ↔ ∃ x, ThresholdPrices R x := by
  classical
  constructor
  · rintro ⟨ge,gt,hstrict,horder,hA,hB⟩
    obtain ⟨x,hx⟩ := ThresholdRealization.exists_prices
      (interiorCuts R) R.market R.market_positive
      (by intro r k hk; exact (Finset.mem_filter.mp hk).2)
      ge gt hstrict horder
    have hi : ∀ r, 0 < x r ∧ x r < R.market r := fun r => ⟨(hx r).1, (hx r).2.1⟩
    have hreal := fun r => (hx r).2.2
    have eg : ∀ r k, k ∈ allCuts R r → (Eval (R.market r) (ge r) k ↔ k ≤ x r) := by
      intro r k hk
      apply eval_weak (hi r)
      intro h0 hP
      exact ((hreal r k (Finset.mem_filter.mpr ⟨hk,h0,hP⟩)).1).symm
    have et : ∀ r k, k ∈ allCuts R r → (Eval (R.market r) (gt r) k ↔ k < x r) := by
      intro r k hk
      apply eval_strict (hi r)
      intro h0 hP
      exact ((hreal r k (Finset.mem_filter.mpr ⟨hk,h0,hP⟩)).2).symm
    refine ⟨x,hi,?_,?_⟩
    · intro t s hq
      have hh := hA t s hq
      simp only [et s _ (cutA_mem R s t s), et t _ (cutA_mem R t t s),
        eg s _ (cutA_mem R s t s), eg t _ (cutA_mem R t t s)] at hh
      simpa only [cutA] using hh
    · intro t s hq
      apply (ThresholdCore.residual_upward_iff (x t) (x s) (R.market t) (R.market s)
        (cutB R t s)).2
      simpa only [et t _ (cutB_mem R t t s), et s _ (cutB_mem R s t s),
        eg t _ (cutB_mem R t t s), eg s _ (cutB_mem R s t s)] using hB t s hq
  · rintro ⟨x,hi,hA,hB⟩
    have eg : ∀ r k, Eval (R.market r) (fun l => l ≤ x r) k ↔ k ≤ x r := by
      intro r k
      exact eval_weak (hi r) _ (fun _ _ => Iff.rfl)
    have et : ∀ r k, Eval (R.market r) (fun l => l < x r) k ↔ k < x r := by
      intro r k
      exact eval_strict (hi r) _ (fun _ _ => Iff.rfl)
    refine ⟨(fun r k => k ≤ x r),(fun r k => k < x r),?_,?_,?_,?_⟩
    · intro r k hk h; exact h.le
    · intro r k hk l hl hkl h; exact lt_of_lt_of_le hkl h
    · intro t s hq
      simpa only [eg,et,cutA] using hA t s hq
    · intro t s hq
      have hb := (ThresholdCore.residual_upward_iff (x t) (x s) (R.market t) (R.market s)
        (cutB R t s)).1 (hB t s hq)
      simpa only [eg,et] using hb

/-- Observable finite-cut characterization, with no unknown prices or utilities
on the left. The quantified labels form a finite Boolean feasibility problem. -/
theorem observable_iff_supported (R : RawObservations T) :
    (∃ ge gt, ClosedCuts R ge gt) ↔
    ∃ σ : PositiveSplit R, EfficientRationalization (R.withSplit σ) :=
  (closed_cuts_iff_threshold_prices R).trans (threshold_prices_iff_supported R)

theorem observable_iff_splitGARP (R : RawObservations T) :
    (∃ ge gt, ClosedCuts R ge gt) ↔ SplitGARP R :=
  (observable_iff_supported R).trans (raw_garp_iff_efficient R).symm

end
end ObservableHousehold
