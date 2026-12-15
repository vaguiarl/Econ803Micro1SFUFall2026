import Econ803.Consumer.Demand

/-!
# Marshallian demand on the nonnegative orthant

Utility outside the consumption set is unrestricted. For stability we extend
utility by replacing negative quantities with zero, which preserves demand at
every budget. All maximizing bundles give the same utility, so upper
hemicontinuity and nearby existence suffice for continuity of indirect utility.
-/

set_option autoImplicit false

open Filter Topology

namespace Econ803.Consumer

variable {L : ℕ}

/-- A continuous utility on the consumption set attains its maximum, including
at zero wealth. -/
theorem exists_utilityDemand (u : Utility L) (p : Bundle L) (w : ℝ)
    (hu : ContinuousOn u {x | WGARP.Nonnegative x})
    (hp : WGARP.PositivePrice p) (hw : 0 ≤ w) :
    ∃ x, UtilityDemand u p w x := by
  obtain ⟨x, hx, hmax⟩ := (WGARP.inBudgetSet_compact p w hp hw).exists_isMaxOn
    (WGARP.inBudgetSet_nonempty p hw) (hu.mono fun _ hy => hy.1)
  exact ⟨x, hx, fun _ hy => hmax hy⟩

private theorem continuous_extension (u : Utility L)
    (hu : ContinuousOn u {x | WGARP.Nonnegative x}) :
    ∃ v : Utility L, Continuous v ∧
      (∀ x, WGARP.Nonnegative x → v x = u x) ∧
      WGARP.utilityDemandSet v = WGARP.utilityDemandSet u := by
  let v : Utility L := fun x => u (x ⊔ 0)
  have hpos : Continuous (fun x : Bundle L => x ⊔ 0) := by
    apply continuous_pi
    intro i
    change Continuous (fun x : Bundle L => max (x i) 0)
    exact (continuous_apply i).max continuous_const
  have hv : Continuous v := hu.comp_continuous hpos (fun x i => le_max_right (x i) 0)
  have heq : ∀ x, WGARP.Nonnegative x → v x = u x := by
    intro x hx
    have h : 0 ≤ x := hx
    simp only [v, sup_eq_left.mpr h]
  refine ⟨v, hv, heq, ?_⟩
  funext p w
  ext x
  constructor
  · intro hx
    refine ⟨hx.1, fun y hy => ?_⟩
    rw [← heq x hx.1.1, ← heq y hy.1]
    exact hx.2 y hy
  · intro hx
    refine ⟨hx.1, fun y hy => ?_⟩
    rw [heq x hx.1.1, heq y hy.1]
    exact hx.2 y hy

/-- The entire set of maximizers is compact. -/
theorem utilityDemandSet_compact (u : Utility L) (p : Bundle L) (w : ℝ)
    (hu : ContinuousOn u {x | WGARP.Nonnegative x})
    (hp : WGARP.PositivePrice p) (hw : 0 ≤ w) :
    IsCompact (WGARP.utilityDemandSet u p w) := by
  obtain ⟨v, hv, _, heq⟩ := continuous_extension u hu
  rw [← heq]
  exact WGARP.utilityDemandSet_compact v p w hv hp hw

/-- Ordinary demand is upper hemicontinuous at strictly positive prices and
wealth, even when several bundles maximize utility. -/
theorem utilityDemand_upperHemicontinuousAt (u : Utility L) (p : Bundle L) (w : ℝ)
    (hu : ContinuousOn u {x | WGARP.Nonnegative x})
    (hp : WGARP.PositivePrice p) (hw : 0 < w) :
    UpperHemicontinuousAt
      (fun pw : Bundle L × ℝ => WGARP.utilityDemandSet u pw.1 pw.2) (p, w) := by
  obtain ⟨v, hv, _, heq⟩ := continuous_extension u hu
  rw [← heq]
  exact WGARP.utilityDemand_upperHemicontinuousAt v p w hv hp hw

/-- The supremum of feasible utility levels, used here at markets where the
maximum is attained. -/
noncomputable def indirectUtility (u : Utility L) (p : Bundle L) (w : ℝ) : ℝ :=
  sSup (u '' {x | InBudget p w x})

theorem indirectUtility_eq_of_demand {u : Utility L} {p x : Bundle L} {w : ℝ}
    (hx : UtilityDemand u p w x) : indirectUtility u p w = u x := by
  have hmax : IsGreatest (u '' {y | InBudget p w y}) (u x) := by
    refine ⟨⟨x, hx.1, rfl⟩, ?_⟩
    rintro _ ⟨y, hy, rfl⟩
    exact hx.2 y hy
  exact hmax.csSup_eq

