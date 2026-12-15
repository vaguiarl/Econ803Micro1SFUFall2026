import Textbook.OrderUtility
import Mathlib.Analysis.Convex.Quasiconvex

/-! Ordinal preferences and utility in general equilibrium. -/
namespace Textbook
open MathEconLib.RevealedPreference

/-- A ranking on the orthant extends continuously to the ambient space.
Neither monotonicity nor convexity is needed for this step. -/
theorem continuousRanking {L : ℕ}
    (R : {x : Bundle L // Nonnegative x} → {x : Bundle L // Nonnegative x} → Prop)
    (hc : ∀ x y, R x y ∨ R y x) (ht : ∀ x y z, R x y → R y z → R x z)
    (hu : ∀ y, IsClosed {x | R x y}) (hl : ∀ y, IsClosed {x | R y x})
    : ∃ u : Utility L, Continuous u ∧ ∀ x y, R x y ↔ u y.val ≤ u x.val := by
  obtain ⟨v, hcont, hrepr⟩ := orthantUtilityRepresentation R hc ht hu hl
  let clip (x : Bundle L) : {x : Bundle L // Nonnegative x} :=
    ⟨fun i => max (x i) 0, fun i => le_max_right _ _⟩
  have hclip : Continuous clip := by
    have h : Continuous (fun x : Bundle L => fun i => max (x i) 0) :=
      continuous_pi fun i => (continuous_apply i).max continuous_const
    exact h.subtype_mk _
  have fixes (x : {x : Bundle L // Nonnegative x}) : clip x.val = x :=
    Subtype.ext (funext fun i => max_eq_left (x.property i))
  let u := v ∘ clip
  have repr (x y : {x : Bundle L // Nonnegative x}) : R x y ↔ u y.val ≤ u x.val := by
    simp only [u, Function.comp_apply, fixes, hrepr]
  exact ⟨u, hcont.comp hclip, repr⟩

/-- A continuous, strongly monotone preference with convex upper contours
admits one continuous utility for all bundles in the nonnegative orthant.
Clipping each negative coordinate to zero extends that function continuously
to the ambient space. Its ranking and shape restrictions apply on the orthant. -/
theorem ordinalUtility {L : ℕ}
    (R : {x : Bundle L // Nonnegative x} → {x : Bundle L // Nonnegative x} → Prop)
    (hc : ∀ x y, R x y ∨ R y x) (ht : ∀ x y z, R x y → R y z → R x z)
    (hu : ∀ y, IsClosed {x | R x y}) (hl : ∀ y, IsClosed {x | R y x})
    (hm : ∀ x y : {x : Bundle L // Nonnegative x}, StrictDominates x.val y.val →
      R x y ∧ ¬ R y x)
    (hv : ∀ y, Convex ℝ (Subtype.val '' {x | R x y})) :
    ∃ u : Utility L, Continuous u ∧ StrictMonoOn u {x | Nonnegative x} ∧
      QuasiconcaveOn ℝ {x | Nonnegative x} u ∧ ∀ x y, R x y ↔ u y.val ≤ u x.val := by
  obtain ⟨u, hcont, repr⟩ := continuousRanking R hc ht hu hl
  refine ⟨u, hcont, ?_, ?_, repr⟩
  · intro x hx y hy hxy
    have h := hm ⟨y, hy⟩ ⟨x, hx⟩ (strictDominates_iff_lt.mpr hxy)
    exact lt_of_not_ge fun hge => h.2 ((repr ⟨x, hx⟩ ⟨y, hy⟩).mpr hge)
  · intro r x hx y hy a b ha hb hab
    let X : {x : Bundle L // Nonnegative x} := ⟨x, hx.1⟩
    let Y : {x : Bundle L // Nonnegative x} := ⟨y, hy.1⟩
    -- Use the worse endpoint as the reference for a common upper contour.
    obtain ⟨t, hrt, hxt, hyt⟩ :
        ∃ t : {x : Bundle L // Nonnegative x}, r ≤ u t.val ∧ R X t ∧ R Y t := by
      rcases hc X Y with h | h
      · exact ⟨Y, hy.2, h, (hc Y Y).elim id id⟩
      · exact ⟨X, hx.2, (hc X X).elim id id, h⟩
    have hmixed : a • x + b • y ∈ Subtype.val '' {z | R z t} :=
      hv t ⟨X, hxt, rfl⟩ ⟨Y, hyt, rfl⟩ ha hb hab
    obtain ⟨z, hz, heq⟩ := hmixed
    rw [← heq]
    exact ⟨z.property, hrt.trans ((repr z t).mp hz)⟩

end Textbook
