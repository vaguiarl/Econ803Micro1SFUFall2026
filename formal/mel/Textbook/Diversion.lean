import MathEconLib.RevealedPreference.Basic
import MathEconLib.RevealedPreference.GARP
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Comp

/-!
# Local diversion on a line

The two marginal consumers are derived from quadratic mismatch utility.
For comparative statics, stable adjacency is expressed by local equalities
to CDF differences. Only differentiability at the two cutoffs is used.
-/

noncomputable section

namespace Textbook.Diversion

open scoped Topology

structure Product where
  location : ℝ
  quality : ℝ

def utility (κ : ℝ) (A : Product) (p b : ℝ) : ℝ :=
  A.quality - p - κ * (b - A.location) ^ 2

def gap (κ : ℝ) (A B : Product) : ℝ := 2 * κ * (B.location - A.location)

def boundary (κ : ℝ) (A B : Product) (p q : ℝ) : ℝ :=
  (A.location + B.location) / 2 + (A.quality - B.quality - p + q) / gap κ A B

variable {κ p q r b : ℝ} {A B C : Product} {F f : ℝ → ℝ}

theorem gap_pos (hκ : 0 < κ) (hAB : A.location < B.location) : 0 < gap κ A B :=
  mul_pos (mul_pos (by norm_num) hκ) (sub_pos.mpr hAB)

