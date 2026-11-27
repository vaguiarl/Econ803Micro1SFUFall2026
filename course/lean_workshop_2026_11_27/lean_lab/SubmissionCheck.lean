import CollectiveStarter

set_option autoImplicit false
open MathEconLib.RevealedPreference
open CollectiveAfriat

-- The named student results must have the intended types, not merely exist.
example {L : ℕ} {T : Type*} [Fintype T] [Nonempty T]
    (DA DB : Dataset L T) (hprice : DA.price = DB.price)
    (vA vB : Utility L)
    (hpareto : ∀ t, ParetoEfficient vA vB (DA.price t) (DA.choice t) (DB.choice t)) :
    UtilityRationalizes DA vA ∧ UtilityRationalizes DB vB :=
  member_rationalization_of_pareto DA DB hprice vA vB hpareto

example {L : ℕ} {T : Type*} [Fintype T] [Nonempty T]
    (DA DB : Dataset L T) (hprice : DA.price = DB.price)
    (hH : HouseholdRegularRationalization DA.price DA.choice DB.choice) : GARP DA ∧ GARP DB :=
  member_GARP_of_household DA DB hprice hH

example {L : ℕ} {T : Type*} [Fintype T] [Nonempty T]
    (DA DB : Dataset L T) (hprice : DA.price = DB.price) :
    HouseholdRegularRationalization DA.price DA.choice DB.choice ↔ GARP DA ∧ GARP DB :=
  household_iff_member_GARP DA DB hprice

example : GARP AggregateCounterexample.dataA := AggregateCounterexample.A_GARP
example : GARP AggregateCounterexample.dataB := AggregateCounterexample.B_GARP
example : HouseholdRegularRationalization AggregateCounterexample.price
    AggregateCounterexample.splitA AggregateCounterexample.splitB :=
  AggregateCounterexample.household_rationalizable
example : StrictlyCheaperAt AggregateCounterexample.aggregate.price
      AggregateCounterexample.aggregate.choice (0 : Fin 2) 1 ∧
    StrictlyCheaperAt AggregateCounterexample.aggregate.price
      AggregateCounterexample.aggregate.choice (1 : Fin 2) 0 :=
  AggregateCounterexample.aggregate_strict_cycle
example : ¬ GARP AggregateCounterexample.aggregate := AggregateCounterexample.aggregate_not_GARP

#check household_iff_member_GARP
#check AggregateCounterexample.aggregate_not_GARP
#print axioms member_rationalization_of_pareto
#print axioms household_iff_member_GARP
#print axioms AggregateCounterexample.household_rationalizable
#print axioms AggregateCounterexample.aggregate_not_GARP
