import Econ803.Equilibrium.Welfare

/-!
# Machine-checked book dependency map

This module checks only that the declared logical dependencies exist and
precede their consumers. It does not prove the economic content of a chapter.
-/

set_option autoImplicit false

namespace Econ803.BookNarrative

inductive VerificationLevel where
  | localLean | importedLean | theoremStar | textbookProof | citedTheorem | empiricalInput | assumption
deriving DecidableEq, Repr

structure Step where
  logicalId : Nat
  label : String
  verification : VerificationLevel
  dependencies : List Nat
deriving Repr

def mainMap : List Step := [
  { logicalId := 1, label := "Relations and order theory",
    verification := .localLean, dependencies := [] },
  { logicalId := 2, label := "Choice and WARP",
    verification := .localLean, dependencies := [1] },
  { logicalId := 3, label := "Demand and revealed preference",
    verification := .importedLean, dependencies := [1, 2] },
  { logicalId := 4, label := "Consumer duality",
    verification := .theoremStar, dependencies := [3] },
  { logicalId := 5, label := "Choice under uncertainty",
    verification := .theoremStar, dependencies := [1] },
  { logicalId := 6, label := "Production and profit",
    verification := .theoremStar, dependencies := [1, 3] },
  { logicalId := 7, label := "Equilibrium welfare",
    verification := .theoremStar, dependencies := [2, 3, 6] },
  { logicalId := 8, label := "Existence, matching, and advanced representation",
    verification := .citedTheorem, dependencies := [1, 2, 3, 7] }
]

def containsId (steps : List Step) (id : Nat) : Bool :=
  steps.any (fun s => s.logicalId == id)

def dependenciesPrecede (steps : List Step) : Bool :=
  steps.all fun s =>
    s.dependencies.all fun d => containsId steps d && d < s.logicalId

def idsIncrease : List Step → Bool
  | [] | [_] => true
  | a :: b :: rest =>
      a.logicalId < b.logicalId && idsIncrease (b :: rest)

theorem mainMap_dependencies_precede : dependenciesPrecede mainMap = true := by
  decide

theorem mainMap_ids_increase : idsIncrease mainMap = true := by
  decide

/-!
## Product-space synthesis

This second map audits the niche consumption and product space chapter. It records the
logical status and order of its claims; it does not prove the analytic or
empirical content named by those claims.
-/

inductive ClaimKind where
  | economicPremise | modelAssumption | definition | analyticResult
  | empiricalInput | empiricalFinding | interpretation
deriving DecidableEq, Repr

structure NarrativeClaim where
  logicalId : Nat
  label : String
  kind : ClaimKind
  dependencies : List Nat
deriving Repr

def productSpaceMap : List NarrativeClaim := [
  { logicalId := 1, label := "Nielsen household-product panel",
    kind := .empiricalInput, dependencies := [] },
  { logicalId := 2,
    label := "Household concentration rises while aggregate concentration falls",
    kind := .empiricalFinding, dependencies := [1] },
  { logicalId := 3,
    label := "Catalog, consideration set, and purchased support are distinct",
    kind := .economicPremise, dependencies := [] },
  { logicalId := 4, label := "Metric product space and ideal points",
    kind := .definition, dependencies := [3] },
  { logicalId := 5,
    label := "Conditional unit demand, Euclidean mismatch, and stable adjacency",
    kind := .modelAssumption, dependencies := [4] },
  { logicalId := 6, label := "Only active neighbors receive local diversion",
    kind := .analyticResult, dependencies := [5] },
  { logicalId := 7, label := "Baskets are positive measures over product space",
    kind := .definition, dependencies := [3, 4] },
  { logicalId := 8, label := "Finite-data Afriat envelope is dimension-free",
    kind := .analyticResult, dependencies := [7] },
  { logicalId := 9, label := "Neighborhood compensated elasticity",
    kind := .definition, dependencies := [7] },
  { logicalId := 10,
    label := "Metric locality is an extra restriction, not a consequence of rationality",
    kind := .interpretation, dependencies := [6, 9] },
  { logicalId := 11,
    label := "Fixed supply marginals turn assignment into transferable-utility matching",
    kind := .modelAssumption, dependencies := [4, 7] },
  { logicalId := 12,
    label := "Niche evidence supports selection but not metric locality",
    kind := .interpretation, dependencies := [2, 10] }
]

def claimContainsId (steps : List NarrativeClaim) (id : Nat) : Bool :=
  steps.any (fun s => s.logicalId == id)

def claimDependenciesPrecede (steps : List NarrativeClaim) : Bool :=
  steps.all fun s =>
    s.dependencies.all fun d => claimContainsId steps d && d < s.logicalId

def claimIdsIncrease : List NarrativeClaim → Bool
  | [] | [_] => true
  | a :: b :: rest =>
      a.logicalId < b.logicalId && claimIdsIncrease (b :: rest)

