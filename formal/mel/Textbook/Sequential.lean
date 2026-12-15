import MathEconLib.RevealedPreference.Basic
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.FiniteDimensional.Basic

/-!
# Sequential trade and contingent goods

Asset payoffs are units of a designated good in each state. The spot price of
that good converts a monetary shortfall to a physical claim. Full spanning lets
one linear replication rule serve all consumers, so portfolios can clear even
when there are redundant securities. The results condition on prices.
-/

noncomputable section

namespace Textbook.Sequential

open MathEconLib.RevealedPreference
open scoped Matrix

variable {S K L : ℕ} {I : Type*}
  {R : Matrix (Fin S) (Fin K) ℝ} {q : Bundle K} {ψ : Bundle S}

/-- Value of a portfolio at date zero equals the state value of its payoffs. -/
theorem value_identity (hq : q = Rᵀ *ᵥ ψ) (z : Bundle K) :
    dot q z = dot ψ (R *ᵥ z) := by
  unfold dot
  rw [hq, Matrix.mulVec_transpose, Matrix.dotProduct_mulVec]

/-- State deficits need only be covered. Full spanning is used exclusively
to implement the reverse implication by exact replication. -/
theorem deficit_projection (hR : Function.Surjective R.mulVec)
    (hq : q = Rᵀ *ᵥ ψ) (hψ : ∀ s, 0 < ψ s) (d : Bundle S) :
    (∃ z : Bundle K, dot q z ≤ 0 ∧ d ≤ R *ᵥ z) ↔ dot ψ d ≤ 0 := by
  constructor
  · rintro ⟨z, hz, hc⟩
    rw [value_identity hq z] at hz
    exact le_trans (Finset.sum_le_sum fun s _ =>
      mul_le_mul_of_nonneg_left (hc s) (hψ s).le) hz
  · intro hd
    obtain ⟨z, hz⟩ := hR d
    exact ⟨z, by rw [value_identity hq z, hz]; exact hd, hz.ge⟩

/-- A portfolio that costs at most zero and has nonnegative payoffs cannot
earn strictly positive proceeds at any date or in any state. -/
def NoArbitrage (R : Matrix (Fin S) (Fin K) ℝ) (q : Bundle K) : Prop :=
  ∀ z, 0 ≤ R *ᵥ z → dot q z ≤ 0 → R *ᵥ z = 0 ∧ dot q z = 0

