# Which results can I check in Lean?

Of 83 result statements, **22** have a matching proof, **18** have a related proof with a specific gap and **43** still need a formal proof in this project.

Click a topic for its LyX paragraph or a declaration for its Lean proof. Read the assumptions first. For example, a proof that a fixed point clears markets still needs a separate argument that a fixed point exists.

The count includes theorems, propositions, lemmas, corollaries, facts and claims. The short and full versions of a result each have a row. Definitions, exercises, examples, empirical claims and unnumbered arguments are outside this count. A proof may use stronger conclusions or weaker assumptions than the text. Matching a formal statement to the economics requires editorial judgment.

Run <code>bash formal/scripts/check.sh</code> from the course root to build both projects, audit the proofs and check this index. See the [project guide](README.md).

### Examples checked separately

* Follow Ana and Luis from Chapter 1 to Chapter 11. Read [household_unique](mel/Textbook/Bakery.lean#L31), [firm_profit_bound](mel/Textbook/Bakery.lean#L52), [bread_clearing_iff](mel/Textbook/Bakery.lean#L60) and [pareto_certificate](mel/Textbook/Bakery.lean#L95). For a change in ownership, see [distribution_accounting](mel/Textbook/Bakery.lean#L65) and [distribution_pareto_certificate](mel/Textbook/Bakery.lean#L74). Both cases assume no smoke damage.
* Compare the next slice with a whole kilo. The exact changes in [household_utility_change](mel/Textbook/Margins.lean#L13) and [firm_profit_change](mel/Textbook/Margins.lean#L18) give the two private calculations. Holding the owner’s consumption fixed uses [compensated_resource_balance](mel/Textbook/Margins.lean#L24) and [compensated_utility_change](mel/Textbook/Margins.lean#L30). See [third_kilo_improvement](mel/Textbook/Margins.lean#L36) for the numerical trade. The exact bounds and cutoff in the bargaining diagram are [slice_trade_interval](mel/Textbook/Margins.lean#L50) and [slice_trade_cutoff](mel/Textbook/Margins.lean#L66). The interpretation of the first order terms requires feasible directions.
* Chapter 11 revisits the exchange question on the Fall 2026 final. Start with [endpoint_two](mel/Textbook/ReplicaCore.lean#L44), add a pair with [add_pair](mel/Textbook/ReplicaCore.lean#L66) and apply induction in [endpoint_all](mel/Textbook/ReplicaCore.lean#L82). The interval calculation uses [capacity_gap](mel/Textbook/ReplicaCore.lean#L99) and [sharp_counts](mel/Textbook/ReplicaCore.lean#L106). Equal treatment, the full interval characterization and general convergence are outside these Lean proofs.
* The cost efficiency example has supremum one and fails the test at one. Read [example_matrix](mel/Textbook/Applications.lean#L12) and [ccei_endpoint](mel/Textbook/Applications.lean#L39) together.
* Chapter 15 uses [calibrate](mel/Textbook/Applications.lean#L79) to recover expenditure shares at positive income. This check does not identify counterfactual elasticities.

## Utility Maximization and Consumer Demand

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Existence and compactness](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L1227) | Checked | [exists_utilityDemand](Econ803/Consumer/Existence.lean#L22), [utilityDemandSet_compact](Econ803/Consumer/Existence.lean#L60) | Continuity on the orthant, positive prices and nonnegative wealth suffice. |
| [Demand and value continuity](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L1343) | Checked | [utilityDemand_upperHemicontinuousAt](Econ803/Consumer/Existence.lean#L70), [continuousAt_indirectUtility](Econ803/Consumer/Existence.lean#L94) | The price and wealth domain is open and positive. |
| [Budget exhaustion](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L1545) | Checked | [demanded_bundle_exhausts_budget_of_locallyNonsatiated](Econ803/Consumer/Existence.lean#L167) | The better point is required to lie in the orthant. |
| [Scale, convexity and uniqueness](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L1585) | Checked | [utilityDemand_scale_iff](Econ803/Consumer/Demand.lean#L46), [utilityDemandSet_convex](Econ803/Consumer/Existence.lean#L127), [existsUnique_utilityDemand](Econ803/Consumer/Existence.lean#L152) | Convex and strictly convex preferences use the corresponding upper contour and strict mixture properties of utility. |

## Duality, Comparative Statics, and Welfare

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Indirect utility properties](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L4009) | Partial | [continuousAt_indirectUtility](Econ803/Consumer/Existence.lean#L94) | Continuity is checked. Prove the remaining shape and monotonicity claims for the value function. |
| [Marshallian and Hicksian optimality](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L4438) | Checked | [marshallian_to_hicksian](mel/Textbook/Duality.lean#L30), [hicksian_to_marshallian](mel/Textbook/Duality.lean#L66) | The two implications hold for any optimizer, including ties. The reverse implication needs a target above utility at zero. |
| [Expenditure properties](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L4526) | Partial | [expenditure_homogeneous](Econ803/Consumer/Duality.lean#L49), [expenditure_concave](Econ803/Consumer/Duality.lean#L69) | The two price properties assume attained minima. Add attainment, monotonicity and continuity in the target. |
| [Hicksian demand](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L4764) | Partial | [hicksian_to_marshallian](mel/Textbook/Duality.lean#L66) | Target attainment is checked for optimizers. Prove existence, compactness, price scaling and convexity. |
| [Shephard's lemma](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L4932) | Partial | [hicksian_bundle_is_supergradient](Econ803/Consumer/Duality.lean#L93) | Pass from a supporting plane to the differentiable envelope. |
| [Compensated price effects](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L5057) | Open | Pending | Derive the Hessian, symmetry, curvature and homogeneous null direction. |
| [Consumer duality identities](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L5188) | Partial | [marshallian_to_hicksian](mel/Textbook/Duality.lean#L30), [hicksian_to_marshallian](mel/Textbook/Duality.lean#L66) | Prove existence for the expenditure problem and assemble the identities as equalities of sets and values. |
| [Slutsky restrictions](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L6074) | Partial | [utilityDemand_scale_iff](Econ803/Consumer/Demand.lean#L46), [demanded_bundle_exhausts_budget_of_locallyNonsatiated](Econ803/Consumer/Existence.lean#L167) | Add the differentiable Slutsky decomposition and curvature. |

## Revealed Preference and Recoverability

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Differentiated Walras identities](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L7126) | Open | Pending | Differentiate the expenditure identity in wealth and prices. |
| [Price direction of Slutsky](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L7171) | Open | Pending | Differentiate joint scaling and substitute the budget identity. |
| [Strict compensated law](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L7292) | Checked | [compensatedStrict](mel/Textbook/Comparisons.lean#L12) | WARP and exhaustion are instantiated at the two budgets. The comparison needs distinct bundles. |
| [Differential compensated law](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L7414) | Open | Pending | Pass from the finite comparison to the directional derivative for each direction. |
| [Afriat's four conditions](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L8005) | Checked | [afriat](mel/Textbook/Afriat.lean#L44), [garp_of_lns](mel/Textbook/Afriat.lean#L32), [strictIncrease_lns](mel/Textbook/Afriat.lean#L17) | At least one commodity and a finite nonempty sample. The library supplies the graph and regular utility results. |
| [Singleton coalition](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L8603) | Partial | [singletonComparison](mel/Textbook/Comparisons.lean#L22) | Pointwise comparison is checked. Formalize the coalition operators and singleton topology. |
| [WGARP and coherent CMU](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L8666) | Partial | [finite_wgarp_cmu_characterization](Econ803/Consumer/CoalitionalMultiUtility.lean#L36) | The imported result uses finite and simplex normal forms. Relate these to the compact coalition model. |
| [WARP and strict coherent CMU](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L8725) | Open | Pending | Specify the strict representation and prove both directions. |
| [Compensated comparison for preference functions](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L8794) | Checked | [compensated_law_of_demand](Econ803/Consumer/RevealedPreference.lean#L57) | The hypotheses use asymmetric comparisons, strict increase and preference demand on the two budgets. |

## Choice Without Budget Geometry

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Finite utility representation](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L10239) | Open | Pending | Rank indifference classes, then prove representation and uniqueness on the range. |
| [Countable representation](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L10341) | Open | Pending | Construct an order embedding of the quotient into the rationals. |
| [Continuous representation](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L10374) | Open | Pending | Supply the continuous representation theorem on the orthant. |
| [Exact choice implies WGARP](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L10566) | Checked | [rationalization_implies_WARP](Econ803/Choice/WARP.lean#L59) | The code calls the menu version WARP. It excludes the reverse strict choice as defined in this chapter. |

## Expected Utility and Risk

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Finite expected utility](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L11177) | Open | Pending | Build the representation and the converse from the two finite lottery lemmas. |
| [Affine representation](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L11221) | Open | Pending | Handle indifference separately, then use best and worst lotteries for normalization. |
| [Affine functions on lotteries](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L11377) | Open | Pending | Induct over the support of a finite lottery. |
| [Affine uniqueness](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L11476) | Open | Pending | Construct one positive affine change on the entire attainable interval. |
| [Local risk premium](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L11885) | Open | Pending | Control the remainder of the expectation and invert utility near the certain outcome. |
| [Finite stochastic dominance](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L11968) | Checked | [fosd](mel/Textbook/Risk.lean#L81), [fosd_strict](mel/Textbook/Risk.lean#L102) | Ordered finite prizes. A strict CDF gap must coincide with a strictly positive utility increment for strict preference. |
| [Risk portfolio conditions](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L12220) | Open | Pending | Relate the budget multiplier to marginal utility in each state. |
| [Risk data test](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L12297) | Open | Pending | Prove necessity and sufficiency, including ties at equal consumption. |
| [Compact prize spaces](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L12891) | Open | Pending | Specify the topology on lotteries and extend the finite representation. |
| [General stochastic dominance](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L12972) | Open | Pending | Prove the ordered quantile coupling and check integrability. |

## Stochastic Choice and Random Utility

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Cost efficiency for discrete bundles](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L13664) | Open | Pending | Eliminate the numeraire and establish the two maximizing sets. |
| [Logit odds](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L14071) | Checked | [logit_odds_ratio](Econ803/DiscreteChoice/Logit.lean#L51) | Finite menus with positive scale. The odds cancel the common denominator. |
| [Expected surplus derivative](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L14266) | Open | Pending | Justify interchange of the expectation and derivative under the stated tie conditions. |
| [Stochastic demand law](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L14313) | Open | Pending | Sum the two maximization inequalities before integrating. |

## Limited Attention and Costly Information

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Perceived price effects](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L14908) | Open | Pending | Differentiate the two price systems and the budget multiplier. |
| [Rational inattention probabilities](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L15125) | Open | Pending | Derive the entropy optimum and the converse on a fixed active support. |
| [Hiring cutoff](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L15381) | Checked | [hiringCutoff](mel/Textbook/Applications.lean#L59) | Given the posterior mean formula, compare the two expected payoffs with rejection at equality. |

## Aggregate Demand and Representative Consumers

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Gorman aggregation](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L15812) | Partial | [gorman](mel/Textbook/Comparisons.lean#L31) | The summation given individual Roy equations is proved. Derive these equations from the differentiable Gorman form. |
| [Aggregate WARP](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L15944) | Open | Pending | Combine compensated comparisons at normalized prices with the fixed wealth rule. |

## Theory of the Firm

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Profit function](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L16719) | Partial | [profit_homogeneous](Econ803/Firm/Profit.lean#L44), [profit_convex](Econ803/Firm/Profit.lean#L63), [profit_maximizer_is_subgradient](Econ803/Firm/Profit.lean#L83) | Attained profit values on the price domain. Add supply properties and the differentiable envelope. |
| [Cost function](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L16904) | Open | Pending | Use the production constraint to prove output curvature and the cost envelope. |
| [Aggregation of production plans](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L17000) | Partial | [profitAggregation](mel/Textbook/Comparisons.lean#L44) | The maximizing profiles and the sum of values for a fixed profile are checked. Package the aggregate profit and supply correspondences. |
| [Efficient supply](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L17049) | Partial | [profit_maximizer_is_efficient](Econ803/Firm/Profit.lean#L97) | Positive price optimality implies efficiency. The support converse needs separation. |
| [Productivity ordering](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L17355) | Open | Pending | Compare support functions at all admissible prices and prove the converse under the stated restrictions. |
| [Technology recovery](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L18098) | Open | Pending | Separate an excluded production plan from the closed convex technology. |

## Competitive Markets and Partial Equilibrium

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Normalization and Walras' law](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L19685) | Open | Pending | Sum the ownership budgets and prove invariance of both sides of the market. |
| [Partial equilibrium existence](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L19900) | Open | Pending | Check endpoints and strict monotonicity, then apply the intermediate value theorem. |
| [Partial equilibrium efficiency](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L20449) | Checked | [first_welfare](mel/Textbook/Surplus.lean#L87), [competitive_maximizes_surplus](mel/Textbook/Surplus.lean#L62) | Individual global optima, unrestricted numeraire, profit distribution and clearing imply no Pareto improvement. |
| [Partial equilibrium decentralization](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L20516) | Partial | [second_welfare](mel/Textbook/Surplus.lean#L145), [balanced_transfers](mel/Textbook/Surplus.lean#L101) | The result assumes a supporting global multiplier. A bridge from the differential conditions remains. |

## General Equilibrium

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Exchange welfare](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L22378) | Checked | [exchange_firstWelfareTheorem](Econ803/Equilibrium/FromChoice.lean#L90) | Household optimality, local nonsatiation and exact clearing in a represented exchange economy. |
| [Interior price support](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L22404) | Open | Pending | Use a separating direction to get proportional gradients and construct transfers. |
| [Excess demand identities](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L22822) | Partial | [utilityDemand_scale_iff](Econ803/Consumer/Demand.lean#L46), [demanded_bundle_exhausts_budget_of_locallyNonsatiated](Econ803/Consumer/Existence.lean#L167) | Assemble the selection result, resource bound and scale invariance at endowment wealth. |
| [Brouwer's theorem](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L23203) | Open | Pending | Needs a checked fixed point existence result on a compact convex domain. |
| [Exchange existence via Brouwer](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L23230) | Partial | [priceUpdate_inSimplex](mel/Textbook/Prices.lean#L36), [priceUpdate_fixed_nonpos](mel/Textbook/Prices.lean#L65), [priceUpdate_fixed_clears](mel/Textbook/Prices.lean#L78) | The price map and fixed point algebra are proved. Capped demand continuity, existence of a fixed point, positivity and cap removal remain. |
| [One owner and one firm](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L23691) | Open | Pending | Prove feasibility implies affordability and derive prices for the converse. |
| [Production welfare](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L24057) | Checked | [firstWelfareTheorem](Econ803/Equilibrium/FromChoice.lean#L125), [privateOwnership_firstWelfareTheorem](Econ803/Equilibrium/FromChoice.lean#L168) | Finite firms and consumers. Aggregate budget balance or ownership shares, local nonsatiation and profit maximization suffice. |
| [Second welfare theorem](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L24350) | Open | Pending | Prove separation, quasi-equilibrium and the strict affordability upgrade. |
| [Regularity and local uniqueness](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L24467) | Open | Pending | Apply the inverse function theorem to the reduced price system. |
| [Gross substitutes uniqueness](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L25085) | Open | Pending | Scale by the minimum ratio and raise all remaining prices in sequence. |
| [Equilibrium in the strong core](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L25309) | Checked | [walrasian_mem_strongCore](Econ803/Equilibrium/FromChoice.lean#L208), [strongCore_subset_core](Econ803/Equilibrium/FromChoice.lean#L200), [walrasian_mem_core](Econ803/Equilibrium/FromChoice.lean#L218) | Nonempty coalitions redistribute their own endowments exactly. Weak improvement for all, strict for at least one. |
| [Inattention and efficiency](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L26264) | Open | Pending | Derive positive supporting gradients and characterize compatibility of perceived price rays. |

## Niche Consumption and Product Space

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Diversion to neighbors](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L28132) | Partial | [boundary_iff](mel/Textbook/Diversion.lean#L46), [cell_iff](mel/Textbook/Diversion.lean#L53), [local_diversion](mel/Textbook/Diversion.lean#L119), [unaffected_of_stable_boundaries](mel/Textbook/Diversion.lean#L111) | The derivative and adding up arguments take local share interval identities as input. Derive these identities from the full catalog and stability hypotheses. |
| [Continuum Afriat](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L28532) | Partial | [garp_iff_certificate](mel/Textbook/Diversion.lean#L172), [envelope_rationalizes](mel/Textbook/Diversion.lean#L190) | The finite graph and rationalization apply to arbitrary bundles. Prove regularity, weak star continuity and attainment on measure budgets. |

## Sequential Trade

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Sequential and contingent budgets](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L29320) | Checked | [state_prices](mel/Textbook/Sequential.lean#L51), [budget_projection](mel/Textbook/Sequential.lean#L129), [arrow_radner](mel/Textbook/Sequential.lean#L172) | Full row rank, unrestricted portfolios and positive spot prices. The no arbitrage argument gives positive state prices. The allocation comparison is conditional on prices. |

## Matching

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Deferred acceptance](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L29828) | Checked | [deferredAcceptance](mel/Textbook/Matching.lean#L8) | The fixed rejection history, stability and both sides' extremal rankings use the finite marriage market library. |
| [Trading cycles](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L29901) | Open | Pending | Prove termination, strong core uniqueness and price support. |

## Order Theory

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Relation parts](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L32712) | Checked | [symmetricPart_is_equivalence](Econ803/Foundations/Relations.lean#L35), [strictPart_asymmetric](Econ803/Foundations/Relations.lean#L47), [strictPart_transitive](Econ803/Foundations/Relations.lean#L51) | A preorder has an equivalence part and a transitive asymmetric strict part. |
| [Quotient order](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L32834) | Open | Pending | Prove independence of representatives and antisymmetry on the quotient. |
| [Finite greatest elements](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L33022) | Checked | [finite_exists_greatest](Econ803/Foundations/Relations.lean#L89), [greatest_implies_maximal](Econ803/Foundations/Relations.lean#L65) | Completeness and transitivity give a greatest element. A greatest element is maximal. |
| [Transitive closure](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L33141) | Checked | [relation_subset_transitiveClosure](Econ803/Foundations/Relations.lean#L120), [transitiveClosure_transitive](Econ803/Foundations/Relations.lean#L125), [transitiveClosure_least](Econ803/Foundations/Relations.lean#L132) | The closure is expressed using finite chains. |
| [Linear extension](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L33224) | Checked | [partialOrder_has_linearExtension](Econ803/Foundations/Relations.lean#L142) | Uses the partial order extension theorem in Mathlib. |
| [Preorder extension](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L33276) | Open | Pending | Lift a linear extension of the quotient while preserving the strict part. |

## Fixed Points and Equilibrium Existence

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Compact budget continuity](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L33677) | Open | Pending | Show lower hemicontinuity on the closed simplex for capped budgets, including zero prices. |
| [Removing the cap](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L33769) | Open | Pending | Turn a preferred affordable bundle into a feasible improving mixture below the cap. |
| [Kakutani's theorem](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L33874) | Open | Pending | Prove the fixed point result for a correspondence with the stated compact convex values. |
| [Exchange existence via Kakutani](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L33913) | Open | Pending | Build the product correspondence, apply Kakutani and prove positivity and cap removal. |

## Technical Theorem Records

| Statement | Scope | Lean proof | What to check |
|---|---|---|---|
| [Full WGARP representation](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L34122) | Partial | [finite_wgarp_cmu_characterization](Econ803/Consumer/CoalitionalMultiUtility.lean#L36) | The finite normal forms are checked. The compact coalition formulation remains. |
| [Full strict WARP representation](../notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx#L34257) | Open | Pending | Formalize strict star concavity and the strict coalition representation. |
