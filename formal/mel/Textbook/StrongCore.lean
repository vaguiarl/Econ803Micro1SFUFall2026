import Textbook.Housing

/-! Chapter 14. The same removal stages support prices, exclude a weak
block and identify the unique strong core assignment. -/
namespace Textbook.Housing
variable {Agent : Type*} [Fintype Agent] {rank : Agent → Agent → ℕ}
    {μ : Equiv.Perm Agent} {stage : Agent → ℕ}

/-- A permutation preserving S assigns its members exactly the houses
they owned. Outside S its assignments have no bearing on the block. -/
def StrongCore (rank : Agent → Agent → ℕ) (μ : Equiv.Perm Agent) : Prop :=
  ∀ (S : Set Agent) (ν : Equiv.Perm Agent), (∀ i, ν i ∈ S ↔ i ∈ S) →
    (∀ i ∈ S, rank i (ν i) ≤ rank i (μ i)) → ∀ i ∈ S, rank i (μ i) ≤ rank i (ν i)

def Competitive (rank : Agent → Agent → ℕ) (μ : Equiv.Perm Agent) (p : Agent → ℝ) : Prop :=
  (∀ i, 0 < p i) ∧ (∀ i, p (μ i) = p i) ∧
  ∀ i j, p j ≤ p i → rank i (μ i) ≤ rank i j

/-- A weak improvement cannot receive a cheaper house, because ranks
are strict. A strict improvement must receive a more expensive one. -/
theorem competitive_core (strict : ∀ i, Function.Injective (rank i))
    {p : Agent → ℝ} (eq : Competitive rank μ p) : StrongCore rank μ := by
  classical
  intro S ν stay weak k hk
  by_contra! better
  let bill := fun i => if i ∈ S then p i else 0
  have le (i) (_ : i ∈ Finset.univ) : bill i ≤ bill (ν i) := by
    simp only [bill,stay]
    split
    · next hi =>
      by_contra! lt
      have same := strict i ((weak i hi).antisymm (eq.2.2 i (ν i) lt.le))
      exact lt.ne ((congrArg p same).trans (eq.2.1 i))
    · exact le_rfl
  have lt : bill k < bill (ν k) := by
    simp only [bill,stay,hk,ite_true]
    exact lt_of_not_ge fun cheap => better.not_ge (eq.2.2 k (ν k) cheap)
  exact (Finset.sum_lt_sum le ⟨k,Finset.mem_univ k,lt⟩).ne (Equiv.sum_comp ν bill).symm

omit [Fintype Agent] in
/-- The grand coalition can use any permutation. -/
theorem core_pareto (h : StrongCore rank μ) (ν : Equiv.Perm Agent)
    (weak : ∀ i, rank i (ν i) ≤ rank i (μ i)) : ∀ i, rank i (μ i) ≤ rank i (ν i) :=
  fun i => h Set.univ ν (fun _ => Iff.rfl) (fun j _ => weak j) i trivial

/-- Select the earliest stage where another assignment differs. Its
members can reclaim the whole stage. Earlier houses are already assigned
to their owners' trading partners and so cannot go to this stage. -/
theorem earliest_block (strict : ∀ i, Function.Injective (rank i))
    (same : ∀ i, stage (μ i) = stage i)
    (best : ∀ i j, stage i ≤ stage j → rank i (μ i) ≤ rank i j)
    {ν : Equiv.Perm Agent} (h : StrongCore rank ν) : ν = μ := by
  classical
  by_contra diff
  have nz : (Finset.univ.filter (fun i => ν i ≠ μ i)).Nonempty := by
    by_contra h0
    exact diff (Equiv.ext fun i => by
      by_contra ne
      exact h0 ⟨i,Finset.mem_filter.mpr ⟨Finset.mem_univ _,ne⟩⟩)
  obtain ⟨k,hk,first⟩ := Finset.exists_min_image _ stage nz
  let S := {i | stage i = stage k}
  have weak (i) (hi : i ∈ S) : rank i (μ i) ≤ rank i (ν i) := by
    apply best
    by_contra! earlier
    let j := μ.symm (ν i)
    have eq : μ j = ν i := μ.apply_symm_apply _
    have hj : stage j < stage k := by rw [← same j,eq,← show stage i = _ from hi]; exact earlier
    have diffj : ν j ≠ μ j := by
      intro e
      have e' := ν.injective (e.trans eq)
      exact hj.ne ((congrArg stage e').trans hi)
    exact hj.not_ge (first j (Finset.mem_filter.mpr ⟨Finset.mem_univ _,diffj⟩))
  have back := h S μ (fun i => by simp [S,same]) weak k rfl
  exact (Finset.mem_filter.mp hk).2 (strict k (back.antisymm (weak k rfl)))

/-- The algorithm, including generation of each remaining agent's pointer,
runs on the initial endowments with no supplied matching or prices. -/
theorem top_trading_cycles [DecidableEq Agent] (rank : Agent → Agent → ℕ)
    (strict : ∀ i, Function.Injective (rank i)) :
    let top := rankedTop rank (fun _ _ => True) strict (fun _ => trivial)
    let μ := allocation rank (fun _ _ => True) top
      (rankedTop_spec rank (fun _ _ => True) strict (fun _ => trivial))
    (outcome top).remaining = ∅ ∧ (∀ i, (outcome top).stage i < Fintype.card Agent) ∧
      StrongCore rank μ ∧ (∀ ν, StrongCore rank ν → ν = μ) ∧
      (∀ ν : Equiv.Perm Agent, (∀ i, rank i (ν i) ≤ rank i (μ i)) →
        ∀ i, rank i (μ i) ≤ rank i (ν i)) ∧ ∃ p, Competitive rank μ p := by
  intro top μ
  let A : Agent → Agent → Prop := fun _ _ => True
  have ht : TopSpec rank A top := rankedTop_spec rank (fun _ _ => True) strict (fun _ => trivial)
  have spec := outcome_spec rank A top ht
  let t := (outcome top).stage
  have same (i : Agent) : t (μ i) = t i := spec.owner_consistency i (Finset.mem_univ _)
  have best (i j : Agent) (h : t i ≤ t j) : rank i (μ i) ≤ rank i j :=
    spec.chosen_best i (Finset.mem_univ _) j (Finset.mem_univ _) h trivial
  let p := fun i => (Fintype.card Agent : ℝ) - (t i : ℝ)
  have hp : Competitive rank μ p := by
    refine ⟨fun i => sub_pos.mpr (by exact_mod_cast outcome_stage_lt rank A top ht i),
      fun i => by simp [p,same],?_⟩
    intro i j afford
    apply best
    exact_mod_cast (sub_le_sub_iff_left _).mp afford
  have core := competitive_core strict hp
  exact ⟨spec.terminated,outcome_stage_lt rank A top ht,core,
    fun _ h => earliest_block strict same best h,core_pareto core,p,hp⟩

end Textbook.Housing
