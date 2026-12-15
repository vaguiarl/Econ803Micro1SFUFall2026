import Textbook.Comparisons
import MathEconLib.RevealedPreference.GARP
import Mathlib.Topology.CompactOpen

/-! Chapters 3, 6 and 8. Pass a numerical ranking along observed budget
comparisons. The catalogue may have holes or indivisible goods. -/
namespace Textbook
open MathEconLib.RevealedPreference
noncomputable section

/-- The max of coalition minima, with the two extrema taken on the actual menus. -/
def coalitionalValue {X : Type*} [TopologicalSpace X]
    (Ω : Set (Set C(X, ℝ))) (x y : X) : ℝ :=
  sSup ((fun U => sInf ((fun u : C(X, ℝ) => u x - u y) '' U)) '' Ω)

/-- This applies to any topology on the coalitions, in particular the compact
hyperspace topology. We equip the continuous utilities with the compact open topology. -/
theorem singleton_coalition {X : Type*} [TopologicalSpace X]
    (u : C(X, ℝ)) (A : Set X) [TopologicalSpace (Set C(X, ℝ))] :
    let Ω : Set (Set C(X, ℝ)) := {{u}}
    Ω.Nonempty ∧ IsCompact Ω ∧
    (∀ U ∈ Ω, U.Nonempty ∧ IsCompact U ∧ ∀ V ∈ Ω, (U ∩ V).Nonempty) ∧
    (∀ x y, coalitionalValue Ω x y = u x - u y) ∧
    {x ∈ A | ∀ y ∈ A, 0 ≤ coalitionalValue Ω x y} =
      {x ∈ A | ∀ y ∈ A, u y ≤ u x} := by
  dsimp only
  have h (x y : X) : coalitionalValue {{u}} x y = u x - u y := by
    simp [coalitionalValue]
  refine ⟨Set.singleton_nonempty _, isCompact_singleton, ?_, h, ?_⟩
  · intro U hu
    obtain rfl := Set.mem_singleton_iff.mp hu
    refine ⟨Set.singleton_nonempty _, isCompact_singleton, ?_⟩
    intro V hv
    obtain rfl := Set.mem_singleton_iff.mp hv
    exact ⟨u, rfl, rfl⟩
  · ext x
    simp only [Set.mem_ofPred_eq, h]
    exact singletonComparison A u x

variable {L : ℕ} {T I : Type*}

/-- Each candidate can spend any saving on the outside good. The optimum
need only be feasible, and the subutility need never be extended off the menu. -/
theorem discrete_cost_efficiency {X : Set (Bundle L)} {v : Utility L}
    {Φ : ℝ → ℝ → ℝ} {p x : Bundle L} {q w z : ℝ}
    (hu : ∀ b, StrictMono fun a => Φ a b) (hz : ∀ a, StrictMono (Φ a))
    (hq : 0 < q) (hn : 0 ≤ z) (hb : dot p x + q*z ≤ w)
    (opt : ∀ y ∈ X, ∀ b : ℝ, 0 ≤ b → dot p y + q*b ≤ w → Φ (v y) b ≤ Φ (v x) z)
    (y : Bundle L) (hy : y ∈ X) :
    (dot p y ≤ dot p x → v y ≤ v x) ∧ (dot p y < dot p x → v y < v x) := by
  constructor
  · intro h
    exact (hu z).le_iff_le.mp (opt y hy z hn (by linarith))
  · intro h
    let d := (dot p x - dot p y) / q
    have hd : 0 < d := div_pos (sub_pos.mpr h) hq
    have he : q*d = dot p x - dot p y := mul_div_cancel₀ _ hq.ne'
    have hf := opt y hy (z+d) (by linarith) (by linarith)
    exact (hu z).lt_iff_lt.mp (((hz (v y)) (show z < z+d by linarith)).trans_le hf)

/-- Reuse the graph API of MathEconLib. No continuity or convexity of the
catalogue is needed, and neither the outside price nor wealth must be constant. -/
theorem discrete_choice_garp (X : Set (Bundle L)) (v : Utility L)
    (Φ : ℝ → ℝ → ℝ) (hu : ∀ b, StrictMono fun a => Φ a b) (hz : ∀ a, StrictMono (Φ a))
    (p x : T → Bundle L) (q w z : T → ℝ) (hx : ∀ t, x t ∈ X)
    (hq : ∀ t, 0 < q t) (hn : ∀ t, 0 ≤ z t)
    (hb : ∀ t, dot (p t) (x t) + q t * z t ≤ w t)
    (opt : ∀ t, ∀ y ∈ X, ∀ b : ℝ, 0 ≤ b → dot (p t) y + q t * b ≤ w t →
      Φ (v y) b ≤ Φ (v (x t)) (z t)) : GraphGARP p x := by
  have H (s t : T) := discrete_cost_efficiency hu hz (hq s) (hn s) (hb s) (opt s) _ (hx t)
  intro s t chain back
  exact (not_lt_of_ge (revealedPreferred_mono p x (fun i => v (x i))
    (fun {i j} => (H i j).1) chain)) ((H t s).2 back)

