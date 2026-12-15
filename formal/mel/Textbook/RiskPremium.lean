import Mathlib.Analysis.Calculus.Taylor
import Mathlib.Analysis.Calculus.DSlope
import Mathlib.Analysis.Calculus.ContDiff.RCLike
import Mathlib.Analysis.Calculus.InverseFunctionTheorem.Deriv
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! Chapter 5. The two Taylor expansions cancel the linear terms.
The divided difference of the local inverse is continuous even when the
lottery and the mean give exactly the same utility. -/
namespace Textbook.Risk
open Filter Topology Set Asymptotics
variable {x : ℝ} {u : ℝ → ℝ}

noncomputable def symmetricUtility (u : ℝ → ℝ) (x e : ℝ) : ℝ :=
  (u (x - e) + u (x + e)) / 2

noncomputable def symmetricCE (u : ℝ → ℝ) (s : Set ℝ) (x e : ℝ) : ℝ :=
  Function.invFunOn u s (symmetricUtility u x e)

private theorem right_shift (x : ℝ) : Tendsto (fun e : ℝ => x + e) (𝓝[>] 0) (𝓝 x) := by
  simpa using (tendsto_const_nhds (x := x)).add
    (tendsto_id'.mpr (nhdsWithin_le_nhds : 𝓝[>] (0 : ℝ) ≤ 𝓝 0))

private theorem left_shift (x : ℝ) : Tendsto (fun e : ℝ => x - e) (𝓝[>] 0) (𝓝 x) := by
  simpa using (tendsto_const_nhds (x := x)).sub
    (tendsto_id'.mpr (nhdsWithin_le_nhds : 𝓝[>] (0 : ℝ) ≤ 𝓝 0))

/-- The second-order coefficient of the expected utility change. -/
theorem symmetric_utility_limit (h : ContDiffAt ℝ 2 u x) :
    Tendsto (fun e => (symmetricUtility u x e - u x) / e^2)
      (𝓝[>] 0) (𝓝 (deriv (deriv u) x / 2)) := by
  obtain ⟨s,hs,hc⟩ := h.contDiffOn le_rfl (by simp)
  obtain ⟨r,hr,hr'⟩ := Metric.mem_nhds_iff.mp hs
  let B := Metric.ball x r
  have hx : x ∈ B := Metric.mem_ball_self hr
  have H := taylor_tendsto (n := 2) (convex_ball x r) hx (hc.mono hr')
  rw [nhdsWithin_eq_nhds.mpr (Metric.ball_mem_nhds _ hr)] at H
  have h1 : iteratedDerivWithin 1 u B x = deriv u x := by
    rw [iteratedDerivWithin_eq_iteratedDeriv Metric.isOpen_ball.uniqueDiffOn
      (h.of_le (by norm_num)) hx, iteratedDeriv_one]
  have h2 : iteratedDerivWithin 2 u B x = deriv (deriv u) x := by
    rw [iteratedDerivWithin_eq_iteratedDeriv Metric.isOpen_ball.uniqueDiffOn
      (by simpa using h) hx, iteratedDeriv_succ, iteratedDeriv_one]
  have taylor (z : ℝ) : taylorWithinEval u 2 B x z =
      u x + (z - x) * deriv u x + (z - x)^2 * deriv (deriv u) x / 2 := by
    rw [taylorWithinEval_succ, taylorWithinEval_succ, taylor_within_zero_eval, h1, h2]
    norm_num [smul_eq_mul]
    ring
  dsimp [B] at taylor
  have pair := ((H.comp (left_shift x)).add (H.comp (right_shift x))).div_const 2
  have shift := pair.add_const (deriv (deriv u) x / 2)
  simp only [zero_add,zero_div] at shift
  apply shift.congr'
  filter_upwards [self_mem_nhdsWithin] with e he
  have hp : 0 < e := he
  simp only [Function.comp_apply, smul_eq_mul, symmetricUtility, taylor,
    show x - e - x = -e by ring, show x + e - x = e by ring, neg_sq]
  field_simp
  ring

/-- The inverse lies in the chosen neighborhood for every small positive
spread. This proves the certainty-equivalent equation and the premium's
little-o expansion under only local regularity. -/
theorem local_risk_premium {s : Set ℝ} (hs : s ∈ 𝓝 x) (hi : StrictMonoOn u s)
    (h : ContDiffAt ℝ 2 u x) (hp : 0 < deriv u x) :
    (∀ᶠ e in 𝓝[>] 0, symmetricCE u s x e ∈ s ∧
      u (symmetricCE u s x e) = symmetricUtility u x e) ∧
    (fun e => (x - symmetricCE u s x e) -
      (-deriv (deriv u) x / (2 * deriv u x)) * e^2) =o[𝓝[>] 0] (fun e : ℝ => e^2) := by
  let g := Function.invFunOn u s
  have hg : ∀ᶠ z in 𝓝 x, g (u z) = z :=
    (eventually_mem_set.mpr hs).mono fun _ hz => hi.injOn.leftInvOn_invFunOn hz
  have gx : g (u x) = x := hg.self_of_nhds
  have hd := h.hasStrictDerivAt (by norm_num)
  have hg' := (hd.to_local_left_inverse hp.ne' hg).hasDerivAt
  have hm : Tendsto (symmetricUtility u x) (𝓝[>] 0) (𝓝 (u x)) := by
    have h0 := ((h.continuousAt.tendsto.comp (left_shift x)).add
      (h.continuousAt.tendsto.comp (right_shift x))).div_const 2
    rw [show (u x + u x) / 2 = u x by ring] at h0
    exact h0
  constructor
  · have image : u '' s ∈ 𝓝 (u x) := by
      rw [← hd.map_nhds_eq hp.ne']
      exact mem_map_iff_exists_image.mpr ⟨s,hs,Subset.rfl⟩
    filter_upwards [hm.eventually (eventually_mem_set.mpr image)] with e he
    exact ⟨Function.invFunOn_mem he, Function.invFunOn_eq he⟩
  · have slope := (continuousAt_dslope_same.mpr hg'.differentiableAt).tendsto.comp hm
    rw [dslope_same, hg'.deriv] at slope
    let c := -deriv (deriv u) x / (2 * deriv u x)
    have gain := ((symmetric_utility_limit h).mul slope).neg.sub_const c
    rw [show -(deriv (deriv u) x / 2 * (deriv u x)⁻¹) - c = 0 by
      dsimp [c]; ring] at gain
    apply isLittleO_of_tendsto'
    · filter_upwards [self_mem_nhdsWithin] with e he
      exact fun hz => False.elim ((pow_ne_zero 2 (ne_of_gt (show 0 < e from he))) hz)
    apply gain.congr'
    filter_upwards [self_mem_nhdsWithin] with e he
    have ep : 0 < e := he
    have hq := sub_smul_dslope g (u x) (symmetricUtility u x e)
    rw [smul_eq_mul,gx] at hq
    change -((symmetricUtility u x e - u x) / e ^ 2 *
      dslope g (u x) (symmetricUtility u x e)) - c =
        (x - g (symmetricUtility u x e) - c * e^2) / e^2
    rw [div_mul_eq_mul_div,hq]
    field_simp
    ring

end Textbook.Risk
