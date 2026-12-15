import Textbook.Afriat

/-!
# Chapter 2. Utility maximization and expenditure minimization

Both demands are predicates on individual bundles. The results apply to every
optimizer, including ties. Utility only needs to be continuous on the orthant.
-/

namespace Textbook

open MathEconLib.RevealedPreference

variable {L : ℕ}

/-- A utility-maximizing bundle at wealth `w`. -/
def Marshallian (u : Utility L) (p : Bundle L) (w : ℝ) (x : Bundle L) : Prop :=
  Nonnegative x ∧ dot p x ≤ w ∧
    ∀ y, Nonnegative y → dot p y ≤ w → u y ≤ u x

/-- An expenditure-minimizing bundle at utility target `v`. -/
def Hicksian (u : Utility L) (p : Bundle L) (v : ℝ) (x : Bundle L) : Prop :=
  Nonnegative x ∧ v ≤ u x ∧
    ∀ y, Nonnegative y → v ≤ u y → dot p x ≤ dot p y

variable {u : Utility L} {p x : Bundle L} {w v : ℝ}

/-- A cheaper bundle attaining the same utility could be improved within
the budget. Applying this argument to the chosen bundle gives exhaustion. -/
theorem marshallian_to_hicksian (hn : LocallyNonsatiated u)
    (hx : Marshallian u p w x) :
    Hicksian u p (u x) x ∧ dot p x = w := by
  obtain ⟨hx, hbudget, hmax⟩ := hx
  have lower : ∀ y, Nonnegative y → u x ≤ u y → w ≤ dot p y := by
    intro y hy hyu
    apply le_of_not_gt
    intro hcheap
    have hop : IsOpen {z | dot p z < w} := isOpen_lt (continuous_dot p) continuous_const
    obtain ⟨z, hz, hz0, hzbetter⟩ := hn y hy _ hop hcheap
    have hcost : dot p z < w := hz
    exact (not_lt_of_ge (hmax z hz0 hcost.le)) (hyu.trans_lt hzbetter)
  exact ⟨⟨hx, le_rfl, fun y hy hyu => hbudget.trans (lower y hy hyu)⟩,
    le_antisymm hbudget (lower x hx le_rfl)⟩

/-- If a bundle exceeds the target, it still exceeds it after a sufficiently
small proportional contraction. This also covers bundles on the boundary. -/
private theorem contract_above_target
    (hu : ContinuousOn u {y | Nonnegative y}) {y : Bundle L}
    (hy : Nonnegative y) (hyu : v < u y) :
    ∃ t : ℝ, 0 < t ∧ t < 1 ∧ v < u (t • y) := by
  let ray : ℝ → Bundle L := fun t => t • y
  have hray : Continuous ray :=
    continuous_pi fun i => continuous_id.mul (continuous_const (y := y i))
  have hmaps : Set.MapsTo ray (Set.Ici 0) {z | Nonnegative z} :=
    fun _ ht i => mul_nonneg ht (hy i)
  have hc : ContinuousAt (u ∘ ray) 1 :=
    (hu.comp hray.continuousOn hmaps).continuousAt (Ici_mem_nhds zero_lt_one)
  have h1 : (u ∘ ray) 1 ∈ Set.Ioi v := by simpa [ray] using hyu
  obtain ⟨s, hs, hseg⟩ := exists_Ioc_subset_of_mem_nhds'
    (hc.preimage_mem_nhds (isOpen_Ioi.mem_nhds h1)) zero_lt_one
  obtain ⟨t, hst, ht⟩ := exists_between hs.2
  exact ⟨t, hs.1.trans_lt hst, ht, hseg ⟨hst, ht.le⟩⟩

/-- Above baseline utility, every strictly better affordable bundle would
contract to a strictly cheaper feasible bundle for the expenditure problem. -/
theorem hicksian_to_marshallian (hu : ContinuousOn u {y | Nonnegative y})
    (hp : ∀ i, 0 < p i) (hv : u 0 < v) (hx : Hicksian u p v x) :
    Marshallian u p (dot p x) x ∧ u x = v := by
  obtain ⟨hx, htarget, hmin⟩ := hx
  have upper : ∀ y, Nonnegative y → dot p y ≤ dot p x → u y ≤ v := by
    intro y hy hcost
    apply le_of_not_gt
    intro hyu
    have hne : y ≠ 0 := by
      intro he
      rw [he] at hyu
      exact (not_lt_of_ge hv.le) hyu
    have hpos : 0 < dot p y := by
      simpa using dot_strictlyIncreasing_of_pos hp (x := y) (z := 0) ⟨hy, hne⟩
    obtain ⟨t, ht, ht1, htu⟩ := contract_above_target hu hy hyu
    have hlow := hmin (t • y) (fun i => mul_nonneg ht.le (hy i)) htu.le
    have hless : dot p (t • y) < dot p y := by
      rw [dot, dotProduct_smul, smul_eq_mul]
      exact mul_lt_of_lt_one_left hpos ht1
    exact (not_lt_of_ge (hcost.trans hlow)) hless
  exact ⟨⟨hx, le_rfl, fun y hy hcost => (upper y hy hcost).trans htarget⟩,
    le_antisymm (upper x hx le_rfl) htarget⟩

end Textbook
