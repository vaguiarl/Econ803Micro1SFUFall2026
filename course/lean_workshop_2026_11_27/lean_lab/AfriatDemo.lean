import MathEconLib.RevealedPreference.Afriat
import Mathlib.Tactic

/-!
Victor H. Aguiar's finite Afriat theorem, reused from MathEconLib.
The pinned MathEconLib source records the port from his WGARP development.
This is ordinary individual-demand rationalization. The household extension
is the exercise in CollectiveStarter.lean.
-/
set_option autoImplicit false
namespace WorkshopAfriatDemo
open MathEconLib.RevealedPreference

/-- The same finite ordinary-Afriat conclusion used in the course's WGARP wrapper,
now directly from the author's MathEconLib port. -/
theorem finite_Afriat_theorem {L : ℕ} {T : Type*} [Finite T] [Nonempty T]
    (D : Dataset L T) : GARP D ↔ HasRegularUtilityRationalization D := by
  exact garp_iff_hasRegularUtilityRationalization D

/-- A two-date individual dataset for live theorem inspection. -/
def demoData : Dataset 2 (Fin 2) where
  price := ![![1, 2], ![2, 1]]
  choice := ![![2, 1], ![1, 2]]
  price_pos := by intro t i; fin_cases t <;> fin_cases i <;> norm_num
  choice_nonneg := by intro t i; fin_cases t <;> fin_cases i <;> norm_num

theorem demo_certificate :
    AfriatInequalities (fun _ => 0) (fun _ => 1) demoData.price demoData.choice := by
  intro s t; fin_cases s <;> fin_cases t <;>
    norm_num [globalAfriatSupport, dot, Fin.sum_univ_two, demoData]

theorem demo_regular_rationalization : HasRegularUtilityRationalization demoData := by
  refine ⟨globalAfriatUtility (fun _ => 0) (fun _ => 1) demoData.price demoData.choice,
    globalAfriatUtility_continuous _ _ _ _, globalAfriatUtility_concaveOn _ _ _ _, ?_, ?_⟩
  · exact globalAfriatUtility_strictlyIncreasing _ _ _ _ demoData.price_pos (by intro t; norm_num)
  · exact globalAfriatUtility_rationalizes demoData _ _ demo_certificate (by intro t; norm_num)

theorem demo_GARP : GARP demoData :=
  (finite_Afriat_theorem demoData).2 demo_regular_rationalization

#check garp_iff_exists_afriatCertificate_and_regularUtility
#print axioms finite_Afriat_theorem
#print axioms demo_regular_rationalization
#print axioms demo_GARP
end WorkshopAfriatDemo
