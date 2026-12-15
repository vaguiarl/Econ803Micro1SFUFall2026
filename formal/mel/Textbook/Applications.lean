import MathEconLib.RevealedPreference.Afriat

/-! A boundary example from Chapter 3, the hiring cutoff from Chapter 7,
and benchmark accounting from Chapter 15. -/
namespace Textbook
open MathEconLib.RevealedPreference

/-- Entries (t,s) of the expenditure matrix are pᵗ · xˢ. The two
observations buy the two coordinate vectors at (1,1) and (1,2). -/
def exampleCost (t s : Bool) : ℝ := if t && s then 2 else 1

theorem example_matrix (t s : Bool) :
    dot (if t then ![1, 2] else ![1, 1]) (if s then ![0, 1] else ![1, 0]) =
      exampleCost t s := by
  cases t <;> cases s <;> simp [dot, dotProduct, Fin.sum_univ_two, exampleCost]

def efficientEdge (a : ℝ) (t s : Bool) : Prop :=
  exampleCost t s ≤ a * exampleCost t t

def passesAdjusted (a : ℝ) : Prop :=
  ∀ t s, Relation.TransGen (efficientEdge a) t s →
    ¬ (exampleCost s t < a * exampleCost s s)

theorem adjusted_below_one {a : ℝ} (ha : a < 1) : passesAdjusted a := by
  have fromSecond : ∀ {t s}, efficientEdge a t s → t = true ∧ s = false := by
    intro t s h
    cases t <;> cases s <;> simp [efficientEdge, exampleCost] at h ⊢ <;> linarith
  have chain : ∀ {t s}, Relation.TransGen (efficientEdge a) t s →
      t = true ∧ s = false := by
    intro t s h
    induction h with
    | single h => exact fromSecond h
    | tail _ h ih => exact ⟨ih.1, (fromSecond h).2⟩
  intro t s h
  obtain ⟨rfl,rfl⟩ := chain h
  simp [exampleCost]
  linarith

theorem ccei_endpoint :
    sSup {a : ℝ | a ∈ Set.Icc 0 1 ∧ passesAdjusted a} = 1 ∧ ¬ passesAdjusted 1 := by
  constructor
  · apply csSup_eq_of_forall_le_of_forall_lt_exists_gt
    · exact ⟨0, ⟨le_rfl, zero_le_one⟩, adjusted_below_one zero_lt_one⟩
    · exact fun _ h => h.1.2
    · intro b hb
      obtain ⟨a, ha, ha'⟩ := exists_between (max_lt zero_lt_one hb)
      exact ⟨a, ⟨⟨(le_max_left _ _).trans ha.le, ha'.le⟩, adjusted_below_one ha'⟩,
        (le_max_right _ _).trans_lt ha⟩
  · intro hg
    have h : efficientEdge 1 false true := by simp [efficientEdge, exampleCost]
    apply hg false true (Relation.TransGen.single h)
    simp [exampleCost]

/-- A payoff maximizing binary decision, with rejection at a tie. -/
def BestHire (m : ℝ) (h : Bool) : Prop :=
  (∀ k : Bool, (if k then m else 0) ≤ (if h then m else 0)) ∧
  (m = 0 → h = false)

theorem hiringCutoff {γ y q : ℝ} (hγ : 0 < γ) :
    BestHire (γ*y + (1-γ)*q) true ↔ -(1-γ)*q/γ < y := by
  rw [div_lt_iff₀ hγ]
  constructor
  · rintro ⟨best, tie⟩
    have hn := best false
    have hne : γ*y + (1-γ)*q ≠ 0 := fun he => Bool.noConfusion (tie he)
    simp at hn
    have hpos := lt_of_le_of_ne hn (Ne.symm hne)
    linarith
  · intro h
    constructor
    · intro k
      cases k <;> simp
      linarith
    · intro hz
      linarith

/-- Given observed spending by category and positive total income, the
expenditure equations determine all benchmark shares and they sum to one. -/
theorem calibrate {L : ℕ} (p x : Bundle L) {Y : ℝ}
    (hy : 0 < Y) (hbudget : dot p x = Y) :
    (∑ j, p j * x j / Y) = 1 ∧
    ∀ β : Bundle L, (∀ j, p j * x j = β j * Y) ↔ β = fun j => p j * x j / Y := by
  constructor
  · simp only [div_eq_mul_inv, ← Finset.sum_mul]
    change dot p x * Y⁻¹ = 1
    rw [hbudget, mul_inv_cancel₀ hy.ne']
  · intro β
    constructor
    · intro h
      exact funext fun j => ((eq_div_iff hy.ne').mpr (h j).symm)
    · rintro rfl j
      exact (div_mul_cancel₀ _ hy.ne').symm

end Textbook
