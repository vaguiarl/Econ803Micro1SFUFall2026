import Econ803.Equilibrium.Welfare

/-!
# From optimal choice to welfare and the core

The first welfare theorem allows firms, transfers and free disposal. Coalition
deviations in pure exchange instead redistribute exactly the members' initial
endowments. Both arguments use the same household optimality lemma.

Utilities are defined on the ambient finite product for convenience. Only
values on the individual consumption set enter any comparison.
-/

set_option autoImplicit false

open scoped BigOperators

namespace Econ803.Equilibrium

open Econ803.Consumer Econ803.Foundations

variable {L : ℕ} {I J : Type*}

/-- Every open neighborhood of a consumption bundle contains a strictly
better bundle in the consumption set. The finite product topology gives
the usual Euclidean neighborhoods, including at boundary points of X. -/
def LocallyNonsatiatedOn (X : Set (Bundle L)) (u : Utility L) : Prop :=
  ∀ x ∈ X, ∀ U : Set (Bundle L), IsOpen U → x ∈ U → ∃ y ∈ X, y ∈ U ∧ u x < u y

/-- A utility maximum on the affordable part of an arbitrary consumption set. -/
def MaximizesOnBudget (X : Set (Bundle L)) (u : Utility L)
    (p : Bundle L) (w : ℝ) (x : Bundle L) : Prop :=
  x ∈ X ∧ expenditure p x ≤ w ∧ ∀ y ∈ X, expenditure p y ≤ w → u y ≤ u x

/-- A weak improvement cannot be strictly affordable. Otherwise the open
strict budget contains a further improvement, contradicting optimality. -/
theorem weakImprovement_costs_at_least_wealth
    {X : Set (Bundle L)} {u : Utility L} {p x y : Bundle L} {w : ℝ}
    (hns : LocallyNonsatiatedOn X u) (hx : MaximizesOnBudget X u p w x)
    (hy : y ∈ X) (hweak : u x ≤ u y) :
    w ≤ expenditure p y := by
  by_contra! hcheap
  have hopen : IsOpen {z : Bundle L | expenditure p z < w} :=
    isOpen_Iio.preimage (WGARP.continuous_dot p)
  obtain ⟨z, hz, hcost, hbetter⟩ := hns y hy _ hopen hcheap
  exact (not_lt_of_ge (hx.2.2 z hz (le_of_lt hcost))) (hweak.trans_lt hbetter)

/-- A demanded bundle itself is a weak improvement. -/
theorem MaximizesOnBudget.exhausts
    {X : Set (Bundle L)} {u : Utility L} {p x : Bundle L} {w : ℝ}
    (hx : MaximizesOnBudget X u p w x) (hns : LocallyNonsatiatedOn X u) :
    expenditure p x = w :=
  le_antisymm hx.2.1 (weakImprovement_costs_at_least_wealth hns hx hx.1 le_rfl)

/-- Budget exhaustion for the ordinary nonnegative-orthant demand API. -/
theorem utilityDemand_exhausts_of_locallyNonsatiated
    {u : Utility L} {p x : Bundle L} {w : ℝ}
    (hns : LocallyNonsatiatedOn {z | WGARP.Nonnegative z} u)
    (hx : UtilityDemand u p w x) : expenditure p x = w := by
  exact MaximizesOnBudget.exhausts
    ⟨hx.1.1, hx.1.2, fun y hy hcost => hx.2 y ⟨hy, hcost⟩⟩ hns

/-- Comparisons in the existing price-support API range over all ambient
bundles. Restrict both arguments to the consumer's actual domain. -/
def prefersOn (X : I → Set (Bundle L)) (u : I → Utility L)
    (i : I) (y x : Bundle L) : Prop :=
  y ∈ X i ∧ x ∈ X i ∧ u i x ≤ u i y

variable [Fintype I] {X : I → Set (Bundle L)} {u : I → Utility L}
  {p : Bundle L} {w : I → ℝ} {x : I → Bundle L}

/-- Derive both support inequalities. Strict improvements violate the
budget by optimality alone. The weak inequality uses local nonsatiation. -/
theorem priceSupport_of_choice
    (hns : ∀ i, LocallyNonsatiatedOn (X i) (u i))
    (hopt : ∀ i, MaximizesOnBudget (X i) (u i) p (w i) (x i)) :
    PriceSupportsAt (prefersOn X u) p x := by
  constructor
  · intro i y hy
    exact (hopt i).2.1.trans
      (weakImprovement_costs_at_least_wealth (hns i) (hopt i) hy.1 hy.2.2)
  · intro i y hy
    apply lt_of_le_of_lt (hopt i).2.1
    apply lt_of_not_ge
    intro hcost
    exact hy.2 ⟨(hopt i).1, hy.1.1, (hopt i).2.2 y hy.1.1 hcost⟩