theorem utility_difference (hκ : 0 < κ) (hAB : A.location < B.location) (p q b : ℝ) :
    utility κ A p b - utility κ B q b = gap κ A B * (boundary κ A B p q - b) := by
  unfold boundary
  rw [mul_sub, mul_add, mul_div_cancel₀ _ (gap_pos hκ hAB).ne']
  unfold gap utility
  ring

/-- Applied to each adjacent pair, this identifies both indifference points. -/
theorem boundary_iff (hκ : 0 < κ) (hAB : A.location < B.location) :
    utility κ A p b = utility κ B q b ↔ b = boundary κ A B p q := by
  rw [← sub_eq_zero, utility_difference hκ hAB, mul_eq_zero,
    or_iff_right (gap_pos hκ hAB).ne', sub_eq_zero, eq_comm]

/-- With all other products slack, the central product wins precisely
between its two adjacent cutoffs. Boundaries include ties. -/
theorem cell_iff (hκ : 0 < κ) (hAB : A.location < B.location)
    (hBC : B.location < C.location) :
    (utility κ A p b ≤ utility κ B q b ∧ utility κ C r b ≤ utility κ B q b) ↔
      b ∈ Set.Icc (boundary κ A B p q) (boundary κ B C q r) := by
  have hl : utility κ A p b ≤ utility κ B q b ↔ boundary κ A B p q ≤ b := by
    rw [← sub_nonpos, utility_difference hκ hAB, ← mul_zero (gap κ A B),
      mul_le_mul_iff_right₀ (gap_pos hκ hAB), sub_nonpos]
  have hr : utility κ C r b ≤ utility κ B q b ↔ b ≤ boundary κ B C q r := by
    rw [← sub_nonneg, utility_difference hκ hBC, mul_nonneg_iff_of_pos_left (gap_pos hκ hBC),
      sub_nonneg]
  exact and_congr hl hr

/-- An arbitrary family of additional rivals can be checked just at the
two endpoints. Their utility differences with B are affine in the ideal
point, so no rival can win strictly in the interior. -/
theorem full_cell_iff {J : Type*} (D : J → Product) (v : J → ℝ)
    (hκ : 0 < κ) (hAB : A.location < B.location) (hBC : B.location < C.location)
    (hL : ∀ i, utility κ (D i) (v i) (boundary κ A B p q) ≤
      utility κ B q (boundary κ A B p q))
    (hR : ∀ i, utility κ (D i) (v i) (boundary κ B C q r) ≤
      utility κ B q (boundary κ B C q r)) :
    ((utility κ A p b ≤ utility κ B q b ∧ utility κ C r b ≤ utility κ B q b) ∧
      ∀ i, utility κ (D i) (v i) b ≤ utility κ B q b) ↔
      b ∈ Set.Icc (boundary κ A B p q) (boundary κ B C q r) := by
  rw [cell_iff hκ hAB hBC]
  refine ⟨And.left, fun hb => ⟨hb, ?_⟩⟩
  intro i
  rcases le_total (D i).location B.location with h | h
  · have hmon := mul_nonneg (mul_nonneg hκ.le (sub_nonneg.mpr h)) (sub_nonneg.mpr hb.1)
    have hx := hL i
    unfold utility at hx ⊢
    nlinarith only [hmon, hx]
  · have hmon := mul_nonneg (mul_nonneg hκ.le (sub_nonneg.mpr h)) (sub_nonneg.mpr hb.2)
    have hx := hR i
    unfold utility at hx ⊢
    nlinarith only [hmon, hx]

/-- Density at the boundary divided by twice the mismatch coefficient
times the distance between the products. -/
def flow (κ : ℝ) (f : ℝ → ℝ) (A B : Product) (p q : ℝ) : ℝ :=
  f (boundary κ A B p q) / gap κ A B

theorem boundary_derivatives
    (hF : HasDerivAt F (f (boundary κ A B p q)) (boundary κ A B p q)) :
    HasDerivAt (fun t => F (boundary κ A B t q)) (-flow κ f A B p q) p ∧
    HasDerivAt (fun t => F (boundary κ A B p t)) (flow κ f A B p q) q := by
  have hl : HasDerivAt (fun t => boundary κ A B t q) (-1 / gap κ A B) p :=
    ((((hasDerivAt_id' p).const_sub (A.quality - B.quality)).add_const q).div_const
      (gap κ A B)).const_add ((A.location + B.location) / 2)
  have hr : HasDerivAt (fun t => boundary κ A B p t) (1 / gap κ A B) q :=
    (((hasDerivAt_id' q).const_add (A.quality - B.quality - p)).div_const
      (gap κ A B)).const_add ((A.location + B.location) / 2)
  constructor
  · simpa only [Function.comp_def, flow, neg_div, mul_neg, mul_one_div] using hF.comp p hl
  · simpa only [Function.comp_def, flow, mul_one_div] using hF.comp q hr

/-- If neither active endpoint moves with a nonneighbor's price, its
derivative is zero. This applies to either direction of substitution. -/
theorem unaffected_of_stable_boundaries {s : ℝ → ℝ} {t a b : ℝ}
    (h : s =ᶠ[𝓝 t] (fun _ => F b - F a)) : HasDerivAt s 0 t :=
  (hasDerivAt_const t (F b - F a)).congr_of_eventuallyEq h

/-- Price paths are separate univariate restrictions of the actual shares.
The first three functions give the central share when the left, own, or
right price changes. The last two give neighboring shares when the central
price moves. Their far endpoints stay fixed locally. -/
theorem local_diversion
    (hκ : 0 < κ) (hAB : A.location < B.location) (hBC : B.location < C.location)
    (hL : HasDerivAt F (f (boundary κ A B p q)) (boundary κ A B p q))
    (hR : HasDerivAt F (f (boundary κ B C q r)) (boundary κ B C q r))
    (hfL : 0 < f (boundary κ A B p q)) (hfR : 0 < f (boundary κ B C q r))
    {sL own sR gainL gainR : ℝ → ℝ} {a c : ℝ}
    (hl : sL =ᶠ[𝓝 p] fun t => F (boundary κ B C q r) - F (boundary κ A B t q))
    (ho : own =ᶠ[𝓝 q] fun t => F (boundary κ B C t r) - F (boundary κ A B p t))
    (hr : sR =ᶠ[𝓝 r] fun t => F (boundary κ B C q t) - F (boundary κ A B p q))
    (hgl : gainL =ᶠ[𝓝 q] fun t => F (boundary κ A B p t) - F a)
    (hgr : gainR =ᶠ[𝓝 q] fun t => F c - F (boundary κ B C t r)) :
    HasDerivAt sL (flow κ f A B p q) p ∧
    HasDerivAt own (-flow κ f B C q r - flow κ f A B p q) q ∧
    HasDerivAt sR (flow κ f B C q r) r ∧
    HasDerivAt gainL (flow κ f A B p q) q ∧
    HasDerivAt gainR (flow κ f B C q r) q ∧
    0 < deriv sL p ∧ deriv own q < 0 ∧ 0 < deriv sR r ∧
    deriv gainL q + deriv gainR q = -deriv own q := by
  obtain ⟨hll, hlr⟩ := boundary_derivatives hL
  obtain ⟨hrl, hrr⟩ := boundary_derivatives hR
  have dl := (hll.const_sub (F (boundary κ B C q r))).congr_of_eventuallyEq hl
  have dc := (hrl.sub hlr).congr_of_eventuallyEq ho
  have dr := (hrr.sub_const (F (boundary κ A B p q))).congr_of_eventuallyEq hr
  have dgl := (hlr.sub_const (F a)).congr_of_eventuallyEq hgl
  have dgr := (hrl.const_sub (F c)).congr_of_eventuallyEq hgr
  rw [neg_neg] at dl dgr
  have posL : 0 < flow κ f A B p q := div_pos hfL (gap_pos hκ hAB)
  have posR : 0 < flow κ f B C q r := div_pos hfR (gap_pos hκ hBC)
  refine ⟨dl, dc, dr, dgl, dgr, dl.deriv.symm ▸ posL, ?_, dr.deriv.symm ▸ posR, ?_⟩
  · rw [dc.deriv]
    linarith
  · rw [dgl.deriv, dgr.deriv, dc.deriv]
    ring

end Textbook.Diversion

namespace Textbook.Expenditure

open MathEconLib.RevealedPreference

variable {X : Type*} {T : ℕ}

/-- The through-observation comparisons can use any bundle space. -/
def Garp (cost : Fin T → X → ℝ) (x : Fin T → X) : Prop :=
  ∀ s t, Relation.ReflTransGen (fun i j => cost i (x j) ≤ cost i (x i)) s t →
    ¬ cost t (x s) < cost t (x t)

def Certificate (cost : Fin T → X → ℝ) (x : Fin T → X) (U lam : Fin T → ℝ) : Prop :=
  (∀ t, 0 < lam t) ∧ ∀ s t, U s ≤ U t + lam t * (cost t (x s) - cost t (x t))

/-- Encode each row of observed expenditures as a vector and each chosen
bundle as a coordinate vector. The resulting dot products reproduce every
comparison without a finite-dimensional assumption on X. -/
theorem garp_iff_certificate (cost : Fin T → X → ℝ) (x : Fin T → X) :
    Garp cost x ↔ ∃ U lam, Certificate cost x U lam := by
  let p : Fin T → Bundle T := fun i j => cost i (x j)
  let q : Fin T → Bundle T := fun j => Pi.single j 1
  have hd : DirectlyRevealedPreferred p q = (fun i j => cost i (x j) ≤ cost i (x i)) := by
    funext i j
    simp only [DirectlyRevealedPreferred, dot, q, dotProduct_single_one, p]
  simpa only [Garp, GraphGARP, RevealedPreferred, hd, StrictlyCheaperAt, Certificate,
    PositiveMultipliers, AfriatInequalities, globalAfriatSupport, q, dot, dotProduct_single_one, p]
    using graphGARP_iff_exists_afriatInequalities p q

variable [NeZero T]

def envelope (cost : Fin T → X → ℝ) (x : Fin T → X) (U lam : Fin T → ℝ) (y : X) : ℝ :=
  Finset.univ.inf' Finset.univ_nonempty (fun t => U t + lam t * (cost t y - cost t (x t)))

/-- Any certificate interpolates the observed utility levels and rationalizes
the choices on the original bundle space, including off-sample alternatives. -/
theorem envelope_rationalizes {cost : Fin T → X → ℝ} {x : Fin T → X} {U lam : Fin T → ℝ}
    (h : Certificate cost x U lam) (s : Fin T) :
    envelope cost x U lam (x s) = U s ∧
    ∀ y, cost s y ≤ cost s (x s) → envelope cost x U lam y ≤ envelope cost x U lam (x s) := by
  have hle (y : X) : envelope cost x U lam y ≤ U s + lam s * (cost s y - cost s (x s)) :=
    Finset.inf'_le _ (Finset.mem_univ s)
  have heq : envelope cost x U lam (x s) = U s := by
    refine le_antisymm (by simpa using hle (x s)) ?_
    exact Finset.le_inf' _ _ (fun t _ => h.2 s t)
  refine ⟨heq, fun y hy => ?_⟩
  rw [heq]
  exact (hle y).trans (add_le_of_nonpos_right
    (mul_nonpos_of_nonneg_of_nonpos (h.1 s).le (sub_nonpos.mpr hy)))

end Textbook.Expenditure
