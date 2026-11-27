# Propose and prove a household theorem

[Open the lab in the lecture](https://vaguiarl.github.io/Econ803Micro1SFUFall2026/#lab-start)

One more hour of heat costs $5. A pays $3 and B pays $2. Both enjoy the same hour. What can their individual choices tell us about the household?

- At each date observe private spending for A and B, shared heat Q, and the market price P. For this proof you are given positive personal prices that add to P.
- Each member faces prices (1, πᵢ) and chooses (cᵢ, Q). GARP on that member’s observations lets us construct a utility and a bound on utility gains.
- An affordable Pareto improvement would leave both people at least as well off and make one strictly better off. Can the two bounds rule it out at every date?

Open the starter’s lean_lab folder in Codex. Run lake exe cache get and lake build. Start one chat for the lab and paste the prompts in order.

Use the first six prompts in the same Codex chat. Review the proposed theorem before approving its proof. The last prompt is an optional extension.

## A two minute demonstration

Open `AfriatDemo.lean`. Assume `D` is a finite, nonempty dataset and `h : GARP D`. Ask Codex to explain what this line of Lean returns:

```lean
(garp_iff_hasRegularUtilityRationalization D).1 h
```

The result has type `HasRegularUtilityRationalization D`. Try replacing `.1` with `.2` in a scratch example. Lean now expects a rationalization proof as its argument. Your proof `h` establishes GARP. Read the two types aloud and restore the forward direction.

The household proof needs more information. The prompt below asks Codex to find the theorem that also returns the support inequalities and multipliers.

## Ask Codex for a conjecture you can defend

Decide what the data can establish before writing any Lean.

```text
Read HouseholdProofLab.lean. Propose a theorem for finite, nonempty household data with a supplied Lindahl price split and GARP for each member. Write the assumptions and conclusion in economics language, then give a Lean signature named efficient_of_member_garp in namespace HouseholdProofLab. Put the two utility functions before “for every date.” Contrast your claim with uniqueness: what happens if we double A’s utility? Show the proposal in chat and wait for me to approve it.
```

**Check your work.** Read it aloud. One pair of utilities must work at all dates. Each date may have its own welfare weights.

## Find the Afriat result that carries the proof

Two theorems both say a utility exists. Only one also hands you the numbers you need.

```text
Work in lean_lab. Create HouseholdSubmission.lean with import HouseholdProofLab. Open MathEconLib.RevealedPreference. Use #check on garp_iff_hasRegularUtilityRationalization and garp_iff_exists_afriatCertificate_and_regularUtility. Also inspect LindahlDemo.weighted_max and LindahlDemo.efficient_of_weighted_max. Run lake env lean HouseholdSubmission.lean. From the actual signatures, tell me which forward implication supplies the positive multipliers and the support inequalities.
```

**Check your work.** Find Uᵗ and λᵗ in the output. A bare existence proof for an arbitrary utility does not supply this particular certificate.

## Use the library once for each person

A and B face different personal prices. The two calls must use their respective datasets.

```text
In HouseholdSubmission.lean, prove a helper for an arbitrary member dataset D. From GARP D, return Afriat levels, positive multipliers, the inequalities, and regularity and rationalization of the very same envelope. Use the forward direction of the library equivalence. Check the helper on H.memberA and H.memberB with their own GARP hypotheses. Compile. Show me the two calls and explain which data change between them.
```

**Check your work.** The two certificates may differ. Keep the link between each certificate and the envelope utility it constructs.

## Turn two personal bounds into one household bound

An alternative can move money between the two people. Only its total cost must fit the household budget.

```text
In HouseholdSubmission.lean, write a lemma for an arbitrary date t and an alternative y affordable at the household’s market price. Use LindahlDemo.weighted_max with the two Afriat certificates. Explain why the two support bounds are divided by the positive multipliers at t and why the shared heat bills add to P times y.q. Compile the lemma. Check whether your proof accidentally assumes y is affordable for each person separately.
```

**Check your work.** Each member sees the same change in heat. The welfare weights are 1/λᴬᵗ and 1/λᴮᵗ.

## Close the efficiency theorem in Lean

The last step is a contradiction. A strict gain for either person would raise the positively weighted sum.

```text
Now prove HouseholdProofLab.efficient_of_member_garp in HouseholdSubmission.lean for arbitrary H. Use your two certificates to choose the envelope utilities once. Supply their regularity and individual rationalization. At each date combine your household bound with LindahlDemo.efficient_of_weighted_max. Compile after each completed lemma. If Lean rejects a line, show the first error, the goal and the proposed repair. Keep the approved theorem statement fixed. Use no sorry, admit or new axioms.
```

**Check your work.** The proof must cover every affordable alternative at every observed date, including transfers of private spending.

## Test what your proof actually establishes

A green check establishes the statement Lean read. Now check that it is the economics you intended.

```text
Run ./check.sh --household-proof-submission and show me the output for the exact theorem type and its axiom dependencies. Explain one assumption your proof used. Try pricing one shared hour at 4 for A and 2 for B when the market price is 5. Which accounting identity fails? Does that calculation alone refute every efficiency claim? Finally, explain what still has to be found when only market prices are observed.
```

**Check your work.** For the hidden price exercise you must find one split that passes GARP for both members before applying this theorem.

## Optional: propose the converse

You have proved one direction. Can the same library help you prove a converse for this model?

```text
In a new HouseholdExtension.lean importing HouseholdProofLab, propose two candidate converses. Compare assuming only household Pareto efficiency with assuming EfficientRationalization H at the supplied prices. Inspect which individual optimality hypotheses the reverse Afriat implication needs. Choose a defensible theorem, state it for both members, and pause for my approval. Then prove it, run lake env lean HouseholdExtension.lean, and report exactly which parts of the household hypothesis you used.
```

**Check your work.** Explain why personal budget optimality matters when the proposed conclusion is GARP at these particular prices.

## If a proof gets stuck

```text
Show the first Lean error exactly. Print the current goal and the type of the term you supplied. Explain the economic difference, propose one small edit, and rerun the same command. Keep the theorem and its assumptions fixed.
```
