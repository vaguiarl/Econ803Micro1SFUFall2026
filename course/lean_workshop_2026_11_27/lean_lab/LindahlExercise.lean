import LindahlDemo

/-!
Work in the two-date example in LindahlDemo.lean. First solve by hand, then
move each example below out of its comment and supply its proof. Replace
neither the premises nor the conclusion. Run `lake env lean LindahlExercise.lean`
after building the project with `lake build`.

1. Calculate each member's two off-diagonal Afriat bounds. Dates are 0 and 1
   in Lean. Which price enters each side of the interval?
2. Add the two personalized costs for an arbitrary alternative at the first
   date. Notice the same y.q occurs in both terms.
3. Use the two verified certificates to compare total utility across all
   affordable alternatives at that date. Both multipliers equal one.
-/
set_option autoImplicit false
open LindahlDemo LindahlDemo.Example
open MathEconLib.RevealedPreference

/- Part 1. Expand the definitions in the dataset and use exact arithmetic.
example :
    pA 1 * ((data 1).q - (data 0).q) ≤ UA 1 - UA 0 ∧
    UA 1 - UA 0 ≤ pA 0 * ((data 1).q - (data 0).q) ∧
    pB 1 * ((data 1).q - (data 0).q) ≤ UB 1 - UB 0 ∧
    UB 1 - UB 0 ≤ pB 0 * ((data 1).q - (data 0).q) := by
  -- Your proof here.
-/

/- Part 2. Use add_personal_costs and price_split.
example (y : Allocation) :
    dot (price (pA 0)) (bundle y.a y.q) + dot (price (pB 0)) (bundle y.b y.q) =
    cost (marketP 0) y := by
  -- Your proof here.
-/

/- Part 3. Apply weighted_max, then simplify the two multipliers.
example (y : Allocation) (budget : cost (marketP 0) y ≤ cost (marketP 0) (data 0)) :
    utility UA one pA Allocation.a data y + utility UB one pB Allocation.b data y ≤
    utility UA one pA Allocation.a data (data 0) + utility UB one pB Allocation.b data (data 0) := by
  -- Your proof here.
-/