def empiricalFindingsAreGrounded (steps : List NarrativeClaim) : Bool :=
  steps.all fun s =>
    if s.kind == .empiricalFinding then
      s.dependencies.any fun d =>
        steps.any fun prior => prior.logicalId == d && prior.kind == .empiricalInput
    else true

def theoryAvoidsEmpiricalInputs (steps : List NarrativeClaim) : Bool :=
  steps.all fun s =>
    if s.kind == .modelAssumption || s.kind == .analyticResult then
      s.dependencies.all fun d =>
        steps.all fun prior =>
          prior.logicalId != d || prior.kind != .empiricalInput
    else true

theorem productSpaceMap_dependencies_precede :
    claimDependenciesPrecede productSpaceMap = true := by
  decide

theorem productSpaceMap_ids_increase : claimIdsIncrease productSpaceMap = true := by
  decide

theorem productSpaceMap_empirical_grounding :
    empiricalFindingsAreGrounded productSpaceMap = true := by
  decide

theorem productSpaceMap_theory_independent_of_evidence :
    theoryAvoidsEmpiricalInputs productSpaceMap = true := by
  decide

/-!
## Unified general equilibrium chapter

The map below records the dependency architecture of Chapter 11 and its
technical appendix, not a literal page order or an existence formalization.
In particular, budget continuity, the capped demand theorem,
Brouwer, the clearing and uncapping step, and the Kakutani extension are
analytic results. Their proofs remain in the textbook or its cited sources.
Strict convexity is needed for the function proof, not the correspondence
extension. Regularity and gross substitutes are additional assumptions, not
consequences of existence. Finite observation restrictions characterize a
maintained model; they do not assert that arbitrary observations fit it.
-/

def generalEquilibriumMap : List NarrativeClaim := [
  { logicalId := 1,
    label := "Finite exchange economy with strictly positive individual endowments",
    kind := .modelAssumption, dependencies := [] },
  { logicalId := 2,
    label := "Continuous convex strongly monotone preferences",
    kind := .modelAssumption, dependencies := [1] },
  { logicalId := 3,
    label := "Strict convexity for the unique demand function branch",
    kind := .modelAssumption, dependencies := [2] },
  { logicalId := 4,
    label := "Compact capped budgets are continuous on the closed price simplex",
    kind := .analyticResult, dependencies := [1, 2] },
  { logicalId := 5,
    label := "Unique continuous capped demand by the maximum theorem",
    kind := .analyticResult, dependencies := [2, 3, 4] },
  { logicalId := 6,
    label := "Continuous price self map on the closed simplex",
    kind := .definition, dependencies := [1, 5] },
  { logicalId := 7,
    label := "The continuous simplex map has a fixed point by Brouwer",
    kind := .analyticResult, dependencies := [6] },
  { logicalId := 8,
    label := "Affordability gives feasibility; positivity and uncapping give equilibrium",
    kind := .analyticResult, dependencies := [1, 2, 5, 7] },
  { logicalId := 9,
    label := "Appendix Kakutani proof drops strict convexity and keeps convex demand values",
    kind := .analyticResult, dependencies := [1, 2, 4] },
  { logicalId := 10,
    label := "Competitive optimality and budget equalities give price support",
    kind := .analyticResult, dependencies := [1, 8] },
  { logicalId := 11,
    label := "The finite price support certificate implies Pareto efficiency",
    kind := .analyticResult, dependencies := [10] },
  { logicalId := 12,
    label := "Differentiable normalized excess demand and a nonsingular reduced Jacobian",
    kind := .modelAssumption, dependencies := [8] },
  { logicalId := 13,
    label := "Regularity gives local uniqueness, not global uniqueness",
    kind := .analyticResult, dependencies := [12] },
  { logicalId := 14,
    label := "A separately stated strict gross substitutes condition",
    kind := .modelAssumption, dependencies := [8] },
  { logicalId := 15,
    label := "Strict gross substitutes give normalized global price uniqueness",
    kind := .analyticResult, dependencies := [14] },
  { logicalId := 16,
    label := "Coalitions redistribute their own endowments under the strong blocking convention",
    kind := .definition, dependencies := [1] },
  { logicalId := 17,
    label := "Budget equalities and common price support rule out a strong coalition block",
    kind := .analyticResult, dependencies := [10, 16] },
  { logicalId := 18,
    label := "Finite equilibrium observations distinguish observed and latent quantities",
    kind := .definition, dependencies := [1, 8] },
  { logicalId := 19,
    label := "Fixed preference consistency and market clearing characterize finite data rationalization",
    kind := .analyticResult, dependencies := [2, 18] }
]

def claimRootsAreExplicit (steps : List NarrativeClaim) : Bool :=
  steps.all fun s =>
    !s.dependencies.isEmpty || s.kind == .economicPremise ||
      s.kind == .modelAssumption || s.kind == .empiricalInput

theorem generalEquilibriumMap_dependencies_precede :
    claimDependenciesPrecede generalEquilibriumMap = true := by
  decide

