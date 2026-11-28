import HouseholdChains.ObservableHousehold

/-!
Data-only implication graph for the two-member household.
Real cut values name vertices, but only the finitely many observed cut values
in `interiorCuts` can be incident to an edge. All other vertices are isolated.
Boundary literals collapse to the designated true/false vertices.
The graph includes every implied cutoff-order edge, rather than only the
adjacent edges of the Python implementation; their transitive closures agree.
The final statement concerns Lindahl-supported rationalization.
-/

set_option autoImplicit false
namespace ObservableGraph
open HouseholdGARP HouseholdProofLab ObservableHousehold
noncomputable section
variable {T : Type*} [Fintype T] [Nonempty T]

inductive Node (T : Type*) where
  | truth : Node T
  | falsity : Node T
  | cut (date : T) (value : ℝ) (strict : Bool) : Node T

def literal (R : RawObservations T) (r : T) (k : ℝ) (strict : Bool) : Node T :=
  if k ≤ 0 then .truth else if k < R.market r then .cut r k strict else .falsity

inductive Arrow (R : RawObservations T) : Node T → Node T → Prop where
  | strict (r : T) (k : ℝ) (hk : k ∈ interiorCuts R r) :
      Arrow R (.cut r k true) (.cut r k false)
  | order (r : T) (k : ℝ) (hk : k ∈ interiorCuts R r)
      (l : ℝ) (hl : l ∈ interiorCuts R r) (hkl : k < l) :
      Arrow R (.cut r l false) (.cut r k true)
  | aStrict (t s : T) (hq : (R.data t).q < (R.data s).q) :
      Arrow R (literal R s (cutA R t s) true) (literal R t (cutA R t s) true)
  | aWeak (t s : T) (hq : (R.data t).q < (R.data s).q) :
      Arrow R (literal R s (cutA R t s) false) (literal R t (cutA R t s) false)
  | bStrict (t s : T) (hq : (R.data t).q < (R.data s).q) :
      Arrow R (literal R t (R.market t - cutB R t s) true)
        (literal R s (R.market s - cutB R t s) true)
  | bWeak (t s : T) (hq : (R.data t).q < (R.data s).q) :
      Arrow R (literal R t (R.market t - cutB R t s) false)
        (literal R s (R.market s - cutB R t s) false)

theorem literal_label (R : RawObservations T) (label : Node T → Prop)
    (ht : label .truth) (hf : ¬ label .falsity) (r : T) (k : ℝ) (b : Bool) :
    label (literal R r k b) ↔
      Eval (R.market r) (fun z => label (.cut r z b)) k := by
  classical
  unfold literal Eval
  by_cases h0 : k ≤ 0
  · simp [h0, ht]
  · by_cases hp : k < R.market r
    · simp [h0, hp, lt_of_not_ge h0]
    · simp [h0, hp, hf]

theorem labeling_iff_closed (R : RawObservations T) :
    (∃ label : Node T → Prop, label .truth ∧ ¬ label .falsity ∧
      ∀ u v, Arrow R u v → label u → label v) ↔
    ∃ ge gt, ClosedCuts R ge gt := by
  constructor
  · rintro ⟨label, ht, hf, hp⟩
    refine ⟨(fun r k => label (.cut r k false)),
      (fun r k => label (.cut r k true)), ?_, ?_, ?_, ?_⟩
    · intro r k hk h
      exact hp _ _ (.strict r k hk) h
    · intro r k hk l hl hkl h
      exact hp _ _ (.order r k hk l hl hkl) h
    · intro t s hq
      constructor
      · intro h
        exact (literal_label R label ht hf t _ true).mp
          (hp _ _ (.aStrict t s hq) ((literal_label R label ht hf s _ true).mpr h))
      · intro h
        exact (literal_label R label ht hf t _ false).mp
          (hp _ _ (.aWeak t s hq) ((literal_label R label ht hf s _ false).mpr h))
    · intro t s hq
      constructor
      · intro h
        exact (literal_label R label ht hf s _ true).mp
          (hp _ _ (.bStrict t s hq) ((literal_label R label ht hf t _ true).mpr h))
      · intro h
        exact (literal_label R label ht hf s _ false).mp
          (hp _ _ (.bWeak t s hq) ((literal_label R label ht hf t _ false).mpr h))
  · rintro ⟨ge, gt, hs, ho, ha, hb⟩
    let label : Node T → Prop
      | .truth => True
      | .falsity => False
      | .cut r k b => if b then gt r k else ge r k
    have ht : label .truth := True.intro
    have hf : ¬ label .falsity := not_false
    refine ⟨label, ht, hf, ?_⟩
    intro u v edge h
    cases edge with
    | strict r k hk => exact hs r k hk h
    | order r k hk l hl hkl => exact ho r k hk l hl hkl h
    | aStrict t s hq =>
      apply (literal_label R label ht hf t _ true).mpr
      exact (ha t s hq).1 ((literal_label R label ht hf s _ true).mp h)
    | aWeak t s hq =>
      apply (literal_label R label ht hf t _ false).mpr
      exact (ha t s hq).2 ((literal_label R label ht hf s _ false).mp h)
    | bStrict t s hq =>
      apply (literal_label R label ht hf s _ true).mpr
      exact (hb t s hq).1 ((literal_label R label ht hf t _ true).mp h)
    | bWeak t s hq =>
      apply (literal_label R label ht hf s _ false).mpr
      exact (hb t s hq).2 ((literal_label R label ht hf t _ false).mp h)

