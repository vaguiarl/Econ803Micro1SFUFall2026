import HouseholdChains.ObservableHousehold

/-!
# A universal inequality for finite sequences of household observations

Each chain starts at any date with bound zero. When heat falls from s to t,
the incoming bound must cover A's cutoff, and the same cutoff is carried to t.
When heat rises from t to s, the two bounds are B's cutoff subtracted from
the two observed market prices. The join test is weak in both cases.
Equal-heat pairs impose no restriction.
-/

set_option autoImplicit false
namespace UniversalChains
open HouseholdGARP HouseholdProofLab ObservableHousehold
noncomputable section
variable {T : Type*}

/-- The dates occur in traversal order along the chain, with no
restriction on repetitions. The last two indices are its terminal date and
the bound delivered there. Every constructor uses only observations. -/
inductive Chain (R : RawObservations T) : List T → T → ℝ → Prop where
  | start (t : T) : Chain R [t] t 0
  | falling {dates : List T} {s : T} {b : ℝ} (t : T)
      (previous : Chain R dates s b) (heat : (R.data t).q < (R.data s).q)
      (join : cutA R t s ≤ b) :
      Chain R (dates ++ [t]) t (cutA R t s)
  | rising {dates : List T} {t : T} {b : ℝ} (s : T)
      (previous : Chain R dates t b) (heat : (R.data t).q < (R.data s).q)
      (join : R.market t - cutB R t s ≤ b) :
      Chain R (dates ++ [s]) s (R.market s - cutB R t s)

/-- The bound delivered by every finite joined sequence is strictly below
the observed market price at its last date. -/
def ChainAxiom (R : RawObservations T) : Prop :=
  ∀ (dates : List T) (t : T) (b : ℝ), Chain R dates t b → b < R.market t

/-- Every chain delivers a strict lower bound for A's personal price in
every feasible schedule, including when consecutive cutoffs coincide. -/
theorem chain_bound {R : RawObservations T} {x : T → ℝ} (hx : ThresholdPrices R x)
    {dates : List T} {t : T} {b : ℝ} (h : Chain R dates t b) : b < x t := by
  induction h with
  | start t => exact (hx.1 t).1
  | @falling dates s b t previous heat join ih =>
    exact (hx.2.1 t s heat).1 (lt_of_le_of_lt join ih)
  | @rising dates t b s previous heat join ih =>
    have transfer := (ThresholdCore.residual_upward_iff (x t) (x s) (R.market t)
      (R.market s) (cutB R t s)).1 (hx.2.2 t s heat)
    exact transfer.1 (lt_of_le_of_lt join ih)

/-- A numerical bound is forced at t when some chain delivers at least that
bound there. The one-date chain forces every nonpositive bound. -/
def Forced (R : RawObservations T) (t : T) (k : ℝ) : Prop :=
  ∃ (dates : List T) (b : ℝ), Chain R dates t b ∧ k ≤ b

theorem eval_forced {R : RawObservations T} (safe : ChainAxiom R) (t : T) (k : ℝ) :
    Eval (R.market t) (Forced R t) k ↔ Forced R t k := by
  constructor
  · rintro (h | ⟨_, _, h⟩)
    · exact ⟨[t], 0, .start t, h⟩
    · exact h
  · intro h
    by_cases h0 : k ≤ 0
    · exact Or.inl h0
    · obtain ⟨dates, b, walk, join⟩ := h
      exact Or.inr ⟨lt_of_not_ge h0, lt_of_le_of_lt join (safe dates t b walk),
        dates, b, walk, join⟩

variable [Fintype T]

/-- The same forced set can label both weak and strict comparisons. A larger
arrival licenses each smaller departure, including an equal-cutoff join. -/
theorem closed_of_chainAxiom {R : RawObservations T} (safe : ChainAxiom R) :
    ClosedCuts R (Forced R) (Forced R) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro r k hk h
    exact h
  · intro r k hk l hl hkl h
    obtain ⟨dates, b, walk, join⟩ := h
    exact ⟨dates, b, walk, hkl.le.trans join⟩
  · intro t s heat
    simp only [eval_forced safe, and_self]
    rintro ⟨dates, b, walk, join⟩
    exact ⟨dates ++ [t], _, .falling t walk heat join, le_rfl⟩
  · intro t s heat
    simp only [eval_forced safe, and_self]
    rintro ⟨dates, b, walk, join⟩
    exact ⟨dates ++ [s], _, .rising s walk heat join, le_rfl⟩

