import FixedPointTheorems
import Textbook.Prices
import Mathlib.Topology.Semicontinuity.Hemicontinuity

/-! Chapter 11 and Appendix B. The pinned fixed-point-theorems library
provides the topology. We pass from the book's upper hemicontinuity to
its closed graph interface and apply Brouwer to the actual price update. -/

namespace Textbook
open MathEconLib.RevealedPreference
variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] [FiniteDimensional ℝ V]
    {K : Set V}

theorem brouwer (hk : IsCompact K) (hc : Convex ℝ K) (hn : K.Nonempty)
    (T : K → K) (ht : Continuous T) : ∃ v, T v = v :=
  brouwer_fixed_point K hc hk hn ⟨T, ht⟩

/-- Separate any point outside the graph from the corresponding compact value.
Upper hemicontinuity keeps all nearby values in the separating neighborhood. -/
theorem compact_values_closed_graph {X Y : Type*} [TopologicalSpace X]
    [TopologicalSpace Y] [T2Space Y] [NormalSpace Y] {F : X → Set Y}
    (hu : UpperHemicontinuous F) (hk : ∀ x, IsCompact (F x)) : closedGraph F := by
  apply isOpen_compl_iff.mp
  rw [isOpen_iff_mem_nhds]
  rintro ⟨x,y⟩ (h : y ∉ F x)
  obtain ⟨U,W,hU,hW,sub,mem,d⟩ := normal_separation (hk x).isClosed
    (show IsClosed ({y} : Set Y) from isClosed_singleton) (Set.disjoint_singleton_right.mpr h)
  have op := (upperHemicontinuous_iff_isOpen_preimage_Iic.mp hu U hU).prod hW
  apply Filter.mem_of_superset (op.mem_nhds (show (x,y) ∈ _ from ⟨sub,mem rfl⟩))
  rintro ⟨a,b⟩ ⟨(ha : F a ⊆ U),hb⟩ (hm : b ∈ F a)
  exact Set.disjoint_left.mp d (ha hm) hb

theorem kakutani (hk : IsCompact K) (hc : Convex ℝ K) (hn : K.Nonempty)
    (F : K → Set V) (hu : UpperHemicontinuous F) (sub : ∀ x, F x ⊆ K)
    (compact : ∀ x, IsCompact (F x)) (convex : ∀ x, Convex ℝ (F x))
    (nonempty : ∀ x, (F x).Nonempty) : ∃ x : K, x.val ∈ F x :=
  kakutani_fixed_point K hc hk hn F (compact_values_closed_graph hu compact)
    fun x => ⟨sub x,convex x,nonempty x⟩

variable {L : ℕ}
abbrev PriceDomain (L : ℕ) : Set (Bundle L) := {p | InPriceSimplex p}

/-- Equivalently, prices lie in the unit box and sum to one. -/
theorem price_domain [NeZero L] : IsCompact (PriceDomain L) ∧
    Convex ℝ (PriceDomain L) ∧ (PriceDomain L).Nonempty := by
  refine ⟨?_, ?_, Pi.single 0 1, ?_⟩
  · have eq : PriceDomain L = Set.Icc (0 : Bundle L) 1 ∩ {p | ∑ i, p i = 1} := by
      ext p
      constructor
      · rintro ⟨hp,hs⟩
        exact ⟨⟨hp,fun i => (Finset.single_le_sum (f := p) (fun j _ => hp j)
          (Finset.mem_univ i)).trans_eq hs⟩,hs⟩
      · exact fun h => ⟨h.1.1,h.2⟩
    rw [eq]
    exact isCompact_Icc.inter_right (isClosed_eq (by fun_prop) continuous_const)
  · intro p hp q hq a b ha hb hab
    have sp := hp.2
    have sq := hq.2
    refine ⟨fun i => add_nonneg (mul_nonneg ha (hp.1 i)) (mul_nonneg hb (hq.1 i)), ?_⟩
    simpa only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, Finset.sum_add_distrib,
      ← Finset.mul_sum, sp, sq, mul_one] using hab
  · constructor
    · intro i
      by_cases h : i = 0 <;> simp [h]
    · simp [Pi.single_apply]

/-- The same price rule works on prices alone and on price and allocation pairs. -/
theorem continuous_price_update {X : Type*} [TopologicalSpace X] {q z : X → Bundle L}
    (hq : Continuous q) (hc : Continuous z) :
    Continuous (fun p => priceUpdate (q p) (z p)) := by
    apply continuous_pi
    intro i
    have den (p : X) : 1 + totalShortage (z p) ≠ 0 :=
      (add_pos_of_pos_of_nonneg zero_lt_one (show 0 ≤ totalShortage (z p) from
        Finset.sum_nonneg fun j _ => le_max_right _ _)).ne'
    have num : Continuous (fun p : X => q p i + max (z p i) 0) :=
      ((continuous_apply i).comp hq).add
        (((continuous_apply i).comp hc).max continuous_const)
    have ct : Continuous (fun p => totalShortage (z p)) := by
      unfold totalShortage
      exact continuous_finsetSum _ (fun j _ => ((continuous_apply j).comp hc).max continuous_const)
    exact num.div (continuous_const.add ct) den

/-- A continuous excess demand on the *closed* simplex obeying aggregate
affordability has a price with no shortages. Only continuity of the actual
rule on the simplex is required. In particular a zero price is allowed. -/
theorem price_with_no_shortage [NeZero L] (z : PriceDomain L → Bundle L)
    (hc : Continuous z) (hb : ∀ p, dot p.val (z p) ≤ 0) :
    ∃ p : PriceDomain L, priceUpdate p.val (z p) = p.val ∧ ∀ i, z p i ≤ 0 := by
  let f : PriceDomain L → PriceDomain L :=
    fun p => ⟨priceUpdate p.val (z p), priceUpdate_inSimplex p.property (z p)⟩
  have hf : Continuous f := by
    apply Continuous.subtype_mk
    exact continuous_price_update continuous_subtype_val hc
  obtain ⟨hk,cv,ne⟩ := price_domain (L := L)
  obtain ⟨p,hp⟩ := brouwer hk cv ne f hf
  have fix : priceUpdate p.val (z p) = p.val := congrArg Subtype.val hp
  exact ⟨p,fix,priceUpdate_fixed_nonpos fix (hb p)⟩

/-- Once demand rules out free goods at a no-shortage price, exact budget
balance upgrades the conclusion to clearing in every market. -/
theorem continuous_market_clears [NeZero L] (z : PriceDomain L → Bundle L)
    (hc : Continuous z) (hb : ∀ p, dot p.val (z p) = 0)
    (boundary : ∀ p : PriceDomain L, (∀ i, z p i ≤ 0) → ∀ i, 0 < p.val i) :
    ∃ p : PriceDomain L, (∀ i, 0 < p.val i) ∧ z p = 0 := by
  obtain ⟨p,hf,hs⟩ := price_with_no_shortage z hc (fun q => (hb q).le)
  exact ⟨p,boundary p hs,priceUpdate_fixed_clears hf (boundary p hs) (hb p)⟩

end Textbook
