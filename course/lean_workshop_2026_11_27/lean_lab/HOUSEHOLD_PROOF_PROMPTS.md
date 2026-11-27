# Propose and prove a household theorem

[Open the lab in the lecture](https://vaguiarl.github.io/Econ803Micro1SFUFall2026/#lab-start)

To do the workshop inside Codex, download the [student project](https://raw.githubusercontent.com/vaguiarl/Econ803Micro1SFUFall2026/main/course/lean_workshop_2026_11_27/ECON803_Household_Lean_Starter.zip), extract it, and open the `lean_lab` folder as a project. In a new Codex chat, send `$econ803-household`. The tutor will present the model and wait for your conjecture.

One hour of heat costs $5. A pays $3 and B pays $2. They enjoy the same heat, but they can disagree about spending an extra dollar on it.

- Start with the observed household and a proposed division of the heating price.
- Read the two model pages. Use the transfer example to distinguish what each person can buy from what the household can afford.
- Write your own if–then conjecture before asking Codex for a Lean statement.

Open the starter’s lean_lab folder in Codex. Run lake exe cache get and lake build. Start one chat for the lab and paste the prompts in order.

Use the first six prompts in the same Codex chat. Review the proposed theorem before approving its proof. The last prompt is an optional extension.

## Economic model

### The household and its budget

A and B can transfer private consumption between them. They share the same heating level. One unit of private consumption costs one dollar.

**What we observe**

Dates t form a finite, nonempty set. At each date we observe A’s and B’s private consumption cᵗ(A), cᵗ(B), shared heat Qᵗ, and its market price Pᵗ > 0. All quantities are nonnegative.

**What we supply**

At every date, take two positive personal prices πᵗ(A) and πᵗ(B) with πᵗ(A) + πᵗ(B) = Pᵗ. These proposed Lindahl prices can change across dates. The household pays for each unit of heat once.

**Which alternatives are feasible?**

Define household income by observed spending, Mᵗ = cᵗ(A) + cᵗ(B) + PᵗQᵗ. An alternative (a, b, q) ≥ 0 is feasible at t if a + b + Pᵗq ≤ Mᵗ. Here a goes to A, b goes to B, and both enjoy q.

**On paper.** At (4, 3, 1) with P = 5, the household spends 12. Can it choose (5, 2, 1) instead? Keep this transfer in mind.

### What would explain the observations?

Member i is either A or B. A candidate utility uᵢ(c, q) values that person’s own private consumption and the shared heat. The same uᵢ must apply at every date.

**The personal budget and GARP**

Set mᵗ(i) = cᵗ(i) + πᵗ(i)Qᵗ. Member i can afford any (c, q) ≥ 0 with c + πᵗ(i)q ≤ mᵗ(i). Test GARP across dates for each member’s choices (cᵗ(i), Qᵗ) at prices (1, πᵗ(i)).

**Individual rationalization**

Seek continuous, concave, strictly increasing utilities. On every observed personal budget, the chosen bundle must attain at least as much utility as every affordable bundle. Ties are allowed.

**Household Pareto efficiency**

Compare the observation with every feasible (a, b, q) on the household budget. A Pareto improvement gives both members at least their observed utility and at least one member strictly more. Efficiency rules out such an alternative.

**On paper.** At the split (3, 2), A’s bill for (5, 2, 1) is 8, above A’s budget of 7. Which budget governs efficiency? Write one sentence saying what two GARP tests might imply.

### Write your conjecture

For the GARP test, write $x_i^t=(c^t(i),Q^t)$ and $p_i^t=(1,\pi^t(i))$. At date $t$, the choice from $s$ was affordable exactly when $p_i^t\cdot x_i^s\leq p_i^t\cdot x_i^t$. GARP rules out a chain of weak affordability comparisons with a strictly cheaper return. Apply this test separately to each member using the supplied split.

For a feasible alternative $(a,b,q)$, the two comparisons use $u_A(a,q)$ and $u_B(b,q)$. Before opening Lean, write an if–then claim. What properties of the data would you check? Which objects would your claim say exist, and which allocations would those objects have to explain?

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
Read the economic model in HOUSEHOLD_PROOF_PROMPTS.md. Ask me for my one sentence conjecture and wait. Then compare it with your own. List the data, the GARP hypotheses and what must be proved. Decide which objects stay fixed across dates. Use HouseholdProofLab.lean to propose a Lean signature named efficient_of_member_garp in namespace HouseholdProofLab. Would doubling A’s utility change the choices? Show me the signature and wait for my approval before proving it.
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
