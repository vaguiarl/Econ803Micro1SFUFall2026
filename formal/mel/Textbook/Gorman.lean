import Textbook.Comparisons
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul

/-! Chapter 8. Differentiate on coordinate lines, then invoke the
finite summation lemma once. Roy's identity is assumed in the text. -/
namespace Textbook
open MathEconLib.RevealedPreference

/-- At the prices and wealths in question, a and b are the intercepts
and common slope of the indirect utilities. The two derivatives in Roy's
identity are initially unknown. They are identified by differentiation. -/
theorem gorman_aggregation {L : ℕ} {I : Type*} [Fintype I]
    (x : I → Bundle L) (w : I → ℝ) (p : Bundle L) (W : ℝ)
    (a : I → Bundle L → ℝ) (b : Bundle L → ℝ)
    (A : I → Bundle L) (B : Bundle L) (hW : ∑ i, w i = W)
    (da : ∀ i j, HasDerivAt (fun t : ℝ => a i (p + t • Pi.single j 1)) (A i j) 0)
    (db : ∀ j, HasDerivAt (fun t : ℝ => b (p + t • Pi.single j 1)) (B j) 0)
    (roy : ∀ i j, ∃ dp dw : ℝ,
      HasDerivAt (fun t : ℝ => a i (p + t • Pi.single j 1) +
        b (p + t • Pi.single j 1) * w i) dp 0 ∧
      HasDerivAt (fun t : ℝ => a i p + b p * t) dw (w i) ∧
      0 < dw ∧ x i j = -dp / dw) (j : Fin L) :
    ∑ i, x i j = -(∑ i, A i j) / b p + (-B j / b p) * W := by
  apply gorman x A B (b p) W w hW _ j
  intro i k
  obtain ⟨dp,dw,hp,hw,_,hx⟩ := roy i k
  have hp' := (da i k).add ((db k).mul_const (w i))
  have hw' : HasDerivAt (fun t : ℝ => a i p + b p * t) (b p) (w i) := by
    simpa using (((hasDerivAt_id' (𝕜 := ℝ) (w i)).const_mul (b p)).const_add (a i p))
  rw [hx,hp.unique hp',hw.unique hw',mul_comm (B k)]

end Textbook
