/- Structure of the revised arguments in chapters 5 to 10.
   This checks dependencies only. No economic result is proved by this audit. -/
namespace Econ803.MiddleAudit
inductive Kind where
  | foundation | definition | result | interpretation
  deriving DecidableEq
structure Step where
  id : Nat
  label : String
  kind : Kind
  deps : List Nat

def steps : List Step := [
  ⟨1, "Commodity budgets, preference and optimization", .foundation, []⟩,
  ⟨2, "Finite lottery simplex, rationality, independence and continuity", .foundation, []⟩,
  ⟨3, "Affine representation and its positive affine uniqueness", .result, [2]⟩,
  ⟨4, "Bernoulli comparison of certainty and lotteries", .definition, [2,3]⟩,
  ⟨5, "Local expansion with positive marginal utility", .result, [4]⟩,
  ⟨6, "Monotone utility and ordered finite prizes", .foundation, []⟩,
  ⟨7, "Dominance follows from nonnegative increments", .result, [3,6]⟩,
  ⟨8, "Positive state prices, probabilities and interior plans", .foundation, []⟩,
  ⟨9, "Concave Bernoulli supporting slopes and price equations", .result, [1,3,8]⟩,
  ⟨10, "One ranking draw on finite menus, integrable shocks and unique maximizers", .foundation, []⟩,
  ⟨11, "Common shocks and fixed bundle menu", .foundation, []⟩,
  ⟨12, "Envelope formula and cyclical monotonicity", .result, [1,10,11]⟩,
  ⟨13, "Perceived prices, smooth tangency and nonzero multiplier derivative", .foundation, []⟩,
  ⟨14, "Sparse demand derivatives", .result, [1,13]⟩,
  ⟨15, "Finite channels, full support prior, positive cost per unit", .foundation, []⟩,
  ⟨16, "Conditional logit equations and restricted sufficiency", .result, [15]⟩,
  ⟨17, "Roy identity and common wealth slope", .foundation, []⟩,
  ⟨18, "Wealth distribution invariance", .result, [1,17]⟩,
  ⟨19, "Fixed shares, Walras law, homogeneity and strict normalized demand law", .foundation, []⟩,
  ⟨20, "Aggregate WARP", .result, [1,19]⟩,
  ⟨21, "Fixed technology and attained value functions", .foundation, []⟩,
  ⟨22, "Differentiability yields unique conditional plans", .result, [21]⟩,
  ⟨23, "Firm ownership, affordability and full profit distribution", .foundation, []⟩,
  ⟨24, "Walras law before market clearing", .result, [1,21,23]⟩,
  ⟨25, "Unrestricted numeraire, concave benefits and convex costs", .foundation, []⟩,
  ⟨26, "Equilibrium maximizes surplus and is Pareto efficient", .result, [1,21,23,25]⟩,
  ⟨27, "Implementation with balanced transfers and resource exhaustion", .result, [1,21,23,25]⟩
]

def valid : List Step → List Nat → Bool
  | [], _ => true
  | step :: rest, prior =>
    step.id == prior.length + 1 &&
    (step.deps.isEmpty == (step.kind == .foundation)) &&
    step.deps.all (fun d => prior.contains d) &&
    valid rest (step.id :: prior)
set_option maxRecDepth 4096 in
theorem dependencies_in_order : valid steps [] = true := by decide
end Econ803.MiddleAudit