/-- Exchange with transfers and exact market clearing, using the original
finite price-summing theorem. -/
theorem exchange_firstWelfareTheorem
    {resources : Bundle L}
    (hns : ∀ i, LocallyNonsatiatedOn (X i) (u i))
    (hopt : ∀ i, MaximizesOnBudget (X i) (u i) p (w i) (x i))
    (hclear : aggregate x = resources) :
    ¬ ∃ z : I → Bundle L, aggregate z = resources ∧ ParetoDominates (prefersOn X u) z x :=
  priceSupport_rulesOut_paretoImprovement _ p resources x hclear (priceSupport_of_choice hns hopt)

section Production

variable [Fintype J] {Y : J → Set (Bundle L)} {ω : Bundle L} {y : J → Bundle L}

/-- Physical feasibility permits free disposal in each good. -/
def Feasible (X : I → Set (Bundle L)) (Y : J → Set (Bundle L))
    (ω : Bundle L) (x : I → Bundle L) (y : J → Bundle L) : Prop :=
  (∀ i, x i ∈ X i) ∧ (∀ j, y j ∈ Y j) ∧ aggregate x ≤ ω + aggregate y

def ParetoEfficient (X : I → Set (Bundle L)) (u : I → Utility L)
    (Y : J → Set (Bundle L)) (ω : Bundle L) (x : I → Bundle L) (y : J → Bundle L) : Prop :=
  Feasible X Y ω x y ∧
    ¬ ∃ z t, Feasible X Y ω z t ∧ ParetoDominates (prefersOn X u) z x

/-- The book's price equilibrium with transfers. Wealth may be assigned
arbitrarily as long as the payments add up to the value of resources. -/
structure PriceEquilibriumWithTransfers (X : I → Set (Bundle L)) (u : I → Utility L)
    (Y : J → Set (Bundle L)) (ω p : Bundle L) (w : I → ℝ)
    (x : I → Bundle L) (y : J → Bundle L) : Prop where
  positive : WGARP.PositivePrice p
  demand : ∀ i, MaximizesOnBudget (X i) (u i) p (w i) (x i)
  profit : ∀ j, y j ∈ Y j ∧ ∀ t ∈ Y j, expenditure p t ≤ expenditure p (y j)
  clearing : aggregate x = ω + aggregate y
  balance : ∑ i, w i = expenditure p ω + ∑ j, expenditure p (y j)

/-- First Fundamental Welfare Theorem for a finite production economy.
Both consumption and production plans may change in a proposed improvement. -/
theorem firstWelfareTheorem
    (hns : ∀ i, LocallyNonsatiatedOn (X i) (u i))
    (he : PriceEquilibriumWithTransfers X u Y ω p w x y) :
    ParetoEfficient X u Y ω x y := by
  refine ⟨⟨fun i => (he.demand i).1, fun j => (he.profit j).1, he.clearing.le⟩, ?_⟩
  rintro ⟨z, t, hfeas, hweak, k, hstrict⟩
  have hs := priceSupport_of_choice hns he.demand
  have hpay : ∑ i, w i < ∑ i, expenditure p (z i) := by
    apply Finset.sum_lt_sum
    · intro i _
      rw [← (he.demand i).exhausts (hns i)]
      exact hs.1 i (z i) (hweak i)
    · refine ⟨k, Finset.mem_univ k, ?_⟩
      rw [← (he.demand k).exhausts (hns k)]
      exact hs.2 k (z k) hstrict
  apply (not_le_of_gt hpay)
  calc
    ∑ i, expenditure p (z i) = expenditure p (aggregate z) := (expenditure_aggregate p z).symm
    _ ≤ expenditure p (ω + aggregate t) := by
      exact Finset.sum_le_sum fun ℓ _ => mul_le_mul_of_nonneg_left (hfeas.2.2 ℓ) (he.positive ℓ).le
    _ = expenditure p ω + expenditure p (aggregate t) := by
      simp only [expenditure, WGARP.dot, Pi.add_apply, mul_add, Finset.sum_add_distrib]
    _ ≤ expenditure p ω + ∑ j, expenditure p (y j) := by
      rw [expenditure_aggregate]
      exact add_le_add le_rfl (Finset.sum_le_sum fun j _ => (he.profit j).2 (t j) (hfeas.2.1 j))
    _ = ∑ i, w i := he.balance.symm

/-- Individual wealth from initial endowments and ownership shares. -/
def ownershipWealth (p : Bundle L) (e : I → Bundle L) (θ : I → J → ℝ)
    (y : J → Bundle L) (i : I) : ℝ :=
  expenditure p (e i) + ∑ j, θ i j * expenditure p (y j)

