import Econ803.Consumer.CompactCoalitions

/-!
# From the mixed-strategy representation to the compact family

An entire row of mixed utilities is a compact set of continuous functions.
The row varies continuously in the hyperspace. Its image over the simplex
therefore gives a compact collection of compact coalitions.
-/

set_option autoImplicit false
set_option linter.unusedSectionVars false

noncomputable section

open WGARP TopologicalSpace Set

namespace Econ803.Consumer.CMU

variable {L : ℕ} {T : Type*} [Fintype T] [Nonempty T]

def simplex (T : Type*) [Fintype T] [Nonempty T] : NonemptyCompacts (MixedStrategy T) :=
  ⟨⟨strategySimplex T, strategySimplex_compact⟩, strategySimplex_nonempty⟩

variable {u : T → T → Utility L} (hc : ∀ i j, Continuous (u i j))

def agent (p q : MixedStrategy T) : C(X L, ℝ) :=
  ⟨fun x => mixedUtility u p q x.val, (mixedUtility_continuous hc p q).comp continuous_subtype_val⟩

theorem agent_continuous : Continuous (Function.uncurry (agent hc)) := by
  apply ContinuousMap.continuous_of_continuous_uncurry
  change Continuous (fun z : (MixedStrategy T × MixedStrategy T) × X L =>
    mixedUtility u z.1.1 z.1.2 z.2.val)
  simp only [mixedUtility_eq_sum]
  refine continuous_finsetSum _ fun i _ => continuous_finsetSum _ fun j _ => ?_
  exact ((by fun_prop : Continuous (fun z : (MixedStrategy T × MixedStrategy T) × X L =>
    z.1.1 i * z.1.2 j))).mul ((hc i j).comp (by fun_prop))

def row (p : MixedStrategy T) : Coalition L :=
  (simplex T).map (agent hc p) ((agent_continuous hc).comp
    (continuous_const.prodMk continuous_id))

theorem row_continuous : Continuous (row hc) :=
  Continuous.nonemptyCompacts_map' (f := fun _ : MixedStrategy T => simplex T)
    continuous_const (agent_continuous hc)

def matrixFamily : Family L :=
  (simplex T).map (row hc) (row_continuous hc)

theorem matrixFamily_value (x y : X L) :
    value (matrixFamily hc) x y = matrixCMU u x.val y.val := by
  change sSup (lower x y '' (row hc '' strategySimplex T)) = _
  rw [Set.image_image]
  unfold matrixCMU compactCMU
  apply congrArg sSup
  congr 1
  funext p
  change sInf ((fun v : C(X L, ℝ) => v x - v y) '' (agent hc p '' strategySimplex T)) = _
  rw [Set.image_image]
  rfl

theorem matrixFamily_coherence (hs : SymmetricUtilityMatrix u) :
    Coherence (matrixFamily hc) := by
  rintro _ ⟨p, hp, rfl⟩ _ ⟨q, hq, rfl⟩
  refine ⟨agent hc p q, ⟨q, hq, rfl⟩, ⟨p, hp, ?_⟩⟩
  ext x
  exact congrFun (mixedUtility_swap hs q p) x.val

theorem matrixFamily_members {P : C(X L, ℝ) → Prop}
    (h : ∀ p ∈ strategySimplex T, ∀ q ∈ strategySimplex T, P (agent hc p q)) :
    Members (matrixFamily hc) P := by
  rintro _ ⟨p, hp, rfl⟩ _ ⟨q, hq, rfl⟩
  exact h p hp q hq

private theorem restricted_continuous {r : PreferenceFunction L} (hr : ContinuousPreference r) :
    Continuous (fun z : X L × X L => r z.1.val z.2.val) := by
  have h : Continuous (fun z : X L × X L => (z.1.val, z.2.val)) :=
    (continuous_subtype_val.comp continuous_fst).prodMk
      (continuous_subtype_val.comp continuous_snd)
  have hmat : Continuous (fun z : Bundle L × Bundle L => r z.1 z.2) := hr
  have hcomp := hmat.comp h
  exact hcomp

theorem matrixFamily_continuous :
    Continuous (Function.uncurry (value (matrixFamily hc))) := by
  change Continuous (fun z : X L × X L => value (matrixFamily hc) z.1 z.2)
  simp only [matrixFamily_value]
  exact restricted_continuous (matrixCMU_continuous hc)

theorem matrixFamily_skew (hs : SymmetricUtilityMatrix u) :
    Skew (value (matrixFamily hc)) := by
  intro x y
  rw [matrixFamily_value, matrixFamily_value]
  exact matrixCMU_skewSymmetric hs x.val y.val

theorem matrixFamily_rationalizes {D : Dataset L T} (hr : PreferenceRationalizes D (matrixCMU u)) :
    Rationalizes D (value (matrixFamily hc)) := by
  intro s y hy
  rw [matrixFamily_value]
  exact hr s y.val hy

theorem agent_increasing (hi : ∀ i j, StrictlyIncreasing (u i j))
    {p q : MixedStrategy T} (hp : p ∈ strategySimplex T) (hq : q ∈ strategySimplex T) :
    UtilityIncreasing (agent hc p q) := by
  intro x z hxz
  exact mixedUtility_strictlyIncreasing hi hp hq hxz

theorem agent_concave (hu : ConcaveUtilityMatrix u)
    {p q : MixedStrategy T} (hp : p ∈ strategySimplex T) (hq : q ∈ strategySimplex T) :
    UtilityConcave (agent hc p q) := by
  intro x y a b ha hb hab
  exact (mixedUtility_concave hu hp hq).2 (mem_univ x.val) (mem_univ y.val) ha hb hab


private theorem weighted_strict {p : MixedStrategy T} (hp : p ∈ strategySimplex T)
    {f g : T → ℝ} (h : ∀ i, f i < g i) :
    ∑ i, p i * f i < ∑ i, p i * g i := by
  obtain ⟨i, hi⟩ := exists_pos_coord_of_mem_strategySimplex hp
  exact Finset.sum_lt_sum (fun j _ => mul_le_mul_of_nonneg_left (h j).le (hp.1 j))
    ⟨i, Finset.mem_univ i, mul_lt_mul_of_pos_left (h i) hi⟩

private theorem agent_eq (p q : MixedStrategy T) (x : X L) :
    agent hc p q x = ∑ i, p i * ∑ j, q j * u i j x.val := by
  change mixedUtility u p q x.val = _
  simp only [mixedUtility_eq_sum, Finset.mul_sum, mul_assoc]

/-- A strict Jensen inequality survives both mixtures, even when some
individual weights vanish. -/
theorem agent_strictConcave (hu : ∀ i j, StrictConcaveOn ℝ univ (u i j))
    {p q : MixedStrategy T} (hp : p ∈ strategySimplex T) (hq : q ∈ strategySimplex T) :
    UtilityStrictConcave (agent hc p q) := by
  intro x y hne a b ha hb hab
  simp only [agent_eq]
  calc
    _ = ∑ i, p i * ∑ j, q j * (a * u i j x.val + b * u i j y.val) := by
      simp only [Finset.mul_sum, ← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
      ring
    _ < _ := by
      apply weighted_strict hp
      intro i
      apply weighted_strict hq
      intro j
      exact (hu i j).2 (mem_univ x.val) (mem_univ y.val)
        (fun heq => hne (Subtype.ext heq)) ha hb hab

end Econ803.Consumer.CMU