theorem generalEquilibriumMap_ids_increase :
    claimIdsIncrease generalEquilibriumMap = true := by
  decide

theorem generalEquilibriumMap_roots_explicit :
    claimRootsAreExplicit generalEquilibriumMap = true := by
  decide

theorem generalEquilibriumMap_theory_independent_of_evidence :
    theoryAvoidsEmpiricalInputs generalEquilibriumMap = true := by
  decide

/-- Abstract propositions used to lint the chapter's multi-premise argument.
These fields are not definitions of an economy or claims proved by this file.
The analytic implications are explicit proof obligations in `Links` below.
`priceSupportCertificate` includes market clearing, individual budget
equalities, and common weak and strict support inequalities. -/
structure GeneralEquilibriumClaims where
  exchangeModel : Prop
  continuousConvexPreferences : Prop
  strictConvexity : Prop
  continuousCompactBudgets : Prop
  continuousCappedDemand : Prop
  continuousSimplexMap : Prop
  cappedFixedPoint : Prop
  equilibrium : Prop
  priceSupportCertificate : Prop
  paretoEfficiency : Prop
  regularity : Prop
  localUniqueness : Prop
  strictGrossSubstitutes : Prop
  normalizedGlobalUniqueness : Prop
  strongCore : Prop
  finiteObservationModel : Prop
  finiteRationalizabilityCharacterization : Prop

structure GeneralEquilibriumCommonInputs (c : GeneralEquilibriumClaims) : Prop where
  exchangeModel : c.exchangeModel
  continuousConvexPreferences : c.continuousConvexPreferences

/-- Every analytic step is an input, not a concealed axiom or placeholder.
The final finite-data link is a characterization theorem conditional on its
observation model, not a claim that a given dataset is rationalizable. The
price support consequences can be instantiated by the concrete checked
certificate theorem below; deriving support from optimization is separate. -/
structure GeneralEquilibriumLinks (c : GeneralEquilibriumClaims) : Prop where
  budgetContinuity : c.exchangeModel → c.continuousConvexPreferences →
    c.continuousCompactBudgets
  cappedDemandContinuity : c.continuousCompactBudgets →
    c.continuousConvexPreferences → c.strictConvexity → c.continuousCappedDemand
  simplexMap : c.exchangeModel → c.continuousCappedDemand → c.continuousSimplexMap
  brouwer : c.continuousSimplexMap → c.cappedFixedPoint
  clearingAndUncapping : c.exchangeModel → c.continuousConvexPreferences →
    c.continuousCappedDemand → c.cappedFixedPoint → c.equilibrium
  optimizationGivesSupport : c.equilibrium → c.priceSupportCertificate
  priceSupportConsequences : c.priceSupportCertificate →
    c.paretoEfficiency ∧ c.strongCore
  regularityGivesLocalUniqueness : c.equilibrium → c.regularity → c.localUniqueness
  grossSubstitutesGiveGlobalUniqueness : c.equilibrium → c.strictGrossSubstitutes →
    c.normalizedGlobalUniqueness
  finiteDataCharacterization : c.exchangeModel → c.continuousConvexPreferences →
    c.finiteObservationModel → c.finiteRationalizabilityCharacterization

/-- The correspondence branch is independent of every unique demand or
Brouwer bridge. It does not require a proof of the function branch. -/
structure GeneralEquilibriumConvexLinks (c : GeneralEquilibriumClaims) : Prop where
  budgetContinuity : c.exchangeModel → c.continuousConvexPreferences →
    c.continuousCompactBudgets
  kakutani : c.exchangeModel → c.continuousConvexPreferences →
    c.continuousCompactBudgets → c.equilibrium

structure GeneralEquilibriumConclusions (c : GeneralEquilibriumClaims) : Prop where
  equilibrium : c.equilibrium
  welfare : c.paretoEfficiency
  core : c.strongCore
  localUniquenessUnderRegularity : c.regularity → c.localUniqueness
  globalUniquenessUnderGrossSubstitutes : c.strictGrossSubstitutes →
    c.normalizedGlobalUniqueness
  finiteDataCharacterization : c.finiteObservationModel →
    c.finiteRationalizabilityCharacterization

/-- Logical closure of the function-proof narrative. This theorem checks
composition of declared bridges; it does not prove Brouwer, continuity,
uncapping, equilibrium existence, or the finite-data characterization. -/
theorem generalEquilibrium_function_branch_closes
    (c : GeneralEquilibriumClaims) (i : GeneralEquilibriumCommonInputs c)
    (strict : c.strictConvexity) (links : GeneralEquilibriumLinks c) :
    GeneralEquilibriumConclusions c := by
  have budgets := links.budgetContinuity i.exchangeModel i.continuousConvexPreferences
  have demand := links.cappedDemandContinuity budgets i.continuousConvexPreferences strict
  have selfMap := links.simplexMap i.exchangeModel demand
  have fixedPoint := links.brouwer selfMap
  have equilibrium := links.clearingAndUncapping i.exchangeModel
    i.continuousConvexPreferences demand fixedPoint
  have consequences := links.priceSupportConsequences
    (links.optimizationGivesSupport equilibrium)
  exact {
    equilibrium := equilibrium
    welfare := consequences.1
    core := consequences.2
    localUniquenessUnderRegularity := links.regularityGivesLocalUniqueness equilibrium
    globalUniquenessUnderGrossSubstitutes :=
      links.grossSubstitutesGiveGlobalUniqueness equilibrium
    finiteDataCharacterization :=
      links.finiteDataCharacterization i.exchangeModel i.continuousConvexPreferences
  }

