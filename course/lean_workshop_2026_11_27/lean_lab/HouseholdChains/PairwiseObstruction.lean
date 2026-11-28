import HouseholdProofLab
import LindahlGarp

/-!
# Every pair can pass with an incompatible split

The three observations (a,b,q,P) are (3,5,1,2), (2,4,2,1), and (1,1,3,3).
Each pair admits prices satisfying both members' GARP conditions, but no
common schedule satisfies GARP across the three dates. Each comparison
uses the revealed preference relations from MathEconLib.
-/
set_option autoImplicit false
namespace PairwiseObstruction
open MathEconLib.RevealedPreference LindahlDemo HouseholdProofLab
noncomputable section

def data : Fin 3 → Allocation :=
  ![⟨3,5,1⟩, ⟨2,4,2⟩, ⟨1,1,3⟩]

def market : Fin 3 → ℝ := ![2,1,3]

def Interior {n : ℕ} (dates : Fin n → Fin 3) (x : Fin n → ℝ) : Prop :=
  ∀ t, 0 < x t ∧ x t < market (dates t)

def observations {n : ℕ} (dates : Fin n → Fin 3) (x : Fin n → ℝ)
    (h : Interior dates x) : Observations (Fin n) where
  data := data ∘ dates
  market := market ∘ dates
  pA := x
  pB := fun t => market (dates t) - x t
  nonneg := by
    intro t
    change 0 ≤ (data (dates t)).a ∧ 0 ≤ (data (dates t)).b ∧
      0 ≤ (data (dates t)).q
    generalize dates t = k
    fin_cases k <;> norm_num [data]
  positiveA := fun t => (h t).1
  positiveB := fun t => sub_pos.mpr (h t).2
  split := by intro t; simp

def PairFeasible (i j : Fin 3) : Prop :=
  ∃ x : Fin 2 → ℝ, ∃ h : Interior ![i,j] x,
    GARP (observations ![i,j] x h).memberA ∧
    GARP (observations ![i,j] x h).memberB

/-- Pair 1,2 uses A prices (1/2,1/2). -/
theorem pair01 : PairFeasible 0 1 := by
  have h : Interior ![0,1] ![(1/2 : ℝ),1/2] := by
    intro t; fin_cases t <;> norm_num [market]
  refine ⟨![(1/2 : ℝ),1/2], h, ?_, ?_⟩ <;>
    rw [LindahlGarp.two_dates_iff] <;>
    norm_num [observations, Observations.memberA, Observations.memberB,
      personalData, data, market, DirectlyRevealedPreferred, StrictlyCheaperAt,
      price, bundle]

/-- Pair 1,3 uses A prices (3/2,2). -/
theorem pair02 : PairFeasible 0 2 := by
  have h : Interior ![0,2] ![(3/2 : ℝ),2] := by
    intro t; fin_cases t <;> norm_num [market]
  refine ⟨![(3/2 : ℝ),2], h, ?_, ?_⟩ <;>
    rw [LindahlGarp.two_dates_iff] <;>
    norm_num [observations, Observations.memberA, Observations.memberB,
      personalData, data, market, DirectlyRevealedPreferred, StrictlyCheaperAt,
      price, bundle]

/-- Pair 2,3 uses A prices (1/2,1/2). -/
theorem pair12 : PairFeasible 1 2 := by
  have h : Interior ![1,2] ![(1/2 : ℝ),1/2] := by
    intro t; fin_cases t <;> norm_num [market]
  refine ⟨![(1/2 : ℝ),1/2], h, ?_, ?_⟩ <;>
    rw [LindahlGarp.two_dates_iff] <;>
    norm_num [observations, Observations.memberA, Observations.memberB,
      personalData, data, market, DirectlyRevealedPreferred, StrictlyCheaperAt,
      price, bundle]

/-- Every unordered two-date restriction has a positive supporting split. -/
theorem every_pair : ∀ i j : Fin 3, i < j → PairFeasible i j := by
  intro i j hij
  fin_cases i <;> fin_cases j <;> norm_num at hij
  all_goals first | exact pair01 | exact pair02 | exact pair12

/-- No positive date-specific schedule works simultaneously at all three dates. -/
theorem no_common_schedule :
    ¬ ∃ x : Fin 3 → ℝ, ∃ h : Interior id x,
      GARP (observations id x h).memberA ∧
      GARP (observations id x h).memberB := by
  rintro ⟨x, h, hA, hB⟩
  have hx0 : 0 < x 0 := (h 0).1
  have hx1 : x 1 < 1 := by simpa [market] using (h 1).2
  have edgeB : DirectlyRevealedPreferred
      (observations id x h).memberB.price (observations id x h).memberB.choice 0 2 := by
    simp [observations, Observations.memberB, personalData, data, market,
      DirectlyRevealedPreferred, price, bundle]
    linarith
  have boundB := hB 0 2 (directlyRevealedPreferred_revealedPreferred _ _ edgeB)
  have hx2 : 1 ≤ x 2 := by
    simp [observations, Observations.memberB, personalData, data, market,
      StrictlyCheaperAt, price, bundle] at boundB
    linarith
  have edgeA : DirectlyRevealedPreferred
      (observations id x h).memberA.price (observations id x h).memberA.choice 2 1 := by
    simp [observations, Observations.memberA, personalData, data, market,
      DirectlyRevealedPreferred, price, bundle]
    linarith
  have boundA := hA 2 1 (directlyRevealedPreferred_revealedPreferred _ _ edgeA)
  apply boundA
  simp [observations, Observations.memberA, personalData, data, market,
    StrictlyCheaperAt, price, bundle]
  linarith

/-- Pairwise existential feasibility is insufficient for a common GARP split. -/
theorem pairwise_not_joint :
    (∀ i j : Fin 3, i < j → PairFeasible i j) ∧
    ¬ (∃ x : Fin 3 → ℝ, ∃ h : Interior id x,
      GARP (observations id x h).memberA ∧
      GARP (observations id x h).memberB) :=
  ⟨every_pair, no_common_schedule⟩

end
end PairwiseObstruction
