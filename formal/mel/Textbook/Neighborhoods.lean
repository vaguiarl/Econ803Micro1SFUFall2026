import Textbook.Diversion
import Mathlib.MeasureTheory.Measure.Real
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic

/-! Derive local share formulas from consumer choices. All prices except
one are fixed on each path. Competitors outside the two neighbors can be
arbitrarily numerous. Their market shares need not be positive. -/
noncomputable section
namespace Textbook.Diversion
open MeasureTheory Filter Topology Set
variable {J : Type*} {D : J → Product} {v : J → ℝ} {A B C : Product}
  {κ p q r b : ℝ} {μ : Measure ℝ} [IsProbabilityMeasure μ] {F f : ℝ → ℝ}

def Adjacent (κ : ℝ) (A B C : Product) (D : J → Product) (p q r : ℝ) (v : J → ℝ) :=
  boundary κ A B p q ≤ boundary κ B C q r ∧
  (∀ i, utility κ (D i) (v i) (boundary κ A B p q) < utility κ A p (boundary κ A B p q)) ∧
  (∀ i, utility κ (D i) (v i) (boundary κ B C q r) < utility κ C r (boundary κ B C q r))

/-- Weak winners include ties. Only atomless interval probabilities enter the proof. -/
def wins (κ : ℝ) (A B C : Product) (D : J → Product) (p q r : ℝ) (v : J → ℝ)
    (X : Product) (t : ℝ) : Set ℝ :=
  {b | utility κ A p b ≤ utility κ X t b ∧ utility κ B q b ≤ utility κ X t b ∧
       utility κ C r b ≤ utility κ X t b ∧ ∀ i, utility κ (D i) (v i) b ≤ utility κ X t b}

def share (μ : Measure ℝ) (κ : ℝ) (A B C : Product) (D : J → Product)
    (p q r : ℝ) (v : J → ℝ) (X : Product) (t : ℝ) :=
  μ.real (wins κ A B C D p q r v X t)

private theorem left_side (hk : 0 < κ) (hab : A.location < B.location) :
    utility κ B q b ≤ utility κ A p b ↔ b ≤ boundary κ A B p q := by
  rw [← sub_nonneg, utility_difference hk hab, mul_nonneg_iff_of_pos_left (gap_pos hk hab),
      sub_nonneg]

private theorem right_side (hk : 0 < κ) (hab : A.location < B.location) :
    utility κ A p b ≤ utility κ B q b ↔ boundary κ A B p q ≤ b := by
  rw [← sub_nonpos,utility_difference hk hab,← mul_zero (gap κ A B),
    mul_le_mul_iff_right₀ (gap_pos hk hab),sub_nonpos]

/-- Once the left product loses, it loses strictly at every point farther right. -/
private theorem single_cross {z : ℝ} (hk : 0 < κ) (hab : A.location < B.location)
    (le : z ≤ b) : utility κ A p b - utility κ B q b ≤ utility κ A p z - utility κ B q z := by
  rw [utility_difference hk hab,utility_difference hk hab]
  exact mul_le_mul_of_nonneg_left (sub_le_sub_left le _) (gap_pos hk hab).le

theorem central_cell (hk : 0 < κ) (hab : A.location < B.location)
    (hbc : B.location < C.location) (h : Adjacent κ A B C D p q r v) :
    wins κ A B C D p q r v B q = Icc (boundary κ A B p q) (boundary κ B C q r) := by
  have hl i := (h.2.1 i).le.trans ((boundary_iff hk hab).mpr rfl).le
  have hr i := (h.2.2 i).le.trans ((boundary_iff hk hbc).mpr rfl).ge
  ext b
  simp only [wins,mem_ofPred_eq,le_refl,true_and,← and_assoc]
  exact full_cell_iff D v hk hab hbc hl hr

/-- Points at which an outside product beats a given neighbor. The type
of product (left or right) is specified by a fixed predicate. -/
def lost (κ : ℝ) (D : J → Product) (v : J → ℝ) (P : J → Prop)
    (X : Product) (t : ℝ) : Set ℝ :=
  {b | ∃ i, P i ∧ utility κ X t b < utility κ (D i) (v i) b}

private theorem measurable_lost (κ : ℝ) (D : J → Product) (v : J → ℝ) (P : J → Prop)
    (X : Product) (t : ℝ) : MeasurableSet (lost κ D v P X t) := by
  apply IsOpen.measurableSet
  simp only [lost,ofPred_exists]
  apply isOpen_iUnion
  intro i
  by_cases hi : P i
  · simp only [hi,true_and]
    unfold utility
    exact isOpen_lt (by fun_prop) (by fun_prop)
  · simp [hi]