/-- The appendix branch has no strict convexity input. Kakutani remains an
explicit analytic bridge rather than a Lean-verified existence theorem. -/
theorem generalEquilibrium_convex_branch_closes
    (c : GeneralEquilibriumClaims) (i : GeneralEquilibriumCommonInputs c)
    (links : GeneralEquilibriumConvexLinks c) : c.equilibrium := by
  exact links.kakutani i.exchangeModel i.continuousConvexPreferences
    (links.budgetContinuity i.exchangeModel i.continuousConvexPreferences)

/-- Concrete, kernel-checked realization of the finite welfare and core
consequences. All price support, market clearing, and individual budget
equalities are hypotheses. This does not derive those hypotheses from an
equilibrium or prove an existence theorem. -/
theorem generalEquilibrium_priceSupport_consequences
    {I : Type*} [Fintype I] {L : Nat}
    (r : I → Econ803.Consumer.Bundle L → Econ803.Consumer.Bundle L → Prop)
    (p resources : Econ803.Consumer.Bundle L)
    (endowment x : I → Econ803.Consumer.Bundle L)
    (hclear : Econ803.Equilibrium.aggregate x = resources)
    (hbudget : ∀ i, Econ803.Consumer.expenditure p (x i) =
      Econ803.Consumer.expenditure p (endowment i))
    (hsupport : Econ803.Equilibrium.PriceSupportsAt r p x) :
    (¬ ∃ y : I → Econ803.Consumer.Bundle L,
      Econ803.Equilibrium.aggregate y = resources ∧
        Econ803.Equilibrium.ParetoDominates r y x) ∧
    (¬ ∃ (S : Finset I) (_hS : S.Nonempty) (y : I → Econ803.Consumer.Bundle L),
      Econ803.Equilibrium.aggregateOn S y =
        Econ803.Equilibrium.aggregateOn S endowment ∧
      (∀ i ∈ S, r i (y i) (x i)) ∧
        ∃ j ∈ S, Econ803.Foundations.StrictPart (r j) (y j) (x j)) := by
  exact ⟨Econ803.Equilibrium.priceSupport_rulesOut_paretoImprovement
    r p resources x hclear hsupport,
    Econ803.Equilibrium.priceSupport_rulesOut_strongCoalitionBlock
      r p endowment x hbudget hsupport⟩

/-!
## Modern production: a value-first dependency audit

The common commodity space comes before a comparison of technologies. A
scalar physical output measure is a separate specialization, and a scalar
productivity type that nests technologies is a maintained rankability
restriction. Neither follows from a scalar profit observation.

This map records analytic and identification obligations; its checks do not
prove support-function duality, the counterexamples about chosen quantities,
or econometric identification. In particular, the all-supporting-prices
converse has stronger premises than the forward value comparison. Observed
values are an empirical input, not a substitute for measurement or price-proxy
restrictions. The physical-output/share-equation branch enters only after its
own timing, interiority, and shock assumptions.
-/