/-- All profits are distributed exactly once when each firm's shares sum to one. -/
theorem ownershipWealth_sum (e : I → Bundle L) (θ : I → J → ℝ)
    (hshares : ∀ j, ∑ i, θ i j = 1) (p : Bundle L) (y : J → Bundle L) :
    ∑ i, ownershipWealth p e θ y i = expenditure p (aggregate e) + ∑ j, expenditure p (y j) := by
  unfold ownershipWealth
  rw [Finset.sum_add_distrib, expenditure_aggregate, Finset.sum_comm (s := Finset.univ)
    (t := Finset.univ) (f := fun i j => θ i j * expenditure p (y j))]
  simp_rw [← Finset.sum_mul, hshares, one_mul]

/-- The private-ownership case. Only the column sums of shares matter for
the argument, so it applies in particular to shares in the unit interval. -/
theorem privateOwnership_firstWelfareTheorem
    (e : I → Bundle L) (θ : I → J → ℝ) (hshares : ∀ j, ∑ i, θ i j = 1)
    (hp : WGARP.PositivePrice p)
    (hns : ∀ i, LocallyNonsatiatedOn (X i) (u i))
    (hopt : ∀ i, MaximizesOnBudget (X i) (u i) p (ownershipWealth p e θ y i) (x i))
    (hprofit : ∀ j, y j ∈ Y j ∧ ∀ t ∈ Y j, expenditure p t ≤ expenditure p (y j))
    (hclear : aggregate x = aggregate e + aggregate y) :
    ParetoEfficient X u Y (aggregate e) x y :=
  firstWelfareTheorem (p := p) (w := ownershipWealth p e θ y) hns
    ⟨hp, hopt, hprofit, hclear, ownershipWealth_sum e θ hshares p y⟩

end Production

section Core

variable {e : I → Bundle L}

/-- The core requires feasibility and rules out strict improvement for
every member of a nonempty coalition using its own aggregate endowment. -/
def InCore (X : I → Set (Bundle L)) (u : I → Utility L) (e x : I → Bundle L) : Prop :=
  (∀ i, x i ∈ X i) ∧ aggregate x = aggregate e ∧
  ¬ ∃ (S : Finset I) (_hS : S.Nonempty) (z : I → Bundle L),
    aggregateOn S z = aggregateOn S e ∧ ∀ i ∈ S, StrictPart (prefersOn X u i) (z i) (x i)

/-- A strong block only needs one member to improve strictly. -/
def InStrongCore (X : I → Set (Bundle L)) (u : I → Utility L) (e x : I → Bundle L) : Prop :=
  (∀ i, x i ∈ X i) ∧ aggregate x = aggregate e ∧
  ¬ ∃ (S : Finset I) (_hS : S.Nonempty) (z : I → Bundle L),
    aggregateOn S z = aggregateOn S e ∧ (∀ i ∈ S, prefersOn X u i (z i) (x i)) ∧
    ∃ j ∈ S, StrictPart (prefersOn X u j) (z j) (x j)

/-- Any ordinary block supplies a strong block by selecting one member. -/
theorem strongCore_subset_core (hx : InStrongCore X u e x) : InCore X u e x := by
  refine ⟨hx.1, hx.2.1, ?_⟩
  rintro ⟨S, hS, z, heq, hbetter⟩
  obtain ⟨k, hk⟩ := hS
  exact hx.2.2 ⟨S, ⟨k, hk⟩, z, heq, fun i hi => (hbetter i hi).1, k, hk, hbetter k hk⟩

/-- With exact redistribution, the proof works at any common price vector
supporting optimal choices, including the book's strictly positive prices. -/
theorem walrasian_mem_strongCore
    (hns : ∀ i, LocallyNonsatiatedOn (X i) (u i))
    (hopt : ∀ i, MaximizesOnBudget (X i) (u i) p (expenditure p (e i)) (x i))
    (hclear : aggregate x = aggregate e) :
    InStrongCore X u e x := by
  refine ⟨fun i => (hopt i).1, hclear, ?_⟩
  exact priceSupport_rulesOut_strongCoalitionBlock _ p e x
    (fun i => (hopt i).exhausts (hns i))
    (priceSupport_of_choice (w := fun i => expenditure p (e i)) hns hopt)

theorem walrasian_mem_core
    (hns : ∀ i, LocallyNonsatiatedOn (X i) (u i))
    (hopt : ∀ i, MaximizesOnBudget (X i) (u i) p (expenditure p (e i)) (x i))
    (hclear : aggregate x = aggregate e) :
    InCore X u e x :=
  strongCore_subset_core (walrasian_mem_strongCore hns hopt hclear)

end Core

end Econ803.Equilibrium
