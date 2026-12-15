import Textbook.Afriat

/-! Section 3.6.1. Add a candidate purchase to the data first. It can be
any observation in the enlarged sample. No budget is rescaled here. -/
namespace Textbook
open MathEconLib.RevealedPreference
variable {L : ℕ} {T : Type*}

/-- The positive scale can be fixed at any one observation. -/
theorem normalized_afriat [Finite T] (D : Dataset L T) (k : T) :
    GARP D ↔ ∃ U lam, PositiveMultipliers lam ∧ lam k = 1 ∧
      AfriatInequalities U lam D.price D.choice := by
  let : Nonempty T := ⟨k⟩
  rw [garp_iff_exists_afriatInequalities D]
  constructor
  · rintro ⟨U,m,pos,h⟩
    refine ⟨fun i => U i / m k,fun i => m i / m k,
      fun i => div_pos (pos i) (pos k),div_self (pos k).ne',?_⟩
    intro i j
    have cmp := div_le_div_of_nonneg_right (h i j) (pos k).le
    unfold globalAfriatSupport at cmp ⊢
    rw [add_div,mul_div_right_comm] at cmp
    exact cmp
  · rintro ⟨U,m,pos,_,h⟩
    exact ⟨U,m,pos,h⟩

end Textbook