def modernProductionMap : List NarrativeClaim := [
  { logicalId := 1,
    label := "Heterogeneous products need not have a natural scalar physical aggregate",
    kind := .economicPremise, dependencies := [] },
  { logicalId := 2,
    label := "Declare a common commodity space for technology comparisons",
    kind := .modelAssumption, dependencies := [1] },
  { logicalId := 3,
    label := "Production sets contain vector net plans in that common space",
    kind := .definition, dependencies := [2] },
  { logicalId := 4,
    label := "Globally optimizing profit is the support value of the net-plan set",
    kind := .definition, dependencies := [3] },
  { logicalId := 5,
    label := "Nested feasible sets are compared at common prices and constraints",
    kind := .modelAssumption, dependencies := [2, 3, 4] },
  { logicalId := 6,
    label := "A larger feasible set gives weak profit dominance by copying plans",
    kind := .analyticResult, dependencies := [4, 5] },
  { logicalId := 7,
    label := "A strict comparison additionally requires a priced profit improvement",
    kind := .modelAssumption, dependencies := [4, 5] },
  { logicalId := 8,
    label := "The priced improvement gives strict rather than only weak value dominance",
    kind := .analyticResult, dependencies := [6, 7] },
  { logicalId := 9,
    label := "Closed convex freely disposable sets and all supporting prices",
    kind := .modelAssumption, dependencies := [3, 4] },
  { logicalId := 10,
    label := "Uniform support-value ordering implies set inclusion under these extra premises",
    kind := .analyticResult, dependencies := [4, 9] },
  { logicalId := 11,
    label := "Several outputs allow substitution among feasible net plans",
    kind := .modelAssumption, dependencies := [3, 5] },
  { logicalId := 12,
    label := "Nested technologies can reduce a chosen coordinate or switch the output mix",
    kind := .analyticResult, dependencies := [4, 5, 11] },
  { logicalId := 13,
    label := "Profit-level ordering supplies no coordinatewise quantity ranking",
    kind := .interpretation, dependencies := [6, 8, 12] },
  { logicalId := 14,
    label := "A scalar nested productivity index assumes rankability of the technology family",
    kind := .modelAssumption, dependencies := [3, 5, 13] },
  { logicalId := 15,
    label := "Incomparable technologies need not fit that scalar nested representation",
    kind := .interpretation, dependencies := [10, 14] },
  { logicalId := 16,
    label := "Observed optimizing values and available price or proxy measurements",
    kind := .empiricalInput, dependencies := [] },
  { logicalId := 17,
    label := "Valid value measurement and a specified observed-price or proxy model",
    kind := .modelAssumption, dependencies := [2, 4] },
  { logicalId := 18,
    label := "Value identification requires explicit heterogeneity noise support and proxy restrictions",
    kind := .modelAssumption, dependencies := [4, 17] },
  { logicalId := 19,
    label := "The value function is identified only under those identifying restrictions",
    kind := .analyticResult, dependencies := [4, 17, 18] },
  { logicalId := 20,
    label := "Observed values measure the identified object only under the declared measurement model",
    kind := .interpretation, dependencies := [16, 17, 18, 19] },
  { logicalId := 21,
    label := "The observed price support can be a finite or restricted domain",
    kind := .modelAssumption, dependencies := [3, 4] },
  { logicalId := 22,
    label := "Identified optimizing values give supporting outer bounds on that price domain",
    kind := .analyticResult, dependencies := [4, 19, 21] },
  { logicalId := 23,
    label := "Full set recovery needs the all-supporting-prices premises beyond restricted bounds",
    kind := .interpretation, dependencies := [9, 10, 22] },
  { logicalId := 24,
    label := "The physical-output branch separately assumes a single measured output technology",
    kind := .modelAssumption, dependencies := [1, 3] },
  { logicalId := 25,
    label := "Productivity is known before choices and the independent output shock arrives afterward",
    kind := .modelAssumption, dependencies := [24] },
  { logicalId := 26,
    label := "A differentiable flexible input is interior without an omitted constraint or dynamic wedge",
    kind := .modelAssumption, dependencies := [24, 25] },
  { logicalId := 27,
    label := "The input optimality condition yields the conditional-revenue share equation",
    kind := .analyticResult, dependencies := [24, 25, 26] },
  { logicalId := 28,
    label := "The share equation and shock restrictions recover the flexible elasticity on support",
    kind := .analyticResult, dependencies := [25, 26, 27] },
  { logicalId := 29,
    label := "A valid integration domain and further dynamic identifying restrictions are imposed",
    kind := .modelAssumption, dependencies := [24, 25] },
  { logicalId := 30,
    label := "Recovering one derivative leaves a function of other inputs until the extra restrictions apply",
    kind := .analyticResult, dependencies := [27, 28, 29] },
  { logicalId := 31,
    label := "Value-first analysis and the scalar-output specialization answer distinct measurement questions",
    kind := .interpretation, dependencies := [13, 15, 20, 22, 23, 24, 30] }
]

theorem modernProductionMap_dependencies_precede :
    claimDependenciesPrecede modernProductionMap = true := by
  decide

theorem modernProductionMap_ids_increase :
    claimIdsIncrease modernProductionMap = true := by
  decide

theorem modernProductionMap_roots_explicit :
    claimRootsAreExplicit modernProductionMap = true := by
  decide

theorem modernProductionMap_empirical_grounding :
    empiricalFindingsAreGrounded modernProductionMap = true := by
  decide

theorem modernProductionMap_theory_independent_of_evidence :
    theoryAvoidsEmpiricalInputs modernProductionMap = true := by
  decide