/-- The observable cycle obstruction contains no unknown prices or utilities. -/
def NoContradiction (R : RawObservations T) : Prop :=
  ¬ Relation.ReflTransGen (Arrow R) Node.truth Node.falsity

/-- An explicit finite observed support for every graph edge. -/
def vertices (R : RawObservations T) : Finset (Node T) := by
  classical
  exact {Node.truth, Node.falsity} ∪ Finset.univ.biUnion (fun r : T =>
    (interiorCuts R r).biUnion (fun k => {Node.cut r k true, Node.cut r k false}))

theorem cut_mem_vertices (R : RawObservations T) (r : T) (k : ℝ) (b : Bool)
    (hk : k ∈ interiorCuts R r) : Node.cut r k b ∈ vertices R := by
  classical
  apply Finset.mem_union_right
  apply Finset.mem_biUnion.mpr
  refine ⟨r, Finset.mem_univ _, ?_⟩
  apply Finset.mem_biUnion.mpr
  refine ⟨k, hk, ?_⟩
  cases b <;> simp

theorem literal_mem_vertices (R : RawObservations T) (r : T) (k : ℝ) (b : Bool)
    (hk : k ∈ allCuts R r) : literal R r k b ∈ vertices R := by
  classical
  by_cases h0 : k ≤ 0
  · simp [literal, h0, vertices]
  · by_cases hp : k < R.market r
    · rw [literal, if_neg h0, if_pos hp]
      apply cut_mem_vertices R r k b
      exact Finset.mem_filter.mpr ⟨hk, lt_of_not_ge h0, hp⟩
    · simp [literal, h0, hp, vertices]

/-- No hidden continuum search is present: every nonisolated vertex belongs
to the explicit finite set computed from observations. -/
theorem arrow_endpoints_mem (R : RawObservations T) {u v : Node T}
    (h : Arrow R u v) : u ∈ vertices R ∧ v ∈ vertices R := by
  cases h with
  | strict r k hk =>
    exact ⟨cut_mem_vertices R r k true hk, cut_mem_vertices R r k false hk⟩
  | order r k hk l hl hkl =>
    exact ⟨cut_mem_vertices R r l false hl, cut_mem_vertices R r k true hk⟩
  | aStrict t s hq =>
    exact ⟨literal_mem_vertices R s _ true (cutA_mem R s t s),
      literal_mem_vertices R t _ true (cutA_mem R t t s)⟩
  | aWeak t s hq =>
    exact ⟨literal_mem_vertices R s _ false (cutA_mem R s t s),
      literal_mem_vertices R t _ false (cutA_mem R t t s)⟩
  | bStrict t s hq =>
    exact ⟨literal_mem_vertices R t _ true (cutB_mem R t t s),
      literal_mem_vertices R s _ true (cutB_mem R s t s)⟩
  | bWeak t s hq =>
    exact ⟨literal_mem_vertices R t _ false (cutB_mem R t t s),
      literal_mem_vertices R s _ false (cutB_mem R s t s)⟩

theorem no_contradiction_iff_closed (R : RawObservations T) :
    NoContradiction R ↔ ∃ ge gt, ClosedCuts R ge gt :=
  (ThresholdCore.implication_labeling_iff_no_path (Arrow R) .truth .falsity).symm.trans
    (labeling_iff_closed R)

/-- Exact price-free graph characterization of the household lab's target. -/
theorem no_contradiction_iff_supported (R : RawObservations T) :
    NoContradiction R ↔
    ∃ σ : PositiveSplit R, EfficientRationalization (R.withSplit σ) :=
  (no_contradiction_iff_closed R).trans (observable_iff_supported R)

theorem no_contradiction_iff_splitGARP (R : RawObservations T) :
    NoContradiction R ↔ SplitGARP R :=
  (no_contradiction_iff_closed R).trans (observable_iff_splitGARP R)


end
end ObservableGraph
