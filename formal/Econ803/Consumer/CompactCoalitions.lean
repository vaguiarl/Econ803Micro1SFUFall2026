import WGARP.TheoremOne
import Mathlib.Topology.Sets.VietorisTopology
import Mathlib.Topology.CompactOpen
import Mathlib.Topology.UniformSpace.CompactConvergence

/-!
# Compact coalitions on the consumption set

The utility space is the space of continuous functions on the nonnegative
orthant with the compact-open topology. We use the Vietoris topology on
nonempty compact subsets, the topology of Hausdorff convergence on compacta.
Neither the coalitions nor their family are assumed finite or parametrized.
-/

set_option autoImplicit false

noncomputable section

open WGARP TopologicalSpace Set Filter Topology

namespace Econ803.Consumer.CMU

variable {L : ℕ} {T : Type*}

abbrev X (L : ℕ) := {x : Bundle L // Nonnegative x}
abbrev Score (L : ℕ) := X L → X L → ℝ
abbrev Coalition (L : ℕ) := NonemptyCompacts C(X L, ℝ)
abbrev Family (L : ℕ) := NonemptyCompacts (Coalition L)

def purchase (D : Dataset L T) (s : T) : X L :=
  ⟨D.choice s, D.choice_nonneg s⟩

def Rationalizes (D : Dataset L T) (r : Score L) : Prop :=
  ∀ s (y : X L), Affordable D s y.val → 0 ≤ r (purchase D s) y

def Asym (r : Score L) : Prop :=
  ∀ x y, (0 ≤ r x y → r y x ≤ 0) ∧ (0 < r x y → r y x < 0)

def Skew (r : Score L) : Prop := ∀ x y, r x y = -r y x

def Increasing (r : Score L) : Prop :=
  ∀ x z y, StrictDominates x.val z.val → r z y < r x y

def UtilityIncreasing (u : C(X L, ℝ)) : Prop :=
  ∀ x z : X L, StrictDominates x.val z.val → u z < u x

def mix (x y : X L) {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) : X L :=
  ⟨a • x.val + b • y.val, fun i =>
    add_nonneg (mul_nonneg ha (x.property i)) (mul_nonneg hb (y.property i))⟩

def UtilityConcave (u : C(X L, ℝ)) : Prop :=
  ∀ (x y : X L) {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b), a + b = 1 →
    a * u x + b * u y ≤ u (mix x y ha hb)

def UtilityStrictConcave (u : C(X L, ℝ)) : Prop :=
  ∀ (x y : X L), x ≠ y → ∀ {a b : ℝ} (ha : 0 < a) (hb : 0 < b), a + b = 1 →
    a * u x + b * u y < u (mix x y ha.le hb.le)

def StrictStarConcave (r : Score L) : Prop :=
  ∀ (x y : X L), x ≠ y → ∀ {a b : ℝ} (ha : 0 < a) (hb : 0 < b), a + b = 1 →
    a * r x x + b * r y x < r (mix x y ha.le hb.le) x

def Coherence (Ω : Family L) : Prop :=
  ∀ U ∈ Ω, ∀ V ∈ Ω, ∃ u, u ∈ U ∧ u ∈ V

def Members (Ω : Family L) (P : C(X L, ℝ) → Prop) : Prop :=
  ∀ U ∈ Ω, ∀ u ∈ U, P u

def lower (x y : X L) (U : Coalition L) : ℝ :=
  sInf ((fun u : C(X L, ℝ) => u x - u y) '' (U : Set C(X L, ℝ)))

def value (Ω : Family L) (x y : X L) : ℝ :=
  sSup (lower x y '' (Ω : Set (Coalition L)))

theorem diff_continuous (x y : X L) :
    Continuous (fun u : C(X L, ℝ) => u x - u y) :=
  (continuous_eval_const x).sub (continuous_eval_const y)

theorem lower_attained (x y : X L) (U : Coalition L) :
    ∃ u ∈ U, lower x y U = u x - u y :=
  U.isCompact.exists_sInf_image_eq U.nonempty (diff_continuous x y).continuousOn

theorem lower_le (x y : X L) {U : Coalition L} {u : C(X L, ℝ)} (hu : u ∈ U) :
    lower x y U ≤ u x - u y :=
  csInf_le (U.isCompact.image (diff_continuous x y)).bddBelow (mem_image_of_mem _ hu)

/-- Both Vietoris subbasic open sets are needed for continuity of the inner minimum. -/
theorem lower_continuous (x y : X L) : Continuous (lower x y) := by
  refine continuous_iff_continuousAt.mpr fun U => tendsto_order.mpr ⟨?_, ?_⟩
  · intro a ha
    have hopen := NonemptyCompacts.isOpen_subsets_of_isOpen
      (isOpen_lt (continuous_const (y := a)) (diff_continuous x y))
    have hU : (U : Set C(X L, ℝ)) ⊆ {u | a < u x - u y} :=
      fun _ hu => ha.trans_le (lower_le x y hu)
    filter_upwards [hopen.mem_nhds hU] with V hV
    obtain ⟨u, hu, heq⟩ := lower_attained x y V
    rw [heq]
    exact hV hu
  · intro b hb
    have hopen := NonemptyCompacts.isOpen_inter_nonempty_of_isOpen
      (isOpen_lt (diff_continuous x y) (continuous_const (y := b)))
    obtain ⟨u, hu, heq⟩ := lower_attained x y U
    have hU : ((U : Set C(X L, ℝ)) ∩ {v | v x - v y < b}).Nonempty :=
      ⟨u, hu, heq.symm.trans_lt hb⟩
    filter_upwards [hopen.mem_nhds hU] with V hV
    obtain ⟨v, hv, hvb⟩ := hV
    exact (lower_le x y hv).trans_lt hvb

theorem value_attained (Ω : Family L) (x y : X L) :
    ∃ U ∈ Ω, value Ω x y = lower x y U :=
  Ω.isCompact.exists_sSup_image_eq Ω.nonempty (lower_continuous x y).continuousOn

theorem lower_le_value (Ω : Family L) (x y : X L) {U : Coalition L} (hU : U ∈ Ω) :
    lower x y U ≤ value Ω x y :=
  le_csSup (Ω.isCompact.image (lower_continuous x y)).bddAbove (mem_image_of_mem _ hU)

theorem value_self (Ω : Family L) (x : X L) : value Ω x x = 0 := by
  obtain ⟨U, _, hU⟩ := value_attained Ω x x
  obtain ⟨u, _, hu⟩ := lower_attained x x U
  rw [hU, hu, sub_self]

theorem asymmetric {Ω : Family L} (h : Coherence Ω) : Asym (value Ω) := by
  intro x y
  obtain ⟨U, hU, hxy⟩ := value_attained Ω x y
  obtain ⟨V, hV, hyx⟩ := value_attained Ω y x
  obtain ⟨u, hu, hv⟩ := h U hU V hV
  have h₁ := lower_le x y hu
  have h₂ := lower_le y x hv
  rw [hxy, hyx]
  constructor <;> intro <;> linarith

theorem increasing {Ω : Family L} (h : Members Ω UtilityIncreasing) :
    Increasing (value Ω) := by
  intro x z y hdom
  obtain ⟨U, hU, hz⟩ := value_attained Ω z y
  obtain ⟨u, hu, hx⟩ := lower_attained x y U
  calc
    value Ω z y = lower z y U := hz
    _ ≤ u z - u y := lower_le z y hu
    _ < u x - u y := sub_lt_sub_right (h U hU u hu x z hdom) _
    _ = lower x y U := hx.symm
    _ ≤ value Ω x y := lower_le_value Ω x y hU

theorem strictStarConcave {Ω : Family L} (h : Members Ω UtilityStrictConcave) :
    StrictStarConcave (value Ω) := by
  intro x y hne a b ha hb hab
  obtain ⟨U, hU, hy⟩ := value_attained Ω y x
  obtain ⟨u, hu, hz⟩ := lower_attained (mix x y ha.le hb.le) x U
  apply lt_of_lt_of_le _ (lower_le_value Ω _ _ hU)
  rw [hz, value_self, hy]
  have h₁ := h U hU u hu x y hne ha hb hab
  have h₂ := mul_le_mul_of_nonneg_left (lower_le y x hu) hb.le
  nlinarith [congrArg (fun t => t * u x) hab]

end Econ803.Consumer.CMU