/-- Abstract obligations for the value-first argument. None of these fields
defines a technology, a scalar index, an observation model, or an identified
object. The substantive analytic and econometric implications are inputs in
`ModernProductionValueLinks`, not mathematical results established here. -/
structure ModernProductionClaims where
  commonCommoditySpace : Prop
  vectorNetPlans : Prop
  globallyOptimizingValue : Prop
  commonPricesAndConstraints : Prop
  nestedTechnologies : Prop
  weakValueOrder : Prop
  pricedStrictImprovement : Prop
  strictValueOrder : Prop
  closedConvexFreeDisposal : Prop
  allSupportingPrices : Prop
  uniformValueOrder : Prop
  technologyInclusion : Prop
  multiOutputChoiceExamples : Prop
  noCoordinatewiseQuantityRanking : Prop
  scalarNestedRankability : Prop
  scalarTypeRepresentation : Prop
  validValueMeasurement : Prop
  priceAndProxyIdentifyingRestrictions : Prop
  identifiedValueFunction : Prop
  restrictedPriceDomain : Prop
  outerTechnologyBounds : Prop
  fullTechnologyRecovery : Prop
  scalarOutputModel : Prop
  timingAndShockRestrictions : Prop
  flexibleInteriorInput : Prop
  identifiedFlexibleElasticity : Prop
  additionalIntegrationDynamicRestrictions : Prop
  recoveredRemainingTechnology : Prop

structure ModernProductionValueInputs (c : ModernProductionClaims) : Prop where
  commonCommoditySpace : c.commonCommoditySpace
  globallyOptimizingValue : c.globallyOptimizingValue

/-- All bridges are explicit premises. The support converse and full recovery
consume closedness, convexity, free disposal, and all supporting prices;
restricted bounds consume an already identified value function. The scalar
type representation has its own rankability premise. No link turns observed
profit alone into a technology or a productivity ranking. -/
structure ModernProductionValueLinks (c : ModernProductionClaims) : Prop where
  vectorPlans : c.commonCommoditySpace → c.vectorNetPlans
  weakOrder : c.vectorNetPlans → c.globallyOptimizingValue →
    c.commonPricesAndConstraints → c.nestedTechnologies → c.weakValueOrder
  strictOrder : c.weakValueOrder → c.pricedStrictImprovement → c.strictValueOrder
  supportConverse : c.vectorNetPlans → c.globallyOptimizingValue →
    c.closedConvexFreeDisposal → c.allSupportingPrices → c.uniformValueOrder →
    c.technologyInclusion
  quantityRankingCounterexamples : c.vectorNetPlans → c.globallyOptimizingValue →
    c.multiOutputChoiceExamples → c.noCoordinatewiseQuantityRanking
  scalarRepresentation : c.vectorNetPlans → c.scalarNestedRankability →
    c.scalarTypeRepresentation
  valueIdentification : c.vectorNetPlans → c.globallyOptimizingValue →
    c.validValueMeasurement → c.priceAndProxyIdentifyingRestrictions →
    c.identifiedValueFunction
  restrictedBounds : c.vectorNetPlans → c.globallyOptimizingValue →
    c.identifiedValueFunction → c.restrictedPriceDomain → c.outerTechnologyBounds
  fullRecovery : c.vectorNetPlans → c.globallyOptimizingValue →
    c.identifiedValueFunction → c.closedConvexFreeDisposal → c.allSupportingPrices →
    c.fullTechnologyRecovery

structure ModernProductionValueConclusions (c : ModernProductionClaims) : Prop where
  vectorNetPlans : c.vectorNetPlans
  weakOrderUnderNesting : c.commonPricesAndConstraints →
    c.nestedTechnologies → c.weakValueOrder
  strictOrderUnderPricedImprovement : c.commonPricesAndConstraints →
    c.nestedTechnologies → c.pricedStrictImprovement → c.strictValueOrder
  inclusionUnderFullSupport : c.closedConvexFreeDisposal → c.allSupportingPrices →
    c.uniformValueOrder → c.technologyInclusion
  noQuantityRankingGivenExamples : c.multiOutputChoiceExamples →
    c.noCoordinatewiseQuantityRanking
  scalarRepresentationUnderRankability : c.scalarNestedRankability →
    c.scalarTypeRepresentation
  valueIdentificationUnderRestrictions : c.validValueMeasurement →
    c.priceAndProxyIdentifyingRestrictions → c.identifiedValueFunction
  boundsAfterValueIdentification : c.validValueMeasurement →
    c.priceAndProxyIdentifyingRestrictions → c.restrictedPriceDomain →
    c.outerTechnologyBounds
  fullRecoveryUnderExtraPremises : c.validValueMeasurement →
    c.priceAndProxyIdentifyingRestrictions → c.closedConvexFreeDisposal →
    c.allSupportingPrices → c.fullTechnologyRecovery

