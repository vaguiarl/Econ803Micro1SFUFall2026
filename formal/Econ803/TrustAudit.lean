import Econ803

/-!
# Kernel trust audit

The commands below ask Lean to report the axioms used by every coverage-listed
result and selected supporting declarations. The build script requires every
verified coverage declaration to occur here and accepts exactly
`Classical.choice`, `propext`, and `Quot.sound`; every other reported axiom is
rejected.
-/

#print axioms Econ803.Foundations.symmetricPart_is_equivalence
#print axioms Econ803.Foundations.strictPart_asymmetric
#print axioms Econ803.Foundations.strictPart_transitive
#print axioms Econ803.Foundations.finite_exists_greatest
#print axioms Econ803.Foundations.relation_subset_transitiveClosure
#print axioms Econ803.Foundations.transitiveClosure_transitive
#print axioms Econ803.Foundations.transitiveClosure_least
#print axioms Econ803.Foundations.partialOrder_has_linearExtension

#print axioms Econ803.Choice.rational_choice_satisfies_WARP
#print axioms Econ803.Choice.rationalization_implies_WARP

#print axioms Econ803.Consumer.utilityDemand_scale_iff
#print axioms Econ803.Consumer.demanded_bundle_exhausts_budget
#print axioms Econ803.Consumer.finite_GARP_iff_Afriat_inequalities
#print axioms Econ803.Consumer.finite_Afriat_theorem
#print axioms Econ803.Consumer.finite_Afriat_constructive
#print axioms Econ803.Consumer.compensated_law_of_demand
#print axioms Econ803.Consumer.finite_wgarp_cmu_characterization
#print axioms Econ803.Consumer.CMU.diff_continuous
#print axioms Econ803.Consumer.CMU.lower_attained
#print axioms Econ803.Consumer.CMU.lower_le
#print axioms Econ803.Consumer.CMU.lower_continuous
#print axioms Econ803.Consumer.CMU.value_attained
#print axioms Econ803.Consumer.CMU.lower_le_value
#print axioms Econ803.Consumer.CMU.value_self
#print axioms Econ803.Consumer.CMU.asymmetric
#print axioms Econ803.Consumer.CMU.increasing
#print axioms Econ803.Consumer.CMU.strictStarConcave
#print axioms Econ803.Consumer.CMU.agent_continuous
#print axioms Econ803.Consumer.CMU.row_continuous
#print axioms Econ803.Consumer.CMU.matrixFamily_value
#print axioms Econ803.Consumer.CMU.matrixFamily_coherence
#print axioms Econ803.Consumer.CMU.matrixFamily_members
#print axioms Econ803.Consumer.CMU.matrixFamily_continuous
#print axioms Econ803.Consumer.CMU.matrixFamily_skew
#print axioms Econ803.Consumer.CMU.matrixFamily_rationalizes
#print axioms Econ803.Consumer.CMU.agent_increasing
#print axioms Econ803.Consumer.CMU.agent_concave
#print axioms Econ803.Consumer.CMU.agent_strictConcave
#print axioms Econ803.Consumer.CMU.strict_matrix
#print axioms Econ803.Consumer.CMU.hausdorff_compact
#print axioms Econ803.Consumer.CMU.preference_of_coherent
#print axioms Econ803.Consumer.CMU.coherent_of_concave
#print axioms Econ803.Consumer.CMU.coherent_of_strictConcave
#print axioms Econ803.Consumer.CMU.wgarp_of_preference
#print axioms Econ803.Consumer.CMU.warp_of_preference
#print axioms Econ803.Consumer.CMU.skew_of_wgarp
#print axioms Econ803.Consumer.CMU.skew_of_warp
#print axioms Econ803.Consumer.full_wgarp_cmu_characterization
#print axioms Econ803.Consumer.full_warp_cmu_characterization
#print axioms Econ803.Consumer.wgarp_and_coherent_cmu
#print axioms Econ803.Consumer.warp_and_strict_coherent_cmu
#check Econ803.Consumer.IsExpenditureValue
#check Econ803.Consumer.IsSupergradientOn
#print axioms Econ803.Consumer.expenditure_homogeneous
#print axioms Econ803.Consumer.expenditure_concave
#print axioms Econ803.Consumer.hicksian_bundle_is_supergradient

