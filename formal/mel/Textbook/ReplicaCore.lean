import Mathlib.Analysis.Real.Sqrt
import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! Chapter 11. Strong blocking in the Fall 2026 exchange problem.
Each entry in the two lists is the bundle of one coalition member.
Repeated entries represent distinct consumers. -/

namespace Textbook.ReplicaCore

noncomputable def utility (z : ℝ × ℝ) : ℝ := Real.sqrt (z.1 * z.2)

def Accepts (t : ℝ) (z : ℝ × ℝ) : Prop :=
  0 ≤ z.1 ∧ 0 ≤ z.2 ∧ t ≤ utility z

/-- A and B own (h, ℓ) and (ℓ, h). Their proposed utilities are a and b.
A block must balance both goods and improve at least one member strictly. -/
def StrongBlock (h ℓ a b : ℝ) (m n : ℕ) : Prop :=
  ∃ A B : List (ℝ × ℝ), A.length = m ∧ B.length = n ∧
    (A.map Prod.fst).sum + (B.map Prod.fst).sum = m * h + n * ℓ ∧
    (A.map Prod.snd).sum + (B.map Prod.snd).sum = m * ℓ + n * h ∧
    (∀ z ∈ A, Accepts a z) ∧ (∀ z ∈ B, Accepts b z) ∧
    ((∃ z ∈ A, a < utility z) ∨ (∃ z ∈ B, b < utility z))

theorem diagonal (a : ℝ) (ha : 0 ≤ a) : utility (a, a) = a := by
  change Real.sqrt (a * a) = a
  rw [← sq, Real.sqrt_sq ha]

/-- At the endpoint v is the utility of either original endowment. -/
theorem strict_surplus (h ℓ v : ℝ) (hl : 0 < ℓ) (hh : ℓ < h) (hv : v ^ 2 = h * ℓ) :
    2 * v < h + ℓ := by
  have hp : 0 < (h - ℓ) ^ 2 := sq_pos_of_pos (sub_pos.mpr hh)
  by_contra! hle
  nlinarith [mul_nonneg (sub_nonneg.mpr hle) (show 0 ≤ 2 * v + (h + ℓ) by linarith)]

theorem midpoint_gain (h ℓ v : ℝ) (hv : v ^ 2 = h * ℓ) :
    ((v + ℓ) / 2) * ((v + h) / 2) - v ^ 2 = v * (h + ℓ - 2 * v) / 4 := by
  nlinarith

/-- In the first available coalition, A keeps its proposed bundle.
Each of the two B consumers gets half of what remains and gains strictly. -/
theorem endpoint_two (h ℓ v : ℝ) (hl : 0 < ℓ) (hh : ℓ < h)
    (hp : 0 < v) (hv : v ^ 2 = h * ℓ) : StrongBlock h ℓ (h + ℓ - v) v 1 2 := by
  let z : ℝ × ℝ := ((v + ℓ) / 2, (v + h) / 2)
  have hs := strict_surplus h ℓ v hl hh hv
  have ha : 0 ≤ h + ℓ - v := by linarith
  have hg : v < utility z := by
    apply (Real.lt_sqrt hp.le).2
    change v ^ 2 < ((v + ℓ) / 2) * ((v + h) / 2)
    have pos := mul_pos hp (sub_pos.mpr hs)
    linarith [midpoint_gain h ℓ v hv]
  have hz : Accepts v z := ⟨by dsimp [z]; linarith, by dsimp [z]; linarith, hg.le⟩
  refine ⟨[(h + ℓ - v, h + ℓ - v)], [z, z], rfl, rfl, ?_, ?_, ?_, ?_, ?_⟩
  · simp [z]; ring
  · simp [z]; ring
  · simpa using (show Accepts (h + ℓ - v) (h + ℓ - v, h + ℓ - v) from
      ⟨ha, ha, (diagonal _ ha).ge⟩)
  · simpa using hz
  · exact Or.inr ⟨z, by simp, hg⟩

/-- Add one consumer of each type at the proposed diagonal allocation.
The two new bundles exhaust the new pair's resources. The old witness
of strict improvement is still in the enlarged coalition. -/
theorem add_pair {h ℓ a b : ℝ} {m n : ℕ} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hs : a + b = h + ℓ) (old : StrongBlock h ℓ a b m n) :
    StrongBlock h ℓ a b (m + 1) (n + 1) := by
  obtain ⟨A, B, hA, hB, hx, hy, wa, wb, gain⟩ := old
  refine ⟨(a, a) :: A, (b, b) :: B, by simp [hA], by simp [hB], ?_, ?_, ?_, ?_, ?_⟩
  · simp only [List.map_cons, List.sum_cons, Nat.cast_add, Nat.cast_one]
    linarith
  · simp only [List.map_cons, List.sum_cons, Nat.cast_add, Nat.cast_one]
    linarith
  · exact List.forall_mem_cons.mpr ⟨⟨ha, ha, (diagonal _ ha).ge⟩, wa⟩
  · exact List.forall_mem_cons.mpr ⟨⟨hb, hb, (diagonal _ hb).ge⟩, wb⟩
  · rcases gain with ⟨z, hz, g⟩ | ⟨z, hz, g⟩
    · exact Or.inl ⟨z, List.mem_cons_of_mem _ hz, g⟩
    · exact Or.inr ⟨z, List.mem_cons_of_mem _ hz, g⟩

/-- Every replica with r ≥ 2 admits the indicated (r − 1)A + rB block. -/
theorem endpoint_all (h ℓ : ℝ) (hl : 0 < ℓ) (hh : ℓ < h) (r : ℕ) (hr : 2 ≤ r) :
    let v := Real.sqrt (h * ℓ)
    StrongBlock h ℓ (h + ℓ - v) v (r - 1) r := by
  let v := Real.sqrt (h * ℓ)
  have hp : 0 < h * ℓ := mul_pos (hl.trans hh) hl
  have hv : v ^ 2 = h * ℓ := Real.sq_sqrt hp.le
  have hv' : 0 < v := Real.sqrt_pos.mpr hp
  have ha : 0 ≤ h + ℓ - v := by linarith [strict_surplus h ℓ v hl hh hv]
  change StrongBlock h ℓ (h + ℓ - v) v (r - 1) r
  induction r, hr using Nat.le_induction with
  | base => exact endpoint_two h ℓ v hl hh hv' hv
  | succ r hr ih =>
    rw [show r + 1 - 1 = (r - 1) + 1 by omega]
    exact add_pair ha hv'.le (by ring) ih

/-- In the equal treatment family the squared capacity gap depends on
the number of members and the excess of B over A. Here t = (h + ℓ)/2 + d. -/
theorem capacity_gap (m n h ℓ d : ℝ) :
    (m*h+n*ℓ)*(m*ℓ+n*h) - (m*((h+ℓ)/2+d)+n*((h+ℓ)/2-d))^2 =
      (n-m)*(m+n)*(h+ℓ)*d - (n-m)^2*(d^2+(h-ℓ)^2/4) := by
  ring

/-- With more B than A, the largest population per excess B is 2r − 1.
The coalition with one A missing attains the bound. -/
theorem sharp_counts (r m n : ℕ) (hm : m < n) (hn : n ≤ r) :
    m+n ≤ (2*r-1)*(n-m) ∧ (r-1)+r = (2*r-1)*(r-(r-1)) := by
  constructor
  · calc
      m+n ≤ 2*r-1 := by omega
      _ ≤ (2*r-1)*(n-m) := Nat.le_mul_of_pos_right _ (by omega)
  · rw [show r-(r-1) = 1 by omega, mul_one]
    omega

end Textbook.ReplicaCore