/-- Lean checks the composition and conditional form of the declared value
bridges. It does not prove the support converse, the quantity examples, a
scalar representation theorem, value identification, or technology recovery. -/
theorem modernProduction_value_branch_closes
    (c : ModernProductionClaims) (i : ModernProductionValueInputs c)
    (links : ModernProductionValueLinks c) : ModernProductionValueConclusions c := by
  have vectors := links.vectorPlans i.commonCommoditySpace
  have weakOrder := links.weakOrder vectors i.globallyOptimizingValue
  have identifyValue := links.valueIdentification vectors i.globallyOptimizingValue
  exact {
    vectorNetPlans := vectors
    weakOrderUnderNesting := weakOrder
    strictOrderUnderPricedImprovement := fun prices nested improvement =>
      links.strictOrder (weakOrder prices nested) improvement
    inclusionUnderFullSupport := links.supportConverse vectors i.globallyOptimizingValue
    noQuantityRankingGivenExamples :=
      links.quantityRankingCounterexamples vectors i.globallyOptimizingValue
    scalarRepresentationUnderRankability := links.scalarRepresentation vectors
    valueIdentificationUnderRestrictions := identifyValue
    boundsAfterValueIdentification := fun measurement restrictions domain =>
      links.restrictedBounds vectors i.globallyOptimizingValue
        (identifyValue measurement restrictions) domain
    fullRecoveryUnderExtraPremises := fun measurement restrictions regularity prices =>
      links.fullRecovery vectors i.globallyOptimizingValue
        (identifyValue measurement restrictions) regularity prices
  }

/-- This separate specialization does not consume the value-branch inputs or
links. Timing and flexible-input interiority must be supplied explicitly;
recovering the remaining technology also needs its own extra restrictions. -/
structure ModernProductionPhysicalLinks (c : ModernProductionClaims) : Prop where
  flexibleElasticity : c.scalarOutputModel → c.timingAndShockRestrictions →
    c.flexibleInteriorInput → c.identifiedFlexibleElasticity
  remainingTechnology : c.scalarOutputModel → c.timingAndShockRestrictions →
    c.identifiedFlexibleElasticity → c.additionalIntegrationDynamicRestrictions →
    c.recoveredRemainingTechnology

/-- Only conditional composition is checked. The first-order/share equation,
shock recovery, integration, and dynamic identifying arguments remain explicit
analytic obligations in the supplied links. -/
theorem modernProduction_physical_branch_closes
    (c : ModernProductionClaims) (scalar : c.scalarOutputModel)
    (timing : c.timingAndShockRestrictions) (interior : c.flexibleInteriorInput)
    (links : ModernProductionPhysicalLinks c) :
    c.identifiedFlexibleElasticity ∧
      (c.additionalIntegrationDynamicRestrictions → c.recoveredRemainingTechnology) := by
  have elasticity := links.flexibleElasticity scalar timing interior
  exact ⟨elasticity, links.remainingTechnology scalar timing elasticity⟩

/-!
## Ana and Luis

The rows give the order of the economic arguments, including the two
independent branches on data and forecasts. This checks their prerequisites.
The separate Textbook.Bakery module proves the four marked calculations.
-/
def bakeryMap : List Step := [
  ⟨1, "Budget, tastes and a posted price", .assumption, []⟩,
  ⟨2, "Ana's unrestricted demand", .localLean, [1]⟩,
  ⟨3, "The shelf constraint changes the observed purchase", .textbookProof, [1, 2]⟩,
  ⟨4, "Compensate the old basket or the old utility", .textbookProof, [2, 3]⟩,
  ⟨5, "Test the two receipts on unrestricted budgets", .textbookProof, [1, 3, 4]⟩,
  ⟨6, "Commute probabilities and realized choices in the BART sample", .empiricalInput, []⟩,
  ⟨7, "Sum probabilities to forecast total demand", .textbookProof, [6]⟩,
  ⟨8, "Dependence matters when output precedes arrivals", .textbookProof, [7]⟩,
  ⟨9, "Return to bread with certain sales and a quadratic cost", .assumption, []⟩,
  ⟨10, "Luis's profit bound", .localLean, [9]⟩,
  ⟨11, "A positive price reconciles both plans", .localLean, [2, 10]⟩,
  ⟨12, "Ownership, profit distribution and the composite resource account", .textbookProof, [11]⟩,
  ⟨13, "No feasible Pareto improvement in the original economy", .localLean, [2, 10, 11, 12]⟩,
  ⟨14, "Initial redistribution changes demand and the clearing price", .textbookProof, [11, 12]⟩,
  ⟨15, "With smoke the composite bound no longer follows", .textbookProof, [12, 13]⟩
]

theorem bakery_order :
    idsIncrease bakeryMap = true ∧ dependenciesPrecede bakeryMap = true := by
  decide

