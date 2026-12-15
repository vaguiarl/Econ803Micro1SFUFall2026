import MathEconLib.Preferences.Representation.Finite
import Mathlib.Order.Antisymmetrization
import Mathlib.Order.CountableDenseLinearOrder
import Mathlib.Order.Extension.Linear
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import MathEconLib.RevealedPreference.Basic
import Mathlib.Data.Rat.Encodable
import Mathlib.Topology.Order.MonotoneContinuity
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.UnitInterval

/-! Ordinal utility in Chapter 4 and the order constructions in Appendix A.
In utility statements, R x y means that x is at least as good as y.
MathEconLib orders alternatives from worse to better. -/
namespace Textbook
open MathEconLib.Preferences
variable {X : Type*}

/-- Two alternatives belong to the same class exactly when they are
indifferent. Comparison on the quotient is independent of representatives. -/
theorem quotientOrder [Preorder X] :
    (∀ x y : X, toAntisymmetrization (· ≤ ·) x = toAntisymmetrization (· ≤ ·) y ↔
      x ≤ y ∧ y ≤ x) ∧
    (∀ x y : X, toAntisymmetrization (· ≤ ·) x ≤ toAntisymmetrization (· ≤ ·) y ↔
      x ≤ y) ∧
    IsPartialOrder (Antisymmetrization X (· ≤ ·)) (· ≤ ·) :=
  ⟨fun x y => toAntisymmetrization_eq (· ≤ ·) x y, fun _ _ => Iff.rfl, inferInstance⟩

/-- Pull a linear order on the classes back to a total preorder on X.
Strict comparisons survive because distinct classes remain distinct. -/
theorem preorderExtension [r : Preorder X] :
    ∃ p : Preorder X, Std.Total p.le ∧ (∀ x y : X, r.le x y → p.le x y) ∧
      ∀ x y : X, r.lt x y → p.le x y ∧ ¬ p.le y x := by
  let f : X → LinearExtension (Antisymmetrization X (· ≤ ·)) :=
    fun x => toLinearExtension (toAntisymmetrization (· ≤ ·) x)
  have hf : Monotone f := fun _ _ h => toLinearExtension.monotone
    (toAntisymmetrization_le_toAntisymmetrization_iff.mpr h)
  refine ⟨Preorder.lift f, ⟨fun x y => le_total (f x) (f y)⟩, fun _ _ h => hf h, ?_⟩
  intro x y h
  refine ⟨hf h.le, fun hyx => h.not_ge ?_⟩
  have heq : f x = f y := le_antisymm (hf h.le) hyx
  exact ((toAntisymmetrization_eq (· ≤ ·) x y).mp heq).2

@[instance_reducible] private def utilityOrder (R : X → X → Prop) (hc : ∀ x y, R x y ∨ R y x)
    (ht : ∀ x y z, R x y → R y z → R x z) : Preorder X where
  le x y := R y x
  le_refl x := (hc x x).elim id id
  le_trans x y z hxy hyz := ht z y x hyz hxy

/-- MathEconLib ranks finite alternatives by counting their lower contours. -/
theorem finiteUtilityRepresentation [Finite X] (R : X → X → Prop) :
    (∃ u : X → ℝ, ∀ x y, R x y ↔ u y ≤ u x) ↔
      (∀ x y, R x y ∨ R y x) ∧ (∀ x y z, R x y → R y z → R x z) := by
  constructor
  · rintro ⟨u, hu⟩
    exact ⟨fun x y => (le_total (u y) (u x)).imp (hu x y).mpr (hu y x).mpr,
      fun x y z hxy hyz => (hu x z).mpr (((hu y z).mp hyz).trans ((hu x y).mp hxy))⟩
  · rintro ⟨hc, ht⟩
    let p := utilityOrder R hc ht
    have htot : Std.Total p.le := ⟨fun x y => hc y x⟩
    obtain ⟨u, hu⟩ := (CompletePreference.ofPreorder p htot).exists_isRepresentedBy_nat
    exact ⟨fun x => (u x : ℝ), fun x y => (hu y x).trans (Nat.cast_le (α := ℝ)).symm⟩

/-- The increasing transformation is defined on the attained utility levels.
This part of the finite representation theorem needs no finiteness. -/
theorem utilityUniqueOnRange {R : X → X → Prop} {u v : X → ℝ}
    (hu : ∀ x y, R x y ↔ u y ≤ u x) (hv : ∀ x y, R x y ↔ v y ≤ v x) :
    ∃ f : Set.range u → ℝ, StrictMono f ∧ ∀ x, f ⟨u x, x, rfl⟩ = v x := by
  let pick (z : Set.range u) := Classical.choose z.property
  have hpick (z : Set.range u) : u (pick z) = z.val := Classical.choose_spec z.property
  have hle (x y : X) : u x ≤ u y ↔ v x ≤ v y := (hu y x).symm.trans (hv y x)
  refine ⟨fun z => v (pick z), ?_, ?_⟩
  · intro a b hab
    show v (pick a) < v (pick b)
    rw [lt_iff_le_not_ge, ← hle, ← hle, hpick, hpick]
    exact lt_iff_le_not_ge.mp (show a.val < b.val from hab)
  · intro x
    apply le_antisymm <;> rw [← hle, hpick]

