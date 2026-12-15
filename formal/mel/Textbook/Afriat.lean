import MathEconLib.RevealedPreference.Afriat

/-! Chapters 1 and 3. Local nonsatiation is relative to the orthant.
An open set may contain infeasible points, but the preferred point must be
nonnegative. The index of a good is needed only for strict increase to imply
local nonsatiation. An arbitrary utility on the orthant may be extended by
any values off it for the first condition. -/
namespace Textbook
open MathEconLib.RevealedPreference

variable {L : ℕ} {T : Type*}

def LocallyNonsatiated (u : Utility L) : Prop :=
  ∀ x, Nonnegative x → ∀ V : Set (Bundle L), IsOpen V → x ∈ V →
    ∃ y ∈ V, Nonnegative y ∧ u x < u y

theorem strictIncrease_lns (hL : 0 < L) {u : Utility L}
    (hu : StrictlyIncreasing u) : LocallyNonsatiated u := by
  intro x hx V hV hxV
  let f : ℝ → Bundle L := fun t i => x i + t
  have hf : Continuous f := continuous_pi fun i => continuous_const.add continuous_id
  have hzero : (0 : ℝ) ∈ f ⁻¹' V := by simpa [f] using hxV
  obtain ⟨δ, hδ, hb⟩ := Metric.isOpen_iff.mp (hV.preimage hf) 0 hzero
  have ht : 0 < δ / 2 := half_pos hδ
  refine ⟨f (δ / 2), hb ?_, fun i => add_nonneg (hx i) ht.le, hu ?_⟩
  · rw [Metric.mem_ball, Real.dist_eq, sub_zero, abs_of_pos ht]
    linarith
  · refine ⟨fun i => le_add_of_nonneg_right ht.le, ?_⟩
    intro he
    exact (ne_of_gt (lt_add_of_pos_right (x ⟨0,hL⟩) ht)) (congrFun he ⟨0,hL⟩)

theorem garp_of_lns (D : Dataset L T) {u : Utility L}
    (hn : LocallyNonsatiated u) (hr : UtilityRationalizes D u) : GARP D := by
  intro s t hst hcheap
  have hchain := revealedPreferred_mono_of_utilityRationalization D u hr hst
  let V := {y | dot (D.price t) y < dot (D.price t) (D.choice t)}
  have hv : IsOpen V := isOpen_lt (continuous_dot _) continuous_const
  obtain ⟨y, hy, hnonneg, hbetter⟩ := hn _ (D.choice_nonneg s) V hv hcheap
  have hcost : dot (D.price t) y < dot (D.price t) (D.choice t) := hy
  exact (not_lt_of_ge ((hr t y ⟨hnonneg, hcost.le⟩).trans hchain)) hbetter

/-- The book's four assertions, in order. The middle equivalences consume
the library's graph and lower envelope results. -/
theorem afriat [Finite T] [Nonempty T] (D : Dataset L T) (hL : 0 < L) :
    ((∃ u, LocallyNonsatiated u ∧ UtilityRationalizes D u) ↔ GARP D) ∧
    (GARP D ↔ ∃ U lam, PositiveMultipliers lam ∧
      AfriatInequalities U lam D.price D.choice) ∧
    (GARP D ↔ HasRegularUtilityRationalization D) := by
  refine ⟨⟨?_, ?_⟩, garp_iff_exists_afriatInequalities D,
    garp_iff_hasRegularUtilityRationalization D⟩
  · rintro ⟨u, hn, hr⟩
    exact garp_of_lns D hn hr
  · intro h
    obtain ⟨u, _, _, hu, hr⟩ := hasRegularUtilityRationalization_of_garp D h
    exact ⟨u, strictIncrease_lns hL hu, hr⟩

end Textbook
