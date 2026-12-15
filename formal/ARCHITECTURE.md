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

## What can be proved once?

**The same bundle solves two problems.** At an optimum, local nonsatiation
rules out spending less for the same utility. The converse uses continuity
to contract a bundle that beats the target. Keep both arguments at the
level of [sets of maximizers](mel/Textbook/Duality.lean). This preserves
ties and gives [Hicksian existence and duality](mel/Textbook/Hicksian.lean)
without imposing smoothness. The contraction argument also helps
[remove a cap](mel/Textbook/Truncation.lean) in general equilibrium.

**One supporting price calculation.** A cost minimizing bundle gives an
upper bound on expenditure at any other prices. A profit maximizing plan
gives a lower bound on profit. At a differentiability point, the same
[linear support argument](mel/Textbook/Envelope.lean) identifies either
optimizer with the gradient. The shared Hessian calculation gives symmetry.
The signs follow from the [law of supply](mel/Textbook/Supply.lean)
and the compensated law of demand. Only [the Slutsky identity](mel/Textbook/Restrictions.lean)
needs the extra step of varying wealth with expenditure.

**Two existence proofs with one economic conclusion.** A constant objective
makes every affordable bundle optimal. Thus upper hemicontinuity of
[capped demand](mel/Textbook/CappedDemand.lean) also gives it for
[budgets](mel/Textbook/BudgetContinuity.lean). A small contraction gives
lower hemicontinuity even when a price is zero. From here choose a route.

| Preferences | Fixed point variables | Lean entry |
|---|---|---|
| Strictly quasiconcave utility | Prices alone, using continuity of unique demand | `via_brouwer` |
| Convex upper contours | Prices and chosen bundles, allowing ties | `ordinalUtility` and `via_kakutani` |

Both routes call `from_price_update` in [Walrasian](mel/Textbook/Walrasian.lean).
If `a` is the positive part of excess demand and `S` its sum, a fixed
point gives `a = S p`. Affordability implies `∑ aᵢ² = S (p · z) ≤ 0`.
All shortages vanish. Each consumer therefore lies strictly below the
cap. Remove it, rule out free goods by strict monotonicity and use
budget exhaustion to turn weak market inequalities into equalities.

## A price that supports an allocation

What prevents all households from gaining at once? In the
[second welfare theorem](mel/Textbook/Welfare.lean), combine feasible
production with bundles that each household weakly prefers. Call the
resources left over after consumption the slack. The proposed allocation
leaves zero slack. If every good had strictly positive slack, local
nonsatiation would let one household improve and leave the others no
worse off. Efficiency rules that out.

The [production argument](mel/Textbook/Technology.lean) separates this
convex set from the strictly positive orthant. The resulting price supports
each firm’s plan and minimizes the bill for each household’s utility level.
This gives a quasi equilibrium. Suppose a household could afford a strictly
preferred bundle. Mix in a little of a strictly cheaper bundle. Continuity
preserves the strict preference while the bill falls below the minimum.
That contradiction is the step from support to demand.

| Where the argument is used | What is reused |
|---|---|
| [Rankings and transfers](mel/Textbook/OrdinalWelfare.lean) | The [continuous ranking](mel/Textbook/Ordinal.lean) from the existence proof, without its strong monotonicity hypothesis |
| [Interior allocations and inattention](mel/Textbook/SmoothWelfare.lean) | Apply the same separation to feasible directions. Each household’s gradient and perceived price vector must lie on the same ray. |
| [Production costs](mel/Textbook/Cost.lean) | A technology target plays the role of a utility level in the Hicksian problem. The same envelope argument gives conditional demands and their price effects. |
| [Partial equilibrium](mel/Textbook/Partial.lean) | One increasing marginal schedule works for supply and for demand after changing signs. The same cutoff handles a firm that stays idle and a household that buys nothing. |

## What can move between projects?

For a dataset with prices and purchases indexed by observation, the two
libraries use the same signed expenditure gap. WGARP also requires at least
two goods and nonzero purchases. [PairTests](mel/Textbook/PairTests.lean)
expresses both tests on the common fields. The audit compiles the same
source against both interfaces, changing only the import and namespace,
then checks definitional equality with WGARP and the strict WARP predicate.
The [full characterization](Econ803/Consumer/CompactCMUCharacterizations.lean)
uses WGARP’s pairwise certificates and minimax theorem. The same
[matrix construction](Econ803/Consumer/MatrixCoalitions.lean) handles
strict and weak utility comparisons. Only the [strict pair
construction](Econ803/Consumer/StrictPairUtilities.lean) needs new curvature.

The same design keeps the economic inputs explicit in other chapters.

* The [portfolio](mel/Textbook/RiskDemand.lean) and [risk data](mel/Textbook/RiskTest.lean)
  arguments use supporting slopes. Differentiability pins down the slope in
  the portfolio problem. At a kink equal consumption levels may support
  different slopes in different observations.
* The [continuum goods proof](mel/Textbook/Continuum.lean) feeds a finite
  matrix of bills to the library’s GARP theorem. The choice set still
  contains arbitrary positive elements of the weak dual. A positive price
  floor bounds their norm and weak star compactness gives attainment.
* [Shannon choice](mel/Textbook/Shannon.lean) uses MathEconLib’s finite
  probability distributions. The Gibbs bound handles zero probabilities.
  The converse restricts deviations to the active actions.
* [Compact lotteries](mel/Textbook/CompactLottery.lean) use Mathlib’s weak
  topology on probability laws. [Quantiles](mel/Textbook/Quantiles.lean)
  couple distributions with atoms. The [surplus proof](mel/Textbook/WDZ.lean)
  derives the choice gradient under almost sure uniqueness.
* The [housing algorithm](mel/Textbook/Housing.lean) adapts the cycle
  routine in the author’s matching project. The [strong core proof](mel/Textbook/StrongCore.lean)
  uses removal stages twice. Earlier houses cost more. The first stage where
  another allocation differs supplies a blocking coalition.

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
