import MathEconLib.RevealedPreference.Basic

/-! The two signed expenditure tests have a common source in both Lean
projects. The WGARP check changes only the import and the open namespace.
Prices and purchases keep their original orientation and observation type. -/
namespace Textbook.Pairs
open MathEconLib.RevealedPreference
variable {L : ℕ} {T : Type*} (D : Dataset L T)

def WeakPairs : Prop :=
  ∀ s t, 0 ≤ expenditureGap D t s → expenditureGap D s t ≤ 0

def StrictPairs : Prop :=
  ∀ s t, D.choice s ≠ D.choice t → 0 ≤ expenditureGap D t s → expenditureGap D s t < 0

/-- A purchase affordable on the second budget rules out a strict saving
in the other direction. -/
theorem weak_pairs_iff : WeakPairs D ↔
    ∀ s t, Affordable D t (D.choice s) →
      expenditure D s (D.choice s) ≤ expenditure D s (D.choice t) := by
  have hn (s : T) : Nonnegative (D.choice s) := D.choice_nonneg s
  simp only [WeakPairs, Affordable, hn, true_and, expenditureGap_eq,
    sub_nonneg, sub_nonpos]

/-- With distinct purchases, affordability cannot hold in both directions. -/
theorem strict_pairs_iff : StrictPairs D ↔
    ∀ s t, D.choice s ≠ D.choice t → Affordable D t (D.choice s) →
      ¬ Affordable D s (D.choice t) := by
  have hn (s : T) : Nonnegative (D.choice s) := D.choice_nonneg s
  simp only [StrictPairs, Affordable, hn, true_and, expenditureGap_eq,
    sub_nonneg, sub_neg, not_le]

theorem strict_pairs_imply_weak (h : StrictPairs D) : WeakPairs D := by
  intro s t hs
  by_cases e : D.choice s = D.choice t
  · rw [expenditureGap_eq,e,sub_self]
  · exact (h s t e hs).le

end Textbook.Pairs
