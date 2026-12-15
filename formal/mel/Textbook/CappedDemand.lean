import Textbook.Prices
import Textbook.FreeGoods
import Mathlib.Analysis.Convex.Quasiconvex
import Mathlib.Topology.Order.Compact
import Mathlib.Topology.Maps.Proper.Basic

/-!
# Chapter 11. Consumer choice on the closed price simplex

The temporary box bounds the choice set even when some goods are free.
Strictly positive endowments keep wealth positive. This lets us test
optimality against strictly affordable bundles and recover all affordable
comparisons by continuity.
-/

namespace Textbook

open MathEconLib.RevealedPreference

variable {L : ℕ} {u : Utility L} {ω B p x y : Bundle L}

/-- Demand in the box with upper corner B and income from the endowment. -/
def capped (u : Utility L) (ω B p : Bundle L) : Set (Bundle L) :=
  {x | Nonnegative x ∧ x ≤ B ∧ dot p x ≤ dot p ω ∧
    ∀ a, Nonnegative a → a ≤ B → dot p a ≤ dot p ω → u a ≤ u x}

private def capBudget (ω B p : Bundle L) : Set (Bundle L) :=
  Set.Icc 0 B ∩ {x | dot p x ≤ dot p ω}

private theorem capBudget_compact (ω B p : Bundle L) : IsCompact (capBudget ω B p) :=
  isCompact_Icc.inter_right (isClosed_le (continuous_dot p) continuous_const)

theorem capped_nonempty (hu : Continuous u) (hw : Nonnegative ω)
    (hB : Nonnegative B) (hp : Nonnegative p) : (capped u ω B p).Nonempty := by
  have income : 0 ≤ dot p ω := Finset.sum_nonneg fun i _ => mul_nonneg (hp i) (hw i)
  have hz : (0 : Bundle L) ∈ capBudget ω B p :=
    ⟨⟨le_rfl, hB⟩, by simpa using income⟩
  obtain ⟨z, h, hmax⟩ := (capBudget_compact ω B p).exists_isMaxOn ⟨0, hz⟩ hu.continuousOn
  exact ⟨z, h.1.1, h.1.2, h.2, fun _ ha hb hc => hmax ⟨⟨ha, hb⟩, hc⟩⟩

theorem capped_compact (hu : Continuous u) (ω B p : Bundle L) : IsCompact (capped u ω B p) := by
  obtain h | ⟨x, hx⟩ := (capped u ω B p).eq_empty_or_nonempty
  · rw [h]
    exact isCompact_empty
  have eq : capped u ω B p = capBudget ω B p ∩ {z | u x ≤ u z} := by
    ext z
    exact ⟨fun h => ⟨⟨⟨h.1, h.2.1⟩, h.2.2.1⟩, h.2.2.2 x hx.1 hx.2.1 hx.2.2.1⟩,
      fun h => ⟨h.1.1.1, h.1.1.2, h.1.2,
        fun a ha hb hc => (hx.2.2.2 a ha hb hc).trans h.2⟩⟩
  rw [eq]
  exact (capBudget_compact ω B p).inter_right (isClosed_le continuous_const hu)

private theorem capBudget_convex (ω B p : Bundle L) : Convex ℝ (capBudget ω B p) := by
  intro x hx y hy a b ha hb hab
  refine ⟨(convex_Icc (𝕜 := ℝ) (0 : Bundle L) B) hx.1 hy.1 ha hb hab, ?_⟩
  change dot p (a • x + b • y) ≤ dot p ω
  rw [dot_add_smul]
  calc
    _ ≤ a * dot p ω + b * dot p ω := add_le_add (mul_le_mul_of_nonneg_left hx.2 ha)
      (mul_le_mul_of_nonneg_left hy.2 hb)
    _ = dot p ω := by rw [← add_mul, hab, one_mul]

private theorem capBudget_mem (hx : x ∈ capped u ω B p) : x ∈ capBudget ω B p :=
  ⟨⟨hx.1, hx.2.1⟩, hx.2.2.1⟩

