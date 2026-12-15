import Textbook.Comparisons
import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.Data.EReal.BigOperators
import Mathlib.Order.Interval.Set.Pi

/-!
# Chapter 9. What prices reveal about a production set

Production plans are signed commodity bundles. The extended real supremum
allows unbounded profit and never presumes an optimizer. The efficiency
argument uses the chapter assumption of at least one commodity.
-/

namespace Textbook
namespace Technology

open MathEconLib.RevealedPreference

variable {L : ℕ} {Y Z : Set (Bundle L)} {y p q : Bundle L}

/-- Net output can be discarded and inputs can be wasted. -/
def FreeDisposal (Y : Set (Bundle L)) : Prop :=
  ∀ ⦃y z⦄, y ∈ Y → z ≤ y → z ∈ Y

noncomputable def profit (Y : Set (Bundle L)) (p : Bundle L) : EReal :=
  ⨆ y ∈ Y, (dot p y : EReal)

def supply (Y : Set (Bundle L)) (p : Bundle L) : Set (Bundle L) :=
  {y | y ∈ Y ∧ ∀ z ∈ Y, dot p z ≤ dot p y}

def Efficient (Y : Set (Bundle L)) (y : Bundle L) : Prop :=
  y ∈ Y ∧ ∀ z ∈ Y, ¬ StrictDominates z y

theorem value_le_profit (p : Bundle L) (hy : y ∈ Y) :
    (dot p y : EReal) ≤ profit Y p :=
  le_iSup₂ (f := fun z (_ : z ∈ Y) => (dot p z : EReal)) y hy

theorem profit_of_supply (hy : y ∈ supply Y p) : profit Y p = (dot p y : EReal) :=
  le_antisymm (iSup₂_le fun z hz => EReal.coe_le_coe_iff.mpr (hy.2 z hz))
    (value_le_profit p hy.1)

/-- A larger feasible set raises the supremum at every price, even if
one of the suprema is infinite. -/
theorem profit_monotone (h : Y ⊆ Z) (p : Bundle L) : profit Y p ≤ profit Z p :=
  iSup₂_le fun _ hy => value_le_profit p (h hy)

/-- The supremum of linear profit schedules is convex, without any
attainment hypothesis. In fact the same bound holds for every positive
linear combination of price vectors. -/
theorem profit_sublinear (Y : Set (Bundle L)) (p q : Bundle L)
    {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) :
    profit Y (a • p + b • q) ≤ (a : EReal) * profit Y p + (b : EReal) * profit Y q := by
  refine iSup₂_le fun x hx => ?_
  simp only [dot, add_dotProduct, smul_dotProduct, smul_eq_mul, EReal.coe_add, EReal.coe_mul]
  exact add_le_add (mul_le_mul_of_nonneg_left (value_le_profit p hx) (EReal.coe_nonneg.mpr ha))
    (mul_le_mul_of_nonneg_left (value_le_profit q hx) (EReal.coe_nonneg.mpr hb))

private theorem profit_scale_le (Y : Set (Bundle L)) (p : Bundle L)
    {a : ℝ} (ha : 0 < a) : profit Y (a • p) ≤ (a : EReal) * profit Y p := by
  refine iSup₂_le fun x hx => ?_
  simp only [dot, smul_dotProduct, smul_eq_mul, EReal.coe_mul]
  exact mul_le_mul_of_nonneg_left (value_le_profit p hx) (EReal.coe_nonneg.mpr ha.le)

/-- Positive changes of price units scale even an unbounded supremum. -/
theorem technology_profit_homogeneous (Y : Set (Bundle L)) (p : Bundle L)
    {a : ℝ} (ha : 0 < a) : profit Y (a • p) = (a : EReal) * profit Y p := by
  refine le_antisymm (profit_scale_le Y p ha) ?_
  have h := mul_le_mul_of_nonneg_left (profit_scale_le Y (a • p) (inv_pos.mpr ha))
    (EReal.coe_nonneg.mpr ha.le)
  rwa [inv_smul_smul₀ ha.ne', ← mul_assoc, ← EReal.coe_mul, mul_inv_cancel₀ ha.ne',
    EReal.coe_one, one_mul] at h