/-- Every optimizer near the reference market must give utility near the
reference value, and a maximizer exists at each nearby market. -/
theorem continuousAt_indirectUtility (u : Utility L) (p : Bundle L) (w : ℝ)
    (hu : ContinuousOn u {x | WGARP.Nonnegative x})
    (hp : WGARP.PositivePrice p) (hw : 0 < w) :
    ContinuousAt (fun pw : Bundle L × ℝ => indirectUtility u pw.1 pw.2) (p, w) := by
  obtain ⟨v, hv, heq, _⟩ := continuous_extension u hu
  apply continuousAt_def.mpr
  intro s hs
  obtain ⟨t, hts, ht, hval⟩ := mem_nhds_iff.mp hs
  have hsub : WGARP.utilityDemandSet u p w ⊆ v ⁻¹' t := by
    intro x hx
    change v x ∈ t
    rw [heq x hx.1.1, ← indirectUtility_eq_of_demand hx]
    exact hval
  have hnear := (utilityDemand_upperHemicontinuousAt u p w hu hp hw).forall_isOpen
    (v ⁻¹' t) (ht.preimage hv) hsub
  have hprice : ∀ᶠ q : Bundle L × ℝ in 𝓝 (p, w), WGARP.PositivePrice q.1 :=
    (WGARP.positivePrice_isOpen.preimage continuous_fst).mem_nhds hp
  have hwealth : ∀ᶠ q : Bundle L × ℝ in 𝓝 (p, w), 0 < q.2 :=
    (isOpen_Ioi.preimage continuous_snd).mem_nhds hw
  filter_upwards [hnear, hprice, hwealth] with q hq hqprice hqwealth
  obtain ⟨x, hx⟩ := exists_utilityDemand u q.1 q.2 hu hqprice hqwealth.le
  change indirectUtility u q.1 q.2 ∈ s
  rw [indirectUtility_eq_of_demand hx, ← heq x hx.1.1]
  exact hts (hq hx)

/-- The budget is the intersection of the nonnegative orthant and a linear
half-space. Neither price nor wealth restrictions are needed for convexity. -/
theorem inBudget_convex (p : Bundle L) (w : ℝ) :
    Convex ℝ {x | InBudget p w x} :=
  (convex_Ici (𝕜 := ℝ) (0 : Bundle L)).inter
    (convex_halfSpace_le (WGARP.dotLinear p).isLinear w)

/-- Quasiconcavity is the upper-contour formulation of convex preferences. -/
theorem utilityDemandSet_convex (u : Utility L) (p : Bundle L) (w : ℝ)
    (hu : QuasiconcaveOn ℝ {x | WGARP.Nonnegative x} u) :
    Convex ℝ (WGARP.utilityDemandSet u p w) :=
  WGARP.utilityDemandSet_convex u p w hu

/-- Every interior mixture of distinct consumption bundles strictly improves
on the less preferred endpoint. -/
def StrictlyQuasiconcaveOnOrthant (u : Utility L) : Prop :=
  ∀ x y, WGARP.Nonnegative x → WGARP.Nonnegative y → x ≠ y →
    ∀ a b : ℝ, 0 < a → 0 < b → a + b = 1 →
      min (u x) (u y) < u (a • x + b • y)

/-- Two distinct maximizers would be dominated by their feasible midpoint. -/
theorem utilityDemand_unique {u : Utility L} {p x y : Bundle L} {w : ℝ}
    (hu : StrictlyQuasiconcaveOnOrthant u)
    (hx : UtilityDemand u p w x) (hy : UtilityDemand u p w y) : x = y := by
  by_contra hxy
  have hhalf : (0 : ℝ) < 1 / 2 := by norm_num
  have hsum : (1 / 2 : ℝ) + 1 / 2 = 1 := by norm_num
  have hmid := inBudget_convex p w hx.1 hy.1 hhalf.le hhalf.le hsum
  have hbetter := hu x y hx.1.1 hy.1.1 hxy _ _ hhalf hhalf hsum
  rw [min_eq_left (hy.2 x hx.1)] at hbetter
  exact hbetter.not_ge (hx.2 _ hmid)

/-- Strict quasiconcavity and continuity give a single demanded bundle. -/
theorem existsUnique_utilityDemand (u : Utility L) (p : Bundle L) (w : ℝ)
    (hu : ContinuousOn u {x | WGARP.Nonnegative x})
    (hstrict : StrictlyQuasiconcaveOnOrthant u)
    (hp : WGARP.PositivePrice p) (hw : 0 ≤ w) :
    ∃! x, UtilityDemand u p w x := by
  obtain ⟨x, hx⟩ := exists_utilityDemand u p w hu hp hw
  exact ⟨x, hx, fun _ hy => utilityDemand_unique hstrict hy hx⟩

/-- Every neighborhood of a consumption bundle contains a strictly preferred
consumption bundle. This uses the finite product topology on bundles. -/
def LocallyNonsatiated (u : Utility L) : Prop :=
  ∀ x, WGARP.Nonnegative x → ∀ V ∈ 𝓝 x, ∃ y ∈ V, WGARP.Nonnegative y ∧ u x < u y

/-- With slack, the strictly affordable bundles form a neighborhood of the
chosen bundle. Local nonsatiation then contradicts optimality. -/
theorem demanded_bundle_exhausts_budget_of_locallyNonsatiated
    {u : Utility L} {p x : Bundle L} {w : ℝ}
    (hu : LocallyNonsatiated u) (hx : UtilityDemand u p w x) :
    expenditure p x = w := by
  refine le_antisymm hx.1.2 (le_of_not_gt ?_)
  intro hslack
  have hV : {y | WGARP.dot p y < w} ∈ 𝓝 x :=
    (isOpen_lt (WGARP.continuous_dot p) continuous_const).mem_nhds hslack
  obtain ⟨y, hy, hy0, hbetter⟩ := hu x hx.1.1 _ hV
  exact hbetter.not_ge (hx.2 y ⟨hy0, le_of_lt hy⟩)

end Econ803.Consumer
