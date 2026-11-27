import LindahlDemo

/-!
# Search for a Lindahl price split, then verify both members' GARP

Dates 1 and 2 have shared heating quantities 1 and 2, market prices 5 and 7,
and private consumption (6,3) for A and (5,2) for B. Write s and t for A's
candidate prices. B must face 5−s and 7−t. These are supporting prices, and we
restrict attention to strictly positive personal prices.

The test below uses the actual MathEconLib GARP relation, including chains.
For two dates it is equivalent to two arithmetic implications per person.
-/
set_option autoImplicit false
namespace LindahlGarp
open MathEconLib.RevealedPreference
noncomputable section

/-- A two-date GARP test. Any chain between distinct dates must use the
direct edge between them. A weak edge rules out a strictly cheaper return. -/
theorem two_dates_iff {L : ℕ} (D : Dataset L (Fin 2)) :
    GARP D ↔
      (DirectlyRevealedPreferred D.price D.choice 0 1 →
        ¬ StrictlyCheaperAt D.price D.choice 1 0) ∧
      (DirectlyRevealedPreferred D.price D.choice 1 0 →
        ¬ StrictlyCheaperAt D.price D.choice 0 1) := by
  constructor
  · intro h
    exact ⟨fun e => h 0 1 (directlyRevealedPreferred_revealedPreferred _ _ e),
      fun e => h 1 0 (directlyRevealedPreferred_revealedPreferred _ _ e)⟩
  · rintro ⟨forward, backward⟩ i j path
    have trans : ∀ i j k, DirectlyRevealedPreferred D.price D.choice i j →
        DirectlyRevealedPreferred D.price D.choice j k →
        DirectlyRevealedPreferred D.price D.choice i k := by
      intro i j k hij hjk
      fin_cases i <;> fin_cases j <;> fin_cases k <;> first | assumption | exact le_rfl
    have direct : DirectlyRevealedPreferred D.price D.choice i j := by
      induction path with
      | refl => exact le_rfl
      | tail _ edge ih => exact trans _ _ _ ih edge
    fin_cases i <;> fin_cases j
    · exact lt_irrefl _
    · exact forward direct
    · exact backward direct
    · exact lt_irrefl _

/-- Each member gives up three units of the numeraire for one extra unit of heat.
The second date's bundle is (c,2), and the first date's bundle is (c+3,1). -/
def member (c s t : ℝ) (hc : 0 ≤ c) (hs : 0 < s) (ht : 0 < t) :
    Dataset 2 (Fin 2) where
  price := ![LindahlDemo.price s, LindahlDemo.price t]
  choice := ![LindahlDemo.bundle (c+3) 1, LindahlDemo.bundle c 2]
  price_pos := by
    intro k j
    fin_cases k <;> fin_cases j <;> simp [LindahlDemo.price] <;> assumption
  choice_nonneg := by
    intro k j
    fin_cases k <;> fin_cases j <;> simp [LindahlDemo.bundle] <;> linarith

/-- Weak affordability one way requires weak cost ordering on the return.
If both prices equal 3, equal expenditure in both directions is allowed. -/
def NoCycle (s t : ℝ) : Prop :=
  (s ≤ 3 → t ≤ 3) ∧ (3 ≤ t → 3 ≤ s)

theorem member_garp_iff (c s t : ℝ) (hc : 0 ≤ c) (hs : 0 < s) (ht : 0 < t) :
    GARP (member c s t hc hs ht) ↔ NoCycle s t := by
  rw [two_dates_iff]
  simp [member, DirectlyRevealedPreferred, StrictlyCheaperAt,
    LindahlDemo.price, LindahlDemo.bundle, NoCycle]
  grind

/-- Positivity of both members' personalized prices at both dates. -/
def Interior (s t : ℝ) : Prop := 0 < s ∧ s < 5 ∧ 0 < t ∧ t < 7

def BothGARP (s t : ℝ) : Prop :=
  ∃ h : Interior s t,
    GARP (member 3 s t (by norm_num) h.1 h.2.2.1) ∧
    GARP (member 2 (5-s) (7-t) (by norm_num) (sub_pos.mpr h.2.1) (sub_pos.mpr h.2.2.2))

/-- The candidate passes exactly when the prices are admissible and neither
member has a revealed preference cycle with a strict comparison. -/
theorem bothGARP_iff (s t : ℝ) :
    BothGARP s t ↔ Interior s t ∧ NoCycle s t ∧ NoCycle (5-s) (7-t) := by
  constructor
  · rintro ⟨h, hA, hB⟩
    exact ⟨h, (member_garp_iff ..).mp hA, (member_garp_iff ..).mp hB⟩
  · rintro ⟨h, hA, hB⟩
    exact ⟨h, (member_garp_iff ..).mpr hA, (member_garp_iff ..).mpr hB⟩

theorem verify_split {s t : ℝ} (h : Interior s t)
    (hA : NoCycle s t) (hB : NoCycle (5-s) (7-t)) : BothGARP s t :=
  (bothGARP_iff s t).mpr ⟨h, hA, hB⟩

/-- Each member fails under the equal split. -/
theorem equal_shares_fail :
    ¬ GARP (member 3 (5/2) (7/2) (by norm_num) (by norm_num) (by norm_num)) ∧
    ¬ GARP (member 2 (5/2) (7/2) (by norm_num) (by norm_num) (by norm_num)) := by
  rw [member_garp_iff, member_garp_iff]
  norm_num [NoCycle]

/-- Aggregating private amounts while counting the shared good once yields
(11,1) and (5,2). Market prices are (1,5) and (1,7). -/
def aggregate : Dataset 2 (Fin 2) where
  price := ![![1,5], ![1,7]]
  choice := ![![11,1], ![5,2]]
  price_pos := by intro k j; fin_cases k <;> fin_cases j <;> norm_num
  choice_nonneg := by intro k j; fin_cases k <;> fin_cases j <;> norm_num

theorem aggregate_fails : ¬ GARP aggregate := by
  rw [two_dates_iff]
  norm_num [aggregate, DirectlyRevealedPreferred, StrictlyCheaperAt]

#print axioms verify_split
end
end LindahlGarp
