# From a textbook claim to a Lean proof

Start with the conclusion the student needs. Work backwards until each
remaining step follows from a definition, an existing theorem or a precise
new lemma. The [chapter index](STATEMENTS.md) records the reach of each
argument. See the [project guide](README.md) for build instructions.

## Choose the proof environment

Start new work in [Textbook](mel/Textbook.lean). Reuse MathEconLib's economic
objects when their domains and conventions agree with the book. For example,
[Afriat](mel/Textbook/Afriat.lean) uses the library's finite dataset and adds
the implication from local nonsatiation. [Deferred acceptance](mel/Textbook/Matching.lean)
uses the library's marriage market and rejection process. Its bound counts
rounds of rejections, not individual operations.

Preserve results tied to [WGARP](Econ803/Consumer/RevealedPreference.lean)
in the existing Econ803 project. The projects currently use different Lean
versions. Before porting a result, compare domains, budgets, tie conventions
and conclusions. Compile the port and check its axioms before changing the
book's reference. A declaration from one build cannot be imported into the
other just by changing its name.

## A completed argument

To rule out a Pareto improvement, first ask what it would cost. In
[FromChoice](Econ803/Equilibrium/FromChoice.lean), a strictly preferred
bundle must cost more than wealth by optimality. A weakly preferred bundle
must cost at least wealth by local nonsatiation and continuity of expenditure.
One strict improvement therefore raises total required spending above total
wealth. Feasibility and profit maximization put the opposite bound on its
value. The file derives the household inequalities and proves the result
for exchange and for production. For coalitions, sum over their members
and use their own endowments.

## An unfinished argument

The [price map](mel/Textbook/Prices.lean) sends the simplex into itself.
At a fixed point, write each positive part of excess demand as `aᵢ` and their
sum as `S`. The fixed point gives `aᵢ = S pᵢ`. Multiplying by each excess
demand and summing gives `∑ aᵢ² = S (p · z) ≤ 0`. Every shortage vanishes.
With strictly positive prices and budget exhaustion, every market clears.

This calculation assumes a fixed point. To complete the existence result,
check the domain and continuity of the actual excess demand on the chosen
simplex, supply the fixed point argument and justify the price conditions
used for equality. In particular, demand at zero prices requires attention.

## Next proof obligations

* **Expected utility.** Derive an affine representation from an order on the
  finite lottery simplex with continuity and independence. Treat universal
  indifference separately. Prove uniqueness up to positive affine changes.
  The current [dominance proof](mel/Textbook/Risk.lean) takes utility as given.
* **Comparative statics.** State the differentiability and interior conditions
  where the book uses Roy's identity or Slutsky derivatives. A supporting
  inequality by itself need not yield an ordinary derivative.
* **Second welfare theorem.** Separate a feasible efficient allocation from
  improvements. Establish the price support and explain which assumptions
  turn a quasi equilibrium into individual optimality. Keep the quasilinear
  transfer calculation separate from this general result.

## Maintain the correspondence

1. Edit the [LyX book](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx).
   Compare the exact statement, all inherited definitions and the proof's
   hypotheses with the formal version. Include ties and boundary cases.
2. Add the proof to its project and import its module in the root library.
   In the MathEconLib project use a public `theorem` declaration beginning
   in column one. The audit collects those declarations. In the WGARP
   project include the full name in `Econ803/TrustAudit.lean`.
3. Run `python3 formal/scripts/statement_map.py`. The script compares the
   normalized text of each LyX result with its reviewed digest. A change
   to a definition outside the result requires manual follow up.
4. Review the affected rows in [statements.tsv](statements.tsv). Update
   the scope, names, missing steps and digest only after that review. Run
   `python3 formal/scripts/statement_map.py --write` to refresh links.
   This command cannot approve a changed statement.
5. From the course root run `bash formal/scripts/check.sh`. The two projects
   check their own declarations and permit only `propext`, `Classical.choice`
   and `Quot.sound` in the reported kernel assumptions. The index then
   checks the references. The editorial comparison remains a human task.
