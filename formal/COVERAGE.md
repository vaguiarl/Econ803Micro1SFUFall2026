# What has Lean checked?

Find the [statement in the chapter index](STATEMENTS.md) before relying on a
proof. The current edition links all 83 numbered statements to their LyX
paragraphs and Lean declarations. The audit rejects a missing proof or a
changed statement until the correspondence is reviewed.

| Scope | What the row establishes |
|---|---|
| Checked | The compiled result covers the stated claim under the book’s hypotheses. The correspondence between the two statements was reviewed by hand. |
| Partial | The proof establishes a named step or a special case. The last column states the missing argument. |
| Open | The book has a mathematical statement for which the project claims no formal proof. |

A statement can require several lemmas. Conversely, one proof can cover a
short statement and its technical version. Counting Lean declarations would
give a misleading measure of progress. The index counts result blocks. It
does not certify exercises, definitions, prose or empirical claims.

## Examples of the boundary

* **Choice.** The [duality proof](mel/Textbook/Duality.lean) works with any
  maximizing bundle. Existence and uniqueness are separate results with
  [their own assumptions](Econ803/Consumer/Existence.lean).
* **Risk.** The [finite representation theorem](mel/Textbook/ExpectedUtility.lean)
  derives expected utility from preferences. The [compact prize theorem](mel/Textbook/CompactLottery.lean)
  extends the representation to Borel laws on compact metric prize spaces.
  [Stochastic dominance](mel/Textbook/Quantiles.lean) on the real line
  requires finite expectations for the utility being compared.
* **Equilibrium.** The [welfare proofs](Econ803/Equilibrium/FromChoice.lean)
  start from optimizing households. The [existence proofs](mel/Textbook/Walrasian.lean)
  construct a fixed point and derive equilibrium in finite pure exchange.
  The [second welfare theorem](mel/Textbook/OrdinalWelfare.lean) allows
  convex production. Strictly cheaper bundles at positive prices upgrade
  a supporting quasi equilibrium to a competitive equilibrium.
* **Sequential trade and matching.** The MathEconLib project checks
  [Arrow and Radner budgets](mel/Textbook/Sequential.lean) and
  [deferred acceptance](mel/Textbook/Matching.lean), as well as [top trading cycles](mel/Textbook/StrongCore.lean) with strict rankings. The older `coverage.json`
  records the separate WGARP project.

## Pinned WGARP certificates

The Lake project pins `vaguiarl/wgarp-lean` at commit
`d874dab846e28928f2a75b2359a0c2a8766a7b93`. The following results use that revision.

| Textbook material | Upstream certificate |
|---|---|
| GARP and Afriat inequalities | `WGARP.garp_iff_exists_afriatInequalities` |
| Constructive regular Afriat utility | `WGARP.garp_iff_hasRegularUtilityRationalization` and `WGARP.garp_iff_exists_afriatCertificate_and_regularUtility` |
| Six-way finite WGARP--CMU characterization | `WGARP.theorem_one` |
| Budget exhaustion | `WGARP.utilityDemand_expenditure_eq_wealth` |
| Compensated law of demand | `WGARP.demand_cross_expenditure`, followed by local algebra |

A clean build fetches the pinned source. The local [coalition
theorems](Econ803/Consumer/CompactCMUCharacterizations.lean) extend the finite
certificates to compact families and include strict WARP. The
[shared budget tests](mel/Textbook/PairTests.lean) compile in both projects.

## Reproduce the checks

Run `bash formal/scripts/check.sh` in the course root. See the [project
guide](README.md) for the two toolchains and [proof design](ARCHITECTURE.md)
for the review process after an edit.
