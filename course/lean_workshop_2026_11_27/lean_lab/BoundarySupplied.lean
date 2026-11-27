import HouseholdSupplied

/-!
Supplied geometry for the bargaining-boundary exercise. All observations are
synthetic. The substantive certificate and cycle arguments belong in the starter.
-/
set_option autoImplicit false
namespace HouseholdBoundary
open MathEconLib.RevealedPreference
noncomputable section

def price : Fin 3 → Bundle 3 := ![![2,1,1], ![1,2,1], ![1,1,2]]
def xA : Fin 3 → Bundle 3 := ![![2,3,1], ![1,2,3], ![5/2,5/2,3/2]]
def xB : Fin 3 → Bundle 3 := ![![2,1,3], ![5/2,3/2,5/2], ![5/2,5/2,3/2]]
def dA : Fin 3 → Fin 3 → ℝ := ![![0,-1,1], ![1,0,1], ![-1,1,0]]
def dB : Fin 3 → Fin 3 → ℝ := ![![0,1,1], ![-1,0,1], ![1,1,0]]

theorem prices_positive : ∀ t j, 0 < price t j := by
  intro t j
  fin_cases t <;> fin_cases j <;> norm_num [price]

theorem splits_at_least_one : ∀ t j, 1 ≤ xA t j ∧ 1 ≤ xB t j := by
  intro t j
  fin_cases t <;> fin_cases j <;> norm_num [xA, xB]

theorem expenditures : ∀ t, dot (price t) (xA t) = 8 ∧
    dot (price t) (xB t) = 8 ∧
    dot (price t) (xA t) + dot (price t) (xB t) = 16 := by
  intro t
  fin_cases t <;> norm_num [price, xA, xB, dot, dotProduct, Fin.sum_univ_succ]

theorem gapA (t s : Fin 3) :
    dot (price t) (xA s) - dot (price t) (xA t) = dA t s := by
  fin_cases t <;> fin_cases s <;>
    norm_num [price, xA, dA, dot, dotProduct, Fin.sum_univ_succ]

theorem gapB (t s : Fin 3) :
    dot (price t) (xB s) - dot (price t) (xB t) = dB t s := by
  fin_cases t <;> fin_cases s <;>
    norm_num [price, xB, dB, dot, dotProduct, Fin.sum_univ_succ]

def lamA (e : ℝ) : Fin 3 → ℝ := ![1,1+e,e]
def lamB (e : ℝ) : Fin 3 → ℝ := ![1+e,1+e,e]
def uA (e : ℝ) : Fin 3 → ℝ := ![0,-1,e]
def uB (e : ℝ) : Fin 3 → ℝ := ![0,1+e,1]

/-- Positive certificates whose multiplier ratios lie in the band [1,R]. -/
def BoundedCertificate (R : ℝ) : Prop :=
  ∃ UA UB a b : Fin 3 → ℝ,
    PositiveMultipliers a ∧ PositiveMultipliers b ∧
    AfriatInequalities UA a price xA ∧ AfriatInequalities UB b price xB ∧
    (∀ t, a t ≤ b t ∧ b t ≤ R*a t)

end
end HouseholdBoundary
