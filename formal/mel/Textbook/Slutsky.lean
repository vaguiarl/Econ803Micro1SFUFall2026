import MathEconLib.RevealedPreference.Basic
import Mathlib.Analysis.Calculus.LineDeriv.Basic
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Prod

/-!
# Chapter 3. Local implications of WARP

A budget consists of a price vector and wealth. Only positive budgets enter
the axioms. The values of demand elsewhere are immaterial. The matrix
identities are stated by their action on every price direction. This avoids
any symmetry assumption and works for any finite number of goods.
-/

namespace Textbook.Slutsky

open Filter Topology MathEconLib.RevealedPreference

abbrev Budget (L : ℕ) := Bundle L × ℝ
abbrev Demand (L : ℕ) := Budget L → Bundle L
abbrev Differential (L : ℕ) := Budget L →L[ℝ] Bundle L

variable {L : ℕ} {x : Demand L} {z y : Budget L} {D : Differential L}

def Positive (z : Budget L) : Prop := (∀ i, 0 < z.1 i) ∧ 0 < z.2

def Walras (x : Demand L) : Prop := ∀ z, Positive z → dot z.1 (x z) = z.2

def HD0 (x : Demand L) : Prop :=
  ∀ z, Positive z → ∀ t : ℝ, 0 < t → x (t • z) = x z

def WARP (x : Demand L) : Prop :=
  ∀ y z, Positive y → Positive z → x y ≠ x z →
    dot y.1 (x z) ≤ y.2 → z.2 < dot z.1 (x y)

/-- The response to a unit of wealth at fixed prices. -/
noncomputable def wealth (D : Differential L) : Bundle L := D (0, 1)

/-- The Marshallian response to a price direction at fixed wealth. -/
noncomputable def price (D : Differential L) (a : Bundle L) : Bundle L := D (a, 0)

/-- The Slutsky matrix applied to a price direction, at the chosen bundle q. -/
noncomputable def S (D : Differential L) (q a : Bundle L) : Bundle L :=
  price D a + dot a q • wealth D

private theorem positive_near (hz : Positive z) (v : Budget L) :
    ∀ᶠ t : ℝ in 𝓝 0, Positive (z + t • v) := by
  refine Filter.Eventually.and (Filter.eventually_all.mpr fun i => ?_) ?_
  · have hc : Continuous (fun t : ℝ => z.1 i + t * v.1 i) :=
      continuous_const.add (continuous_id.mul continuous_const)
    exact hc.continuousAt.eventually (lt_mem_nhds (by simpa using hz.1 i))
  · have hc : Continuous (fun t : ℝ => z.2 + t * v.2) :=
      continuous_const.add (continuous_id.mul continuous_const)
    exact hc.continuousAt.eventually (lt_mem_nhds (by simpa using hz.2))

private theorem deriv_dot {f g : ℝ → Bundle L} {a b : Bundle L}
    (hf : HasDerivAt f a 0) (hg : HasDerivAt g b 0) :
    HasDerivAt (fun t => dot (f t) (g t)) (dot a (g 0) + dot (f 0) b) 0 := by
  simp only [dot, dotProduct, ← Finset.sum_add_distrib]
  exact HasDerivAt.fun_sum fun i _ => (hasDerivAt_pi.mp hf i).mul (hasDerivAt_pi.mp hg i)

