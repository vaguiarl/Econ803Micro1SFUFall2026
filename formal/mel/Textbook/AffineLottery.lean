import Mathlib.Geometry.Convex.ConvexSpace.Module
import Mathlib.Geometry.Convex.Set
import Mathlib.Topology.UnitInterval
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Finite expected utility, Chapter 5. A lottery is a point of Mathlib's
standard simplex. Its coordinates are probabilities and single z is the
degenerate lottery at prize z. -/
namespace Textbook
open Convexity
variable {Z : Type*}

/-- The binary mixture condition from the text. -/
def LotteryAffine (U : StdSimplex ℝ Z → ℝ) : Prop :=
  ∀ (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) (hab : a + b = 1) (p q : StdSimplex ℝ Z),
    U (convexCombPair a b ha hb hab p q) = a * U p + b * U q

private theorem affineMk (u : Z → ℝ) :
    LotteryAffine (StdSimplex.affineMapMk (R := ℝ) u) := by
  intro a b ha hb hab p q
  rw [(StdSimplex.affineMapMk (R := ℝ) u).isAffineMap.map_convexCombPair,
    convexCombPair_eq_sum, smul_eq_mul, smul_eq_mul]

private theorem affineMkScore [Fintype Z] (u : Z → ℝ) (p : StdSimplex ℝ Z) :
    StdSimplex.affineMapMk (R := ℝ) u p = ∑ z : Z, u z * p.weights z := by
  rw [StdSimplex.affineMapMk_apply_eq_sum_of_fintype]
  exact Finset.sum_congr rfl fun z _ => mul_comm _ _

/-- A convex set of lotteries containing all prizes contains every lottery.
This is the finite support induction packaged by Mathlib. -/
theorem allLotteries (s : Set (StdSimplex ℝ Z))
    (hp : ∀ z, StdSimplex.single z ∈ s)
    (hm : ∀ (a b : ℝ) (ha hb hab) (p : StdSimplex ℝ Z), p ∈ s →
      ∀ q ∈ s, convexCombPair a b ha hb hab p q ∈ s) (p : StdSimplex ℝ Z) : p ∈ s := by
  have hs : IsConvexSet ℝ s := IsConvexSet.of_convexCombPair_mem hm
  have h := hs.iConvexComb_mem (w := p) (f := StdSimplex.single) (fun z _ => hp z)
  rwa [StdSimplex.iConvexComb_single] at h

/-- Affinity for binary mixtures is equivalent to expected utility, with
each prize valued by its degenerate lottery. -/
theorem affineFunctionsOnLotteries [Fintype Z] (U : StdSimplex ℝ Z → ℝ) :
    LotteryAffine U ↔ ∀ p, U p = ∑ z : Z, U (.single z) * p.weights z := by
  let F := StdSimplex.affineMapMk (R := ℝ) (fun z : Z => U (.single z))
  have hF : LotteryAffine F := affineMk _
  have hsum (p : StdSimplex ℝ Z) : F p = ∑ z : Z, U (.single z) * p.weights z :=
    affineMkScore _ p
  constructor
  · intro hu p
    rw [← hsum]
    apply allLotteries {q | U q = F q} _ _ p
    · intro z
      exact (StdSimplex.affineMapMk_single (R := ℝ) (fun i : Z => U (.single i)) z).symm
    · intro a b ha hb hab q hq r hr
      change U q = F q at hq
      change U r = F r at hr
      change U _ = F _
      rw [hu a b ha hb hab, hF a b ha hb hab, hq, hr]
  · intro h
    have he : U = ⇑F := funext fun p => (h p).trans (hsum p).symm
    rw [he]
    exact hF

