import HouseholdChains.ObservableHousehold

/-! How the set of feasible Lindahl price schedules behaves under changes of split. -/
set_option autoImplicit false
noncomputable section
namespace ShareLattice
open HouseholdGARP HouseholdProofLab ObservableHousehold
variable {T : Type*} [Fintype T] [Nonempty T]

lemma upward_min (c q x y : T → ℝ) (hx : Upward c q x) (hy : Upward c q y) :
    Upward c q (fun t => min (x t) (y t)) := by
  intro t s hq
  obtain ⟨xs,xw⟩ := hx t s hq
  obtain ⟨ys,yw⟩ := hy t s hq
  simp only [lt_min_iff, le_min_iff]
  tauto

lemma upward_max (c q x y : T → ℝ) (hx : Upward c q x) (hy : Upward c q y) :
    Upward c q (fun t => max (x t) (y t)) := by
  intro t s hq
  obtain ⟨xs,xw⟩ := hx t s hq
  obtain ⟨ys,yw⟩ := hy t s hq
  simp only [lt_max_iff, le_max_iff]
  tauto

/-- Lower and upper envelopes of any two admissible schedules are both admissible. -/
theorem feasible_min_and_max (R : RawObservations T) (x y : T → ℝ)
    (hx : ThresholdPrices R x) (hy : ThresholdPrices R y) :
    ThresholdPrices R (fun t => min (x t) (y t)) ∧
    ThresholdPrices R (fun t => max (x t) (y t)) := by
  obtain ⟨ix,ax,bx⟩ := hx
  obtain ⟨iy,ay,byy⟩ := hy
  have bmin := upward_min _ _ _ _ bx byy
  have bmax := upward_max _ _ _ _ bx byy
  have swapMin (p a b : ℝ) : p - min a b = max (p-a) (p-b) := by
    rcases le_total a b with h|h
    · rw [min_eq_left h, max_eq_left (by linarith)]
    · rw [min_eq_right h, max_eq_right (by linarith)]
  have swapMax (p a b : ℝ) : p - max a b = min (p-a) (p-b) := by
    rcases le_total a b with h|h
    · rw [max_eq_right h, min_eq_right (by linarith)]
    · rw [max_eq_left h, min_eq_left (by linarith)]
  constructor
  · refine ⟨?_,upward_min _ _ _ _ ax ay,?_⟩
    · intro t
      exact ⟨lt_min (ix t).1 (iy t).1, lt_of_le_of_lt (min_le_left _ _) (ix t).2⟩
    · simpa only [swapMin] using bmax
  · refine ⟨?_,upward_max _ _ _ _ ax ay,?_⟩
    · intro t
      exact ⟨lt_of_lt_of_le (ix t).1 (le_max_left _ _), max_lt (ix t).2 (iy t).2⟩
    · simpa only [swapMax] using bmin

/-- Fix A's actual schedule in the economic model. -/
def SupportedAt (R : RawObservations T) (x : T → ℝ) : Prop :=
  ∃ σ : PositiveSplit R, σ.pA = x ∧ EfficientRationalization (R.withSplit σ)

theorem exact_schedule (R : RawObservations T) (x : T → ℝ) :
    ThresholdPrices R x ↔ SupportedAt R x := by
  constructor
  · rintro ⟨hi,hA,hB⟩
    let σ : PositiveSplit R := ⟨x, fun t => R.market t - x t, fun t => (hi t).1,
      fun t => sub_pos.mpr (hi t).2, fun t => by ring⟩
    let H := R.withSplit σ
    refine ⟨σ,rfl,efficient_of_member_garp H ?_ ?_⟩
    · exact PlanarHousehold.twoGoodWGARP_implies_GARP _ _ H.memberA.price_pos
        ((personal_pairwise _ _ _ _ _ _).2 ((pairwise_iff_upward _ _ _).2 hA))
    · exact PlanarHousehold.twoGoodWGARP_implies_GARP _ _ H.memberB.price_pos
        ((personal_pairwise _ _ _ _ _ _).2 ((pairwise_iff_upward _ _ _).2 hB))
  · rintro ⟨σ,rfl,h⟩
    let H := R.withSplit σ
    obtain ⟨a,b⟩ := member_garp_of_efficient H h
    have hA := (PlanarHousehold.twoGoodWGARP_iff_GARP _ _ H.memberA.price_pos).mpr a
    have hB := (PlanarHousehold.twoGoodWGARP_iff_GARP _ _ H.memberB.price_pos).mpr b
    have residual : (fun t => R.market t - σ.pA t) = σ.pB := by
      funext t
      have := σ.sum_market t
      linarith
    refine ⟨?_, (pairwise_iff_upward _ _ _).1 ((personal_pairwise _ _ _ _ _ _).1 hA), ?_⟩
    · intro t
      have := σ.sum_market t
      have := σ.positiveB t
      exact ⟨σ.positiveA t, by linarith⟩
    · rw [residual]
      exact (pairwise_iff_upward _ _ _).1 ((personal_pairwise _ _ _ _ _ _).1 hB)

theorem supported_min_and_max (R : RawObservations T) (x y : T → ℝ)
    (hx : SupportedAt R x) (hy : SupportedAt R y) :
    SupportedAt R (fun t => min (x t) (y t)) ∧
    SupportedAt R (fun t => max (x t) (y t)) := by
  obtain ⟨hm,hM⟩ := feasible_min_and_max R x y
    ((exact_schedule R x).2 hx) ((exact_schedule R y).2 hy)
  exact ⟨(exact_schedule R _).1 hm,(exact_schedule R _).1 hM⟩

end ShareLattice
end