/-! Reading order for the margin arguments. Historical illustrations
are kept separate from the assumptions of the bread economy. The identity
proofs live in Textbook.Margins. This graph checks prerequisites alone. -/
def marginMap : List Step := [
  ⟨1, "A stock and a ranking of alternative uses", .assumption, []⟩,
  ⟨2, "Removing one interchangeable loaf displaces the last use", .textbookProof, [1]⟩,
  ⟨3, "Positive prices, divisible goods and product utility", .assumption, []⟩,
  ⟨4, "Exact utility change along the budget", .localLean, [3]⟩,
  ⟨5, "Feasible directions at an interior choice and at a cap", .textbookProof, [3, 4]⟩,
  ⟨6, "Equal inputs on plots of unequal quality and a free marginal plot", .assumption, []⟩,
  ⟨7, "Competition for the better plot and differential rent", .textbookProof, [6]⟩,
  ⟨8, "Quadratic cost and price taking", .assumption, []⟩,
  ⟨9, "Exact change in profit", .localLean, [8]⟩,
  ⟨10, "Compare the prices of a slice and a whole kilo", .textbookProof, [3, 4, 8, 9]⟩,
  ⟨11, "Two smooth consumers with interior holdings and positive gradients", .assumption, []⟩,
  ⟨12, "A rate between two distinct marginal valuations permits a small gain", .textbookProof, [11]⟩,
  ⟨13, "Twelve units of the composite and a fixed amount for Luis", .assumption, []⟩,
  ⟨14, "Resource balance and utility change when Ana covers extra cost", .localLean, [3, 8, 13]⟩,
  ⟨15, "Third kilo at the original shortage leaves Luis whole", .localLean, [3, 8, 13, 14]⟩,
  ⟨16, "Interior marginal equality and the separate global welfare test", .textbookProof, [3, 5, 8, 9, 13, 14]⟩
]

theorem margins_in_order :
    idsIncrease marginMap = true ∧ dependenciesPrecede marginMap = true ∧
    marginMap.all (fun step => step.dependencies.isEmpty ==
      (step.verification == .assumption)) = true := by
  decide

/-! Chapter 11. The induction excludes a particular endpoint. The interval
requires a separate argument over all coalitions. The last step invokes an
independent result under different hypotheses. This map checks reading order.
The mathematical proofs marked localLean are in Textbook.ReplicaCore. -/
def replicaMap : List Step := [
  ⟨1, "Finite exchange, feasibility and the two blocking conventions", .assumption, []⟩,
  ⟨2, "Two endowments, divisible goods, Cobb Douglas shares and r copies", .assumption, []⟩,
  ⟨3, "Competitive demands and the clearing price", .textbookProof, [2]⟩,
  ⟨4, "Equal expenditure shares of one half", .assumption, []⟩,
  ⟨5, "Competitive division survives every coalition", .textbookProof, [1, 2, 3, 4]⟩,
  ⟨6, "Diagonal efficiency and the interval for one pair", .textbookProof, [1, 2, 4]⟩,
  ⟨7, "Grand coalition and the two minima imply equal treatment", .textbookProof, [1, 2, 4, 6]⟩,
  ⟨8, "The three person trade at the upper endpoint", .localLean, [1, 2, 4, 6]⟩,
  ⟨9, "Append a pair and retain a strict gainer by induction", .localLean, [1, 2, 4, 8]⟩,
  ⟨10, "Cauchy Schwarz and proportional shares give an exact test", .textbookProof, [1, 2, 4, 7]⟩,
  ⟨11, "Squared gap identity and the sharp count bound", .localLean, [2, 4, 10]⟩,
  ⟨12, "Sharp interval from every composition and its reflection", .textbookProof, [1, 2, 4, 6, 7, 10, 11]⟩,
  ⟨13, "A new exclusion at three copies", .textbookProof, [2, 4, 10, 12]⟩,
  ⟨14, "Every finite interval has width and the radius tends to zero", .textbookProof, [2, 4, 5, 12]⟩,
  ⟨15, "Finite types, positive endowments, continuous strictly convex and strongly monotone preferences", .assumption, []⟩,
  ⟨16, "General replica limit under those assumptions", .citedTheorem, [1, 15]⟩
]

theorem replica_in_order :
    idsIncrease replicaMap = true ∧ dependenciesPrecede replicaMap = true ∧
    replicaMap.all (fun step => step.dependencies.isEmpty ==
      (step.verification == .assumption)) = true := by
  decide

/-- The introduction distinguishes a selection from the whole demand set.
This check concerns the order of exposition. Textbook.BreadLimit checks
the economic implications in the MathEconLib project. -/
def studyMap : List Step := [
  ⟨1, "Divisible goods, product utility, budget inequality and shelf limit", .assumption, []⟩,
  ⟨2, "A positive bread price and positive wealth", .assumption, []⟩,
  ⟨3, "A feasible selection for every nonnegative limit", .localLean, [1, 2]⟩,
  ⟨4, "Compare the selection with every other affordable bundle in stock", .localLean, [1, 2, 3]⟩,
  ⟨5, "A positive limit makes this the only optimum", .localLean, [1, 2, 4]⟩,
  ⟨6, "With an empty shelf every feasible bundle is optimal", .localLean, [1]⟩,
  ⟨7, "Zero and full expenditure can both be optimal", .localLean, [2, 6]⟩,
  ⟨8, "The selection does not exhaust demand at a zero limit", .textbookProof, [4, 7]⟩
]

theorem study_in_order :
    idsIncrease studyMap = true ∧ dependenciesPrecede studyMap = true ∧
    studyMap.all (fun step => step.dependencies.isEmpty ==
      (step.verification == .assumption)) = true := by
  decide

end Econ803.BookNarrative
