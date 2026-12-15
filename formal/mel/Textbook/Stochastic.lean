import MathEconLib.RevealedPreference.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set

/-! Chapter 6. Hold the shocks fixed across counterfactuals. A single
supporting inequality for expected surplus covers arbitrary price cycles. -/
namespace Textbook.Stochastic
open MathEconLib.RevealedPreference MeasureTheory
variable {L : ℕ} {J Ω : Type*} [Fintype J] [MeasurableSpace Ω]
    {μ : Measure Ω} [IsProbabilityMeasure μ] {X : J → Bundle L}
    {v : J → Ω → ℝ} {c : Ω → J} {p q : Bundle L}

/-- The probability of a product is the mass of the shocks selecting it. -/
noncomputable def demand (μ : Measure Ω) (X : J → Bundle L) (c : Ω → J) : Bundle L :=
  ∑ j, μ.real {s | c s = j} • X j

noncomputable def net (v : J → Ω → ℝ) (X : J → Bundle L)
    (c : Ω → J) (p : Bundle L) (s : Ω) := v (c s) s - dot p (X (c s))

def Chooses (μ : Measure Ω) (v : J → Ω → ℝ) (X : J → Bundle L)
    (p : Bundle L) (c : Ω → J) :=
  (∀ j, MeasurableSet {s | c s = j}) ∧
  ∀ᵐ s ∂μ, ∀ j, v j s - dot p (X j) ≤ net v X c p s

omit [MeasurableSpace Ω] in
private theorem partition (c : Ω → J) (f : J → Ω → ℝ) :
    (fun s => f (c s) s) = fun s => ∑ j, {t | c t = j}.indicator (f j) s := by
  classical
  funext s
  simp [Set.indicator, eq_comm]

private theorem integrable_net (hv : ∀ j, Integrable (v j) μ)
    (hc : ∀ j, MeasurableSet {s | c s = j}) (X : J → Bundle L) (p : Bundle L) :
    Integrable (net v X c p) μ := by
  let f := fun j s => v j s - dot p (X j)
  change Integrable (fun s => f (c s) s) μ
  rw [partition c f]
  exact integrable_finsetSum _ fun j _ => ((hv j).sub (integrable_const _)).indicator (hc j)

theorem expected_bill (hc : ∀ j, MeasurableSet {s | c s = j})
    (X : J → Bundle L) (a : Bundle L) :
    (∫ s, dot a (X (c s)) ∂μ) = dot a (demand μ X c) := by
  let f := fun (j : J) (_ : Ω) => dot a (X j)
  change (∫ s, f (c s) s ∂μ) = _
  rw [partition c f, integral_finsetSum]
  · simp only [demand,dot,dotProduct_sum,dotProduct_smul]
    exact Finset.sum_congr rfl fun j _ => integral_indicator_const _ (hc j)
  · exact fun j _ => (integrable_const _).indicator (hc j)

theorem surplus_support {d : Ω → J} (hv : ∀ j, Integrable (v j) μ)
    (hp : Chooses μ v X p c) (hq : Chooses μ v X q d) :
    (∫ s, net v X c p s ∂μ) - (∫ s, net v X d q s ∂μ) ≤
      dot (q - p) (demand μ X c) := by
  rw [← expected_bill hp.1, ← integral_sub (integrable_net hv hp.1 X p)
    (integrable_net hv hq.1 X q)]
  have bill : Integrable (fun s => dot (q - p) (X (c s))) μ := by
    rw [partition c (fun j _ => dot (q - p) (X j))]
    exact integrable_finsetSum _ fun j _ => (integrable_const _).indicator (hp.1 j)
  apply integral_mono_ae ((integrable_net hv hp.1 X p).sub (integrable_net hv hq.1 X q)) bill
  filter_upwards [hq.2] with s hs
  have h := hs (c s)
  simp only [Pi.sub_apply,net,dot,sub_dotProduct] at h ⊢
  linarith

theorem stochastic_law {d : Ω → J} (hv : ∀ j, Integrable (v j) μ)
    (hp : Chooses μ v X p c) (hq : Chooses μ v X q d) :
    dot (p - q) (demand μ X c - demand μ X d) ≤ 0 := by
  have h := surplus_support hv hp hq
  have k := surplus_support hv hq hp
  simp only [dot,dotProduct_sub,sub_dotProduct] at h k ⊢
  linarith

/-- Any permutation decomposes into cycles. The potential cancels in the sum. -/
theorem stochastic_cycles {T : Type*} [Fintype T] (σ : Equiv.Perm T)
    (prices : T → Bundle L) (choices : T → Ω → J) (hv : ∀ j, Integrable (v j) μ)
    (best : ∀ t, Chooses μ v X (prices t) (choices t)) :
    0 ≤ ∑ t, dot (prices (σ t) - prices t) (demand μ X (choices t)) := by
  let g (t : T) := ∫ s, net v X (choices t) (prices t) s ∂μ
  calc
    0 = ∑ t, (g t - g (σ t)) := by rw [Finset.sum_sub_distrib, Equiv.sum_comp σ g, sub_self]
    _ ≤ _ := Finset.sum_le_sum fun t _ => surplus_support hv (best t) (best (σ t))

end Textbook.Stochastic
