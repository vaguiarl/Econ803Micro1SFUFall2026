import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Finset.Max
import Mathlib.GroupTheory.Perm.Basic
import Mathlib.Data.Fintype.Inv
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Basic.Real.Basic

/-! Chapter 14. The executable finite cycle kernel is adapted from the
author’s MatchingLimitedConsiderationFormal.TopTradingCycles, specialized
below to full consideration. Earlier removal means a higher house price.
An agent is indexed by the house initially owned. Smaller ranks are better.
-/
namespace Textbook.Housing

variable {Agent : Type*} [DecidableEq Agent]

/-- Observation interface: only the selected authorized remaining house
and its rank-optimality are assumed. No allocation or cycle is supplied. -/
def TopSpec (rank : Agent → Agent → Nat) (A : Agent → Agent → Prop)
    (top : Finset Agent → Agent → Agent) : Prop :=
  ∀ S i, i ∈ S → top S i ∈ S ∧ A i (top S i) ∧
    ∀ j, j ∈ S → A i j → rank i (top S i) ≤ rank i j

/-- Computable extraction of the cyclic part of a finite successor graph. -/
def cycleSet (f : Agent → Agent) (S : Finset Agent) : Finset Agent :=
  S.image (f^[S.card])

theorem cycleSet_nonempty (f : Agent → Agent) (S : Finset Agent)
    (hS : S.Nonempty) : (cycleSet f S).Nonempty := hS.image _

theorem cycleSet_subset (f : Agent → Agent) (S : Finset Agent)
    (hmap : ∀ i ∈ S, f i ∈ S) : cycleSet f S ⊆ S := by
  have hm : Set.MapsTo f (S : Set Agent) S := hmap
  exact (hm.iterate S.card).finsetImage_subset