/-- Price each state claim by a replicating portfolio. No arbitrage gives
the law of one price, so the choice of the right inverse does not matter. -/
theorem state_prices (hR : Function.Surjective R.mulVec) (hna : NoArbitrage R q) :
    ∃ ψ : Bundle S, (∀ s, 0 < ψ s) ∧ q = Rᵀ *ᵥ ψ := by
  obtain ⟨g, hg⟩ := R.mulVecLin.exists_rightInverse_of_surjective
    (LinearMap.range_eq_top.mpr hR)
  have hinv : Function.RightInverse g R.mulVecLin := LinearMap.ext_iff.mp hg
  let A := LinearMap.toMatrix' g
  have hA (d : Bundle S) : R *ᵥ (A *ᵥ d) = d := by
    unfold A
    rw [LinearMap.toMatrix'_mulVec]
    exact hinv d
  let a := Aᵀ *ᵥ q
  have ha (d : Bundle S) : dot a d = dot q (A *ᵥ d) := value_identity rfl d
  have hcost (b c : Bundle K) (he : R *ᵥ b = R *ᵥ c) : dot q b ≤ dot q c := by
    by_contra! h
    have hz : R *ᵥ (c - b) = 0 := by rw [Matrix.mulVec_sub, he, sub_self]
    have hn : dot q (c - b) < 0 := by rw [dot_sub]; exact sub_neg.mpr h
    exact hn.ne (hna _ hz.ge hn.le).2
  refine ⟨a, ?_, ?_⟩
  · intro s
    let d : Bundle S := Pi.single s 1
    have hd : 0 ≤ d := by
      intro j
      by_cases hj : j = s <;> simp [d, hj]
    by_contra! hc
    have hcheap : dot q (A *ᵥ d) ≤ 0 := by
      rw [← ha]
      simpa only [d, dot, dotProduct_single_one] using hc
    have hz := (hna (A *ᵥ d) (by rw [hA]; exact hd) hcheap).1
    rw [hA] at hz
    have hs := congrFun hz s
    simp [d] at hs
  · have hval (b : Bundle K) : dot q b = dot (Rᵀ *ᵥ a) b := by
      rw [value_identity (R := R) (ψ := a) rfl, ha]
      exact le_antisymm (hcost _ _ (hA _).symm) (hcost _ _ (hA _))
    funext k
    simpa only [dot, dotProduct_single_one] using hval (Pi.single k 1)

abbrev Plan (S L : ℕ) := Fin S → Bundle L

/-- Contingent prices in date-zero units. -/
def contingent (ψ : Bundle S) (p : Plan S L) (n : Fin L) : Plan S L :=
  fun s => (ψ s / p s n) • p s

def deficit (p : Plan S L) (n : Fin L) (e x : Plan S L) : Bundle S :=
  fun s => (dot (p s) (x s) - dot (p s) (e s)) / p s n

def ArrowBudget (a e x : Plan S L) : Prop :=
  (∀ s, Nonnegative (x s)) ∧ ∑ s, dot (a s) (x s) ≤ ∑ s, dot (a s) (e s)

def RadnerBudget (R : Matrix (Fin S) (Fin K) ℝ) (q : Bundle K)
    (p : Plan S L) (n : Fin L) (e x : Plan S L) (z : Bundle K) : Prop :=
  (∀ s, Nonnegative (x s)) ∧ dot q z ≤ 0 ∧
    ∀ s, dot (p s) (x s) ≤ dot (p s) (e s) + p s n * (R *ᵥ z) s

variable {p : Plan S L} {n : Fin L}

theorem deficit_value (ψ : Bundle S) (p : Plan S L) (n : Fin L) (e x : Plan S L) :
    dot ψ (deficit p n e x) =
      (∑ s, dot (contingent ψ p n s) (x s)) - ∑ s, dot (contingent ψ p n s) (e s) := by
  rw [← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro s _
  simp only [deficit, contingent, dot, smul_dotProduct, smul_eq_mul]
  ring

theorem spot_iff (hp : ∀ s, 0 < p s n) (e x : Plan S L) (d : Bundle S) :
    (∀ s, dot (p s) (x s) ≤ dot (p s) (e s) + p s n * d s) ↔ deficit p n e x ≤ d := by
  constructor
  · intro h s
    apply (div_le_iff₀ (hp s)).mpr
    rw [mul_comm]
    linarith [h s]
  · intro h s
    have hc := (div_le_iff₀ (hp s)).mp (h s)
    rw [mul_comm (d s)] at hc
    linarith

/-- The projection is equality of consumption budgets, including the orthant. -/
theorem budget_projection (hR : Function.Surjective R.mulVec)
    (hq : q = Rᵀ *ᵥ ψ) (hψ : ∀ s, 0 < ψ s) (hp : ∀ s, 0 < p s n)
    (e x : Plan S L) :
    (∃ z, RadnerBudget R q p n e x z) ↔ ArrowBudget (contingent ψ p n) e x := by
  simp only [RadnerBudget, spot_iff hp, ArrowBudget, exists_and_left,
    deficit_projection hR hq hψ, deficit_value, sub_nonpos]

/-- A single linear right inverse, applied to each consumer's deficit,
preserves the zero sum of claims without assuming unique replication. -/
theorem clearing_replication [Fintype I] (hR : Function.Surjective R.mulVec)
    (d : I → Bundle S) (hd : ∑ i, d i = 0) :
    ∃ z : I → Bundle K, (∑ i, z i) = 0 ∧ ∀ i, R *ᵥ z i = d i := by
  obtain ⟨g, hg⟩ := R.mulVecLin.exists_rightInverse_of_surjective
    (LinearMap.range_eq_top.mpr hR)
  have hinv : Function.RightInverse g R.mulVecLin := LinearMap.ext_iff.mp hg
  exact ⟨fun i => g (d i), by rw [← map_sum, hd, map_zero], fun i => hinv (d i)⟩

variable [Fintype I] {e x : I → Plan S L}

def GoodsClear (e x : I → Plan S L) : Prop :=
  ∀ s, ∑ i, x i s = ∑ i, e i s

theorem deficits_sum_zero (p : Plan S L) (n : Fin L) (hc : GoodsClear e x) :
    ∑ i, deficit p n (e i) (x i) = 0 := by
  funext s
  simp only [Finset.sum_apply, deficit, div_eq_mul_inv, ← Finset.sum_mul, Finset.sum_sub_distrib,
    dot, ← dotProduct_sum, hc s, sub_self, zero_mul, Pi.zero_apply]

/-- The utility comparison concerns consumption only. Portfolios are
unrestricted and every feasible portfolio is available in a deviation. -/
def ArrowEquilibrium (u : I → Plan S L → ℝ) (a : Plan S L) (e x : I → Plan S L) : Prop :=
  GoodsClear e x ∧ ∀ i, ArrowBudget a (e i) (x i) ∧
    ∀ y, ArrowBudget a (e i) y → u i y ≤ u i (x i)

def RadnerEquilibrium (u : I → Plan S L → ℝ) (R : Matrix (Fin S) (Fin K) ℝ)
    (q : Bundle K) (p : Plan S L) (n : Fin L) (e x : I → Plan S L) (z : I → Bundle K) : Prop :=
  GoodsClear e x ∧ (∑ i, z i) = 0 ∧ ∀ i, RadnerBudget R q p n (e i) (x i) (z i) ∧
    ∀ y b, RadnerBudget R q p n (e i) y b → u i y ≤ u i (x i)

/-- Allocation equivalence at given prices. The full row rank condition is
used to span claims. Positive state prices and the pricing identity are
explicit inputs. Neither strict monotonicity nor continuity is needed for
the comparison of maximizing sets. -/
theorem arrow_radner (hrank : R.rank = S)
    (hq : q = Rᵀ *ᵥ ψ) (hψ : ∀ s, 0 < ψ s) (hp : ∀ s ℓ, 0 < p s ℓ)
    (n : Fin L) (u : I → Plan S L → ℝ) (e x : I → Plan S L) :
    ArrowEquilibrium u (contingent ψ p n) e x ↔ ∃ z, RadnerEquilibrium u R q p n e x z := by
  have hR : Function.Surjective R.mulVec :=
    Matrix.mulVec_surjective_iff_rank_eq_card.mpr (by simpa using hrank)
  have hn : ∀ s, 0 < p s n := fun s => hp s n
  have hproj := budget_projection hR hq hψ hn
  constructor
  · rintro ⟨hc, hmax⟩
    obtain ⟨z, hzero, hz⟩ := clearing_replication hR
      (fun i => deficit p n (e i) (x i)) (deficits_sum_zero p n hc)
    refine ⟨z, hc, hzero, fun i => ⟨⟨(hmax i).1.1, ?_, ?_⟩, ?_⟩⟩
    · rw [value_identity hq, hz i, deficit_value]
      exact sub_nonpos.mpr (hmax i).1.2
    · exact (spot_iff hn _ _ _).mpr (hz i).ge
    · intro y b hb
      exact (hmax i).2 y ((hproj _ _).mp ⟨b, hb⟩)
  · rintro ⟨z, hc, _, hmax⟩
    refine ⟨hc, fun i => ⟨(hproj _ _).mp ⟨z i, (hmax i).1⟩, ?_⟩⟩
    intro y hy
    obtain ⟨b, hb⟩ := (hproj _ _).mpr hy
    exact (hmax i).2 y b hb

end Textbook.Sequential