variable [Fintype I]

/-- Strict losses cannot disappear on aggregation unless the bundles coincide. -/
theorem sum_strict_demand (a : Bundle L) (x y : I → Bundle L)
    (weak : ∀ i, dot a (x i - y i) ≤ 0)
    (strict : ∀ i, x i ≠ y i → dot a (x i - y i) < 0)
    (hne : ∑ i, x i ≠ ∑ i, y i) :
    dot a ((∑ i, x i) - ∑ i, y i) < 0 := by
  have ex : ∃ i, x i ≠ y i := by
    by_contra! h
    exact hne (Finset.sum_congr rfl fun i _ => h i)
  obtain ⟨i, hi⟩ := ex
  rw [← Finset.sum_sub_distrib, dot, dotProduct_sum]
  simpa using (Finset.sum_lt_sum (s := Finset.univ)
    (f := fun j => dot a (x j - y j)) (g := fun _ => (0:ℝ)) (fun j _ => weak j)
    ⟨i, Finset.mem_univ i, strict i hi⟩)

/-- Aggregate WARP for fixed wealth shares. Normalization is derived from
homogeneity. The proof even permits arbitrary positive individual shares. -/
theorem fixed_shares_warp (x : I → Bundle L → ℝ → Bundle L) (α : I → ℝ)
    (ha : ∀ i, 0 < α i)
    (scale : ∀ i (p : Bundle L) (w c : ℝ), (∀ k, 0 < p k) → 0 < w → 0 < c →
      x i (c • p) (c*w) = x i p w)
    (law : ∀ i (p q : Bundle L), (∀ k, 0 < p k) → (∀ k, 0 < q k) →
      let a := x i p (α i)
      let b := x i q (α i)
      dot (p-q) (a-b) ≤ 0 ∧ (a ≠ b → dot (p-q) (a-b) < 0))
    (p q : Bundle L) (w v : ℝ) (hp : ∀ k, 0 < p k) (hq : ∀ k, 0 < q k)
    (hw : 0 < w) (hv : 0 < v) :
    let X := ∑ i, x i p (α i * w)
    let Y := ∑ i, x i q (α i * v)
    X ≠ Y → dot p Y ≤ dot p X → dot q Y < dot q X := by
  intro X Y hne hpy
  have norm (r : Bundle L) (b : ℝ) (hr : ∀ k, 0 < r k) (hb : 0 < b) :
      (∑ i, x i (b⁻¹ • r) (α i)) = ∑ i, x i r (α i * b) := by
    apply Finset.sum_congr rfl
    intro i _
    have h := scale i r (α i*b) b⁻¹ hr (mul_pos (ha i) hb) (inv_pos.mpr hb)
    rwa [show b⁻¹*(α i*b) = α i by field_simp] at h
  have pair (i : I) := law i (w⁻¹ • p) (v⁻¹ • q)
    (fun k => mul_pos (inv_pos.mpr hw) (hp k)) (fun k => mul_pos (inv_pos.mpr hv) (hq k))
  have h := sum_strict_demand (w⁻¹ • p-v⁻¹ • q)
    (fun i => x i (w⁻¹ • p) (α i)) (fun i => x i (v⁻¹ • q) (α i))
    (fun i => (pair i).1) (fun i => (pair i).2) (by rw [norm p w hp hw, norm q v hq hv]; exact hne)
  rw [norm p w hp hw, norm q v hq hv] at h
  change dot (w⁻¹ • p - v⁻¹ • q) (X-Y) < 0 at h
  unfold dot at h
  rw [sub_dotProduct, smul_dotProduct, smul_dotProduct, smul_eq_mul, smul_eq_mul,
      dotProduct_sub, dotProduct_sub] at h
  exact sub_pos.mp (pos_of_mul_pos_right (lt_of_le_of_lt
    (mul_nonneg (inv_nonneg.mpr hw.le) (sub_nonneg.mpr hpy)) (sub_neg.mp h)) (inv_nonneg.mpr hv.le))

end
end Textbook
