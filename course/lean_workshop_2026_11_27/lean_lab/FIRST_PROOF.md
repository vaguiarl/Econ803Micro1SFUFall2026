# Your first Lean proof

Lean is a programming language and a proof assistant. You write a mathematical claim, and Lean checks that your proof derives that claim from the hypotheses you give it.

A purchase costs at most your income, and your income is at most a spending limit. Can you prove that the purchase respects the limit? We use natural numbers, so you can think of all three amounts as whole cents.

Open the `lean_lab` folder in VS Code with the Lean 4 extension. Open [FirstProof.lean](FirstProof.lean) and the Lean Infoview. Move the cursor to the end of each line below.

| At the end of this line | What to look for |
| --- | --- |
| `#eval decide ((7 : Nat) ≤ 10)` | Lean evaluates the comparison for these two numbers and returns `true`. |
| `#check Nat.le_trans` | Lean displays the type of the transitivity rule. Two linked inequalities yield a third. |
| `cost ≤ limit := by` | Above `⊢` are the hypotheses you may use. After `⊢` is your goal, `cost ≤ limit`. |
| `apply Nat.le_trans affordable` | You have supplied the first link, `cost ≤ income`. The remaining goal is `income ≤ limit`. |
| `exact cap` | The hypothesis `cap` has exactly the required type. The Infoview reports `No goals`. |

The theorem covers every choice of the three amounts satisfying its two hypotheses. The final `#check budget_trans` displays the statement you can now reuse.

**Try a mistake.** In a working copy, replace `exact cap` with `exact affordable`. Read the expected and supplied inequalities in the diagnostic. Restore `exact cap` and save. From the `lean_lab` folder, run `lean FirstProof.lean` to check the whole file.

**Try it on a household budget.** A child's spending is at most her allowance, her allowance is at most household income, and household income is at most a credit limit. Prove that her spending respects the credit limit. Which two inequalities would you combine first? Can you use `budget_trans` twice?
