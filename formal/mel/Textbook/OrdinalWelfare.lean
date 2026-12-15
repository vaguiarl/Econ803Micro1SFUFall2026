import Textbook.Ordinal
import Textbook.Welfare

/-! A preference based statement of the second welfare theorem. The same
ranking construction as in the equilibrium existence proof works here,
even for consumers who are locally nonsatiated but dislike some goods. -/
namespace Textbook.Welfare
open MathEconLib.RevealedPreference Textbook.Technology
abbrev Consumption (L : ℕ) := {z : Bundle L // Nonnegative z}
variable {L : ℕ} {I J : Type*} [Fintype I] [Nonempty I] [Fintype J]

/-- All rankings, upper contours, improvements and budgets are relative
to the consumption set. The last clause upgrades support to optimality. -/
theorem ordinal_second_welfare (R : I → Consumption L → Consumption L → Prop)
    (Y : J → Set (Bundle L)) (ω : Bundle L) (x : I → Consumption L) (y : J → Bundle L)
    (hc : ∀ i a b, R i a b ∨ R i b a)
    (ht : ∀ i a b c, R i a b → R i b c → R i a c)
    (hu : ∀ i b, IsClosed {a | R i a b}) (hl : ∀ i b, IsClosed {a | R i b a})
    (hv : ∀ i b, Convex ℝ (Subtype.val '' {a | R i a b}))
    (hn : ∀ i a, ∀ V : Set (Consumption L), IsOpen V → a ∈ V → ∃ b ∈ V, ¬ R i a b)
    (hY : ∀ j, Convex ℝ (Y j)) (hy : ∀ j, y j ∈ Y j)
    (clear : (∑ i, (x i).val) = ω + ∑ j, y j)
    (eff : ∀ (z : I → Consumption L) (b : J → Bundle L), (∀ j, b j ∈ Y j) →
      (∑ i, (z i).val) ≤ ω + ∑ j, b j → (∀ i, R i (z i) (x i)) → ∀ i, R i (x i) (z i)) :
    ∃ (p : Bundle L) (w : I → ℝ), p ≠ 0 ∧ Nonnegative p ∧
      (∀ j, y j ∈ supply (Y j) p) ∧
      (∀ i, w i = dot p (x i).val) ∧ (∑ i, w i) = dot p ω + ∑ j, dot p (y j) ∧
      (∀ i a, R i a (x i) → w i ≤ dot p a.val) ∧
      ((∀ k, 0 < p k) → (∀ i, ∃ a : Consumption L, dot p a.val < w i) →
        ∀ i (a : Consumption L), dot p a.val ≤ w i → R i (x i) a) := by
  choose u cont rep using fun i => continuousRanking (R i) (hc i) (ht i) (hu i) (hl i)
  have lns (i) : LocallyNonsatiated (u i) := by
    intro a ha V ho he
    obtain ⟨b,hb,h⟩ := hn i ⟨a,ha⟩ (Subtype.val ⁻¹' V) (ho.preimage continuous_subtype_val) he
    exact ⟨b.val,hb,b.property,lt_of_not_ge (fun le => h ((rep i _ _).mpr le))⟩
  have upper (i) : Convex ℝ {a | Nonnegative a ∧ u i (x i).val ≤ u i a} := by
    have e : {a | Nonnegative a ∧ u i (x i).val ≤ u i a} =
        Subtype.val '' {a | R i a (x i)} := by
      ext a
      constructor
      · rintro ⟨ha,le⟩
        exact ⟨⟨a,ha⟩,(rep i _ _).mpr le,rfl⟩
      · rintro ⟨b,hb,rfl⟩
        exact ⟨b.property,(rep i b _).mp hb⟩
    rw [e]
    exact hv i _
  have pareto : EfficientAt u Y ω (fun i => (x i).val) := by
    intro z b hb hz weak i
    exact (rep i _ _).mp (eff (fun k => ⟨z k,(weak k).1⟩) b hb hz
      (fun k => (rep k _ _).mpr (weak k).2) i)
  obtain ⟨p,w,nz,hp,firm,_,bill,balance,least,best⟩ :=
    second_welfare_with_transfers (fun i => (cont i).continuousOn) lns upper hY
      (fun i => (x i).property) hy clear pareto
  refine ⟨p,w,nz,hp,firm,bill,balance,fun i a h => least i a.val a.property
    ((rep i _ _).mp h),?_⟩
  intro pos cheaper i a ha
  have cheap (k) : ∃ b, Nonnegative b ∧ dot p b < w k := by
    obtain ⟨b,hb⟩ := cheaper k
    exact ⟨b.val,b.property,hb⟩
  exact (rep i _ _).mpr ((best pos cheap i).2.2 _ a.property ha)

end Textbook.Welfare