theorem capped_convex (hq : QuasiconcaveOn ℝ {x | Nonnegative x} u) :
    Convex ℝ (capped u ω B p) := by
  intro x hx y hy a b ha hb hab
  have h := capBudget_convex ω B p (capBudget_mem hx) (capBudget_mem hy) ha hb hab
  refine ⟨h.1.1, h.1.2, h.2, fun z hz hzB hcost => ?_⟩
  exact (hq (u z) ⟨hx.1, hx.2.2.2 z hz hzB hcost⟩ ⟨hy.1, hy.2.2.2 z hz hzB hcost⟩
    ha hb hab).2

/-- Strictly convex preferences rule out two distinct maximizing bundles.
Only the midpoint comparison is used. -/
theorem capped_subsingleton
    (hs : ∀ x y : Bundle L, Nonnegative x → Nonnegative y → x ≠ y →
      ∀ a b : ℝ, 0 < a → 0 < b → a + b = 1 →
        min (u x) (u y) < u (a • x + b • y)) :
    (capped u ω B p).Subsingleton := by
  intro x hx y hy
  by_contra hne
  have half : 0 < (1 : ℝ) / 2 := half_pos zero_lt_one
  have pair : (1 : ℝ) / 2 + 1 / 2 = 1 := add_halves _
  have hm := capBudget_convex ω B p (capBudget_mem hx) (capBudget_mem hy) half.le half.le pair
  have hi := hs x y hx.1 hy.1 hne _ _ half half pair
  exact hi.not_ge (le_min (hx.2.2.2 _ hm.1.1 hm.1.2 hm.2)
    (hy.2.2.2 _ hm.1.1 hm.1.2 hm.2))

/-- An affordable improvement on the budget line would remain an
improvement after a sufficiently small contraction toward zero. -/
private theorem strict_cap_improvement (hu : Continuous u) (hB : Nonnegative B)
    (hinc : 0 < dot p ω) (hy : Nonnegative y) (hyB : y ≤ B)
    (hcost : dot p y ≤ dot p ω) (hbetter : u x < u y) :
    ∃ z, Nonnegative z ∧ z ≤ B ∧ dot p z < dot p ω ∧ u x < u z := by
  let ray : ℝ → Bundle L := fun t => t • y
  have hray : Continuous ray :=
    continuous_pi fun i => continuous_id.mul (continuous_const (y := y i))
  have h1 : (u ∘ ray) 1 ∈ Set.Ioi (u x) := by simpa [ray] using hbetter
  obtain ⟨s, hs, hseg⟩ := exists_Ioc_subset_of_mem_nhds'
    ((hu.comp hray).continuousAt.preimage_mem_nhds (isOpen_Ioi.mem_nhds h1)) zero_lt_one
  obtain ⟨t, hst, ht⟩ := exists_between hs.2
  have ht0 := hs.1.trans_lt hst
  refine ⟨t • y, fun i => mul_nonneg ht0.le (hy i), fun i => ?_, ?_, hseg ⟨hst, ht.le⟩⟩
  · exact (mul_le_mul_of_nonneg_left (hyB i) ht0.le).trans (mul_le_of_le_one_left (hB i) ht.le)
  · rw [dot, dotProduct_smul, smul_eq_mul]
    exact (mul_le_mul_of_nonneg_left hcost ht0.le).trans_lt (mul_lt_of_lt_one_left hinc ht)

