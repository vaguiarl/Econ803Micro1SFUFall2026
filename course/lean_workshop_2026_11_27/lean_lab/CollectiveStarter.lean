import HouseholdSupplied

/-!
Core exercise: ordinary GARP for each member characterizes collective rationalization
of observed private splits at common prices. The sufficient direction is supplied;
prove the necessary direction and exhibit the failure of aggregate GARP.
This is a restricted classical characterization, with no economic novelty claim.
-/
set_option autoImplicit false
namespace CollectiveAfriat
open MathEconLib.RevealedPreference
variable {L : ℕ} {T : Type*} [Fintype T] [Nonempty T]

/- Exercise 1 (main economic step). Move this declaration outside its comment.
Hold the other member's observed bundle fixed. An affordable strict improvement
for one member would be a feasible household Pareto improvement.
theorem member_rationalization_of_pareto
    (DA DB : Dataset L T) (hprice : DA.price = DB.price)
    (vA vB : Utility L)
    (hpareto : ∀ t, ParetoEfficient vA vB (DA.price t) (DA.choice t) (DB.choice t)) :
    UtilityRationalizes DA vA ∧ UtilityRationalizes DB vB := by
  -- Supply your proof.
-/

/- Exercise: compose the previous fact with the supplied library theorem.
theorem member_GARP_of_household
    (DA DB : Dataset L T) (hprice : DA.price = DB.price)
    (hH : HouseholdRegularRationalization DA.price DA.choice DB.choice) :
    GARP DA ∧ GARP DB := by
  -- Supply your proof.
-/

/- Exercise: compose the previous fact with the supplied library theorem.
theorem household_iff_member_GARP
    (DA DB : Dataset L T) (hprice : DA.price = DB.price) :
    HouseholdRegularRationalization DA.price DA.choice DB.choice ↔ GARP DA ∧ GARP DB := by
  -- Supply your proof.
-/

#check household_of_member_GARP
#check garp_of_strictlyIncreasing_utilityRationalization

/- Exercise 2: certify the member datasets, then show aggregate GARP fails.
The public table has a private instructor proof. This is a synthetic counterexample,
not a new economic impossibility theorem. -/
namespace AggregateCounterexample
def price : Fin 2 → Bundle 2 := ![![2, 1], ![1, 2]]
def splitA : Fin 2 → Bundle 2 := ![![1, 0], ![0, 9]]
def splitB : Fin 2 → Bundle 2 := ![![9, 0], ![0, 1]]
def UA : Fin 2 → ℝ := ![0, 20]
def UB : Fin 2 → ℝ := ![20, 0]
def lamA : Fin 2 → ℝ := ![3, 1]
def lamB : Fin 2 → ℝ := ![1, 3]

def dataA : Dataset 2 (Fin 2) where
  price := price
  choice := splitA
  price_pos := by intro t i; fin_cases t <;> fin_cases i <;> norm_num [price]
  choice_nonneg := by intro t i; fin_cases t <;> fin_cases i <;> norm_num [splitA]
def dataB : Dataset 2 (Fin 2) where
  price := price
  choice := splitB
  price_pos := dataA.price_pos
  choice_nonneg := by intro t i; fin_cases t <;> fin_cases i <;> norm_num [splitB]
def aggregate : Dataset 2 (Fin 2) where
  price := price
  choice := fun t => splitA t + splitB t
  price_pos := dataA.price_pos
  choice_nonneg := by intro t i; exact add_nonneg (dataA.choice_nonneg t i) (dataB.choice_nonneg t i)


/-
theorem A_GARP : GARP dataA := by
  -- Supply your proof.
-/

/-
theorem B_GARP : GARP dataB := by
  -- Supply your proof.
-/

/-
theorem household_rationalizable :
    HouseholdRegularRationalization price splitA splitB := by
  -- Supply your proof.
-/

/-
theorem aggregate_strict_cycle :
    StrictlyCheaperAt aggregate.price aggregate.choice (0 : Fin 2) 1 ∧
    StrictlyCheaperAt aggregate.price aggregate.choice (1 : Fin 2) 0 := by
  -- Supply your proof.
-/

/-
theorem aggregate_not_GARP : ¬ GARP aggregate := by
  -- Supply your proof.
-/

end AggregateCounterexample
end CollectiveAfriat
