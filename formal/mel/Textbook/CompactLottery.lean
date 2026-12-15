import Textbook.WeakLotteries
import Mathlib.Tactic.FieldSimp

/-! Chapter 5. Expected utility on a nonempty compact metric prize space. -/
namespace Textbook.WeakLotteries
open MeasureTheory Set
variable {Z : Type*} [MetricSpace Z] [MeasurableSpace Z] [BorelSpace Z] [CompactSpace Z]
local notation "Lot" => ProbabilityMeasure Z
local notation "Prob" => Set.Icc (0 : ℝ) 1

def Independence (R : Lot → Lot → Prop) : Prop :=
  ∀ p q r, ∀ a : Prob, 0 < a.val → (R p q ↔ R (mix a p r) (mix a q r))

def WeakContinuity (R : Lot → Lot → Prop) : Prop :=
  ∀ p, IsOpen {q | R q p ∧ ¬ R p q} ∧ IsOpen {q | R p q ∧ ¬ R q p}

variable {R : ProbabilityMeasure Z → ProbabilityMeasure Z → Prop}

/-- Nonempty compact spaces with closed upper contours have a best
alternative under any complete transitive relation. -/
private theorem best {X : Type*} [TopologicalSpace X] [CompactSpace X] [Nonempty X]
    (r : X → X → Prop) (c : ∀ p q, r p q ∨ r q p)
    (tr : ∀ p q s, r p q → r q s → r p s) (cl : ∀ q, IsClosed {p | r p q}) :
    ∃ p, ∀ q, r p q := by
  classical
  have finite (s : Finset X) : ∃ p, ∀ q ∈ s, r p q := by
    induction s using Finset.induction_on with
    | empty => exact ⟨Classical.arbitrary X, by simp⟩
    | @insert a s _ ih =>
      obtain ⟨p,hp⟩ := ih
      rcases c a p with h|h
      · exact ⟨a,fun q hq => (Finset.mem_insert.mp hq).elim
          (fun e => e.symm ▸ (c a a).elim id id) (fun m => tr _ _ _ h (hp _ m))⟩
      · exact ⟨p,fun q hq => (Finset.mem_insert.mp hq).elim
          (fun e => e.symm ▸ h) (hp _)⟩
  have F (s : Finset X) : (⋂ q ∈ s, {p | r p q}).Nonempty := by
    obtain ⟨p,hp⟩ := finite s
    exact ⟨p,mem_iInter₂.mpr hp⟩
  obtain ⟨p,hp⟩ := CompactSpace.iInter_nonempty cl F
  exact ⟨p,fun q => mem_iInter.mp hp q⟩

omit [CompactSpace Z] in
private theorem closed_contours (c : ∀ p q, R p q ∨ R q p) (w : WeakContinuity (Z := Z) R) (p : Lot) :
    IsClosed {q | R q p} ∧ IsClosed {q | R p q} := by
  have close (A B : Lot → Prop) (op : IsOpen {q | B q ∧ ¬ A q})
      (full : ∀ q, A q ∨ B q) : IsClosed {q | A q} := by
    have e : {q | A q} = {q | B q ∧ ¬ A q}ᶜ := by
      ext q
      exact ⟨fun ha h => h.2 ha,fun h => by
        by_contra n
        exact h ⟨(full q).resolve_left n,n⟩⟩
    rw [e]
    exact op.isClosed_compl
  exact ⟨close _ _ (w p).2 (fun q => c q p),close _ _ (w p).1 (fun q => c p q)⟩

