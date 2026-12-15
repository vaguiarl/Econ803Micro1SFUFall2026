# What has Lean checked?

Find the [statement in the chapter index](STATEMENTS.md) before relying on a
proof. Each row links to the LyX paragraph. Each checked or partial row also
links to the declarations used for that result.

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
* **Risk.** The [finite dominance theorem](mel/Textbook/Risk.lean) compares
  the expected utilities of two lotteries. Deriving an expected utility
  representation from preferences over lotteries remains open.
* **Equilibrium.** The [welfare proofs](Econ803/Equilibrium/FromChoice.lean)
  start from optimizing households. The [price proof](mel/Textbook/Prices.lean)
  starts from a fixed point. A formal proof of its existence is still needed.
  The general second welfare theorem also remains open.
* **Sequential trade and matching.** The MathEconLib project checks
  [Arrow and Radner budgets](mel/Textbook/Sequential.lean) and
  [deferred acceptance](mel/Textbook/Matching.lean). The older `coverage.json`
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

Because the upstream commit is a normal Lake dependency, these are no longer
conditional on an environment variable. A clean build fetches and compiles the
recorded source.

## Reproduce the checks

Run `bash formal/scripts/check.sh` in the course root. See the [project
guide](README.md) for the two toolchains and [proof design](ARCHITECTURE.md)
for the review process after an edit.