/-- The two outside losses are constant as the central price varies.
A rival on the left can beat A only to the left of the first cutoff.
A rival on the right can beat C only to the right of the second cutoff. -/
theorem neighbor_accounting (hk : 0 < κ) (hab : A.location < B.location)
    (hbc : B.location < C.location)
    (out : ∀ i, (D i).location < A.location ∨ C.location < (D i).location)
    (h : Adjacent κ A B C D p q r v) (μ : Measure ℝ) [IsProbabilityMeasure μ] :
    share μ κ A B C D p q r v A p +
      μ.real (lost κ D v (fun i => (D i).location < A.location) A p) =
        μ.real (Iic (boundary κ A B p q)) ∧
    share μ κ A B C D p q r v C r +
      μ.real (lost κ D v (fun i => C.location < (D i).location) C r) =
        μ.real (Ici (boundary κ B C q r)) ∧
    ∀ i, wins κ A B C D p q r v (D i) (v i) =
      {b | utility κ A p b ≤ utility κ (D i) (v i) b ∧ utility κ C r b ≤ utility κ (D i) (v i) b ∧
      ∀ j, utility κ (D j) (v j) b ≤ utility κ (D i) (v i) b} := by
  have dl (i) (hi : (D i).location < A.location) {b} (hb : boundary κ A B p q ≤ b) :
      utility κ (D i) (v i) b < utility κ A p b :=
    sub_neg.mp ((single_cross (p := v i) (q := p) hk hi hb).trans_lt (sub_neg.mpr (h.2.1 i)))
  have dr (i) (hi : C.location < (D i).location) {b} (hb : b ≤ boundary κ B C q r) :
      utility κ (D i) (v i) b < utility κ C r b :=
    sub_pos.mp ((sub_pos.mpr (h.2.2 i)).trans_le (single_cross hk hi hb))
  have dis (P : J → Prop) (X : Product) (t : ℝ) :
      Disjoint (wins κ A B C D p q r v X t) (lost κ D v P X t) := by
    apply Set.disjoint_left.mpr
    rintro b hb ⟨i,_,lt⟩
    exact lt.not_ge (hb.2.2.2 i)
  unfold share
  rw [← measureReal_union (dis _ _ _) (measurable_lost _ _ _ _ _ _),
      ← measureReal_union (dis _ _ _) (measurable_lost _ _ _ _ _ _)]
  refine ⟨congrArg μ.real ?_,congrArg μ.real ?_,?_⟩
  · ext b
    constructor
    · rintro (hb|⟨i,hi,lt⟩)
      · exact (left_side hk hab).mp hb.2.1
      · exact le_of_not_gt fun gt => (dl i hi gt.le).asymm lt
    · intro hb
      have ab := (left_side (b := b) hk hab).mpr hb
      have bc := (left_side hk hbc).mpr (le_trans hb h.1)
      by_cases H : ∀ i, utility κ (D i) (v i) b ≤ utility κ A p b
      · exact Or.inl ⟨le_rfl,ab,bc.trans ab,H⟩
      · push Not at H
        obtain ⟨i,hi⟩ := H
        exact Or.inr ⟨i,(out i).resolve_right (fun t =>
          hi.not_ge ((dr i t (le_trans hb h.1)).le.trans (bc.trans ab))),hi⟩
  · ext b
    constructor
    · rintro (hb|⟨i,hi,lt⟩)
      · exact (right_side hk hbc).mp hb.2.1
      · exact le_of_not_gt fun gt => (dr i hi gt.le).asymm lt
    · intro hb
      have bc := (right_side (b := b) hk hbc).mpr hb
      have ab := (right_side hk hab).mpr (le_trans h.1 hb)
      by_cases H : ∀ i, utility κ (D i) (v i) b ≤ utility κ C r b
      · exact Or.inl ⟨ab.trans bc,bc,le_rfl,H⟩
      · push Not at H
        obtain ⟨i,hi⟩ := H
        exact Or.inr ⟨i,(out i).resolve_left (fun t =>
          hi.not_ge ((dl i t (le_trans h.1 hb)).le.trans (ab.trans bc))),hi⟩
  · intro i
    ext b
    refine ⟨fun hb => ⟨hb.1,hb.2.2.1,hb.2.2.2⟩,?_⟩
    rintro ⟨ha,hc,hd⟩
    refine ⟨ha,?_,hc,hd⟩
    rcases out i with hi|hi
    · exact ((left_side hk hab).mpr (le_of_not_ge fun t => (dl i hi t).not_ge ha)).trans ha
    · exact ((right_side hk hbc).mpr (le_of_not_ge fun t => (dr i hi t).not_ge hc)).trans hc


/-- The usual interval identities for an atomless distribution. -/
structure Distribution (μ : Measure ℝ) (F : ℝ → ℝ) : Prop where
  lower : ∀ x, μ.real (Iic x) = F x
  upper : ∀ x, μ.real (Ici x) = 1 - F x
  interval : ∀ x y, x ≤ y → μ.real (Icc x y) = F y - F x