private theorem deriv_ray (c d : ℝ) :
    HasDerivAt (fun t : ℝ => c + t * d) d 0 := by
  simpa using (((hasDerivAt_id' (0 : ℝ)).mul_const d).const_add c)

/-- Differentiate the budget identity along an arbitrary joint change.
The two terms are the cost of repricing and the cost of changing quantities. -/
theorem walras_derivative (hw : Walras x) (hz : Positive z)
    (hd : HasFDerivAt x D z) (v : Budget L) :
    dot v.1 (x z) + dot z.1 (D v) = v.2 := by
  have hp : HasDerivAt (fun t : ℝ => (z + t • v).1) v.1 0 :=
    hasDerivAt_pi.mpr fun i => deriv_ray (z.1 i) (v.1 i)
  have hx : HasDerivAt (fun t : ℝ => x (z + t • v)) (D v) 0 := hd.hasLineDerivAt v
  have h := deriv_dot hp hx
  have hb : HasDerivAt (fun t : ℝ => dot (z + t • v).1 (x (z + t • v))) v.2 0 :=
    (deriv_ray z.2 v.2).congr_of_eventuallyEq
      ((positive_near hz v).mono fun t ht => hw _ ht)
  simpa using h.unique hb

/-- Fact 3.5. Walras' law restricts wealth, price and compensated effects. -/
theorem walras_identities (hw : Walras x) (hz : Positive z) (hd : HasFDerivAt x D z) :
    dot z.1 (wealth D) = 1 ∧
    (∀ a, dot z.1 (price D a) = - dot a (x z)) ∧
    (∀ a, dot z.1 (S D (x z) a) = 0) := by
  have hi : dot z.1 (wealth D) = 1 := by
    simpa [wealth] using walras_derivative hw hz hd (0, 1)
  have hp (a : Bundle L) : dot z.1 (price D a) = - dot a (x z) := by
    have h : dot a (x z) + dot z.1 (price D a) = 0 := walras_derivative hw hz hd (a, 0)
    linarith
  refine ⟨hi, hp, fun a => ?_⟩
  unfold S
  rw [dot, dotProduct_add, dotProduct_smul, smul_eq_mul]
  change dot z.1 (price D a) + dot a (x z) * dot z.1 (wealth D) = 0
  rw [hp, hi, mul_one, neg_add_cancel]

/-- The joint derivative at the compensation that keeps q affordable. -/
theorem compensated_derivative (hd : HasFDerivAt x D z) (q a : Bundle L) :
    HasLineDerivAt ℝ x (S D q a) z (a, dot a q) := by
  have he : (a, dot a q) = (a, (0 : ℝ)) + dot a q • ((0, 1) : Budget L) := by
    ext <;> simp
  have h : D (a, dot a q) = S D q a := by
    rw [he, map_add, map_smul]
    rfl
  rw [← h]
  exact hd.hasLineDerivAt _

/-- Claim 3.6. Scaling all prices and wealth leaves demand unchanged. -/
theorem price_direction (hw : Walras x) (hh : HD0 x) (hz : Positive z)
    (hd : HasFDerivAt x D z) : S D (x z) z.1 = 0 := by
  have h := compensated_derivative hd (x z) z.1
  rw [hw z hz, Prod.mk.eta] at h
  apply h.unique
  change HasDerivAt (fun t : ℝ => x (z + t • z)) 0 0
  apply (hasDerivAt_const (0 : ℝ) (x z)).congr_of_eventuallyEq
  filter_upwards [Ioi_mem_nhds (show (-1 : ℝ) < 0 by norm_num)] with t ht
  rw [show z + t • z = (1 + t) • z by rw [add_smul, one_smul]]
  exact hh _ hz (1 + t) (by linarith [show -1 < t from ht])

/-- Proposition 3.8. A compensated budget change with a different choice
strictly lowers the inner product of price and quantity changes. -/
theorem compensated_law (hw : Walras x) (ha : WARP x) (hy : Positive y)
    (hz : Positive z) (hc : y.2 = dot y.1 (x z)) (hne : x y ≠ x z) :
    dot (y.1 - z.1) (x y - x z) < 0 := by
  have h := ha y z hy hz hne hc.ge
  rw [dot, sub_dotProduct, dotProduct_sub, dotProduct_sub]
  change dot y.1 (x y) - dot y.1 (x z) - (dot z.1 (x y) - dot z.1 (x z)) < 0
  rw [hw y hy, hw z hz, ← hc]
  linarith

/-- The compensated path exactly reprices the original chosen bundle. -/
theorem compensation_exact (hw : Walras x) (hz : Positive z)
    (a : Bundle L) (t : ℝ) :
    (z + t • (a, dot a (x z))).2 = dot (z + t • (a, dot a (x z))).1 (x z) := by
  change z.2 + t * dot a (x z) = (z.1 + t • a) ⬝ᵥ x z
  rw [add_dotProduct, smul_dotProduct, smul_eq_mul]
  exact congrArg (fun r => r + t * dot a (x z)) (hw z hz).symm

/-- Corollary 3.9. The quadratic form is nonpositive in every direction.
Taking a right limit suffices because the direction itself is arbitrary. -/
theorem compensated_nonpositive (hw : Walras x) (ha : WARP x)
    (hz : Positive z) (hd : HasFDerivAt x D z) (a : Bundle L) :
    dot a (S D (x z) a) ≤ 0 := by
  let v : Budget L := (a, dot a (x z))
  have hs := (compensated_derivative hd (x z) a).tendsto_slope_zero_right
  apply le_of_tendsto (((continuous_dot a).tendsto _).comp hs)
  have hp : ∀ᶠ t : ℝ in 𝓝[>] 0, Positive (z + t • v) :=
    (positive_near hz v).filter_mono nhdsWithin_le_nhds
  filter_upwards [hp, self_mem_nhdsWithin] with t hy ht
  change 0 < t at ht
  change dot a (t⁻¹ • (x (z + t • v) - x z)) ≤ 0
  by_cases he : x (z + t • v) = x z
  · simp [he]
  have h := compensated_law hw ha hy hz (compensation_exact hw hz a t) he
  have heq : (z + t • v).1 - z.1 = t • a := by
    change z.1 + t • a - z.1 = t • a
    exact add_sub_cancel_left _ _
  rw [heq, dot, smul_dotProduct, smul_eq_mul] at h
  rw [dot, dotProduct_smul, smul_eq_mul]
  exact mul_nonpos_of_nonneg_of_nonpos (inv_nonneg.mpr ht.le)
    (nonpos_of_mul_nonpos_right h.le ht)

/-- The symmetric part has the same quadratic form. Its mixed terms
are the averages of the two cross effects, even when these differ. -/
noncomputable def symmetricForm (D : Differential L) (q a b : Bundle L) : ℝ :=
  (dot a (S D q b) + dot b (S D q a)) / 2

theorem symmetric_part_nonpositive (hw : Walras x) (ha : WARP x)
    (hz : Positive z) (hd : HasFDerivAt x D z) (a : Bundle L) :
    symmetricForm D (x z) a a ≤ 0 := by
  unfold symmetricForm
  linarith [compensated_nonpositive hw ha hz hd a]

/-- Entry by entry, the total price effect is the compensated effect
less the original quantity of good k times the wealth effect on good i. -/
theorem price_decomposition (D : Differential L) (q : Bundle L) (i k : Fin L) :
    price D (Pi.single k 1) i = S D q (Pi.single k 1) i - q k * wealth D i := by
  simp only [S, Pi.add_apply, Pi.smul_apply, dot, single_dotProduct, one_mul,
    smul_eq_mul, add_sub_cancel_right]

/-- The compensated own price effect is nonpositive for every good. -/
theorem compensated_own_price (hw : Walras x) (ha : WARP x)
    (hz : Positive z) (hd : HasFDerivAt x D z) (i : Fin L) :
    S D (x z) (Pi.single i 1) i ≤ 0 := by
  have h := compensated_nonpositive hw ha hz hd (Pi.single i 1)
  rw [dot, single_dotProduct, one_mul] at h
  exact h

/-- A Giffen good must be inferior. Only nonnegativity of its own
quantity is needed. -/
theorem giffen_inferior (hw : Walras x) (ha : WARP x) (hz : Positive z)
    (hd : HasFDerivAt x D z) (i : Fin L) (hq : 0 ≤ x z i)
    (hg : 0 < price D (Pi.single i 1) i) : wealth D i < 0 := by
  have h := compensated_own_price hw ha hz hd i
  simp only [S, Pi.add_apply, Pi.smul_apply, dot, single_dotProduct, one_mul, smul_eq_mul] at h
  by_contra! hn
  exact (add_pos_of_pos_of_nonneg hg (mul_nonneg hq hn)).not_ge h

/-- Positive prices imply at least one strictly positive wealth effect. -/
theorem exists_normal_good (hw : Walras x) (hz : Positive z)
    (hd : HasFDerivAt x D z) : ∃ i, 0 < wealth D i := by
  by_contra! hn
  have h : dot z.1 (wealth D) ≤ 0 :=
    Finset.sum_nonpos fun i _ => mul_nonpos_of_nonneg_of_nonpos (hz.1 i).le (hn i)
  rw [(walras_identities hw hz hd).1] at h
  exact one_pos.not_ge h

end Textbook.Slutsky
