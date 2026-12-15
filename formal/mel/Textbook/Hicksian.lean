import Textbook.Duality
import Mathlib.Topology.Order.Compact
import Mathlib.Analysis.Convex.Quasiconvex

/-!
# Chapters 1 and 2. Demand, indirect utility and expenditure

The utility function is continuous only on the consumption set. A feasible
bundle caps the cost of the search for a Hicksian minimizer. The same
compact budget argument then gives both existence theorems.

Indirect utility and expenditure below are the supremum and infimum of
the actual feasible values. We use them only where the optimum exists.
-/

namespace Textbook.Consumer

open MathEconLib.RevealedPreference

variable {L : ℕ} {u : Utility L} {p q x y : Bundle L} {w v : ℝ}

def budget (p : Bundle L) (w : ℝ) : Set (Bundle L) :=
  {x | Nonnegative x ∧ dot p x ≤ w}

def target (u : Utility L) (v : ℝ) : Set (Bundle L) :=
  {x | Nonnegative x ∧ v ≤ u x}

noncomputable def indirect (u : Utility L) (p : Bundle L) (w : ℝ) : ℝ :=
  sSup (u '' budget p w)

noncomputable def outlay (u : Utility L) (p : Bundle L) (v : ℝ) : ℝ :=
  sInf (dot p '' target u v)

private theorem orthant_closed : IsClosed {x : Bundle L | Nonnegative x} :=
  isClosed_Ici (a := (0 : Bundle L))

private theorem target_closed (hu : ContinuousOn u {x | Nonnegative x}) (v : ℝ) :
    IsClosed (target u v) :=
  hu.preimage_isClosed_of_isClosed orthant_closed (isClosed_Ici (a := v))

/-- The cost of each coordinate is bounded by total spending. -/
theorem compact_budget (hp : ∀ i, 0 < p i) (w : ℝ) : IsCompact (budget p w) := by
  have hcl : IsClosed (budget p w) :=
    orthant_closed.inter (isClosed_le (continuous_dot p) (continuous_const (y := w)))
  refine (isCompact_Icc (a := (0 : Bundle L)) (b := fun i => w / p i)).of_isClosed_subset hcl ?_
  intro z hz
  refine ⟨hz.1, fun i => (le_div_iff₀ (hp i)).mpr ?_⟩
  rw [mul_comm]
  exact (Finset.single_le_sum (f := fun j => p j * z j)
    (fun j _ => mul_nonneg (hp j).le (hz.1 j)) (Finset.mem_univ i)).trans hz.2

private theorem affordable_target (hu : ContinuousOn u {x | Nonnegative x})
    (hp : ∀ i, 0 < p i) (w v : ℝ) :
    IsCompact (budget p w ∩ target u v) :=
  (compact_budget hp w).inter_right (target_closed hu v)

/-- This includes zero wealth and allows ties. -/
theorem marshallian_existence (hu : ContinuousOn u {x | Nonnegative x})
    (hp : ∀ i, 0 < p i) (hw : 0 ≤ w) :
    {x | Marshallian u p w x}.Nonempty ∧ IsCompact {x | Marshallian u p w x} := by
  have zero : (0 : Bundle L) ∈ budget p w := ⟨fun _ => le_rfl, by simpa using hw⟩
  have hc : ContinuousOn u (budget p w) := hu.mono (fun _ h => h.1)
  obtain ⟨z, hz, hmax⟩ := (compact_budget hp w).exists_isMaxOn ⟨0, zero⟩ hc
  refine ⟨⟨z, hz.1, hz.2, fun _ h1 h2 => hmax ⟨h1, h2⟩⟩, ?_⟩
  have eq : {x | Marshallian u p w x} = budget p w ∩ target u (u z) := by
    ext x
    exact ⟨fun h => ⟨⟨h.1, h.2.1⟩, h.1, h.2.2 z hz.1 hz.2⟩,
      fun h => ⟨h.1.1, h.1.2, fun _ h1 h2 => (hmax ⟨h1,h2⟩).trans h.2.2⟩⟩
  rw [eq]
  exact affordable_target hu hp _ _