/-- After at most `S.card` image steps, every surviving vertex has a
surviving predecessor. This is the finite cycle-extraction argument. -/
theorem cycleSet_image (f : Agent → Agent) (S : Finset Agent)
    (hmap : ∀ i ∈ S, f i ∈ S) : (cycleSet f S).image f = cycleSet f S := by
  obtain ⟨n, hn, hstable⟩ := Finset.image_iterate_stabilises_le_card
    (show Set.MapsTo f (S : Set Agent) S from hmap)
  calc
    (cycleSet f S).image f = S.image (f^[S.card + 1]) := by
      rw [cycleSet, Finset.image_image, Function.iterate_succ']
    _ = S.image (f^[n]) := hstable _ (by omega)
    _ = cycleSet f S := (hstable _ hn).symm

/-- The selected successors really form a permutation on the removed set. -/
theorem cycleSet_injective (f : Agent → Agent) (S : Finset Agent)
    (hmap : ∀ i ∈ S, f i ∈ S) : Set.InjOn f (cycleSet f S) := by
  apply Finset.injOn_of_card_image_eq
  rw [cycleSet_image f S hmap]

theorem remaining_card_lt (f : Agent → Agent) (S : Finset Agent)
    (hS : S.Nonempty) (hmap : ∀ i ∈ S, f i ∈ S) :
    (S \ cycleSet f S).card < S.card :=
  Finset.card_lt_card (Finset.sdiff_ssubset
    (cycleSet_subset f S hmap) (cycleSet_nonempty f S hS))

/-- Raw executable output. Nonempty `remaining` explicitly signals that
fuel ran out; the sufficient-fuel theorem rules this out. -/
structure Outcome (Agent : Type*) where
  assignment : Agent → Agent
  stage : Agent → Nat
  remaining : Finset Agent

/-- Assign this round's cycles and shift later removal stages by one. -/
def assemble (f : Agent → Agent) (C : Finset Agent) (later : Outcome Agent) :
    Outcome Agent where
  assignment i := if i ∈ C then f i else later.assignment i
  stage i := if i ∈ C then 0 else later.stage i + 1
  remaining := later.remaining

/-- A concrete, total, fuel-bounded simultaneous-cycle TTC kernel. -/
def run (top : Finset Agent → Agent → Agent) : Nat → Finset Agent → Outcome Agent
  | 0, S => ⟨id, fun _ => 0, S⟩
  | fuel + 1, S =>
    if S = ∅ then ⟨id, fun _ => 0, ∅⟩ else
      let C := cycleSet (top S) S
      assemble (top S) C (run top fuel (S \ C))

/-- Induction invariant for a run on an arbitrary active set. Surjectivity
onto that same finite set will produce the final allocation permutation. -/
structure RunSpec (rank : Agent → Agent → Nat) (A : Agent → Agent → Prop)
    (S : Finset Agent) (fuel : Nat) (out : Outcome Agent) : Prop where
  terminated : out.remaining = ∅
  maps : ∀ i ∈ S, out.assignment i ∈ S
  onto : ∀ j ∈ S, ∃ i ∈ S, out.assignment i = j
  feasible : ∀ i ∈ S, A i (out.assignment i)
  owner_consistency : ∀ i ∈ S, out.stage (out.assignment i) = out.stage i
  chosen_best : ∀ i ∈ S, ∀ j ∈ S, out.stage i ≤ out.stage j → A i j →
    rank i (out.assignment i) ≤ rank i j
  stage_lt : ∀ i ∈ S, out.stage i < fuel

/-- Gluing a genuine successor permutation to a solved residual market
preserves all certificate obligations, including comparison across rounds. -/
theorem RunSpec.of_assemble
    {rank : Agent → Agent → Nat} {A : Agent → Agent → Prop}
    {S C : Finset Agent} {fuel : Nat} {later : Outcome Agent}
    (f : Agent → Agent) (hC : C ⊆ S) (hclosed : C.image f = C)
    (hbest : ∀ i ∈ C, A i (f i) ∧
      ∀ j ∈ S, A i j → rank i (f i) ≤ rank i j)
    (h : RunSpec rank A (S \ C) fuel later) :
    RunSpec rank A S (fuel + 1) (assemble f C later) := by
  have hcycleMap : ∀ i ∈ C, f i ∈ C := by
    intro i hi
    rw [← hclosed]
    exact Finset.mem_image_of_mem f hi
  have hcycleOnto : ∀ j ∈ C, ∃ i ∈ C, f i = j := by
    intro j hj
    apply Finset.mem_image.mp
    rwa [hclosed]
  refine ⟨h.terminated, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro i hi
    by_cases hic : i ∈ C
    · simpa [assemble, hic] using hC (hcycleMap i hic)
    · have hr := h.maps i (Finset.mem_sdiff.mpr ⟨hi, hic⟩)
      simpa [assemble, hic] using (Finset.mem_sdiff.mp hr).1
  · intro j hj
    by_cases hjc : j ∈ C
    · obtain ⟨i, hic, hij⟩ := hcycleOnto j hjc
      exact ⟨i, hC hic, by simpa [assemble, hic] using hij⟩
    · obtain ⟨i, hi, hij⟩ := h.onto j (Finset.mem_sdiff.mpr ⟨hj, hjc⟩)
      exact ⟨i, (Finset.mem_sdiff.mp hi).1,
        by simpa [assemble, (Finset.mem_sdiff.mp hi).2] using hij⟩
  · intro i hi
    by_cases hic : i ∈ C
    · simpa [assemble, hic] using (hbest i hic).1
    · simpa [assemble, hic] using h.feasible i (Finset.mem_sdiff.mpr ⟨hi, hic⟩)
  · intro i hi
    by_cases hic : i ∈ C
    · simp [assemble, hic, hcycleMap i hic]
    · have hir : i ∈ S \ C := Finset.mem_sdiff.mpr ⟨hi, hic⟩
      have hout : later.assignment i ∉ C := (Finset.mem_sdiff.mp (h.maps i hir)).2
      simpa [assemble, hic, hout] using h.owner_consistency i hir
  · intro i hi j hj hstage ha
    by_cases hic : i ∈ C
    · simpa [assemble, hic] using (hbest i hic).2 j hj ha
    · have hir : i ∈ S \ C := Finset.mem_sdiff.mpr ⟨hi, hic⟩
      by_cases hjc : j ∈ C
      · simp [assemble, hic, hjc] at hstage
      · have hjr : j ∈ S \ C := Finset.mem_sdiff.mpr ⟨hj, hjc⟩
        have hle : later.stage i ≤ later.stage j := by
          simpa [assemble, hic, hjc] using hstage
        simpa [assemble, hic] using h.chosen_best i hir j hjr hle ha
  · intro i hi
    by_cases hic : i ∈ C
    · simp [assemble, hic]
    · have ht := h.stage_lt i (Finset.mem_sdiff.mpr ⟨hi, hic⟩)
      simpa [assemble, hic] using Nat.add_lt_add_right ht 1

/-- Sufficient fuel is the number of active owners, not a certificate-
dependent bound. Each nonempty round removes at least one cycle member. -/
theorem run_spec
    (rank : Agent → Agent → Nat) (A : Agent → Agent → Prop)
    (top : Finset Agent → Agent → Agent) (htop : TopSpec rank A top)
    (fuel : Nat) (S : Finset Agent) (hbound : S.card ≤ fuel) :
    RunSpec rank A S fuel (run top fuel S) := by
  induction fuel generalizing S with
  | zero =>
    have hS : S = ∅ := Finset.card_eq_zero.mp (Nat.eq_zero_of_le_zero hbound)
    subst S
    constructor <;> simp [run]
  | succ fuel ih =>
    by_cases hS : S = ∅
    · subst S
      constructor <;> simp [run]
    · have hnonempty : S.Nonempty := Finset.nonempty_iff_ne_empty.mpr hS
      have hmap : ∀ i ∈ S, top S i ∈ S := fun i hi => (htop S i hi).1
      have hC : cycleSet (top S) S ⊆ S := cycleSet_subset _ _ hmap
      have hlt := remaining_card_lt (top S) S hnonempty hmap
      have hrec := ih (S \ cycleSet (top S) S) (by omega)
      have hglue := hrec.of_assemble (top S) hC (cycleSet_image _ _ hmap)
        (fun i hi => (htop S i (hC hi)).2)
      simpa only [run, ite_eq_right hS] using hglue

/-- Explicit termination theorem, including the empty market. -/
theorem run_terminates
    (rank : Agent → Agent → Nat) (A : Agent → Agent → Prop)
    (top : Finset Agent → Agent → Agent) (htop : TopSpec rank A top)
    (S : Finset Agent) : (run top S.card S).remaining = ∅ :=
  (run_spec rank A top htop S.card S le_rfl).terminated

section RankedChoice

variable (rank : Agent → Agent → Nat) (A : Agent → Agent → Prop) [DecidableRel A]

omit [DecidableEq Agent] in
/-- Existence and uniqueness of a best remaining authorized house are
derived from finite minimization, strict ranks, and the own-house option. -/
theorem existsUnique_best
    (hstrict : ∀ i, Function.Injective (rank i)) (hself : ∀ i, A i i)
    (S : Finset Agent) (i : Agent) (hi : i ∈ S) :
    ∃! j, j ∈ S ∧ A i j ∧ ∀ k ∈ S, A i k → rank i j ≤ rank i k := by
  let eligible := S.filter (A i)
  have hne : eligible.Nonempty := ⟨i, Finset.mem_filter.mpr ⟨hi, hself i⟩⟩
  obtain ⟨j, hj, hmin⟩ := Finset.exists_min_image eligible (rank i) hne
  have hjs : j ∈ S := (Finset.mem_filter.mp hj).1
  have hja : A i j := (Finset.mem_filter.mp hj).2
  have hbest : ∀ k ∈ S, A i k → rank i j ≤ rank i k :=
    fun k hk ha => hmin k (Finset.mem_filter.mpr ⟨hk, ha⟩)
  refine ⟨j, ⟨hjs, hja, hbest⟩, ?_⟩
  intro k hk
  exact hstrict i (Nat.le_antisymm (hk.2.2 j hjs hja) (hbest k hk.1 hk.2.1))

/-- Executable bounded search for the unique best authorized house. The
existence proof is erased; `Finset.choose` searches the supplied finite set. -/
def rankedTop
    (hstrict : ∀ i, Function.Injective (rank i)) (hself : ∀ i, A i i)
    (S : Finset Agent) (i : Agent) : Agent :=
  if hi : i ∈ S then
    Finset.choose (fun j => A i j ∧ ∀ k ∈ S, A i k → rank i j ≤ rank i k) S
      (existsUnique_best rank A hstrict hself S i hi)
  else i

/-- The built-in finite choice implementation meets the same interface
that an observation-based truthful comparison tournament can implement. -/
theorem rankedTop_spec
    (hstrict : ∀ i, Function.Injective (rank i)) (hself : ∀ i, A i i) :
    TopSpec rank A (rankedTop rank A hstrict hself) := by
  intro S i hi
  unfold rankedTop
  rw [dite_eq_left hi]
  exact Finset.choose_spec _ _ _

end RankedChoice

section FullMarket

variable [Fintype Agent]

/-- Run the concrete kernel with the universal sufficient fuel bound. -/
def outcome (top : Finset Agent → Agent → Agent) : Outcome Agent :=
  run top (Fintype.card Agent) Finset.univ

theorem outcome_spec
    (rank : Agent → Agent → Nat) (A : Agent → Agent → Prop)
    (top : Finset Agent → Agent → Agent) (htop : TopSpec rank A top) :
    RunSpec rank A Finset.univ (Fintype.card Agent) (outcome top) :=
  run_spec rank A top htop _ _ (by simp)

/-- Every actual removal stage is below the original number of owners. -/
theorem outcome_stage_lt
    (rank : Agent → Agent → Nat) (A : Agent → Agent → Prop)
    (top : Finset Agent → Agent → Agent) (htop : TopSpec rank A top) (i : Agent) :
    (outcome top).stage i < Fintype.card Agent :=
  (outcome_spec rank A top htop).stage_lt i (Finset.mem_univ i)

/-- Surjectivity of the assembled cycles on a finite market gives a
bijection; no allocation-permutation premise is assumed by the kernel. -/
theorem outcome_bijective
    (rank : Agent → Agent → Nat) (A : Agent → Agent → Prop)
    (top : Finset Agent → Agent → Agent) (htop : TopSpec rank A top) :
    Function.Bijective (outcome top).assignment := by
  apply Function.Surjective.bijective_of_finite
  intro j
  obtain ⟨i, _, hij⟩ := (outcome_spec rank A top htop).onto j (Finset.mem_univ j)
  exact ⟨i, hij⟩

/-- The constructed allocation, with a computable finite-search inverse. -/
def allocation
    (rank : Agent → Agent → Nat) (A : Agent → Agent → Prop)
    (top : Finset Agent → Agent → Agent) (htop : TopSpec rank A top) :
    Equiv.Perm Agent where
  toFun := (outcome top).assignment
  invFun := Fintype.bijInv (outcome_bijective rank A top htop)
  left_inv := Fintype.leftInverse_bijInv (outcome_bijective rank A top htop)
  right_inv := Fintype.rightInverse_bijInv (outcome_bijective rank A top htop)


end FullMarket
end Textbook.Housing