private theorem equivalent (c : ∀ p q, R p q ∨ R q p) (w : WeakContinuity (Z := Z) R)
    {h p l : Lot} (hp : R h p) (pl : R p l) :
    ∃ a : Prob, R (mix a h l) p ∧ R p (mix a h l) := by
  have ha := (closed_contours c w p).1.preimage (continuous_mix h l)
  have hb := (closed_contours c w p).2.preimage (continuous_mix h l)
  have one : mix ⟨1, by simp⟩ h l = h := by
    apply mean_ext
    intro f
    simp [mean_mix]
  have zero : mix ⟨0, by simp⟩ h l = l := by
    apply mean_ext
    intro f
    simp [mean_mix]
  obtain ⟨a,_,ea⟩ := isPreconnected_closed_iff.mp
    (isPreconnected_univ : IsPreconnected (univ : Set Prob)) _ _ ha hb
    (fun _ _ => c _ _) ⟨_,mem_univ _,show R (mix ⟨1, by simp⟩ h l) p by rwa [one]⟩
    ⟨_,mem_univ _,show R p (mix ⟨0, by simp⟩ h l) by rwa [zero]⟩
  exact ⟨a,ea⟩

private theorem mix_same (a : Prob) (p : Lot) : mix a p p = p := by
  apply mean_ext
  intro f
  rw [mean_mix]
  ring