/-- Embed the countably many indifference classes in the rationals and
read the rational scores as real numbers. -/
theorem countableUtilityRepresentation [Countable X] (R : X → X → Prop)
    (hc : ∀ x y, R x y ∨ R y x) (ht : ∀ x y z, R x y → R y z → R x z) :
    ∃ u : X → ℝ, ∀ x y, R x y ↔ u y ≤ u x := by
  classical
  let p := utilityOrder R hc ht
  let : Std.Total p.le := ⟨fun x y => hc y x⟩
  have hsurj : Function.Surjective (toAntisymmetrization (α := X) (· ≤ ·)) :=
    fun z => ⟨ofAntisymmetrization (· ≤ ·) z, toAntisymmetrization_ofAntisymmetrization _ z⟩
  let : Countable (Antisymmetrization X (· ≤ ·)) := hsurj.countable
  obtain ⟨e⟩ : Nonempty (Antisymmetrization X (· ≤ ·) ↪o ℚ) :=
    Order.embedding_from_countable_to_dense _ _
  refine ⟨fun x => (e (toAntisymmetrization (· ≤ ·) x) : ℝ), ?_⟩
  intro x y
  rw [Rat.cast_le, e.le_iff_le]
  exact Iff.rfl

open Set TopologicalSpace

/-- A separable connected linear order has a continuous real ranking.
Choose a countable dense set, remove the endpoints and assign its elements
the rational numbers strictly between zero and one. -/
private theorem connectedOrderScores (Y : Type*) [LinearOrder Y] [TopologicalSpace Y]
    [OrderTopology Y] [PreconnectedSpace Y] [SeparableSpace Y] :
    ∃ f : Y → ℝ, StrictMono f ∧ Continuous f := by
  classical
  rcases subsingleton_or_nontrivial Y with hs | hn
  · exact ⟨fun _ => 0, fun {x y} h => (h.ne (hs.elim x y)).elim, continuous_const⟩
  have : DenselyOrdered Y := denselyOrdered_of_preconnectedSpace
  obtain ⟨S, hc, hd⟩ := exists_countable_dense Y
  let D : Set Y := {x | x ∈ S ∧ (∃ a, a < x) ∧ ∃ b, x < b}
  have mid {a b : Y} (h : a < b) : ∃ x : D, a < x.val ∧ x.val < b := by
    obtain ⟨x, hx, ax, xb⟩ := hd.exists_between h
    exact ⟨⟨x, hx, ⟨a, ax⟩, b, xb⟩, ax, xb⟩
  obtain ⟨a, b, hab⟩ := exists_pair_lt Y
  have : Nonempty D := (mid hab).nonempty
  have : Countable D := (hc.mono (show D ⊆ S from fun _ hx => hx.1)).to_subtype
  have : DenselyOrdered D := ⟨fun x y h => mid (show x.val < y.val from h)⟩
  have : NoMinOrder D := by
    constructor
    intro x
    obtain ⟨_, h⟩ := x.property.2.1
    obtain ⟨z, _, hz⟩ := mid h
    exact ⟨z, hz⟩
  have : NoMaxOrder D := by
    constructor
    intro x
    obtain ⟨_, h⟩ := x.property.2.2
    obtain ⟨z, hz, _⟩ := mid h
    exact ⟨z, hz⟩
  have : Nonempty (Ioo (0 : ℚ) 1) := (Set.nonempty_Ioo.mpr zero_lt_one).to_subtype
  obtain ⟨e⟩ : Nonempty (D ≃o Ioo (0 : ℚ) 1) := Order.iso_of_countable_dense _ _
  let value (x : D) : Icc (0 : ℝ) 1 :=
    ⟨((e x).val : ℝ), by exact_mod_cast (e x).property.1.le,
      by exact_mod_cast (e x).property.2.le⟩
  have hv : StrictMono value := by
    intro x y h
    change ((e x).val : ℝ) < ((e y).val : ℝ)
    exact Rat.cast_lt.mpr (show (e x).val < (e y).val from e.strictMono h)
  let f (y : Y) : Icc (0 : ℝ) 1 := ⨆ x : D, ⨆ _ : x.val ≤ y, value x
  have hmono : Monotone f := by
    intro a b h
    exact iSup_le fun x => iSup_le fun hx => le_iSup_of_le x
      (le_iSup_of_le (le_trans hx h) le_rfl)
  have heq (x : D) : f x.val = value x := by
    apply le_antisymm
    · exact iSup_le fun y => iSup_le fun hy => hv.monotone (show y ≤ x from hy)
    · exact le_iSup_of_le x (le_iSup_of_le le_rfl le_rfl)
  have hstrict : StrictMono f := by
    intro x y h
    obtain ⟨z, xz, zy⟩ := mid h
    obtain ⟨w, zw, wy⟩ := mid zy
    have hzw : f z.val < f w.val := by
      rw [heq, heq]
      exact hv (show z < w from zw)
    exact lt_of_le_of_lt (hmono xz.le) (hzw.trans_le (hmono wy.le))
  have hden : DenseRange f := by
    apply dense_of_exists_between
    intro x y h
    obtain ⟨q, hx, hy⟩ := exists_rat_btwn (show x.val < y.val from h)
    have hq : q ∈ Ioo (0 : ℚ) 1 := by
      constructor
      · exact_mod_cast (lt_of_le_of_lt x.property.1 hx)
      · exact_mod_cast (lt_of_lt_of_le hy y.property.2)
    obtain ⟨z, hz⟩ := e.surjective ⟨q, hq⟩
    refine ⟨value z, ⟨z.val, heq z⟩, ?_, ?_⟩
    · change x.val < ((e z).val : ℝ)
      rw [hz]
      exact hx
    · change ((e z).val : ℝ) < y.val
      rw [hz]
      exact hy
  exact ⟨fun y => (f y).val, fun {_ _} h => hstrict h,
    continuous_subtype_val.comp (hmono.continuous_of_denseRange hden)⟩