theorem supply_homogeneous (Y : Set (Bundle L)) (p : Bundle L)
    {a : ℝ} (ha : 0 < a) : supply Y (a • p) = supply Y p := by
  ext x
  simp only [supply, Set.mem_ofPred_eq, dot, smul_dotProduct, smul_eq_mul,
    mul_le_mul_iff_right₀ ha]

theorem supply_convex (hY : Convex ℝ Y) (p : Bundle L) : Convex ℝ (supply Y p) := by
  intro x hx z hz a b ha hb hab
  refine ⟨hY hx.1 hz.1 ha hb hab, fun w hw => ?_⟩
  calc
    dot p w = a * dot p w + b * dot p w := by rw [← add_mul, hab, one_mul]
    _ ≤ a * dot p x + b * dot p z := add_le_add (mul_le_mul_of_nonneg_left (hx.2 w hw) ha)
      (mul_le_mul_of_nonneg_left (hz.2 w hw) hb)
    _ = dot p (a • x + b • z) := by
      simp only [dot, dotProduct_add, dotProduct_smul, smul_eq_mul]

/-- Read the separating functional as a vector of commodity prices. -/
private theorem coordinates (f : StrongDual ℝ (Bundle L)) :
    ∃ p : Bundle L, ∀ x, dot p x = f x := by
  refine ⟨fun i => f (Pi.single i 1), fun x => ?_⟩
  have decomp : ∑ i, x i • (Pi.single i 1 : Bundle L) = x := by
    funext j
    simp [Finset.sum_apply, Pi.single_apply]
  conv_rhs => rw [← decomp, map_sum]
  simp only [dot, dotProduct, map_smul, smul_eq_mul, mul_comm]

