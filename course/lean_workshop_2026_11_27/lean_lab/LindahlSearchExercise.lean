import LindahlGarp

/-!
Run your Codex search first. In the comment below, replace the two capitalized
placeholders with the rational prices your search returned, then uncomment all
three declarations. B's two shares are the residuals. Complete the proof using
the public verifier. Run ./check.sh --lindahl-garp-submission from this folder.
-/
namespace LindahlSearchExercise
open LindahlGarp

/-
noncomputable def priceA1 : ℝ := YOUR_FIRST_PRICE
noncomputable def priceA2 : ℝ := YOUR_SECOND_PRICE

theorem found_split : BothGARP priceA1 priceA2 := by
  apply verify_split
  all_goals norm_num [Interior, NoCycle, priceA1, priceA2]
-/

end LindahlSearchExercise