/-- One feasible bundle suffices even when the whole upper contour is unbounded. -/
theorem hicksian_existence (hu : ContinuousOn u {x | Nonnegative x})
    (hp : ∀ i, 0 < p i) (ht : (target u v).Nonempty) :
    {x | Hicksian u p v x}.Nonempty ∧ IsCompact {x | Hicksian u p v x} := by
  obtain ⟨z, hz⟩ := ht
  have hne : (budget p (dot p z) ∩ target u v).Nonempty :=
    ⟨z, ⟨hz.1, le_rfl⟩, hz⟩
  obtain ⟨a, ha, hmin⟩ := (affordable_target hu hp _ _).exists_isMinOn hne
    (continuous_dot p).continuousOn
  have opt : Hicksian u p v a := by
    refine ⟨ha.2.1, ha.2.2, fun b hb hbu => ?_⟩
    rcases le_total (dot p b) (dot p z) with h | h
    · exact hmin ⟨⟨hb,h⟩, hb,hbu⟩
    · exact ha.1.2.trans h
  refine ⟨⟨a, opt⟩, ?_⟩
  have eq : {x | Hicksian u p v x} = budget p (dot p a) ∩ target u v := by
    ext x
    exact ⟨fun h => ⟨⟨h.1, h.2.2 a opt.1 opt.2.1⟩, h.1, h.2.1⟩,
      fun h => ⟨h.1.1, h.2.2, fun b hb hbu => h.1.2.trans (opt.2.2 b hb hbu)⟩⟩
  rw [eq]
  exact affordable_target hu hp _ _

theorem indirect_eq (hx : Marshallian u p w x) : indirect u p w = u x := by
  apply IsGreatest.csSup_eq
  refine ⟨⟨x, ⟨hx.1,hx.2.1⟩, rfl⟩, ?_⟩
  rintro _ ⟨y, hy, rfl⟩
  exact hx.2.2 y hy.1 hy.2

theorem outlay_eq (hx : Hicksian u p v x) : outlay u p v = dot p x := by
  apply IsLeast.csInf_eq
  refine ⟨⟨x, ⟨hx.1,hx.2.1⟩, rfl⟩, ?_⟩
  rintro _ ⟨y, hy, rfl⟩
  exact hx.2.2 y hy.1 hy.2

/-- Every utility maximizer has the same utility. Every minimizer at that
utility costs no more than an original maximizer. -/
theorem duality_at_wealth (hn : LocallyNonsatiated u) (hx : Marshallian u p w x) :
    {y | Hicksian u p (indirect u p w) y} = {y | Marshallian u p w y} ∧
    outlay u p (indirect u p w) = w := by
  obtain ⟨hh, he⟩ := marshallian_to_hicksian hn hx
  rw [indirect_eq hx, outlay_eq hh]
  refine ⟨?_, he⟩
  ext y
  constructor
  · intro hy
    exact ⟨hy.1, (hy.2.2 x hx.1 le_rfl).trans he.le,
      fun b hb hb' => (hx.2.2 b hb hb').trans hy.2.1⟩
  · intro hy
    rw [← indirect_eq hx, indirect_eq hy]
    exact (marshallian_to_hicksian hn hy).1

/-- The demand identities are equalities of sets, including all ties.
A target above the utility of zero has strictly positive expenditure. -/
theorem consumer_duality (hu : ContinuousOn u {x | Nonnegative x})
    (hn : LocallyNonsatiated u) (hp : ∀ i, 0 < p i) (hw : 0 < w)
    (ht : (target u v).Nonempty) (hv : u 0 < v) :
    {x | Hicksian u p (indirect u p w) x} = {x | Marshallian u p w x} ∧
    {x | Marshallian u p (outlay u p v) x} = {x | Hicksian u p v x} ∧
    indirect u p (outlay u p v) = v ∧ outlay u p (indirect u p w) = w ∧
    0 < outlay u p v := by
  obtain ⟨x, hx⟩ := (marshallian_existence hu hp hw.le).1
  obtain ⟨a, ha⟩ := (hicksian_existence hu hp ht).1
  obtain ⟨hm, he⟩ := hicksian_to_marshallian hu hp hv ha
  have hh := duality_at_wealth hn hx
  rw [outlay_eq ha, indirect_eq hm, he]
  have eq := (duality_at_wealth hn hm).1
  rw [indirect_eq hm, he] at eq
  refine ⟨hh.1, eq.symm, rfl, hh.2, ?_⟩
  have hne : a ≠ 0 := fun e => hv.ne ((congrArg u e).symm.trans he)
  simpa using dot_strictlyIncreasing_of_pos hp (x := a) (z := 0) ⟨ha.1, hne⟩

/-- Strictly convex preferences in utility form. Only the midpoint case
for bundles delivering the same utility will be needed. -/
def StrictPreferences (u : Utility L) : Prop :=
  ∀ x y : Bundle L, Nonnegative x → Nonnegative y → x ≠ y →
    ∀ a b : ℝ, 0 < a → 0 < b → a + b = 1 →
      min (u x) (u y) < u (a • x + b • y)

