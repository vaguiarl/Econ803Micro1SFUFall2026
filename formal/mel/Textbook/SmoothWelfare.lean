import Textbook.Welfare
import Textbook.Envelope
import Textbook.Tangents
import Mathlib.Tactic.LinearCombination

/-! Chapter 11. Separate attainable *directions* when an exchange box
requires exact balance. This argument only needs gradients at the allocation.
The tangent inequality turns the local prices into global budget support. -/
namespace Textbook.Welfare
open MathEconLib.RevealedPreference Textbook.Envelope Filter Topology
variable {L : ℕ} {I : Type*} [Fintype I] {u : I → Utility L} {x ω : I → Bundle L}

def ExactEfficient (u : I → Utility L) (x : I → Bundle L) : Prop :=
  ∀ z : I → Bundle L, (∀ i, Nonnegative (z i)) → (∑ i, z i) = ∑ i, x i →
    (∀ i, u i (x i) ≤ u i (z i)) → ∀ i, u i (z i) ≤ u i (x i)

private theorem feasible_uphill {a d : Bundle L} {f : Utility L}
    (hx : ∀ k, 0 < a k) (hd : DifferentiableAt ℝ f a)
    (gain : 0 < dot (gradient f a) d) :
    ∀ᶠ t : ℝ in 𝓝[>] 0, Nonnegative (a + t • d) ∧ f a < f (a + t • d) := by
  have inside : ∀ᶠ t : ℝ in 𝓝 0, ∀ k, 0 < (a + t • d) k := by
    apply eventually_all.mpr
    intro k
    have c : Continuous (fun t : ℝ => a k + t * d k) :=
      continuous_const.add (continuous_id.mul continuous_const)
    exact c.continuousAt.eventually (lt_mem_nhds (by simpa using hx k))
  rw [dot,dotProduct_comm] at gain
  have gd : 0 < fderiv ℝ f a d := by rw [← coordinates_dot]; exact gain
  have slope := (hd.hasFDerivAt.hasLineDerivAt d).tendsto_slope_zero_right
  filter_upwards [mem_nhdsWithin_of_mem_nhds inside,self_mem_nhdsWithin,
    slope.eventually (lt_mem_nhds gd)] with t inside' ht h
  refine ⟨fun k => (inside' k).le, ?_⟩
  change 0 < t at ht
  change 0 < t⁻¹ * (f (a + t • d) - f a) at h
  exact sub_pos.mp (pos_of_mul_pos_right h (inv_pos.mpr ht).le)

/-- A common halfspace has only one normal up to a positive factor. -/
theorem normal_ray {g p : Bundle L} (pos : ∀ k, 0 < g k) (nn : Nonnegative p) (nz : p ≠ 0)
    (hs : ∀ d, 0 ≤ dot g d → 0 ≤ dot p d) :
    ∃ r : ℝ, 0 < r ∧ g = r • p := by
  obtain ⟨j,hj⟩ : ∃ j, 0 < p j := by
    by_contra! hn
    exact nz (funext fun j => le_antisymm (hn j) (nn j))
  refine ⟨g j / p j,div_pos (pos j) hj,?_⟩
  funext k
  let d : Bundle L := g j • Pi.single k 1 - g k • Pi.single j 1
  have val (a : Bundle L) : dot a d = g j * a k - g k * a j := by
    simp [d,dot,dotProduct_sub,dotProduct_smul]
  have h : dot g d = 0 := by rw [val,mul_comm,sub_self]
  have lo := hs d h.ge
  have hi := hs (-d) (by simpa [dot,dotProduct_neg] using h.le)
  rw [show dot p (-d) = - dot p d from dotProduct_neg _ _,val] at hi
  rw [val] at lo
  change g k = g j / p j * p k
  rw [div_mul_eq_mul_div,eq_div_iff hj.ne']
  linarith

/-- Give every household the same share of any strictly positive surplus
of goods. For small steps, every consumer then strictly gains. -/
private theorem no_direction [Nonempty I] [NeZero L]
    (hx : ∀ i k, 0 < x i k) (hd : ∀ i, DifferentiableAt ℝ (u i) (x i))
    (hg : ∀ i k, 0 < gradient (u i) (x i) k) (eff : ExactEfficient u x)
    (d : I → Bundle L) (gain : ∀ i, 0 ≤ dot (gradient (u i) (x i)) (d i)) :
    ¬ ∀ k, (∑ i, d i) k < 0 := by
  intro slack
  let n := (Fintype.card I : ℝ)
  have hn : 0 < n := by unfold n; exact_mod_cast (Fintype.card_pos (α := I))
  let v := n⁻¹ • (-(∑ i, d i))
  have hv : ∀ k, 0 < v k := fun k => mul_pos (inv_pos.mpr hn) (neg_pos.mpr (slack k))
  let e := fun i => d i + v
  have sum : ∑ i, e i = 0 := by
    simp only [e,Finset.sum_add_distrib,Finset.sum_const,Finset.card_univ]
    rw [← Nat.cast_smul_eq_nsmul ℝ,show (Fintype.card I : ℝ) = n from rfl]
    simp [v,smul_inv_smul₀ hn.ne']
  have near : ∀ᶠ t : ℝ in 𝓝[>] 0, ∀ i,
      Nonnegative (x i + t • e i) ∧ u i (x i) < u i (x i + t • e i) := by
    apply eventually_all.mpr
    intro i
    apply feasible_uphill (hx i) (hd i)
    rw [show dot (gradient (u i) (x i)) (e i) = _ + _ from dotProduct_add _ (d i) v]
    exact add_pos_of_nonneg_of_pos (gain i)
      (Finset.sum_pos (fun k _ => mul_pos (hg i k) (hv k)) Finset.univ_nonempty)
  obtain ⟨t,ht⟩ := near.exists
  obtain ⟨i⟩ := ‹Nonempty I›
  exact (ht i).2.not_ge (eff _ (fun j => (ht j).1) (by
    rw [Finset.sum_add_distrib,← Finset.smul_sum,sum,smul_zero,add_zero])
    (fun j => (ht j).2.le) i)

/-- Interior second welfare theorem with balanced transfers, any finite
number of consumers, exact feasibility, and no monotonicity away from x. -/
theorem interior_support [Nonempty I] [NeZero L]
    (hc : ∀ i, ConcaveOn ℝ {z | Nonnegative z} (u i))
    (hx : ∀ i k, 0 < x i k) (hd : ∀ i, DifferentiableAt ℝ (u i) (x i))
    (hg : ∀ i k, 0 < gradient (u i) (x i) k) (eff : ExactEfficient u x)
    (balance : (∑ i, x i) = ∑ i, ω i) :
    ∃ (p : Bundle L) (μ : I → ℝ), (∀ k, 0 < p k) ∧ (∀ i, 0 < μ i) ∧
      (∀ i, gradient (u i) (x i) = μ i • p) ∧ (∑ i, dot p (x i - ω i)) = 0 ∧
      ∀ i, Marshallian (u i) p (dot p (ω i) + dot p (x i - ω i)) (x i) := by
  let g := fun i => gradient (u i) (x i)
  let A := fun i => {d | 0 ≤ dot (g i) d}
  have ca (i) : Convex ℝ (A i) := by
    intro z hz w hw a b ha hb _
    change 0 ≤ dot (g i) _
    rw [dot_add_smul]
    exact add_nonneg (mul_nonneg ha hz) (mul_nonneg hb hw)
  obtain ⟨p,nz,np,_,low⟩ := common_support (Y := fun _ : Empty => Set.univ)
    (x := fun _ => 0) (y := fun _ => 0) (ω := 0) ca (fun _ => convex_univ)
    (fun i => by simp [A,dot]) (fun _ => trivial) (by simp)
    (by intro d b h _; simpa using no_direction hx hd hg eff d h)
  choose μ pos eq using fun i => normal_ray (hg i) np nz (fun d h => by
    simpa [dot] using low i d h)
  refine ⟨p,μ,?_,pos,eq,?_,?_⟩
  · obtain ⟨i⟩ := ‹Nonempty I›
    intro k
    have h := hg i k
    rw [eq] at h
    exact pos_of_mul_pos_right h (pos i).le
  · simp only [dot,← dotProduct_sum,Finset.sum_sub_distrib,balance,sub_self,dotProduct_zero]
  · intro i
    rw [dot_sub,show dot p (ω i) + (dot p (x i) - dot p (ω i)) = dot p (x i) by abel]
    have nn : Nonnegative (x i) := fun k => (hx i k).le
    refine ⟨nn,le_rfl,?_⟩
    intro z hz hb
    have h := concave_tangent (hc i) (hd i).hasFDerivAt.hasFDerivWithinAt nn hz
    rw [← coordinates_dot] at h
    change u i z - u i (x i) ≤ dot (z - x i) (gradient (u i) (x i)) at h
    rw [eq i,dot,dotProduct_comm,
      smul_dotProduct,smul_eq_mul,dotProduct_sub] at h
    exact sub_nonpos.mp (h.trans (mul_nonpos_of_nonneg_of_nonpos (pos i).le (sub_nonpos.mpr hb)))

/-- A strictly increasing concave utility has positive marginal utilities
at an interior point. Any perceived price supporting it must lie on the
same ray as all other perceived prices. -/
theorem perceived_price_ray [Nonempty I] [NeZero L]
    (hc : ∀ i, ConcaveOn ℝ {z | Nonnegative z} (u i))
    (hi : ∀ i, StrictMonoOn (u i) {z | Nonnegative z})
    (hx : ∀ i k, 0 < x i k) (hd : ∀ i, DifferentiableAt ℝ (u i) (x i))
    (eff : ExactEfficient u x) :
    ∃ (q : Bundle L) (μ : I → ℝ), (∀ k, 0 < q k) ∧ (∀ i, 0 < μ i) ∧
      (∀ i, gradient (u i) (x i) = μ i • q) ∧
      ∀ (r : I → Bundle L) (l : I → ℝ), (∀ i, 0 < l i) →
        (∀ i, gradient (u i) (x i) = l i • r i) → ∀ i, r i = (μ i / l i) • q := by
  have hg (i k) : 0 < gradient (u i) (x i) k := by
    let e : Bundle L := Pi.single k 1
    have nn : Nonnegative (x i) := fun j => (hx i j).le
    have up : x i < x i + e := lt_add_of_pos_right _
      (lt_of_le_of_ne (Pi.single_nonneg.mpr zero_le_one) (by
        intro h; have := congrFun h k; simp [e] at this))
    have nz : Nonnegative (x i + e) := fun j => (nn j).trans (up.le j)
    have h := concave_tangent (hc i) (hd i).hasFDerivAt.hasFDerivWithinAt nn nz
    rw [add_sub_cancel_left] at h
    exact (sub_pos.mpr (hi i nn nz up)).trans_le h
  obtain ⟨q,μ,pq,pm,eq,_⟩ := interior_support hc hx hd hg eff (ω := x) rfl
  refine ⟨q,μ,pq,pm,eq,fun r l pl h i => ?_⟩
  rw [div_eq_inv_mul, mul_smul,← eq, h,inv_smul_smul₀ (pl i).ne']

end Textbook.Welfare
