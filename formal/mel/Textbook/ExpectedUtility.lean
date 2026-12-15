import Textbook.AffineLottery
import Textbook.OrderUtility
import Mathlib.Tactic.LinearCombination

/-! Chapter 5. A utility number is the probability of the best prize
in an equally good lottery on the two extreme prizes. -/
namespace Textbook
open Convexity
variable {Z : Type*} {R : StdSimplex ℝ Z → StdSimplex ℝ Z → Prop}
local notation "Prob" => Set.Icc (0 : ℝ) 1
local notation "Lot" => StdSimplex ℝ Z

private theorem first_mix (hc : ∀ p q, R p q ∨ R q p) (hi : LotteryIndependence R) {p q : Lot} (r : Lot)
    (h : R p q) (a b : ℝ) (ha hb hab) :
    R (convexCombPair a b ha hb hab p r) (convexCombPair a b ha hb hab q r) := by
  have a' : a ≤ 1 := by linarith
  by_cases pos : 0 < a
  · have eq : b = 1 - a := by linarith
    subst b
    exact (hi p q r ⟨a,ha,a'⟩ pos).mp h
  · have z : a = 0 := by linarith
    have o : b = 1 := by linarith
    subst a b
    -- A zero weight leaves only the common lottery.
    simp only [convexCombPair_zero]
    exact (hc r r).elim id id

private theorem mix_order (hc : ∀ p q, R p q ∨ R q p)
    (ht : ∀ p q r, R p q → R q r → R p r) (hi : LotteryIndependence R)
    {p q r s : Lot} (h : R p q) (k : R r s) (a b : ℝ) (ha hb hab) :
    R (convexCombPair a b ha hb hab p r) (convexCombPair a b ha hb hab q s) := by
  refine ht _ _ _ (first_mix hc hi r h a b ha hb hab) ?_
  rw [convexCombPair_symm,convexCombPair_symm (x := q) (y := s)]
  exact first_mix hc hi q k _ _ _ _ _

/-- An order on prizes gives bounds for every lottery by convexity. -/
theorem extreme_lotteries [Fintype Z] [Nonempty Z] (hc : ∀ p q, R p q ∨ R q p)
    (ht : ∀ p q r, R p q → R q r → R p r) (hi : LotteryIndependence R) :
    ∃ h l : Lot, ∀ p, R h p ∧ R p l := by
  obtain ⟨u,rep⟩ := (finiteUtilityRepresentation
    (fun i j : Z => R (.single i) (.single j))).mpr
      ⟨fun _ _ => hc _ _,fun _ _ _ => ht _ _ _⟩
  obtain ⟨x,_,hx⟩ := Finset.exists_max_image Finset.univ u Finset.univ_nonempty
  obtain ⟨y,_,hy⟩ := Finset.exists_min_image Finset.univ u Finset.univ_nonempty
  refine ⟨.single x,.single y,allLotteries {p | R (.single x) p ∧ R p (.single y)} ?_ ?_⟩
  · exact fun i => ⟨(rep _ _).mpr (hx i (Finset.mem_univ _)),
      (rep _ _).mpr (hy i (Finset.mem_univ _))⟩
  · intro a b ha hb hab p hp q hq
    exact ⟨by simpa only [convexCombPair_same] using mix_order hc ht hi hp.1 hq.1 a b ha hb hab,
      by simpa only [convexCombPair_same] using mix_order hc ht hi hp.2 hq.2 a b ha hb hab⟩

/-- An indifference probability exists even if the consumer is indifferent
between the extremes. The two open strict preference sets cannot separate
the interval. -/
theorem equivalent_lottery (hc : ∀ p q, R p q ∨ R q p) (hm : LotteryContinuity R)
    {p h l : Lot} (top : R h p) (bot : R p l) :
    ∃ a : Prob, R (lotteryMix a h l) p ∧ R p (lotteryMix a h l) := by
  have close (A B : Prob → Prop) (op : IsOpen {a | B a ∧ ¬ A a})
      (full : ∀ a, A a ∨ B a) : IsClosed {a | A a} := by
    have he : {a | A a} = {a | B a ∧ ¬ A a}ᶜ := by
      ext a
      simp only [Set.mem_ofPred_eq,Set.mem_compl_iff]
      exact ⟨fun ha h => h.2 ha,fun neg => by
        by_contra n; exact neg ⟨(full a).resolve_left n,n⟩⟩
    rw [he]
    exact op.isClosed_compl
  let A := fun a => R (lotteryMix a h l) p
  let B := fun a => R p (lotteryMix a h l)
  have ha := close A B (hm h p l).2 (fun _ => hc _ _)
  have hb := close B A (hm h p l).1 (fun _ => hc _ _)
  have one : A ⟨1,by simp⟩ := by simpa [A,lotteryMix] using top
  have zero : B ⟨0,by simp⟩ := by simpa [B,lotteryMix] using bot
  obtain ⟨a,_,e⟩ := isPreconnected_closed_iff.mp
    (isPreconnected_univ : IsPreconnected (Set.univ : Set Prob)) _ _ ha hb
    (fun _ _ => hc _ _) ⟨_,Set.mem_univ _,one⟩ ⟨_,Set.mem_univ _,zero⟩
  exact ⟨a,e⟩

private theorem line_eq (h l : Lot) (r s t : Prob)
    (e : t.val = r.val*s.val) :
    lotteryMix r (lotteryMix s h l) l = lotteryMix t h l := by
  ext z
  simp only [lotteryMix,StdSimplex.weights_convexCombPair,Finsupp.add_apply,
    Finsupp.smul_apply,smul_eq_mul,e]
  ring

/-- Below probability b, reduce the weight on its lottery to a/b. -/
private theorem line_strict (hi : LotteryIndependence R)
    {h l : Lot} (top : R h l) (strict : ¬ R l h) {a b : Prob} (ab : a.val < b.val) :
    R (lotteryMix b h l) (lotteryMix a h l) ∧ ¬ R (lotteryMix a h l) (lotteryMix b h l) := by
  have pos := a.property.1.trans_lt ab
  let c : Prob := ⟨a.val/b.val,div_nonneg a.property.1 pos.le,(div_le_one pos).mpr ab.le⟩
  let d : Prob := ⟨1-c.val,sub_nonneg.mpr c.property.2,sub_le_self _ c.property.1⟩
  have dp : 0 < d.val := sub_pos.mpr ((div_lt_one pos).mpr ab)
  let m := lotteryMix b h l
  have better : R m l := by simpa [m,lotteryMix] using (hi h l l b pos).mp top
  have worse : ¬ R l m := by
    intro hw
    exact strict ((hi l h l b pos).mpr (by simpa [m,lotteryMix] using hw))
  have eq : lotteryMix d l m = lotteryMix a h l := by
    rw [← line_eq h l c b a (div_mul_cancel₀ _ pos.ne').symm]
    unfold lotteryMix
    rw [convexCombPair_symm]
    simp [m,lotteryMix,d]
  have same : lotteryMix d m m = m := convexCombPair_same _ _ _
  have fw := (hi m l m d dp).mp better
  have bw := mt (hi l m m d dp).mpr worse
  rw [same,eq] at fw bw
  exact ⟨fw,bw⟩

private theorem mix_lines (h l : Lot) (r s t : Prob)
    (a b : ℝ) (ha hb hab) (e : t.val = a*r.val + b*s.val) :
    convexCombPair a b ha hb hab (lotteryMix r h l) (lotteryMix s h l) = lotteryMix t h l := by
  ext z
  simp only [lotteryMix,StdSimplex.weights_convexCombPair,Finsupp.add_apply,
    Finsupp.smul_apply,smul_eq_mul,e]
  linear_combination (l.weights z) * hab

theorem affine_lottery_representation [Fintype Z] [Nonempty Z]
    (hc : ∀ p q, R p q ∨ R q p) (ht : ∀ p q r, R p q → R q r → R p r)
    (hi : LotteryIndependence R) (hm : LotteryContinuity R) :
    ∃ U, LotteryAffine U ∧ ∀ p q, R p q ↔ U q ≤ U p := by
  obtain ⟨h,l,bound⟩ := extreme_lotteries hc ht hi
  by_cases trivial : R l h
  · exact ⟨fun _ => 0, fun _ _ _ _ _ _ _ => by simp,
      fun p q => iff_of_true (ht _ _ _ (bound p).2 (ht _ _ _ trivial (bound q).1)) le_rfl⟩
  choose u up dn using fun p => equivalent_lottery hc hm (bound p).1 (bound p).2
  let f := fun a => lotteryMix a h l
  have order (a b : Prob) : R (f a) (f b) ↔ b.val ≤ a.val := by
    rcases lt_trichotomy a.val b.val with less|eq|more
    · exact iff_of_false (line_strict hi (bound l).1 trivial less).2 less.not_ge
    · have same : a = b := Subtype.ext eq
      subst b
      exact iff_of_true ((hc _ _).elim id id) le_rfl
    · exact iff_of_true (line_strict hi (bound l).1 trivial more).1 more.le
  refine ⟨fun p => (u p).val,?_,fun p q => ?_⟩
  · intro a b ha hb hab p q
    let t : Prob := ⟨a*(u p).val+b*(u q).val,
      add_nonneg (mul_nonneg ha (u p).property.1) (mul_nonneg hb (u q).property.1),
      (add_le_add (mul_le_of_le_one_right ha (u p).property.2)
        (mul_le_of_le_one_right hb (u q).property.2)).trans_eq hab⟩
    have e := mix_lines h l (u p) (u q) t a b ha hb hab rfl
    have h1 := mix_order hc ht hi (up p) (up q) a b ha hb hab
    have h2 := mix_order hc ht hi (dn p) (dn q) a b ha hb hab
    rw [e] at h1 h2
    exact le_antisymm ((order t _).mp (ht _ _ _ h1 (dn _))) ((order _ t).mp (ht _ _ _ (up _) h2))
  · rw [← order]
    exact ⟨fun hp => ht _ _ _ (up _) (ht _ _ _ hp (dn _)),
      fun hp => ht _ _ _ (dn _) (ht _ _ _ hp (up _))⟩

theorem finite_expected_utility [Fintype Z] [Nonempty Z]
    (hc : ∀ p q, R p q ∨ R q p) (ht : ∀ p q r, R p q → R q r → R p r) :
    LotteryIndependence R ∧ LotteryContinuity R ↔
      ∃ u : Z → ℝ, ∀ p q, R p q ↔ (∑ z : Z, u z * q.weights z) ≤
        ∑ z : Z, u z * p.weights z := by
  exact ⟨fun h => (affineRepresentationIffExpectedUtility R).mp
    (affine_lottery_representation hc ht h.1 h.2),
    fun ⟨u,hu⟩ => expectedUtilityImplications R u hu⟩

end Textbook
