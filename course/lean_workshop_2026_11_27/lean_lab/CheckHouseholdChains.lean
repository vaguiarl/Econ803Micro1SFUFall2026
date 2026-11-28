import HouseholdChains
import Lean.Util.CollectAxioms

/-!
After `lake build HouseholdChains`, run `lake env lean CheckHouseholdChains.lean`.
Each name below is resolved by Lean. The command fails if its transitive
dependencies include an axiom outside the three listed foundations.
-/
open Lean

run_cmd do
  let allowed := [``propext, ``Classical.choice, ``Quot.sound]
  let declarations := [
    ``HouseholdGARP.member_garp_of_efficient,
    ``HouseholdGARP.efficient_of_member_garp,
    ``HouseholdGARP.member_garp_iff_efficient,
    ``HouseholdGARP.raw_garp_iff_efficient,
    ``HouseholdGARP.pareto_of_raw_garp,
    ``HouseholdGARP.WrongSplit.pareto_does_not_validate_every_split,
    ``PlanarHousehold.pairwise_iff_supported,
    ``ThresholdCore.member_pair_iff_upward,
    ``ThresholdCore.raw_member_pair_iff_upward,
    ``ThresholdCore.residual_upward_iff,
    ``ThresholdCore.equal_quantity_pair,
    ``ThresholdCore.implication_labeling_iff_no_path,
    ``ThresholdRealization.exists_price,
    ``ThresholdRealization.exists_price_iff,
    ``ThresholdRealization.exists_prices,
    ``PairwiseObstruction.pair01,
    ``PairwiseObstruction.pair02,
    ``PairwiseObstruction.pair12,
    ``PairwiseObstruction.every_pair,
    ``PairwiseObstruction.no_common_schedule,
    ``PairwiseObstruction.pairwise_not_joint,
    ``ObservableHousehold.threshold_prices_iff_supported,
    ``ObservableHousehold.observable_iff_supported,
    ``ObservableHousehold.observable_iff_splitGARP,
    ``ObservableGraph.labeling_iff_closed,
    ``ObservableGraph.arrow_endpoints_mem,
    ``ObservableGraph.no_contradiction_iff_supported,
    ``ObservableGraph.no_contradiction_iff_splitGARP,
    ``ShareLattice.supported_min_and_max,
    ``UniversalChains.chain_bound,
    ``UniversalChains.chainAxiom_iff_splitGARP,
    ``UniversalChains.chainAxiom_iff_supported,
    ``UniversalChains.allDateSequences_iff_splitGARP,
    ``UniversalChains.allDateSequences_iff_supported]
  for declaration in declarations do
    let dependencies ← collectAxioms declaration
    for dependency in dependencies do
      unless allowed.contains dependency do
        throwError "{declaration} depends on the unapproved axiom {dependency}"
  logInfo m!"Verified axiom dependencies of {declarations.length} household declarations."
