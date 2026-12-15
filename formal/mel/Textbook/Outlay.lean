import Textbook.Envelope

/-! Chapter 2. Compare nearby targets using two fixed budgets. No
single valued demand or differentiability hypothesis is needed. -/
namespace Textbook.Consumer
open Filter Topology MathEconLib.RevealedPreference Textbook.Envelope
variable {L : ℕ} {u : Utility L} {p q : Bundle L} {v t : ℝ}

theorem outlay_monotone (hu : ContinuousOn u {x | Nonnegative x})
    (hp : ∀ i, 0 < p i) (ht : (target u t).Nonempty) (pq : p ≤ q) (vt : v ≤ t) :
    outlay u p v ≤ outlay u q t := by
  obtain ⟨x,hx⟩ := (hicksian_existence hu (fun i => (hp i).trans_le (pq i)) ht).1
  rw [outlay_eq hx]
  exact (expenditure_le hp hx.1 (vt.trans hx.2.1)).trans
    (Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_right (pq i) (hx.1 i))

theorem outlay_strict (hu : ContinuousOn u {x | Nonnegative x})
    (hp : ∀ i, 0 < p i) (ht : (target u t).Nonempty) (hv : u 0 < v) (vt : v < t) :
    outlay u p v < outlay u p t := by
  obtain ⟨x,hx⟩ := (hicksian_existence hu hp ht).1
  obtain ⟨y,hy⟩ := (hicksian_existence (v := v) hu hp ⟨x,hx.1,vt.le.trans hx.2.1⟩).1
  obtain ⟨hm,eq⟩ := hicksian_to_marshallian hu hp hv hy
  rw [outlay_eq hy, outlay_eq hx]
  exact lt_of_not_ge fun h => vt.not_ge
    (hx.2.1.trans ((hm.2.2 x hx.1 h).trans_eq eq))

/-- Any proposed higher cost can already buy a strictly better bundle.
Any proposed lower cost falls short even allowing small price changes. -/
theorem continuous_outlay (hu : ContinuousOn u {x | Nonnegative x})
    (hn : LocallyNonsatiated u) (hp : ∀ i, 0 < p i) (ht : (target u v).Nonempty) :
    ContinuousAt (fun z : Bundle L × ℝ => outlay u z.1 z.2) (p,v) := by
  obtain ⟨x,hx⟩ := (hicksian_existence hu hp ht).1
  have pos : ∀ᶠ z : Bundle L × ℝ in 𝓝 (p,v), ∀ i, 0 < z.1 i :=
    eventually_all.mpr fun i =>
      (((continuous_apply i).comp continuous_fst).tendsto (p,v)).eventually (lt_mem_nhds (hp i))
  have improve (b : ℝ) (hb : outlay u p v < b) :
      ∀ᶠ z : Bundle L × ℝ in 𝓝 (p,v), (target u z.2).Nonempty ∧ outlay u z.1 z.2 < b := by
    rw [outlay_eq hx] at hb
    obtain ⟨y,hy,hy0,better⟩ := hn x hx.1 {a | dot p a < b}
      (isOpen_lt (continuous_dot p) continuous_const) hb
    have cy : Continuous (fun z : Bundle L × ℝ => dot z.1 y) :=
      continuous_fst.dotProduct continuous_const
    filter_upwards [pos, (cy.tendsto (p,v)).eventually (gt_mem_nhds (show dot p y < b from hy)),
      (continuous_snd.tendsto (p,v)).eventually (gt_mem_nhds (hx.2.1.trans_lt better))]
      with z hz cost good
    exact ⟨⟨y,hy0,good.le⟩,(expenditure_le hz hy0 good.le).trans_lt cost⟩
  refine tendsto_order.mpr ⟨?_,?_⟩
  · intro a ha
    change a < outlay u p v at ha
    have feasible := improve _ (lt_add_one (outlay u p v))
    rcases lt_or_ge a 0 with neg | nn
    · filter_upwards [pos,feasible] with z hz ht'
      obtain ⟨y,hy⟩ := (hicksian_existence hu hz ht'.1).1
      exact neg.trans_le ((show 0 ≤ dot z.1 y from
        Finset.sum_nonneg fun i _ => mul_nonneg (hz i).le (hy.1 i)).trans_eq (outlay_eq hy).symm)
    obtain ⟨b,ab,be⟩ := exists_between ha
    obtain ⟨c,ac,cb⟩ := exists_between ab
    have bp := nn.trans_lt ab
    obtain ⟨m,hm⟩ := (marshallian_existence hu hp bp.le).1
    have low : u m < v := lt_of_not_ge fun h =>
      be.not_ge ((expenditure_le hp hm.1 h).trans hm.2.1)
    have cmp : ∀ᶠ z : Bundle L × ℝ in 𝓝 (p,v), ∀ i, c * p i < b * z.1 i := by
      apply eventually_all.mpr
      intro i
      have ci : Continuous (fun z : Bundle L × ℝ => b * z.1 i) :=
        continuous_const.mul ((continuous_apply i).comp continuous_fst)
      exact (ci.tendsto _).eventually (lt_mem_nhds (mul_lt_mul_of_pos_right cb (hp i)))
    filter_upwards [pos,feasible,cmp,(continuous_snd.tendsto (p,v)).eventually (lt_mem_nhds low)]
      with z hz ht' hi lo
    obtain ⟨y,hy⟩ := (hicksian_existence hu hz ht'.1).1
    have price : b < dot p y := lt_of_not_ge fun h =>
      (lt_of_lt_of_le lo hy.2.1).not_ge (hm.2.2 y hy.1 h)
    change a < outlay u z.1 z.2
    rw [outlay_eq hy]
    apply lt_of_mul_lt_mul_left _ bp.le
    calc
      b * a < b * c := mul_lt_mul_of_pos_left ac bp
      _ = c * b := mul_comm _ _
      _ ≤ c * dot p y := mul_le_mul_of_nonneg_left price.le (nn.trans ac.le)
      _ ≤ b * dot z.1 y := by
        simp only [dot,dotProduct,Finset.mul_sum,← mul_assoc]
        exact Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_right (hi i).le (hy.1 i)
  · exact fun b hb => (improve b hb).mono fun _ h => h.2

end Textbook.Consumer