/-- Debreu representation on any separable connected space. The weak upper
and lower contour sets are closed. No monotonicity of preferences is needed. -/
theorem continuousUtilityRepresentation [TopologicalSpace X] [PreconnectedSpace X]
    [SeparableSpace X] (R : X → X → Prop)
    (hc : ∀ x y, R x y ∨ R y x) (ht : ∀ x y z, R x y → R y z → R x z)
    (hu : ∀ y, IsClosed {x | R x y}) (hl : ∀ y, IsClosed {x | R y x}) :
    ∃ u : X → ℝ, Continuous u ∧ ∀ x y, R x y ↔ u y ≤ u x := by
  classical
  let p := utilityOrder R hc ht
  have : Std.Total p.le := ⟨fun x y => hc y x⟩
  let Y := Antisymmetrization X (· ≤ ·)
  let q : X → Y := toAntisymmetrization (· ≤ ·)
  have hs : Function.Surjective q :=
    fun z => ⟨ofAntisymmetrization (· ≤ ·) z, toAntisymmetrization_ofAntisymmetrization _ z⟩
  let t : TopologicalSpace Y := Preorder.topology Y
  have : OrderTopology Y := ⟨rfl⟩
  have hq : Continuous q := by
    apply OrderTopology.continuous_iff.mpr
    intro a
    obtain ⟨x, rfl⟩ := hs a
    have qlt (a b : X) : q a < q b ↔ ¬ R a b := @lt_iff_not_ge Y _ (q a) (q b)
    simp only [preimage, mem_Ioi, mem_Iio, qlt]
    exact ⟨(hl x).isOpen_compl, (hu x).isOpen_compl⟩
  have : SeparableSpace Y := hs.denseRange.separableSpace hq
  have : PreconnectedSpace Y := hs.denseRange.preconnectedSpace hq
  obtain ⟨f, hf, hfc⟩ := connectedOrderScores Y
  refine ⟨f ∘ q, hfc.comp hq, ?_⟩
  intro x y
  change q y ≤ q x ↔ f (q y) ≤ f (q x)
  exact hf.le_iff_le.symm

open MathEconLib.RevealedPreference

/-- The consumption set in Chapter 4 is the nonnegative orthant. -/
theorem orthantUtilityRepresentation {L : ℕ}
    (R : {x : Bundle L // Nonnegative x} → {x : Bundle L // Nonnegative x} → Prop)
    (hc : ∀ x y, R x y ∨ R y x) (ht : ∀ x y z, R x y → R y z → R x z)
    (hu : ∀ y, IsClosed {x | R x y}) (hl : ∀ y, IsClosed {x | R y x}) :
    ∃ u : {x : Bundle L // Nonnegative x} → ℝ, Continuous u ∧ ∀ x y, R x y ↔ u y ≤ u x := by
  have hp : IsPreconnected {x : Bundle L | Nonnegative x} := by
    have prod := isPreconnected_univ_pi (X := fun _ : Fin L => ℝ)
      (s := fun _ => Ici (0 : ℝ)) (fun _ => isPreconnected_Ici)
    simpa only [Set.pi, Set.mem_univ, Set.mem_Ici, forall_const, Nonnegative] using prod
  have : PreconnectedSpace {x : Bundle L // Nonnegative x} := Subtype.preconnectedSpace hp
  exact continuousUtilityRepresentation R hc ht hu hl
end Textbook
