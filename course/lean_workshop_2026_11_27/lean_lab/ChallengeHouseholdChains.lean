import HouseholdChains

/-!
# Which observation rules out a price split?

Run `lake build HouseholdChains` and then `lake env lean ChallengeHouseholdChains.lean`.
The note numbers its three dates 1, 2, 3. Lean uses 0, 1, 2.
-/
namespace HouseholdChallenge
open HouseholdGARP ObservableHousehold UniversalChains
noncomputable section

/-- The three observations from the diagrams, with a replaceable third price. -/
def record (p : ℝ) (hp : 0 < p) : RawObservations (Fin 3) where
  data := PairwiseObstruction.data
  market := ![2, 1, p]
  nonneg := by intro t; fin_cases t <;> norm_num [PairwiseObstruction.data]
  market_positive := by intro t; fin_cases t <;> simp [hp]

/-- From date 1 go to 3, then 2. The bound reaches the full price at date 2. -/
theorem original_chain_fails : ¬ testFrom (record 3 (by norm_num)) 0 0 [2, 1] := by
  norm_num [testFrom, cutA, cutB, cutoff, record, PairwiseObstruction.data]

/-- A single failed sequence rules out all common supporting price schedules. -/
example : ¬ SplitGARP (record 3 (by norm_num)) := by
  intro split
  have allDates := (allDateSequences_iff_splitGARP _).mpr split
  exact original_chain_fails (allDates 0 [2, 1])

/-
Try lowering the third price to 5/2. Which implication in this same chain
changes? Can you exhibit positive personal prices that pass every date
sequence? A check of this single sequence proves only that it passes.
-/
#check allDateSequences_iff_splitGARP
#check allDateSequences_iff_supported
#print axioms allDateSequences_iff_supported
#check PairwiseObstruction.pairwise_not_joint

end
end HouseholdChallenge