/-- An affine representation and a Bernoulli index give exactly the same
notion of representability. -/
theorem affineRepresentationIffExpectedUtility [Fintype Z]
    (R : StdSimplex ℝ Z → StdSimplex ℝ Z → Prop) :
    (∃ U, LotteryAffine U ∧ ∀ p q, R p q ↔ U q ≤ U p) ↔
    (∃ u : Z → ℝ, ∀ p q, R p q ↔ (∑ z : Z, u z * q.weights z) ≤
      ∑ z : Z, u z * p.weights z) := by
  constructor
  · rintro ⟨U, hu, hr⟩
    refine ⟨fun z => U (.single z), fun p q => ?_⟩
    have h := (affineFunctionsOnLotteries U).mp hu
    rw [hr, h q, h p]
  · rintro ⟨u, hr⟩
    refine ⟨StdSimplex.affineMapMk (R := ℝ) u, affineMk u, fun p q => ?_⟩
    rw [affineMkScore, affineMkScore, hr]

/-- Every affine score lies between its worst and best prize scores. -/
private theorem lotteryBounds [Fintype Z] [Nonempty Z] {U : StdSimplex ℝ Z → ℝ}
    (hu : LotteryAffine U) :
    ∃ l h : StdSimplex ℝ Z, ∀ p, U l ≤ U p ∧ U p ≤ U h := by
  obtain ⟨l, _, hl⟩ := Finset.exists_min_image Finset.univ (fun z : Z => U (.single z))
    Finset.univ_nonempty
  obtain ⟨h, _, hh⟩ := Finset.exists_max_image Finset.univ (fun z : Z => U (.single z))
    Finset.univ_nonempty
  refine ⟨.single l, .single h, fun p => ?_⟩
  apply allLotteries {q | U (.single l) ≤ U q ∧ U q ≤ U (.single h)} _ _ p
  · exact fun z => ⟨hl z (Finset.mem_univ _), hh z (Finset.mem_univ _)⟩
  · intro a b ha hb hab p hp q hq
    change U (.single l) ≤ U p ∧ U p ≤ U (.single h) at hp
    change U (.single l) ≤ U q ∧ U q ≤ U (.single h) at hq
    change U (.single l) ≤ U _ ∧ U _ ≤ U (.single h)
    rw [hu a b ha hb hab]
    constructor
    · simpa only [← add_mul, hab, one_mul] using
        add_le_add (mul_le_mul_of_nonneg_left hp.1 ha) (mul_le_mul_of_nonneg_left hq.1 hb)
    · simpa only [← add_mul, hab, one_mul] using
        add_le_add (mul_le_mul_of_nonneg_left hp.2 ha) (mul_le_mul_of_nonneg_left hq.2 hb)

