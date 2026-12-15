import MathEconLib.RevealedPreference.Basic
import Mathlib.Analysis.Calculus.InverseFunctionTheorem.ContDiff

/-! Chapter 11. Local isolation is a direct application of the inverse
function theorem. Global uniqueness uses only single price comparisons. -/

namespace Textbook
open MathEconLib.RevealedPreference
open scoped Topology
open Filter
variable {L : ℕ}

/-- An invertible derivative at a regular zero gives a neighborhood with no
other zero. The reduced system may be any finite dimensional price chart. -/
theorem regular_equilibrium_isolated {z : Bundle L → Bundle L}
    {p : Bundle L} (he : z p = 0) (hc : ContDiffAt ℝ 1 z p)
    (A : Bundle L ≃L[ℝ] Bundle L) (hd : HasFDerivAt z (A : Bundle L →L[ℝ] Bundle L) p) :
    ∀ᶠ r in 𝓝 p, z r = 0 → r = p := by
  let e := hc.toOpenPartialHomeomorph z hd one_ne_zero
  have hm : p ∈ e.source := hc.mem_toOpenPartialHomeomorph_source hd one_ne_zero
  filter_upwards [e.open_source.mem_nhds hm] with r hr hz
  exact e.injOn hr hm (hz.trans he.symm)

def PositivePrices (p : Bundle L) : Prop := ∀ i, 0 < p i

/-- Only one price changes. The demand comparison is for another good. -/
def StrictGrossSubstitutes (z : Bundle L → Bundle L) : Prop :=
  ∀ p q, PositivePrices p → PositivePrices q →
    ∀ j, p j < q j → (∀ k, k ≠ j → q k = p k) → ∀ i, i ≠ j → z p i < z q i

variable {z : Bundle L → Bundle L} {p r : Bundle L}

/-- Raise the prices one at a time. Induction extends the textbook's
single price assumption to the ordered pair used in the uniqueness proof. -/
theorem raise_other_prices (g : StrictGrossSubstitutes z) (hp : PositivePrices p)
    (le : p ≤ r) (i : Fin L) (hi : p i = r i) (diff : p ≠ r) : z p i < z r i := by
  classical
  suffices ∀ S : Finset (Fin L), ∀ q : Bundle L, p ≤ q → p i = q i →
      (∀ k, k ∉ S → q k = p k) → p ≠ q → z p i < z q i from
    this Finset.univ r le hi (by simp) diff
  intro S
  induction S using Finset.induction_on with
  | empty =>
    intro q _ _ h d
    exact (d (funext fun k => (h k (by simp)).symm)).elim
  | @insert j S hj ih =>
    intro q h hfix rest d
    have hq : PositivePrices q := fun k => (hp k).trans_le (h k)
    rcases (h j).eq_or_lt with same|up
    · apply ih q h hfix _ d
      intro k hk
      by_cases hkj : k = j
      · subst k; exact same.symm
      · exact rest k (by simp [hkj, hk])
    let b := Function.update q j (p j)
    have off (k) (hk : k ≠ j) : b k = q k := Function.update_of_ne hk _ _
    have bj : b j = p j := Function.update_self _ _ _
    have ij : i ≠ j := by rintro rfl; exact up.ne hfix
    have hb : p ≤ b := by
      intro k
      by_cases hkj : k = j
      · subst k; exact bj.ge
      · rw [off k hkj]; exact h k
    have last : z b i < z q i := g b q (fun k => (hp k).trans_le (hb k)) hq j
      (bj.trans_lt up) (fun k hk => (off k hk).symm) i ij
    by_cases same : p = b
    · rw [same]; exact last
    apply lt_trans (ih b hb (hfix.trans (off i ij).symm) _ same) last
    intro k hk
    by_cases hkj : k = j
    · subst k; exact bj
    · exact (off k hkj).trans (rest k (by simp [hkj, hk]))

/-- No differentiability, consumer representation or Walras identity is required. -/
theorem gross_substitutes_unique [NeZero L] (g : StrictGrossSubstitutes z)
    (scale : ∀ x, PositivePrices x → ∀ c : ℝ, 0 < c → z (c • x) = z x)
    (hp : PositivePrices p) (hr : PositivePrices r) (ep : z p = 0) (er : z r = 0) :
    (∃ c : ℝ, 0 < c ∧ r = c • p) ∧
    ((∑ i, p i) = 1 → (∑ i, r i) = 1 → r = p) := by
  obtain ⟨i, _, hm⟩ := Finset.exists_min_image Finset.univ
    (fun j => r j / p j) Finset.univ_nonempty
  let c := r i / p i
  have hc : 0 < c := div_pos (hr i) (hp i)
  have hle : c • p ≤ r := fun j => (le_div_iff₀ (hp j)).mp (hm j (Finset.mem_univ j))
  have eq : (c • p) i = r i := div_mul_cancel₀ _ (hp i).ne'
  have same : r = c • p := by
    by_contra d
    have impossible := raise_other_prices g
      (p := c • p) (fun j => mul_pos hc (hp j)) hle i eq (Ne.symm d)
    rw [scale p hp c hc, ep, er] at impossible
    exact lt_irrefl _ impossible
  refine ⟨⟨c,hc,same⟩, ?_⟩
  intro h1 h2
  rw [same] at h2 ⊢
  simp only [Pi.smul_apply, smul_eq_mul, ← Finset.mul_sum, h1, mul_one] at h2
  rw [h2, one_smul]

end Textbook
