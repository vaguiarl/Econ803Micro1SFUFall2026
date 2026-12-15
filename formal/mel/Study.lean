import Textbook.BreadLimit

/-!
Work through the example in the introduction on paper first.
From formal/mel run lake build, then lake env lean Study.lean.

Read Optimal r w k x₁ x₂ as “at bread price r, wealth w and stock k,
the bundle (x₁, x₂) is optimal.” The other good costs one.
Open the two definitions before reading any proof. Where does the
household get permission to leave some of its wealth unspent?
-/

open Textbook.BreadLimit

#print Feasible
#print Optimal

-- Predict the answer with two kilos on the shelf.
example : Optimal 2 12 2 2 8 := by
  have h := bread_limit_optimal 2 12 2 (by norm_num) (by norm_num) (by norm_num)
  norm_num [quantity, min_def] at h
  exact h

-- Now the baker puts two more kilos on display.
example : Optimal 2 12 4 3 6 := by
  have h := bread_limit_optimal 2 12 4 (by norm_num) (by norm_num) (by norm_num)
  norm_num [quantity, min_def] at h
  exact h

-- Which hypothesis changes when we ask for uniqueness?
#check bread_limit_optimal
#check bread_limit_unique

-- With an empty shelf, find two different optimal expenditures.
example : Optimal 2 12 0 0 0 ∧ Optimal 2 12 0 0 12 := by
  have h := zero_limit_not_unique 2 12 (by norm_num)
  exact ⟨h.1, h.2.1⟩

-- Can you describe all the answers, including the two above?
example (x₁ x₂ : ℝ) :
    Optimal 2 12 0 x₁ x₂ ↔ x₁ = 0 ∧ 0 ≤ x₂ ∧ x₂ ≤ 12 :=
  zero_limit_iff 2 12 x₁ x₂

-- Try a price of 3, wealth of 18 and a limit of 1. Predict both quantities
-- first. Ask an AI assistant to change only the data and the proposed bundle
-- in the first example. Explain why the same general proof still applies.
#print axioms bread_limit_optimal
#print axioms bread_limit_unique
#print axioms zero_limit_iff