private theorem mix_order (i : Independence (Z := Z) R) (tr : ∀ p q s, R p q → R q s → R p s)
    {p q r s : Lot} (h : R p q) (k : R r s) (a : Prob) :
    R (mix a p r) (mix a q s) := by
  let b : Prob := ⟨1-a.val,sub_nonneg.mpr a.property.2,sub_le_self _ a.property.1⟩
  have sym (x y : Lot) : mix a x y = mix b y x := by
    apply mean_ext
    intro f
    simp only [mean_mix,b]
    ring
  rcases a.property.1.eq_or_lt with e|ha
  · have zero (x y : Lot) : mix a x y = y := by
      apply mean_ext
      intro f
      simp [mean_mix,← e]
    rwa [zero,zero]
  rcases a.property.2.eq_or_lt with e|ha'
  · have one (x y : Lot) : mix a x y = x := by
      apply mean_ext
      intro f
      simp [mean_mix,e]
    rwa [one,one]
  refine tr _ _ _ ((i _ _ r a ha).mp h) ?_
  rw [sym,sym]
  exact (i _ _ _ b (sub_pos.mpr ha')).mp k

/-- A higher probability of the best lottery is strictly better whenever
the endpoints differ in rank. -/
private theorem line_strict (i : Independence (Z := Z) R)
    {h l : Lot} (top : R h l) (strict : ¬ R l h) {a b : Prob} (ab : a.val < b.val) :
    R (mix b h l) (mix a h l) ∧ ¬ R (mix a h l) (mix b h l) := by
  have pos := a.property.1.trans_lt ab
  let d : Prob := ⟨1-a.val/b.val,sub_nonneg.mpr ((div_le_one pos).mpr ab.le),
    sub_le_self _ (div_nonneg a.property.1 pos.le)⟩
  have dp : 0 < d.val := sub_pos.mpr ((div_lt_one pos).mpr ab)
  let m := mix b h l
  have better : R m l := by simpa only [m,mix_same] using (i h l l b pos).mp top
  have worse : ¬ R l m := by
    intro hw
    exact strict ((i l h l b pos).mpr (by simpa only [m,mix_same] using hw))
  have eq : mix d l m = mix a h l := by
    apply mean_ext
    intro f
    simp only [mean_mix,m,d]
    field_simp
    ring
  have fw := (i m l m d dp).mp better
  have bw := mt (i l m m d dp).mpr worse
  rw [mix_same,eq] at fw bw
  exact ⟨fw,bw⟩

theorem continuous_affine [Nonempty Z] (c : ∀ p q, R p q ∨ R q p)
    (tr : ∀ p q s, R p q → R q s → R p s) (i : Independence (Z := Z) R) (w : WeakContinuity (Z := Z) R) :
    ∃ U : Lot → ℝ, Continuous U ∧ Affine (Z := Z) U ∧ ∀ p q, R p q ↔ U q ≤ U p := by
  let _ : Nonempty Lot := ⟨sure (Classical.arbitrary Z)⟩
  obtain ⟨h,top⟩ := best R c tr (fun p => (closed_contours c w p).1)
  obtain ⟨l,bot⟩ := best (fun p q => R q p) (fun p q => c q p)
    (fun _ _ _ a b => tr _ _ _ b a) (fun p => (closed_contours c w p).2)
  by_cases trivial : R l h
  · exact ⟨fun _ => 0,continuous_const,fun _ _ _ => by simp,fun p q =>
      iff_of_true (tr _ _ _ (bot p) (tr _ _ _ trivial (top q))) le_rfl⟩
  choose u up dn using fun p => equivalent c w (top p) (bot p)
  let f := fun a => mix a h l
  have order (a b : Prob) : R (f a) (f b) ↔ b.val ≤ a.val := by
    rcases lt_trichotomy a.val b.val with less|eq|more
    · exact iff_of_false (line_strict i (top l) trivial less).2 less.not_ge
    · have same : a = b := Subtype.ext eq
      subst b
      exact iff_of_true ((c _ _).elim id id) le_rfl
    · exact iff_of_true (line_strict i (top l) trivial more).1 more.le
  have rep (p q) : R p q ↔ (u q).val ≤ (u p).val := by
    rw [← order]
    exact ⟨fun hp => tr _ _ _ (up _) (tr _ _ _ hp (dn _)),
      fun hp => tr _ _ _ (dn _) (tr _ _ _ hp (up _))⟩
  have score (a : Prob) : u (f a) = a := by
    exact Subtype.ext (le_antisymm ((order _ _).mp (dn (f a))) ((order _ _).mp (up (f a))))
  have cu : Continuous u := by
    apply OrderTopology.continuous_iff.mpr
    intro a
    have op := w (f a)
    simp only [rep,score,← lt_iff_le_not_ge] at op
    exact op
  refine ⟨fun p => (u p).val,continuous_subtype_val.comp cu,?_,rep⟩
  intro a p q
  have ha := a.property.1
  have hb := sub_nonneg.mpr a.property.2
  let t : Prob := ⟨a.val*(u p).val+(1-a.val)*(u q).val,
    add_nonneg (mul_nonneg ha (u p).property.1) (mul_nonneg hb (u q).property.1),
    (add_le_add (mul_le_of_le_one_right ha (u p).property.2)
      (mul_le_of_le_one_right hb (u q).property.2)).trans_eq (by ring)⟩
  have e : mix a (mix (u p) h l) (mix (u q) h l) = mix t h l := by
    apply mean_ext
    intro g
    simp only [mean_mix,t]
    ring
  have h1 := mix_order i tr (up p) (up q) a
  have h2 := mix_order i tr (dn p) (dn q) a
  rw [e] at h1 h2
  exact le_antisymm ((order t _).mp (tr _ _ _ h1 (dn _))) ((order _ t).mp (tr _ _ _ (up _) h2))

/-- The topology is Mathlib's weak topology on Borel probability laws.
Every continuous prize score is bounded by compactness. -/
theorem compact_expected_utility [Nonempty Z] (c : ∀ p q, R p q ∨ R q p)
    (tr : ∀ p q s, R p q → R q s → R p s) :
    Independence (Z := Z) R ∧ WeakContinuity (Z := Z) R ↔
      ∃ f : C(Z, ℝ), Bornology.IsBounded (range f) ∧ ∀ p q, R p q ↔ mean f q ≤ mean f p := by
  constructor
  · rintro ⟨i,w⟩
    obtain ⟨U,hu,ha,rep⟩ := continuous_affine c tr i w
    obtain ⟨f,eq⟩ := affine_is_mean hu ha
    exact ⟨f,(isCompact_range f.continuous).isBounded,fun p q => by rw [rep,eq,eq]⟩
  · rintro ⟨f,_,rep⟩
    constructor
    · intro p q r a ha
      rw [rep,rep,mean_mix,mean_mix,add_le_add_iff_right,mul_le_mul_iff_right₀ ha]
    · intro p
      simp only [rep,← lt_iff_le_not_ge]
      exact ⟨isOpen_lt continuous_const (mean_continuous f),
        isOpen_lt (mean_continuous f) continuous_const⟩

end Textbook.WeakLotteries
