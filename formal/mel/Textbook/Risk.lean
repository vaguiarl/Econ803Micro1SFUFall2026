import MathEconLib.RevealedPreference.Basic
import Mathlib.Algebra.BigOperators.Module
import Mathlib.Algebra.Order.BigOperators.Group.Finset

/-!
# Chapter 5. First-order stochastic dominance on finite support

The prizes have increasing indices in `Fin (n + 1)`. There are exactly
`n` relevant cutoffs, since both cumulative probabilities are one at the
last prize. The proof uses summation by parts to compare expected utilities.
-/

namespace Textbook

open MathEconLib.RevealedPreference

/-- A probability distribution on a nonempty finite ordered prize set. -/
structure FiniteLottery (n : ℕ) where
  mass : Bundle (n + 1)
  nonnegative : Nonnegative mass
  unit_mass : ∑ i, mass i = 1

namespace FiniteLottery

variable {n : ℕ}

/-- Extend a finite vector by zero to write partial sums over natural indices. -/
def entry {m : ℕ} (f : Bundle m) (i : ℕ) : ℝ :=
  if h : i < m then f ⟨i, h⟩ else 0

private theorem entry_val {m : ℕ} (f : Bundle m) (i : Fin m) :
    entry f i.val = f i := by
  simp [entry, i.isLt]

/-- Cumulative probability through the prize immediately before `k.succ`. -/
def cdf (p : FiniteLottery n) (k : Fin n) : ℝ :=
  ∑ j ∈ Finset.range (k.val + 1), entry p.mass j

def expectedUtility (p : FiniteLottery n) (u : Bundle (n + 1)) : ℝ :=
  dot p.mass u

def Dominates (p q : FiniteLottery n) : Prop :=
  ∀ k, p.cdf k ≤ q.cdf k

/-- Expected utility is the top prize's utility less the cumulative
probability below each adjacent increment times that increment. -/
theorem expectedUtility_eq (p : FiniteLottery n) (u : Bundle (n + 1)) :
    p.expectedUtility u = u (Fin.last n) -
      ∑ k : Fin n, p.cdf k * (u k.succ - u k.castSucc) := by
  have hm : ∑ j ∈ Finset.range (n + 1), entry p.mass j = 1 := by
    rw [← Fin.sum_univ_eq_sum_range]
    simpa only [entry_val] using p.unit_mass
  have he : p.expectedUtility u =
      ∑ j ∈ Finset.range (n + 1), entry p.mass j * entry u j := by
    rw [← Fin.sum_univ_eq_sum_range]
    simp only [entry_val, expectedUtility, dot, dotProduct]
  have hb := Finset.sum_range_by_parts' (entry p.mass) (entry u) (n + 1)
  simp only [smul_eq_mul, Nat.add_sub_cancel, hm, one_mul] at hb
  rw [he, hb]
  have hlast : entry u n = u (Fin.last n) := entry_val u (Fin.last n)
  rw [hlast, ← Fin.sum_univ_eq_sum_range]
  congr 1
  apply Finset.sum_congr rfl
  intro k _
  have hs : entry u (k.val + 1) = u k.succ := entry_val u k.succ
  have hc : entry u k.val = u k.castSucc := entry_val u k.castSucc
  rw [hs, hc]
  rfl

/-- The book's finite summation identity, before imposing dominance. -/
theorem expectedUtility_sub (p q : FiniteLottery n) (u : Bundle (n + 1)) :
    p.expectedUtility u - q.expectedUtility u =
      ∑ k : Fin n, (q.cdf k - p.cdf k) * (u k.succ - u k.castSucc) := by
  rw [p.expectedUtility_eq, q.expectedUtility_eq, sub_sub_sub_cancel_left,
    ← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun _ _ => (sub_mul _ _ _).symm

/-- A nondecreasing Bernoulli utility weakly prefers the dominating lottery.
Strict preference holds exactly when a strict cumulative gap coincides with
a positive utility increment at that cutoff. -/
theorem fosd {p q : FiniteLottery n} {u : Bundle (n + 1)}
    (h : p.Dominates q) (hu : Monotone u) :
    q.expectedUtility u ≤ p.expectedUtility u ∧
    (q.expectedUtility u < p.expectedUtility u ↔
      ∃ k : Fin n, p.cdf k < q.cdf k ∧ u k.castSucc < u k.succ) := by
  have hd (k : Fin n) : 0 ≤ q.cdf k - p.cdf k := sub_nonneg.mpr (h k)
  have hi (k : Fin n) : 0 ≤ u k.succ - u k.castSucc :=
    sub_nonneg.mpr (hu k.castSucc_lt_succ.le)
  have hn (k : Fin n) (_ : k ∈ Finset.univ) :
      0 ≤ (q.cdf k - p.cdf k) * (u k.succ - u k.castSucc) :=
    mul_nonneg (hd k) (hi k)
  rw [← sub_nonneg, ← sub_pos, expectedUtility_sub, Finset.sum_pos_iff_of_nonneg hn]
  refine ⟨Finset.sum_nonneg hn, ?_⟩
  constructor
  · rintro ⟨k, _, hk⟩
    exact ⟨k, sub_pos.mp (pos_of_mul_pos_left hk (hi k)),
      sub_pos.mp (pos_of_mul_pos_right hk (hd k))⟩
  · rintro ⟨k, hgap, hinc⟩
    exact ⟨k, Finset.mem_univ k, mul_pos (sub_pos.mpr hgap) (sub_pos.mpr hinc)⟩

/-- With strictly increasing utility, a strict gap at any cutoff suffices. -/
theorem fosd_strict {p q : FiniteLottery n} {u : Bundle (n + 1)}
    (h : p.Dominates q) (hu : StrictMono u) (hgap : ∃ k, p.cdf k < q.cdf k) :
    q.expectedUtility u < p.expectedUtility u := by
  obtain ⟨k, hk⟩ := hgap
  exact (fosd h hu.monotone).2.mpr ⟨k, hk, hu k.castSucc_lt_succ⟩

end FiniteLottery
end Textbook