/-- At a negative price, discarding enough of that coordinate would
violate the putative common upper bound. -/
private theorem nonnegative_of_bound (hne : Y.Nonempty) (hd : FreeDisposal Y)
    {b : ℝ} (hb : ∀ z ∈ Y, dot p z < b) : Nonnegative p := by
  obtain ⟨v, hv⟩ := hne
  intro i
  by_contra! hi
  let t := (b - dot p v) / (-p i)
  have ht : 0 < t := div_pos (sub_pos.mpr (hb v hv)) (neg_pos.mpr hi)
  have ht' : 0 ≤ (Pi.single i t : Bundle L) := Pi.single_nonneg.mpr ht.le
  have hz := hb _ (hd hv (sub_le_self v ht'))
  rw [dot_sub, dot, dot, dotProduct_single] at hz
  have he : t * (-p i) = b - dotProduct p v :=
    div_mul_cancel₀ _ (ne_of_gt (neg_pos.mpr hi))
  linarith

/-- Every excluded plan violates a finite bound in a nonnegative price
direction. Some other directions may give infinite profit. -/
theorem technology_recovery (hne : Y.Nonempty) (hc : IsClosed Y)
    (hv : Convex ℝ Y) (hd : FreeDisposal Y) :
    Y = ⋂ p : Bundle L, ⋂ (_ : Nonnegative p), {x | (dot p x : EReal) ≤ profit Y p} := by
  ext x
  simp only [Set.mem_iInter, Set.mem_ofPred_eq]
  refine ⟨fun hx p _ => value_le_profit p hx, fun h => ?_⟩
  by_contra hx
  obtain ⟨f, b, hb, hx'⟩ := geometric_hahn_banach_closed_point hv hc hx
  obtain ⟨p, hp⟩ := coordinates f
  have bound : ∀ z ∈ Y, dot p z < b := fun z hz => (hp z).trans_lt (hb z hz)
  have upper : profit Y p ≤ (b : EReal) :=
    iSup₂_le fun z hz => EReal.coe_le_coe_iff.mpr (bound z hz).le
  have hle := EReal.coe_le_coe_iff.mp ((h p (nonnegative_of_bound hne hd bound)).trans upper)
  exact hx'.not_ge ((hp x).symm.trans_le hle)

/-- Only the technology on the right must be recoverable. -/
theorem productivity_ordering (hne : Z.Nonempty) (hc : IsClosed Z)
    (hv : Convex ℝ Z) (hd : FreeDisposal Z) :
    Y ⊆ Z ↔ ∀ p, Nonnegative p → profit Y p ≤ profit Z p := by
  refine ⟨fun h p _ => profit_monotone h p, fun h x hx => ?_⟩
  rw [technology_recovery hne hc hv hd]
  exact Set.mem_iInter.mpr fun p => Set.mem_iInter.mpr fun hp =>
    (value_le_profit p hx).trans (h p hp)

/-- Strictly positive prices reward every strict commodity improvement. -/
theorem efficient_supply (hp : ∀ i, 0 < p i) (hy : y ∈ supply Y p) :
    Efficient Y y :=
  ⟨hy.1, fun z hz hz' => (dot_strictlyIncreasing_of_pos hp hz').not_ge (hy.2 z hz)⟩

/-- Even on the recoverable class, equal profits at a strictly positive
observed price need not imply inclusion. Each frontier has a different
commodity at that price. -/
theorem observed_price_insufficient :
    ∃ Y Z : Set (Bundle 2),
      (Y.Nonempty ∧ IsClosed Y ∧ Convex ℝ Y ∧ FreeDisposal Y) ∧
      (Z.Nonempty ∧ IsClosed Z ∧ Convex ℝ Z ∧ FreeDisposal Z) ∧
      profit Y ![1,1] = profit Z ![1,1] ∧ ¬ Y ⊆ Z := by
  have hbox (x : Bundle 2) :
      (Set.Iic x).Nonempty ∧ IsClosed (Set.Iic x) ∧
      Convex ℝ (Set.Iic x) ∧ FreeDisposal (Set.Iic x) :=
    ⟨⟨x, Set.self_mem_Iic⟩, isClosed_Iic, convex_Iic x, fun _ _ hv h => le_trans h hv⟩
  have hmax (x : Bundle 2) : x ∈ supply (Set.Iic x) ![1,1] := by
    refine ⟨Set.self_mem_Iic, fun v hv => ?_⟩
    change v ≤ x at hv
    simp only [dot, dotProduct, Fin.sum_univ_two, Matrix.cons_val_zero,
      Matrix.cons_val_one, one_mul]
    exact add_le_add (hv 0) (hv 1)
  refine ⟨_, _, hbox ![1,0], hbox ![0,1], ?_, ?_⟩
  · rw [profit_of_supply (hmax _), profit_of_supply (hmax ![0,1])]
    simp [dot, dotProduct, Fin.sum_univ_two]
  · intro hs
    have hle : (![1,0] : Bundle 2) ≤ ![0,1] := hs Set.self_mem_Iic
    exact zero_lt_one.not_ge (show (1 : ℝ) ≤ 0 from hle 0)

/-- Separate the upper orthant at the candidate plan from the technology.
The argument only needs convexity, even without free disposal or closure. -/
theorem supporting_price_weak (hv : Convex ℝ Y) (hy : y ∈ Y)
    (weak : ∀ z ∈ Y, ¬ ∀ k, y k < z k) :
    ∃ p : Bundle L, p ≠ 0 ∧ Nonnegative p ∧ y ∈ supply Y p := by
  have hbox : interior (Set.Ici y) = Set.univ.pi (fun i => Set.Ioi (y i)) := by
    rw [← Set.pi_univ_Ici y, interior_pi_set Set.finite_univ]
    simp only [interior_Ici]
  have hne : (interior (Set.Ici y)).Nonempty := by
    rw [hbox]
    exact ⟨fun i => y i + 1, fun i _ => lt_add_one (y i)⟩
  have hdisj : Disjoint (interior (Set.Ici y)) Y := by
    rw [hbox]
    exact Set.disjoint_left.mpr fun z hz hzY => weak z hzY fun k => hz k trivial
  obtain ⟨f, b, hf, hlo, hhi⟩ :=
    geometric_hahn_banach_of_nonempty_interior (convex_Ici y) hv hdisj hne ⟨y, hy⟩
  obtain ⟨p, hp⟩ := coordinates (-f)
  have ordered (v z : Bundle L) (hv' : v ∈ Set.Ici y) (hz : z ∈ Y) :
      dot p z ≤ dot p v := by
    rw [hp, hp]
    exact neg_le_neg ((hlo v hv').trans (hhi z hz))
  refine ⟨p, ?_, ?_, hy, ?_⟩
  · intro he
    apply hf
    apply ContinuousLinearMap.ext
    intro x
    simpa [he] using (hp x).symm
  · intro i
    have he : y ≤ y + (Pi.single i 1 : Bundle L) :=
      le_add_of_nonneg_right (Pi.single_nonneg.mpr zero_le_one)
    have hle := ordered _ y he hy
    rw [dot, dot, dotProduct_add, dotProduct_single, mul_one] at hle
    linarith
  · intro z hz
    exact ordered y z Set.self_mem_Ici hz

/-- Chapter 9 only needs the usual efficient plan version. -/
theorem supporting_price (hL : 0 < L) (hv : Convex ℝ Y) (hy : Efficient Y y) :
    ∃ p : Bundle L, p ≠ 0 ∧ Nonnegative p ∧ y ∈ supply Y p :=
  supporting_price_weak hv hy.1 fun z hz h =>
    hy.2 z hz ⟨fun i => (h i).le,fun e => (h ⟨0,hL⟩).ne (congrFun e.symm _)⟩

variable {J : Type*} [Fintype J]

/-- A Minkowski sum consists of sums of independent feasible choices. -/
def aggregate (F : J → Set (Bundle L)) : Set (Bundle L) :=
  {z | ∃ x : J → Bundle L, (∀ j, x j ∈ F j) ∧ ∑ j, x j = z}

/-- Aggregation of supply holds even if one of the sets of maximizers
is empty. A strictly suboptimal component would lower total profit. -/
theorem aggregation_of_supply (F : J → Set (Bundle L)) (p : Bundle L) :
    supply (aggregate F) p = aggregate (fun j => supply (F j) p) := by
  ext z
  constructor
  · rintro ⟨⟨w, hw, rfl⟩, hmax⟩
    have each := (profitAggregation p F w hw).mp (fun x hx => hmax _ ⟨x, hx, rfl⟩)
    exact ⟨w, fun i => ⟨hw i, each i⟩, rfl⟩
  · rintro ⟨w, hw, rfl⟩
    have feasible (i : J) := (hw i).1
    refine ⟨⟨w, feasible, rfl⟩, ?_⟩
    rintro _ ⟨x, hx, rfl⟩
    exact (profitAggregation p F w feasible).mpr (fun i => (hw i).2) x hx

/-- With attainment at the common price, the aggregate supremum is
the sum of the individual profits. The supply identity includes ties. -/
theorem aggregation_of_profit_and_supply (F : J → Set (Bundle L))
    (h : ∀ j, (supply (F j) p).Nonempty) :
    profit (aggregate F) p = ∑ j, profit (F j) p ∧
    supply (aggregate F) p = aggregate (fun j => supply (F j) p) := by
  obtain ⟨x, hx⟩ := Classical.axiomOfChoice h
  have hsum : ∑ i, x i ∈ supply (aggregate F) p := by
    rw [aggregation_of_supply]
    exact ⟨x, hx, rfl⟩
  refine ⟨?_, aggregation_of_supply F p⟩
  rw [profit_of_supply hsum, dot, dotProduct_sum, EReal.coe_finsetSum]
  exact Finset.sum_congr rfl fun j _ => (profit_of_supply (hx j)).symm

/-- The law of supply requires neither differentiability nor convexity. -/
theorem law_of_supply {z : Bundle L} (hy : y ∈ supply Y p) (hz : z ∈ supply Y q) :
    0 ≤ dot (p - q) (y - z) := by
  rw [dot_sub]
  simp only [dot, sub_dotProduct]
  have h₁ := hy.2 z hz.1
  have h₂ := hz.2 y hy.1
  simp only [dot] at h₁ h₂
  linarith

end Technology
end Textbook