/-- The graph is closed in the ambient product space, including prices
on the boundary of the simplex. -/
theorem capped_closed (hu : Continuous u) (hw : ∀ i, 0 < ω i) (hB : Nonnegative B) :
    IsClosed {s : Bundle L × Bundle L | InPriceSimplex s.1 ∧ s.2 ∈ capped u ω B s.1} := by
  let G := {s : Bundle L × Bundle L | InPriceSimplex s.1 ∧ s.2 ∈ capped u ω B s.1}
  have hsimp : IsClosed {p : Bundle L | InPriceSimplex p} :=
    (isClosed_Ici (a := (0 : Bundle L))).inter
      (isClosed_eq (continuous_finsetSum _ fun i _ => continuous_apply i) continuous_const)
  have hc (a : Bundle L) : Continuous (fun s : Bundle L × Bundle L => dot s.1 a) :=
    continuous_fst.dotProduct continuous_const
  have hd : Continuous (fun s : Bundle L × Bundle L => dot s.1 s.2) :=
    continuous_fst.dotProduct continuous_snd
  apply isClosed_of_closure_subset
  intro s hs
  have pass (T : Set (Bundle L × Bundle L)) (hT : IsClosed T) (h : G ⊆ T) : s ∈ T :=
    closure_minimal h hT hs
  have hp : InPriceSimplex s.1 := pass _ (hsimp.preimage continuous_fst) fun _ h => h.1
  have hb : s.2 ∈ Set.Icc 0 B :=
    pass _ (isClosed_Icc.preimage continuous_snd) fun _ h => ⟨h.2.1, h.2.2.1⟩
  have he : dot s.1 s.2 ≤ dot s.1 ω :=
    pass _ (isClosed_le hd (hc ω)) fun _ h => h.2.2.2.1
  refine ⟨hp, hb.1, hb.2, he, fun y hy hyB hyc => ?_⟩
  by_contra! hbetter
  obtain ⟨z, hz, hzB, hzcheap, hzbetter⟩ :=
    strict_cap_improvement hu hB (endowment_income_pos hp hw) hy hyB hyc hbetter
  -- Every graph point satisfies one of two closed inequalities for this fixed z.
  have h : dot s.1 ω ≤ dot s.1 z ∨ u z ≤ u s.2 := by
    refine pass _ ((isClosed_le (hc ω) (hc z)).union
      (isClosed_le (continuous_const (y := u z)) (hu.comp continuous_snd))) ?_
    intro t ht
    rcases le_total (dot t.1 ω) (dot t.1 z) with h | h
    · exact Or.inl h
    · exact Or.inr (ht.2.2.2.2 z hz hzB h)
  exact h.elim hzcheap.not_ge hzbetter.not_ge

/-- When there is no tie, the graph defines a continuous choice on the
whole simplex. The compact codomain here is the artificial box. -/
theorem capped_continuous (hu : Continuous u) (hw : ∀ i, 0 < ω i) (hB : Nonnegative B)
    {d : {p : Bundle L // InPriceSimplex p} → Bundle L}
    (hd : ∀ p, d p ∈ capped u ω B p.val)
    (hun : ∀ p : {p : Bundle L // InPriceSimplex p}, (capped u ω B p.val).Subsingleton) :
    Continuous d := by
  let P := {p : Bundle L // InPriceSimplex p}
  let D : P → Set.Icc 0 B := fun p => ⟨d p, (hd p).1, (hd p).2.1⟩
  let lift : P × Set.Icc 0 B → Bundle L × Bundle L := fun s => (s.1.val, s.2.val)
  have hc : Continuous lift :=
    (continuous_subtype_val.comp continuous_fst).prodMk (continuous_subtype_val.comp continuous_snd)
  have hD : Continuous D := by
    apply continuous_of_isClosed_graph
    have eq : D.graph = lift ⁻¹' {s | InPriceSimplex s.1 ∧ s.2 ∈ capped u ω B s.1} := by
      ext s
      change D s.1 = s.2 ↔ InPriceSimplex s.1.val ∧ s.2.val ∈ capped u ω B s.1.val
      constructor
      · intro he
        rw [← he]
        exact ⟨s.1.property, hd s.1⟩
      · intro h
        exact Subtype.ext (hun s.1 (hd s.1) h.2)
    rw [eq]
    exact (capped_closed hu hw hB).preimage hc
  exact continuous_subtype_val.comp hD

end Textbook
