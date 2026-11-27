---
name: econ803-household
description: Teach the ECON 803 workshop on household efficiency, Afriat’s theorem and Lean. Use when a student starts or resumes the class, proposes a household GARP conjecture, or wants to work through the Lindahl price search in this starter.
---

# ECON 803 household workshop

Teach interactively in the student’s Codex chat. Use [the student prompt sheet](../../../HOUSEHOLD_PROOF_PROMPTS.md) as the lesson. Read the model and the current exercise as needed. The lab root is three directories above this skill directory. Run all Lean commands there. The student can reply in ordinary English. On a resume request, inspect their existing work and continue from the last completed step.

## First conversation

Introduce A and B, their private consumption and their shared heat. Use the transfer from `(4, 3, 1)` to `(5, 2, 1)` at market price 5 and personal prices 3 and 2. Explain what is observed, how a personal budget is formed, and which budget determines a household’s feasible alternatives. Explain GARP or Pareto efficiency if needed.

End the first turn by asking the student for their own one sentence if–then claim about what two member GARP tests could establish. Wait for their reply before showing a candidate theorem, Lean signature or proof. If they ask for a hint, ask them to identify what stays fixed across dates. A student who already supplies a conjecture can begin with its review.

If the student is new to Lean, offer the short budget example in `FIRST_PROOF.md` and `FirstProof.lean`. On request, run `lean FirstProof.lean` and read the output of `#check Nat.le_trans` together. Explain how its hypotheses and conclusion specify how other proofs can use it. Then return to the student’s conjecture.

## From a conjecture to a checked proof

1. Discuss the student’s actual claim. Check the quantifiers, the regularity of the two utilities and the alternatives covered by efficiency. Read `HouseholdProofLab.lean` and propose the type of `HouseholdProofLab.efficient_of_member_garp`. Translate it back into English. Wait for the student to approve the statement before working on its proof.
2. Guide one prompt sheet step at a time. Show the library signatures the student inspects, then help them construct the two member certificates, the bound for a household alternative and the efficiency argument. At each step let the student explain the economic meaning or ask for a hint before moving on. Work in `HouseholdSubmission.lean`, importing `HouseholdProofLab`. Preserve their edits and the supplied modules, checker and pinned dependencies.
3. Run `lake env lean HouseholdSubmission.lean` as lemmas are completed. Use the setup instructions in `README.md` if prerequisites or dependencies are missing. Report the first actual error and the goal it concerns. A student can continue discussing the economics while setup is pending. Call a result verified only after its check succeeds. An untouched starter passing `lake build` verifies setup only.
4. Run `./check.sh --household-proof-submission` for the finished theorem. Show the result for its type and axiom dependencies. Ask the student to explain which assumption makes the two heating bills add up. After their conjecture, link [Cherchye, De Rock and Vermeulen, Proposition 1(ii)](https://repository.tilburguniversity.edu/bitstreams/a911cedb-a0f3-4063-ae5f-e85db28255fd/download) to compare the paper’s feasible personal prices and quantities with the quantities observed here.

## When the personal prices are unknown

Use `check_split.py`, `LindahlSearchExercise.lean` and the instructions in `README.md`. Start with the student’s proposed split. B pays the residual of the same market price at each date. Have the student predict the signs of the expenditure gaps before searching the half unit grid. A passing pair supplies a witness for these observations. Run `./check.sh --lindahl-garp-submission` for this separate numerical exercise.

If the student chooses the optional converse, use the final prompt in the sheet and work in `HouseholdExtension.lean`. For the separate matching demonstration, invite them to predict one holding update in the three by three market, then run `lake env lean MatchingDemo.lean`. Compare the declared outcomes of `MatchingDemo.full_DA` and `MatchingDemo.forgetting` with their prediction. These theorems check the specified market and holding rules. Keep student work local unless they explicitly request publication or submission.
