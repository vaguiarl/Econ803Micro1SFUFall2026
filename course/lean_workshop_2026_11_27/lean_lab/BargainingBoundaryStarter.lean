import BoundarySupplied

/-!
Research exercise: arbitrarily small positive variation need not permit zero
variation. The data have three dates, three goods, strictly positive prices and
consumption, and constant equal member spending. Prove the exact feasible set
of normalized supporting-multiplier ratio bounds is R > 1.

Move each target out of its comment and supply a proof without changing its
statement. Compilation of this untouched file checks setup only. Run
./check.sh --boundary-submission to check completed theorem statements.
This exercise makes no claim of economic novelty or empirical identification.
-/
set_option autoImplicit false
namespace HouseholdBoundary
open MathEconLib.RevealedPreference
noncomputable section

/- Exercise 1: verify all finite Afriat inequalities for the supplied family.
Use gapA/gapB to separate expenditure arithmetic from the economic inequalities.
theorem positive_multipliers {e : ℝ} (he : 0 < e) :
    PositiveMultipliers (lamA e) ∧ PositiveMultipliers (lamB e) := by
  -- Supply your proof.
-/

/-
theorem certificateA {e : ℝ} (he : 0 < e) (he1 : e ≤ 1) :
    AfriatInequalities (uA e) (lamA e) price xA := by
  -- Supply your proof.
-/

/-
theorem certificateB {e : ℝ} (he : 0 < e) :
    AfriatInequalities (uB e) (lamB e) price xB := by
  -- Supply your proof.
-/

/- Exercise 2: state precisely how much the supporting ratios vary.
theorem exact_ratio_endpoints {e : ℝ} (he : 0 < e) :
    (∀ t, 1 ≤ lamB e t / lamA e t ∧ lamB e t / lamA e t ≤ 1+e) ∧
    lamB e 0 / lamA e 0 = 1+e ∧ lamB e 1 / lamA e 1 = 1 := by
  -- Supply your proof.
-/

/- Exercise 3: rule out EVERY positive constant proportional ratio.
Find directed cycles whose summed inequalities eliminate the unknown utility
levels. Keep strict positivity: a multiplier equal to zero changes the problem.
theorem no_constant_proportional_certificates
    (UA UB a b : Fin 3 → ℝ) (k : ℝ) (hk : 0 < k)
    (ha : PositiveMultipliers a)
    (hA : AfriatInequalities UA a price xA)
    (hB : AfriatInequalities UB b price xB)
    (hprop : ∀ t, b t = k*a t) : False := by
  -- Supply your proof.
-/

/- Exercise 4: choose a valid positive epsilon for each R > 1.
theorem feasible_at_every_R_above_one {R : ℝ} (hR : 1 < R) :
    ∃ UA UB a b : Fin 3 → ℝ,
      PositiveMultipliers a ∧ PositiveMultipliers b ∧
      AfriatInequalities UA a price xA ∧ AfriatInequalities UB b price xB ∧
      (∀ t, a t ≤ b t ∧ b t ≤ R*a t) := by
  -- Supply your proof.
-/

/- Terminal theorem: a sharp infimum can fail to be attained.
theorem bounded_certificate_iff {R : ℝ} (hR : 1 ≤ R) :
    BoundedCertificate R ↔ 1 < R := by
  -- Supply your proof.
-/

/- Optional economic bridge: instantiate collective_weighted_max from
HouseholdSupplied with your two certificates. Explain why reciprocal multipliers
give positive welfare weights, and why utility rescaling prevents cardinal
identification of those weights.

Research extension: for a specified real c >= 1, construct strictly positive
three-date data with constant equal spending and feasible bound set exactly
R > c. Preserve the distinction between an infimum and an attained minimum.
This extension is not required by --boundary-submission.

A candidate construction uses the same price vectors and K=c+2:
 A: (K,K+1,K-1), (K-(3c+1)/4,K+(c-1)/4,K+(c+3)/4),
    (K+1/2,K+1/2,K-1/2).
 B: (K,K-1,K+1), (K+1/2,K-1/2,K+1/2),
    (K+1/2,K+1/2,K-1/2).
Its proposed expenditure-gap matrices replace only dA 0 1 by -c.
The following target asks you to certify both the geometry and the open endpoint.

theorem arbitrary_open_endpoint (c : ℝ) (hc : 1 ≤ c) :
    ∃ p qA qB : Fin 3 → Bundle 3,
      (∀ t j, 0 < p t j ∧ 0 < qA t j ∧ 0 < qB t j) ∧
      (∃ E : ℝ, 0 < E ∧ ∀ t, dot (p t) (qA t) = E ∧
        dot (p t) (qB t) = E) ∧
      (∀ R : ℝ,
        (∃ UA UB a b : Fin 3 → ℝ,
          PositiveMultipliers a ∧ PositiveMultipliers b ∧
          AfriatInequalities UA a p qA ∧ AfriatInequalities UB b p qB ∧
          (∀ t, a t ≤ b t ∧ b t ≤ R*a t)) ↔ c < R) := by
  -- Supply your proof.
-/

#check gapA
#check gapB
#check CollectiveAfriat.collective_weighted_max

end
end HouseholdBoundary
