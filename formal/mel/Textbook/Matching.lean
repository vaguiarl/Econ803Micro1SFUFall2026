import MathEconLib.Matching.Classical.Marriage.DeferredAcceptance

/-! Chapter 14. One synchronous round updates the set of rejected pairs.
The bound counts those updates, not the number of operations within a round. -/
namespace Textbook
open MathEconLib.Matching

theorem deferredAcceptance {M W : Type*} [Fintype M] [Fintype W]
    (market : MarriageMarket M W) :
    Function.IsFixedPt market.gsStep
      (market.gsRejected (Fintype.card (M × W))) ∧
    market.IsStableMatching market.galeShapley ∧
    market.IsManOptimal market.galeShapley ∧
    market.IsWomanPessimal market.galeShapley :=
  ⟨market.galeShapleyRoundBound_terminal, market.stable_galeShapley,
   market.isManOptimal_galeShapley, market.isWomanPessimal_galeShapley⟩

end Textbook
