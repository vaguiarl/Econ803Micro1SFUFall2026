import LindahlDemo

/-!
# From two GARP tests to one efficient household

At date t the household chooses private consumption for A and B and one
shared quantity of heat. Both members consume exactly that quantity. The
analyst supplies a positive personal price for each member. The prices add
to the market price at each date. Income equals observed household spending.

The definitions below specify the data and the economic conclusion. Use the
class prompts to propose a theorem, inspect the imported results, and build
your proof in a separate HouseholdSubmission.lean file that imports this module.
-/
set_option autoImplicit false

namespace HouseholdProofLab
open MathEconLib.RevealedPreference LindahlDemo
noncomputable section

/-- A different supporting price split is allowed at each observation. -/
structure Observations (T : Type*) where
  data : T → Allocation
  market : T → ℝ
  pA : T → ℝ
  pB : T → ℝ
  nonneg : ∀ t, 0 ≤ (data t).a ∧ 0 ≤ (data t).b ∧ 0 ≤ (data t).q
  positiveA : ∀ t, 0 < pA t
  positiveB : ∀ t, 0 < pB t
  split : ∀ t, pA t + pB t = market t

variable {T : Type*}

/-- Each member observes a price vector (1, share) and a bundle (c, q). -/
def personalData (c q share : T → ℝ)
    (hc : ∀ t, 0 ≤ c t) (hq : ∀ t, 0 ≤ q t) (hp : ∀ t, 0 < share t) :
    Dataset 2 T where
  price := LindahlDemo.price ∘ share
  choice := fun t => bundle (c t) (q t)
  price_pos := by intro t j; fin_cases j <;> simp [LindahlDemo.price, hp]
  choice_nonneg := by intro t j; fin_cases j <;> simp [bundle, hc, hq]

def Observations.memberA (H : Observations T) : Dataset 2 T :=
  personalData (fun t => (H.data t).a) (fun t => (H.data t).q) H.pA
    (fun t => (H.nonneg t).1) (fun t => (H.nonneg t).2.2) H.positiveA

def Observations.memberB (H : Observations T) : Dataset 2 T :=
  personalData (fun t => (H.data t).b) (fun t => (H.data t).q) H.pB
    (fun t => (H.nonneg t).2.1) (fun t => (H.nonneg t).2.2) H.positiveB

/-- One regular member utility maximizes on each observed personal budget. -/
def RegularFor (D : Dataset 2 T) (u : Utility 2) : Prop :=
  Continuous u ∧ ConcaveOn ℝ Set.univ u ∧ StrictlyIncreasing u ∧ UtilityRationalizes D u

/-- One pair of utilities must work at all dates. Both value their own
private consumption and the same heat. Efficiency compares every affordable
alternative allocation to the observed one. -/
def EfficientRationalization (H : Observations T) : Prop :=
  ∃ uA uB : Utility 2,
    RegularFor H.memberA uA ∧ RegularFor H.memberB uB ∧
    ∀ t, efficient (H.market t) (H.data t)
      (fun y => uA (bundle y.a y.q)) (fun y => uB (bundle y.b y.q))

-- Keep these definitions fixed. Write the proposed theorem in HouseholdSubmission.lean.

end
end HouseholdProofLab