variable [Nonempty T]

theorem chainAxiom_iff_thresholdPrices (R : RawObservations T) :
    ChainAxiom R ↔ ∃ x, ThresholdPrices R x := by
  constructor
  · intro h
    exact (closed_cuts_iff_threshold_prices R).1 ⟨_, _, closed_of_chainAxiom h⟩
  · rintro ⟨x, hx⟩ dates t b walk
    exact lt_trans (chain_bound hx walk) (hx.1 t).2

/-- The universal numerical test on sequences of observed dates is equivalent
to the existence of one actual positive Lindahl split satisfying both GARPs. -/
theorem chainAxiom_iff_splitGARP (R : RawObservations T) :
    ChainAxiom R ↔ SplitGARP R :=
  (chainAxiom_iff_thresholdPrices R).trans
    ((threshold_prices_iff_supported R).trans (raw_garp_iff_efficient R).symm)

/-- Explicit statement for the workshop's supported rationalizability model. -/
theorem chainAxiom_iff_supported (R : RawObservations T) :
    ChainAxiom R ↔ ∃ σ : PositiveSplit R, EfficientRationalization (R.withSplit σ) :=
  (chainAxiom_iff_thresholdPrices R).trans (threshold_prices_iff_supported R)

/-- Evaluate the universal implication for one date sequence. An ineligible
link makes its antecedent false. A completed sequence tests its final bound. -/
def testFrom (R : RawObservations T) (t : T) (b : ℝ) : List T → Prop
  | [] => b < R.market t
  | s :: more =>
    if (R.data t).q < (R.data s).q then
      R.market t - cutB R t s ≤ b →
        testFrom R s (R.market s - cutB R t s) more
    else if (R.data s).q < (R.data t).q then
      cutA R s t ≤ b → testFrom R s (cutA R s t) more
    else True

/-- The only quantified objects in this axiom are a date and a finite list
of subsequent dates. All cutoffs, joins and endpoints are computed from R. -/
def AllDateSequences (R : RawObservations T) : Prop :=
  ∀ (t : T) (more : List T), testFrom R t 0 more

omit [Fintype T] [Nonempty T] in
theorem allDateSequences_iff_chainAxiom (R : RawObservations T) :
    AllDateSequences R ↔ ChainAxiom R := by
  constructor
  · intro hall dates t b walk
    have continued : ∀ more, testFrom R t b more := by
      induction walk with
      | start t => exact hall t
      | @falling dates s b t previous heat join ih =>
        intro more
        simpa only [testFrom, ite_eq_right (not_lt.mpr heat.le), ite_eq_left heat,
          join, true_implies] using ih (t :: more)
      | @rising dates t b s previous heat join ih =>
        intro more
        simpa only [testFrom, ite_eq_left heat, join, true_implies] using ih (s :: more)
    exact continued []
  · intro safe t more
    have continued {dates : List T} {r : T} {b : ℝ} (walk : Chain R dates r b)
        (remaining : List T) : testFrom R r b remaining := by
      induction remaining generalizing dates r b with
      | nil => exact safe dates r b walk
      | cons s rest ih =>
        by_cases rise : (R.data r).q < (R.data s).q
        · rw [testFrom, ite_eq_left rise]
          intro join
          exact ih (.rising s walk rise join)
        · rw [testFrom, ite_eq_right rise]
          by_cases fall : (R.data s).q < (R.data r).q
          · rw [ite_eq_left fall]
            intro join
            exact ih (.falling s walk fall join)
          · simp only [ite_eq_right fall]
    exact continued (.start t) more

/-- A universal household axiom quantified exclusively over observed dates. -/
theorem allDateSequences_iff_splitGARP (R : RawObservations T) :
    AllDateSequences R ↔ SplitGARP R :=
  (allDateSequences_iff_chainAxiom R).trans (chainAxiom_iff_splitGARP R)

theorem allDateSequences_iff_supported (R : RawObservations T) :
    AllDateSequences R ↔ ∃ σ : PositiveSplit R, EfficientRationalization (R.withSplit σ) :=
  (allDateSequences_iff_chainAxiom R).trans (chainAxiom_iff_supported R)


end
end UniversalChains
