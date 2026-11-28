import Mathlib.Basic.Real.Basic
import Mathlib.Data.Finset.Max
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Choose

/-!
Finite threshold truth assignments are exactly realizable by an interior real
price when strict truth implies weak truth at each cut, and weak truth at a
larger cut implies strict truth at every smaller cut. The cut set can be empty.
The realization is the midpoint of the largest weakly true cut (default 0)
and the smallest cut that is not strictly true (default P). This also handles
coincident bounds, where the price must equal an observed threshold.
-/
set_option autoImplicit false
namespace ThresholdRealization
noncomputable section

/-- Exact realization of a finite order-consistent assignment of weak and
strict comparisons to cuts strictly inside the admissible price interval. -/
theorem exists_price (E : Finset ℝ) (P : ℝ) (hP : 0 < P)
    (hcuts : ∀ k ∈ E, 0 < k ∧ k < P) (ge gt : ℝ → Prop)
    (hstrict : ∀ k ∈ E, gt k → ge k)
    (horder : ∀ k ∈ E, ∀ l ∈ E, k < l → ge l → gt k) :
    ∃ x : ℝ, 0 < x ∧ x < P ∧
      ∀ k ∈ E, (k ≤ x ↔ ge k) ∧ (k < x ↔ gt k) := by
  classical
  let L : Finset ℝ := insert 0 (E.filter ge)
  let U : Finset ℝ := insert P (E.filter (fun k => ¬ gt k))
  have hLn : L.Nonempty := ⟨0, by simp [L]⟩
  have hUn : U.Nonempty := ⟨P, by simp [U]⟩
  let lo : ℝ := L.max' hLn
  let hi : ℝ := U.min' hUn
  have hlo_mem : lo ∈ L := Finset.max'_mem L hLn
  have hhi_mem : hi ∈ U := Finset.min'_mem U hUn
  have hLbounds : ∀ a ∈ L, 0 ≤ a ∧ a < P := by
    intro a ha
    rcases Finset.mem_insert.mp ha with rfl | ha
    · exact ⟨le_rfl, hP⟩
    · exact ⟨(hcuts a (Finset.mem_filter.mp ha).1).1.le,
        (hcuts a (Finset.mem_filter.mp ha).1).2⟩
  have hUbounds : ∀ b ∈ U, 0 < b ∧ b ≤ P := by
    intro b hb
    rcases Finset.mem_insert.mp hb with rfl | hb
    · exact ⟨hP, le_rfl⟩
    · exact ⟨(hcuts b (Finset.mem_filter.mp hb).1).1,
        (hcuts b (Finset.mem_filter.mp hb).1).2.le⟩
  have hcross : ∀ a ∈ L, ∀ b ∈ U, a ≤ b := by
    intro a ha b hb
    rcases Finset.mem_insert.mp ha with rfl | ha
    · exact (hUbounds b hb).1.le
    rcases Finset.mem_insert.mp hb with rfl | hb
    · exact (hcuts a (Finset.mem_filter.mp ha).1).2.le
    obtain ⟨haE, hga⟩ := Finset.mem_filter.mp ha
    obtain ⟨hbE, hngb⟩ := Finset.mem_filter.mp hb
    by_contra h
    exact hngb (horder b hbE a haE (lt_of_not_ge h) hga)
  have hlohi : lo ≤ hi := hcross lo hlo_mem hi hhi_mem
  have hlo_bounds := hLbounds lo hlo_mem
  have hhi_bounds := hUbounds hi hhi_mem
  have weak_true : ∀ k ∈ E, ge k → k ≤ lo := by
    intro k hk hg
    exact Finset.le_max' L k (by simp [L, hk, hg])
  have strict_false : ∀ k ∈ E, ¬ gt k → hi ≤ k := by
    intro k hk hng
    exact Finset.min'_le U k (by simp [U, hk, hng])
  have weak_false : ∀ k ∈ E, ¬ ge k → lo < k := by
    intro k hk hng
    rcases Finset.mem_insert.mp hlo_mem with heq | hl
    · rw [heq]
      exact (hcuts k hk).1
    obtain ⟨hlE, hgl⟩ := Finset.mem_filter.mp hl
    by_contra h
    rcases eq_or_lt_of_le (le_of_not_gt h) with heq | hlt
    · exact hng (heq.symm ▸ hgl)
    · exact hng (hstrict k hk (horder k hk lo hlE hlt hgl))
  have strict_true : ∀ k ∈ E, gt k → k < hi := by
    intro k hk hg
    rcases Finset.mem_insert.mp hhi_mem with heq | hu
    · rw [heq]
      exact (hcuts k hk).2
    obtain ⟨huE, hngu⟩ := Finset.mem_filter.mp hu
    by_contra h
    rcases eq_or_lt_of_le (le_of_not_gt h) with heq | hlt
    · exact hngu (heq.symm ▸ hg)
    · exact hngu (horder hi huE k hk hlt (hstrict k hk hg))
  refine ⟨(lo + hi) / 2, by linarith, by linarith, ?_⟩
  intro k hk
  constructor
  · constructor
    · intro hkx
      by_contra hng
      have hkl := weak_false k hk hng
      have hhk := strict_false k hk (fun hgt => hng (hstrict k hk hgt))
      linarith
    · intro hg
      have hkl := weak_true k hk hg
      linarith
  · constructor
    · intro hkx
      by_contra hng
      have hhk := strict_false k hk hng
      linarith
    · intro hg
      have hkl := weak_true k hk (hstrict k hk hg)
      have hkh := strict_true k hk hg
      linarith

/-- The two logical closure rules are also necessary. -/
theorem exists_price_iff (E : Finset ℝ) (P : ℝ) (hP : 0 < P)
    (hcuts : ∀ k ∈ E, 0 < k ∧ k < P) (ge gt : ℝ → Prop) :
    (∃ x : ℝ, 0 < x ∧ x < P ∧
      ∀ k ∈ E, (k ≤ x ↔ ge k) ∧ (k < x ↔ gt k)) ↔
    (∀ k ∈ E, gt k → ge k) ∧
      (∀ k ∈ E, ∀ l ∈ E, k < l → ge l → gt k) := by
  constructor
  · rintro ⟨x, _, _, hx⟩
    constructor
    · intro k hk hgt
      exact (hx k hk).1.mp ((hx k hk).2.mpr hgt).le
    · intro k hk l hl hkl hge
      exact (hx k hk).2.mp (hkl.trans_le ((hx l hl).1.mpr hge))
  · rintro ⟨hs, ho⟩
    exact exists_price E P hP hcuts ge gt hs ho

/-- Each date can have its own finite cuts; the date set need not be finite. -/
theorem exists_prices {T : Type*} (E : T → Finset ℝ) (P : T → ℝ)
    (hP : ∀ t, 0 < P t)
    (hcuts : ∀ t k, k ∈ E t → 0 < k ∧ k < P t)
    (ge gt : T → ℝ → Prop)
    (hstrict : ∀ t k, k ∈ E t → gt t k → ge t k)
    (horder : ∀ t k, k ∈ E t → ∀ l, l ∈ E t → k < l → ge t l → gt t k) :
    ∃ x : T → ℝ, ∀ t, 0 < x t ∧ x t < P t ∧
      ∀ k ∈ E t, (k ≤ x t ↔ ge t k) ∧ (k < x t ↔ gt t k) := by
  choose x hx using fun t =>
    exists_price (E t) (P t) (hP t) (hcuts t) (ge t) (gt t) (hstrict t) (horder t)
  exact ⟨x, hx⟩

end
end ThresholdRealization
