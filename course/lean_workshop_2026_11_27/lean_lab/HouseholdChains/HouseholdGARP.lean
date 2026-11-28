import HouseholdProofLab

/-!
# GARP with a common Lindahl price split

The household has two members, an assignable private numeraire and one public
good. Each observation has one positive split of the public price. Both
members face their own personalized prices from this same split.

Afriat certificates give regular individual utilities and rationalize their
personal budgets. Their weighted sum establishes household efficiency. The
converse under the supported model follows from individual optimality.
The final example shows why the choice of split matters.
-/

set_option autoImplicit false
namespace HouseholdGARP
open MathEconLib.RevealedPreference LindahlDemo HouseholdProofLab
noncomputable section
variable {T : Type*}

/-- Necessity does not require finiteness, continuity, concavity, or efficiency
once the definition's personal rationalizations have been extracted. -/
theorem member_garp_of_efficient (H : Observations T)
    (h : EfficientRationalization H) : GARP H.memberA ∧ GARP H.memberB := by
  obtain ⟨uA, uB, hA, hB, _⟩ := h
  exact ⟨garp_of_strictlyIncreasing_utilityRationalization _ _ hA.2.2.1 hA.2.2.2,
    garp_of_strictlyIncreasing_utilityRationalization _ _ hB.2.2.1 hB.2.2.2⟩

variable [Fintype T] [Nonempty T]

theorem efficient_of_member_garp (H : Observations T)
    (hA : GARP H.memberA) (hB : GARP H.memberB) : EfficientRationalization H := by
  obtain ⟨UA, a, ha, hcertA, hregA⟩ :=
    (garp_iff_exists_afriatCertificate_and_regularUtility H.memberA).1 hA
  obtain ⟨UB, b, hb, hcertB, hregB⟩ :=
    (garp_iff_exists_afriatCertificate_and_regularUtility H.memberB).1 hB
  refine ⟨globalAfriatUtility UA a H.memberA.price H.memberA.choice,
    globalAfriatUtility UB b H.memberB.price H.memberB.choice, hregA, hregB, ?_⟩
  intro t
  apply efficient_of_weighted_max (a := a t) (b := b t) (H.nonneg t) (ha t) (hb t)
  intro y hy
  exact weighted_max t (H.market t) y hcertA hcertB (ha t) (hb t) (H.split t) hy

/-- Fixed-split finite GARP characterization of the lab's exact definition. -/
theorem member_garp_iff_efficient (H : Observations T) :
    (GARP H.memberA ∧ GARP H.memberB) ↔ EfficientRationalization H := by
  exact ⟨fun h => efficient_of_member_garp H h.1 h.2, member_garp_of_efficient H⟩

/-- Observed allocations and market prices, without any supplied personal prices. -/
structure RawObservations (T : Type*) where
  data : T → Allocation
  market : T → ℝ
  nonneg : ∀ t, 0 ≤ (data t).a ∧ 0 ≤ (data t).b ∧ 0 ≤ (data t).q
  market_positive : ∀ t, 0 < market t

/-- One candidate split shared by the two tests; it can change across dates. -/
structure PositiveSplit (R : RawObservations T) where
  pA : T → ℝ
  pB : T → ℝ
  positiveA : ∀ t, 0 < pA t
  positiveB : ∀ t, 0 < pB t
  sum_market : ∀ t, pA t + pB t = R.market t

def RawObservations.withSplit (R : RawObservations T) (s : PositiveSplit R) :
    Observations T where
  data := R.data
  market := R.market
  pA := s.pA
  pB := s.pB
  nonneg := R.nonneg
  positiveA := s.positiveA
  positiveB := s.positiveB
  split := s.sum_market

/-- A data-only condition: there exists one positive market-price split that
makes both personal datasets satisfy GARP. -/
def SplitGARP (R : RawObservations T) : Prop :=
  ∃ s : PositiveSplit R,
    GARP (R.withSplit s).memberA ∧ GARP (R.withSplit s).memberB