#print axioms Econ803.Uncertainty.monotoneCoupling_implies_expectedUtility_order
#print axioms Econ803.DiscreteChoice.logit_odds_ratio_algebraic
#print axioms Econ803.DiscreteChoice.logit_odds_ratio

#check Econ803.Firm.IsProfitValue
#check Econ803.Firm.IsSubgradientOn
#print axioms Econ803.Firm.profit_homogeneous
#print axioms Econ803.Firm.profit_convex
#print axioms Econ803.Firm.profit_maximizer_is_subgradient
#print axioms Econ803.Firm.profit_maximizer_is_efficient

#print axioms Econ803.Equilibrium.priceSupport_rulesOut_paretoImprovement
#print axioms Econ803.Equilibrium.priceSupport_rulesOut_coalitionBlock
#print axioms Econ803.Equilibrium.priceSupport_rulesOut_strongCoalitionBlock

#print axioms Econ803.BookNarrative.mainMap_dependencies_precede
#print axioms Econ803.BookNarrative.productSpaceMap_dependencies_precede
#print axioms Econ803.BookNarrative.productSpaceMap_ids_increase
#print axioms Econ803.BookNarrative.productSpaceMap_empirical_grounding
#print axioms Econ803.BookNarrative.productSpaceMap_theory_independent_of_evidence
#print axioms Econ803.BookNarrative.generalEquilibriumMap_dependencies_precede
#print axioms Econ803.BookNarrative.generalEquilibriumMap_ids_increase
#print axioms Econ803.BookNarrative.generalEquilibriumMap_roots_explicit
#print axioms Econ803.BookNarrative.generalEquilibriumMap_theory_independent_of_evidence
#print axioms Econ803.BookNarrative.generalEquilibrium_function_branch_closes
#print axioms Econ803.BookNarrative.generalEquilibrium_convex_branch_closes
#print axioms Econ803.BookNarrative.generalEquilibrium_priceSupport_consequences
#print axioms Econ803.BookNarrative.modernProductionMap_dependencies_precede
#print axioms Econ803.BookNarrative.modernProductionMap_ids_increase
#print axioms Econ803.BookNarrative.modernProductionMap_roots_explicit
#print axioms Econ803.BookNarrative.modernProductionMap_empirical_grounding
#print axioms Econ803.BookNarrative.modernProductionMap_theory_independent_of_evidence
#print axioms Econ803.BookNarrative.modernProduction_value_branch_closes
#print axioms Econ803.BookNarrative.modernProduction_physical_branch_closes
#print axioms Econ803.Consumer.exists_utilityDemand
#print axioms Econ803.Consumer.utilityDemandSet_compact
#print axioms Econ803.Consumer.utilityDemand_upperHemicontinuousAt
#print axioms Econ803.Consumer.indirectUtility_eq_of_demand
#print axioms Econ803.Consumer.continuousAt_indirectUtility
#print axioms Econ803.Consumer.inBudget_convex
#print axioms Econ803.Consumer.utilityDemandSet_convex
#print axioms Econ803.Consumer.utilityDemand_unique
#print axioms Econ803.Consumer.existsUnique_utilityDemand
#print axioms Econ803.Consumer.demanded_bundle_exhausts_budget_of_locallyNonsatiated
#print axioms Econ803.Equilibrium.weakImprovement_costs_at_least_wealth
#print axioms Econ803.Equilibrium.MaximizesOnBudget.exhausts
#print axioms Econ803.Equilibrium.utilityDemand_exhausts_of_locallyNonsatiated
#print axioms Econ803.Equilibrium.priceSupport_of_choice
#print axioms Econ803.Equilibrium.exchange_firstWelfareTheorem
#print axioms Econ803.Equilibrium.firstWelfareTheorem
#print axioms Econ803.Equilibrium.ownershipWealth_sum
#print axioms Econ803.Equilibrium.privateOwnership_firstWelfareTheorem
#print axioms Econ803.Equilibrium.strongCore_subset_core
#print axioms Econ803.Equilibrium.walrasian_mem_strongCore
#print axioms Econ803.Equilibrium.walrasian_mem_core
#print axioms Econ803.MiddleAudit.dependencies_in_order
#print axioms Econ803.Foundations.greatest_implies_maximal
#print axioms Econ803.BookNarrative.bakery_order
#print axioms Econ803.BookNarrative.margins_in_order
#print axioms Econ803.BookNarrative.replica_in_order
#print axioms Econ803.BookNarrative.study_in_order