theorem marshallian_scale (u : Utility L) (p : Bundle L) (w : ℝ)
    {a : ℝ} (ha : 0 < a) :
    {x | Marshallian u (a • p) (a * w) x} = {x | Marshallian u p w x} := by
  ext x
  simp only [Marshallian, Set.mem_ofPred_eq, dot, smul_dotProduct, smul_eq_mul,
    mul_le_mul_iff_right₀ ha]

theorem hicksian_scale (u : Utility L) (p : Bundle L) (v : ℝ)
    {a : ℝ} (ha : 0 < a) :
    {x | Hicksian u (a • p) v x} = {x | Hicksian u p v x} := by
  ext x
  simp only [Hicksian, Set.mem_ofPred_eq, dot, smul_dotProduct, smul_eq_mul,
    mul_le_mul_iff_right₀ ha]

theorem budget_convex (p : Bundle L) (w : ℝ) : Convex ℝ (budget p w) := by
  intro x hx y hy a b ha hb hab
  refine ⟨fun i => add_nonneg (mul_nonneg ha (hx.1 i)) (mul_nonneg hb (hy.1 i)), ?_⟩
  calc
    dot p (a • x + b • y) = a * dot p x + b * dot p y := by
      simp only [dot, dotProduct_add, dotProduct_smul, smul_eq_mul]
    _ ≤ a * w + b * w := add_le_add (mul_le_mul_of_nonneg_left hx.2 ha)
      (mul_le_mul_of_nonneg_left hy.2 hb)
    _ = w := by rw [← add_mul, hab, one_mul]

theorem marshallian_convex (hq : QuasiconcaveOn ℝ {x | Nonnegative x} u)
    (p : Bundle L) (w : ℝ) : Convex ℝ {x | Marshallian u p w x} := by
  intro x hx y hy a b ha hb hab
  have h := budget_convex p w (show x ∈ budget p w from ⟨hx.1,hx.2.1⟩)
    (show y ∈ budget p w from ⟨hy.1,hy.2.1⟩) ha hb hab
  refine ⟨h.1, h.2, fun z hz hz' => ?_⟩
  exact (hq (u z) ⟨hx.1, hx.2.2 z hz hz'⟩ ⟨hy.1, hy.2.2 z hz hz'⟩ ha hb hab).2

theorem marshallian_unique (hu : ContinuousOn u {x | Nonnegative x})
    (hp : ∀ i, 0 < p i) (hw : 0 ≤ w) (hs : StrictPreferences u) :
    ∃! x, Marshallian u p w x := by
  obtain ⟨x, hx⟩ := (marshallian_existence hu hp hw).1
  refine ⟨x, hx, fun y hy => ?_⟩
  by_contra hne
  have half : 0 < (1:ℝ)/2 := half_pos zero_lt_one
  have pair : (1:ℝ)/2 + 1/2 = 1 := add_halves _
  have hm := budget_convex p w (show y ∈ budget p w from ⟨hy.1,hy.2.1⟩)
    (show x ∈ budget p w from ⟨hx.1,hx.2.1⟩) half.le half.le pair
  have hi := hs y x hy.1 hx.1 hne _ _ half half pair
  exact hi.not_ge (le_min (hy.2.2 _ hm.1 hm.2) (hx.2.2 _ hm.1 hm.2))

/-- All conclusions for Hicksian demand. The target binds and the shape
properties follow from equality with Marshallian demand at minimum cost. -/
theorem hicksian_demand (hu : ContinuousOn u {x | Nonnegative x})
    (hn : LocallyNonsatiated u) (hp : ∀ i, 0 < p i)
    (ht : (target u v).Nonempty) (hv : u 0 < v) :
    {x | Hicksian u p v x}.Nonempty ∧ IsCompact {x | Hicksian u p v x} ∧
    (∀ a : ℝ, 0 < a → {x | Hicksian u (a • p) v x} = {x | Hicksian u p v x}) ∧
    (∀ x, Hicksian u p v x → u x = v) ∧
    (QuasiconcaveOn ℝ {x | Nonnegative x} u → Convex ℝ {x | Hicksian u p v x}) ∧
    (StrictPreferences u → ∃! x, Hicksian u p v x) := by
  obtain ⟨hne, hc⟩ := hicksian_existence hu hp ht
  obtain ⟨_, eq, _, _, hw⟩ := consumer_duality hu hn hp zero_lt_one ht hv
  refine ⟨hne, hc, fun _ ha => hicksian_scale _ _ _ ha,
    fun _ hx => (hicksian_to_marshallian hu hp hv hx).2, ?_, ?_⟩
  · intro hq
    rw [← eq]
    exact marshallian_convex hq _ _
  · intro hs
    obtain ⟨x, hx, huniq⟩ := marshallian_unique hu hp hw.le hs
    have iff (y : Bundle L) : Marshallian u p (outlay u p v) y ↔ Hicksian u p v y :=
      Set.ext_iff.mp eq y
    exact ⟨x, (iff x).mp hx, fun y hy => huniq y ((iff y).mpr hy)⟩

