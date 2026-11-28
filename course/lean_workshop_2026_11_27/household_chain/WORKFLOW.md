# How I developed the household chain axiom

Victor H. Aguiar · ECON 803

In class we gave Codex a small household dataset and asked it to find two personal prices that added up to the price of heat. Lean could check a proposed division. But suppose the search came back empty. Had we ruled out the household model, or had we simply missed the right prices? That question led me to ask for an axiom a student could state using only observed prices and purchases.

### I worked backward from the theorem I wanted

I wrote down both sides first. On the economic side, one division of the price at each date must explain both people across the entire record. On the observable side, I wanted a statement beginning **for every sequence of dates**. I used Codex to trace the implications backward and to inspect which lemmas already existed. The collective demand literature had already characterized rationality through personalized GARP. The job here was to eliminate the unknown personal prices for the particular household we studied. [Cherchye, De Rock and Vermeulen](https://doi.org/10.1093/restud/rdq018) · [Model and theorem](note/Revealed_Bounds_on_Lindahl_Prices.pdf)

### I reused the part of Afriat that gives the multipliers

Once a candidate division is fixed, A and B each face an ordinary consumer problem with two goods. My earlier contribution to MathEconLib exposed the utility levels and the positive multipliers in the finite Afriat theorem. I needed those multipliers to connect the two consumers. Here are the two applications in the household proof. In Lean, `.1` uses the forward direction of an equivalence.

```lean
  obtain ⟨UA, a, ha, hcertA, hregA⟩ :=
    (garp_iff_exists_afriatCertificate_and_regularUtility H.memberA).1 hA
  obtain ⟨UB, b, hb, hcertB, hregB⟩ :=
    (garp_iff_exists_afriatCertificate_and_regularUtility H.memberB).1 hB
```

Here `a t` and `b t` are the two multipliers at date `t`. Divide each member’s utility gain inequality by their own multiplier and add. An extra unit of shared heat then costs the household exactly $p_{At}+p_{Bt}=P_t$. A feasible change cannot make both members weakly better off and one strictly better off. Lean could reuse the individual utility construction and check the household step I had added. [My Afriat pull request](https://github.com/matheconlib/matheconlib/pull/296) · [Pinned theorem in MathEconLib](https://github.com/matheconlib/matheconlib/blob/e32922f1c700f7a0f2571e6cf13a1be5fd5adbe5/MathEconLib/RevealedPreference/Afriat.lean#L115) · [Two applications](../lean_lab/HouseholdChains/HouseholdGARP.lean) · [Adding the inequalities](../lean_lab/LindahlDemo.lean)

### I tried to break the simplest observable test

I reused my Lean proof for two goods to reduce each person’s GARP check to comparisons between pairs at a fixed schedule. That suggested a tempting shortcut. Could we give each pair of dates its own prices and stop there? In the three date example, one pair forces A’s price at date 3 below 1, and another forces B’s price there below 2. The market price is 3. Each pair has a witness, yet they cannot share one. This is the distinction I want you to see in the diagram. [Two goods proof](../lean_lab/HouseholdChains/PlanarHousehold.lean) · [Three date counterexample](../lean_lab/HouseholdChains/PairwiseObstruction.lean) · [Diagram](figures/household_price_compatibility.pdf)

The next step was to carry a bound from one comparison into the next. When heat falls, use A’s break even price. When heat rises, use B’s break even price and the fact that B pays the residual. If a chain exhausts the market price, a positive division is impossible. The harder direction runs backward again. If every chain leaves room, its forced bounds let us construct one interior division at every date. Only then do we apply Afriat to the two members. [Chain proof](../lean_lab/HouseholdChains/UniversalChains.lean) · [Constructing prices](../lean_lab/HouseholdChains/ThresholdRealization.lean)

### How you can audit the result

I used exact fractions to compare the chain rule with an independent full GARP search on 5,842 finite datasets. Lean checks the general equivalence with simultaneous GARP and the rationalization with personal optima and household Pareto efficiency. The multiplier argument from the weighted household program back to personal budgets is in Appendix A. The graph algorithm’s running time is proved in the text. These are two places to extend the formalization. [Run the audit and try a counterexample](README.md#verify-it-in-codex)

To repeat the backward proof exercise yourself, paste this into Codex with the workshop folder open.

```text
Open HouseholdChains/HouseholdGARP.lean under lean_lab. Start at efficient_of_member_garp.
Explain why the proof needs each person's positive multiplier. Then show me the precise
conclusion of weighted_max. Ask me where the condition that the two prices add up enters.
Now remove the supplied price division on paper. Help me identify which claim Afriat
leaves open and where UniversalChains.lean proves it. Let me propose the next step.
```