/-- One scale and one intercept work on every lottery and on every prize.
Complete indifference is included. -/
theorem affineLotteryUniqueness [Fintype Z] [Nonempty Z] {U V : StdSimplex ℝ Z → ℝ}
    (hu : LotteryAffine U) (hv : LotteryAffine V)
    (hs : ∀ p q, U p ≤ U q ↔ V p ≤ V q) :
    ∃ a b : ℝ, 0 < a ∧ (∀ p, V p = a * U p + b) ∧
      ∀ z, V (.single z) = a * U (.single z) + b := by
  have tie {p q} (e : U p = U q) : V p = V q :=
    le_antisymm ((hs p q).mp e.le) ((hs q p).mp e.ge)
  obtain ⟨l, h, bound⟩ := lotteryBounds hu
  suffices ∃ a b : ℝ, 0 < a ∧ ∀ p, V p = a * U p + b by
    obtain ⟨a, b, ha, he⟩ := this
    exact ⟨a, b, ha, he, fun z => he (.single z)⟩
  rcases (bound h).1.eq_or_lt with he | hlt
  · refine ⟨1, V l - U l, zero_lt_one, fun p => ?_⟩
    have hp := le_antisymm ((bound p).2.trans he.ge) (bound p).1
    rw [tie hp, hp]
    ring
  have hlt' : V l < V h := lt_of_not_ge fun hvl => hlt.not_ge ((hs h l).mpr hvl)
  let a := (V h - V l) / (U h - U l)
  have hd : 0 < U h - U l := sub_pos.mpr hlt
  have ha : 0 < a := div_pos (sub_pos.mpr hlt') hd
  have hslope : a * (U h - U l) = V h - V l := div_mul_cancel₀ _ hd.ne'
  refine ⟨a, V l - a * U l, ha, fun p => ?_⟩
  let t := (U p - U l) / (U h - U l)
  have ht : 0 ≤ t := div_nonneg (sub_nonneg.mpr (bound p).1) hd.le
  have ht' : 0 ≤ 1 - t := sub_nonneg.mpr ((div_le_one hd).mpr
    (sub_le_sub (bound p).2 (le_refl (U l))))
  have hsum : t + (1 - t) = 1 := by ring
  have hid : t * (U h - U l) = U p - U l := div_mul_cancel₀ _ hd.ne'
  have hm : U p = U (convexCombPair t (1 - t) ht ht' hsum h l) := by
    rw [hu t (1 - t) ht ht' hsum]
    linarith only [hid]
  rw [tie hm, hv t (1 - t) ht ht' hsum]
  linarith only [congrArg (fun x => a * x) hid, congrArg (fun x => t * x) hslope]

/-- A common mixing probability ranges over the unit interval. -/
noncomputable def lotteryMix (a : Set.Icc (0 : ℝ) 1) (p q : StdSimplex ℝ Z) :=
  convexCombPair a.val (1 - a.val) a.property.1 (sub_nonneg.mpr a.property.2)
    (by ring) p q

/-- Independence includes the weight one and excludes zero. -/
def LotteryIndependence (R : StdSimplex ℝ Z → StdSimplex ℝ Z → Prop) : Prop :=
  ∀ p q r, ∀ a : Set.Icc (0 : ℝ) 1, 0 < a.val →
    (R p q ↔ R (lotteryMix a p r) (lotteryMix a q r))

/-- The two strict comparison sets must be open in the weight interval. -/
def LotteryContinuity (R : StdSimplex ℝ Z → StdSimplex ℝ Z → Prop) : Prop :=
  ∀ p q r, IsOpen {a | R (lotteryMix a p r) q ∧ ¬ R q (lotteryMix a p r)} ∧
    IsOpen {a | R q (lotteryMix a p r) ∧ ¬ R (lotteryMix a p r) q}

/-- The necessity direction of finite expected utility. -/
theorem expectedUtilityImplications [Fintype Z] (R : StdSimplex ℝ Z → StdSimplex ℝ Z → Prop)
    (u : Z → ℝ) (hr : ∀ p q, R p q ↔ (∑ z : Z, u z * q.weights z) ≤
      ∑ z : Z, u z * p.weights z) : LotteryIndependence R ∧ LotteryContinuity R := by
  let U := StdSimplex.affineMapMk (R := ℝ) u
  have hsum (p : StdSimplex ℝ Z) : U p = ∑ z : Z, u z * p.weights z :=
    affineMkScore u p
  have repr (p q) : R p q ↔ U q ≤ U p := by rw [hsum, hsum, hr]
  have hm (a : Set.Icc (0 : ℝ) 1) (p q : StdSimplex ℝ Z) :
      U (lotteryMix a p q) = a.val * U p + (1 - a.val) * U q :=
    affineMk u _ _ _ _ _ p q
  constructor
  · intro p q r a ha
    rw [repr, repr, hm, hm, add_le_add_iff_right, mul_le_mul_iff_right₀ ha]
  · intro p q r
    have hc : Continuous (fun a : Set.Icc (0 : ℝ) 1 => U (lotteryMix a p r)) := by
      simp only [hm]
      exact (continuous_subtype_val.mul continuous_const).add
        ((continuous_const.sub continuous_subtype_val).mul continuous_const)
    simp only [repr, ← lt_iff_le_not_ge]
    exact ⟨isOpen_lt continuous_const hc, isOpen_lt hc continuous_const⟩

end Textbook