/-- Exact data-only characterization; the same split supports the personal
rationalizations and the resulting efficient household allocations. -/
theorem raw_garp_iff_efficient (R : RawObservations T) :
    SplitGARP R ↔ ∃ s : PositiveSplit R, EfficientRationalization (R.withSplit s) := by
  constructor
  · rintro ⟨s, hs⟩
    exact ⟨s, (member_garp_iff_efficient _).1 hs⟩
  · rintro ⟨s, hs⟩
    exact ⟨s, (member_garp_iff_efficient _).2 hs⟩

/-- This weaker conclusion imposes only regular utilities and Pareto
efficiency, with no personal budgets, optimality, or latent price split. -/
def ParetoRationalization (R : RawObservations T) : Prop :=
  ∃ uA uB : Utility 2,
    (Continuous uA ∧ ConcaveOn ℝ Set.univ uA ∧ StrictlyIncreasing uA) ∧
    (Continuous uB ∧ ConcaveOn ℝ Set.univ uB ∧ StrictlyIncreasing uB) ∧
    ∀ t, efficient (R.market t) (R.data t)
      (fun y => uA (bundle y.a y.q)) (fun y => uB (bundle y.b y.q))

/-- Verified Pareto-only sufficiency. No converse is imported or assumed. -/
theorem pareto_of_raw_garp (R : RawObservations T) (h : SplitGARP R) :
    ParetoRationalization R := by
  obtain ⟨s, uA, uB, hA, hB, heff⟩ := (raw_garp_iff_efficient R).1 h
  exact ⟨uA, uB, ⟨hA.1, hA.2.1, hA.2.2.1⟩,
    ⟨hB.1, hB.2.1, hB.2.2.1⟩, heff⟩

namespace WrongSplit

/-- Two allocations, both efficient under u_i(c,q)=c+q at market price 2.
The proof below obtains regular utilities through the verified GARP theorem. -/
def raw : RawObservations (Fin 2) where
  data := ![⟨1, 1, 0⟩, ⟨0, 0, 1⟩]
  market := fun _ => 2
  nonneg := by intro t; fin_cases t <;> norm_num
  market_positive := by intro t; norm_num

def good : PositiveSplit raw where
  pA := fun _ => 1
  pB := fun _ => 1
  positiveA := by intro t; norm_num
  positiveB := by intro t; norm_num
  sum_market := by intro t; norm_num [raw]

def bad : PositiveSplit raw where
  pA := ![1/2, 3/2]
  pB := ![3/2, 1/2]
  positiveA := by intro t; fin_cases t <;> norm_num
  positiveB := by intro t; fin_cases t <;> norm_num
  sum_market := by intro t; fin_cases t <;> norm_num [raw]

theorem good_passes : SplitGARP raw := by
  refine ⟨good, ?_, ?_⟩
  all_goals
    apply (garp_iff_exists_afriatInequalities _).2
    refine ⟨(fun _ => 1), (fun _ => 1), ?_, ?_⟩
    · intro t; norm_num
    · intro s t
      fin_cases s <;> fin_cases t <;>
        norm_num [AfriatInequalities, globalAfriatSupport, Observations.memberA, Observations.memberB,
          personalData, RawObservations.withSplit, raw, good, price, bundle]

theorem pareto_rationalizable : ParetoRationalization raw :=
  pareto_of_raw_garp raw good_passes

theorem bad_A_fails : ¬ GARP (raw.withSplit bad).memberA := by
  intro h
  apply h 0 1 (directlyRevealedPreferred_revealedPreferred _ _ ?_) ?_
  · norm_num [DirectlyRevealedPreferred, Observations.memberA,
      personalData, RawObservations.withSplit, raw, bad, price, bundle]
  · norm_num [StrictlyCheaperAt, Observations.memberA,
      personalData, RawObservations.withSplit, raw, bad, price, bundle]

/-- Bare Pareto rationalizability cannot imply GARP for an arbitrary supplied
split. This does NOT refute the existential-split converse. -/
theorem pareto_does_not_validate_every_split :
    ParetoRationalization raw ∧ ¬ GARP (raw.withSplit bad).memberA :=
  ⟨pareto_rationalizable, bad_A_fails⟩

end WrongSplit


end
end HouseholdGARP