/-- Changing units leaves the budget unchanged. -/
theorem indirect_scale (u : Utility L) (p : Bundle L) (w : ℝ)
    {a : ℝ} (ha : 0 < a) : indirect u (a • p) (a * w) = indirect u p w := by
  have he : budget (a • p) (a * w) = budget p w := by
    ext x
    simp only [budget, Set.mem_ofPred_eq, dot, smul_dotProduct, smul_eq_mul,
      mul_le_mul_iff_right₀ ha]
  simp only [indirect, he]

theorem indirect_price (hu : ContinuousOn u {x | Nonnegative x})
    (hp : ∀ i, 0 < p i) (hw : 0 ≤ w) (hle : p ≤ q) :
    indirect u q w ≤ indirect u p w := by
  obtain ⟨x, hx⟩ := (marshallian_existence hu hp hw).1
  obtain ⟨y, hy⟩ := (marshallian_existence hu (fun i => (hp i).trans_le (hle i)) hw).1
  rw [indirect_eq hx, indirect_eq hy]
  have h : dot p y ≤ dot q y :=
    Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_right (hle i) (hy.1 i)
  exact hx.2.2 y hy.1 (h.trans hy.2.1)

theorem indirect_wealth (hu : ContinuousOn u {x | Nonnegative x})
    (hn : LocallyNonsatiated u) (hp : ∀ i, 0 < p i)
    {w' : ℝ} (hw : 0 ≤ w) (hlt : w < w') :
    indirect u p w < indirect u p w' := by
  obtain ⟨x, hx⟩ := (marshallian_existence hu hp hw).1
  obtain ⟨y, hy⟩ := (marshallian_existence hu hp (hw.trans hlt.le)).1
  rw [indirect_eq hx, indirect_eq hy]
  have ho : IsOpen {z | dot p z < w'} := isOpen_lt (continuous_dot p) continuous_const
  obtain ⟨z, hz, hz0, hbetter⟩ := hn x hx.1 _ ho (hx.2.1.trans_lt hlt)
  exact hbetter.trans_le (hy.2.2 z hz0 (le_of_lt hz))

private theorem mix_pos {a b s t : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hab : a + b = 1) (hs : 0 < s) (ht : 0 < t) : 0 < a * s + b * t := by
  rcases ha.eq_or_lt with he | hi
  · have h : 0 < b := by linarith
    exact add_pos_of_nonneg_of_pos (mul_nonneg ha hs.le) (mul_pos h ht)
  exact add_pos_of_pos_of_nonneg (mul_pos hi hs) (mul_nonneg hb ht.le)

/-- A bundle strictly above the utility bound costs strictly more than
wealth at both endpoints, hence also at their mixture. -/
theorem indirect_quasiconvex (hu : ContinuousOn u {x | Nonnegative x}) :
    QuasiconvexOn ℝ {z : Bundle L × ℝ | (∀ i, 0 < z.1 i) ∧ 0 < z.2}
      (fun z => indirect u z.1 z.2) := by
  intro r z hz t ht a b ha hb hab
  have hp : ∀ i, 0 < (a • z.1 + b • t.1) i :=
    fun i => mix_pos ha hb hab (hz.1.1 i) (ht.1.1 i)
  have hw := mix_pos ha hb hab hz.1.2 ht.1.2
  refine ⟨⟨hp, hw⟩, ?_⟩
  change indirect u (a • z.1 + b • t.1) (a * z.2 + b * t.2) ≤ r
  obtain ⟨x, hx⟩ := (marshallian_existence hu hp hw.le).1
  rw [indirect_eq hx]
  by_contra! hi
  have expensive (s : Bundle L × ℝ) (hs : (∀ i, 0 < s.1 i) ∧ 0 < s.2)
      (hr : indirect u s.1 s.2 ≤ r) : 0 < dot s.1 x - s.2 := by
    obtain ⟨y, hy⟩ := (marshallian_existence hu hs.1 hs.2.le).1
    rw [indirect_eq hy] at hr
    exact sub_pos.mpr (lt_of_not_ge fun h => hi.not_ge ((hy.2.2 x hx.1 h).trans hr))
  have pos := mix_pos ha hb hab (expensive z hz.1 hz.2) (expensive t ht.1 ht.2)
  have cost := hx.2.1
  simp only [dot, add_dotProduct, smul_dotProduct, smul_eq_mul] at cost pos
  linarith only [pos, cost]

end Textbook.Consumer