/-- Separate coordinate paths through the open region of stable neighbors.
The last two statements are local constancy for both directions of a
nonneighbor change. In the first one all outside prices can move at once. -/
theorem diversion_from_choices [Finite J] (hk : 0 < κ) (hab : A.location < B.location)
    (hbc : B.location < C.location)
    (out : ∀ i, (D i).location < A.location ∨ C.location < (D i).location)
    (cdf : Distribution μ F)
    (hL : HasDerivAt F (f (boundary κ A B p q)) (boundary κ A B p q))
    (hR : HasDerivAt F (f (boundary κ B C q r)) (boundary κ B C q r))
    (hfL : 0 < f (boundary κ A B p q)) (hfR : 0 < f (boundary κ B C q r))
    (stable : ∀ᶠ z : ℝ × ℝ × ℝ × (J → ℝ) in 𝓝 (p,q,r,v),
      Adjacent κ A B C D z.1 z.2.1 z.2.2.1 z.2.2.2) :
    let S := share μ κ A B C D
    let left := fun t => S t q r v B q
    let own := fun t => S p t r v B t
    let right := fun t => S p q t v B q
    let gainL := fun t => S p t r v A p
    let gainR := fun t => S p t r v C r
    S p q r v B q = F (boundary κ B C q r) - F (boundary κ A B p q) ∧
    HasDerivAt left (flow κ f A B p q) p ∧
    HasDerivAt own (-flow κ f B C q r - flow κ f A B p q) q ∧
    HasDerivAt right (flow κ f B C q r) r ∧
    HasDerivAt gainL (flow κ f A B p q) q ∧
    HasDerivAt gainR (flow κ f B C q r) q ∧
    0 < deriv left p ∧ deriv own q < 0 ∧ 0 < deriv right r ∧
    deriv gainL q + deriv gainR q = -deriv own q ∧
    (∀ᶠ u in 𝓝 v, S p q r u B q = S p q r v B q) ∧
    (∀ᶠ t in 𝓝 q, ∀ i, S p t r v (D i) (v i) = S p q r v (D i) (v i)) := by
  intro S left own right gainL gainR
  have region {p q r : ℝ} {u : J → ℝ} (h : Adjacent κ A B C D p q r u) :
      S p q r u B q = F (boundary κ B C q r) - F (boundary κ A B p q) := by
    unfold S share
    rw [central_cell hk hab hbc h,cdf.interval _ _ h.1]
  have base : Adjacent κ A B C D p q r v := stable.self_of_nhds
  have hl : ∀ᶠ t in 𝓝 p, Adjacent κ A B C D t q r v :=
    (by fun_prop : ContinuousAt (fun t => (t,q,r,v)) p).eventually stable
  have ho : ∀ᶠ t in 𝓝 q, Adjacent κ A B C D p t r v :=
    (by fun_prop : ContinuousAt (fun t => (p,t,r,v)) q).eventually stable
  have hr : ∀ᶠ t in 𝓝 r, Adjacent κ A B C D p q t v :=
    (by fun_prop : ContinuousAt (fun t => (p,q,t,v)) r).eventually stable
  have hv : ∀ᶠ u in 𝓝 v, Adjacent κ A B C D p q r u :=
    (by fun_prop : ContinuousAt (fun u => (p,q,r,u)) v).eventually stable
  have L : gainL =ᶠ[𝓝 q] fun t => F (boundary κ A B p t) -
      μ.real (lost κ D v (fun i => (D i).location < A.location) A p) := by
    filter_upwards [ho] with t h
    exact eq_sub_of_add_eq ((neighbor_accounting hk hab hbc out h μ).1.trans (cdf.lower _))
  have R : gainR =ᶠ[𝓝 q] fun t =>
      (1 - μ.real (lost κ D v (fun i => C.location < (D i).location) C r)) -
        F (boundary κ B C t r) := by
    filter_upwards [ho] with t h
    rw [sub_right_comm]
    exact eq_sub_of_add_eq ((neighbor_accounting hk hab hbc out h μ).2.1.trans (cdf.upper _))
  obtain ⟨a,b,c,d,e,g,i,j,k⟩ := local_diversion hk hab hbc hL hR hfL hfR
    (sL := left) (own := own) (sR := right)
    (hl.mono fun _ => region) (ho.mono fun _ => region) (hr.mono fun _ => region) L R
  refine ⟨region base,a,b,c,d,e,g,i,j,k,hv.mono (fun _ h =>
    (region h).trans (region base).symm),?_⟩
  filter_upwards [ho] with t h
  intro m
  exact congrArg μ.real (((neighbor_accounting hk hab hbc out h μ).2.2 m).trans
    ((neighbor_accounting hk hab hbc out base μ).2.2 m).symm)

end Textbook.Diversion
