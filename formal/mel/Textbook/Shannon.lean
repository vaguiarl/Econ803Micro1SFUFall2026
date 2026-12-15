import MathEconLib.Probability.FinDist.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Chapter 7. With a fixed baseline distribution over actions, the
maximizer in each state is an exponential tilt. Updating the baseline to
the resulting marginal can only improve the objective. This argument
includes zero conditional probabilities. -/
namespace Textbook.Shannon
open MathEconLib.Probability Real
noncomputable section
variable {S A : Type*} [Fintype S] [Fintype A]

/-- The first distribution uses only actions available under the second. -/
def Uses (p b : FinDist A) : Prop := ∀ a, 0 < p.pmf a → 0 < b.pmf a

/-- Relative entropy on pairs satisfying `Uses`. -/
def entropy (p b : FinDist A) : ℝ :=
  ∑ a, p.pmf a * (log (p.pmf a) - log (b.pmf a))

private theorem entropy_term {x y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y)
    (h : 0 < x → 0 < y) :
    0 ≤ x * (log x - log y) - (x - y) ∧
      (x * (log x - log y) - (x - y) = 0 → x = y) := by
  rcases hx.eq_or_lt with e|xp
  · subst x
    simp [hy,eq_comm]
  have yp := h xp
  by_cases e : x = y
  · simp [e]
  have hlt := log_lt_sub_one_of_pos (div_pos yp xp)
    (fun e' => e ((div_eq_one_iff_eq xp.ne').mp e').symm)
  rw [log_div yp.ne' xp.ne'] at hlt
  have ht := mul_lt_mul_of_pos_right hlt xp
  rw [sub_mul,sub_mul,div_mul_cancel₀ _ xp.ne'] at ht
  have z : 0 < x * (log x - log y) - (x - y) := by linarith
  exact ⟨z.le, fun h0 => (z.ne' h0).elim⟩

/-- Gibbs' inequality with its equality case. -/
theorem gibbs {p b : FinDist A} (h : Uses p b) :
    0 ≤ entropy p b ∧ (entropy p b = 0 ↔ p = b) := by
  let d := fun a => p.pmf a * (log (p.pmf a) - log (b.pmf a)) - (p.pmf a - b.pmf a)
  have ht (a) := entropy_term (p.nonneg a) (b.nonneg a) (h a)
  have hd (a) (_ : a ∈ Finset.univ) : 0 ≤ d a := (ht a).1
  have eq : entropy p b = ∑ a, d a := by
    simp only [entropy, d, Finset.sum_sub_distrib, p.sum_one, b.sum_one, sub_self, sub_zero]
  refine ⟨eq.symm ▸ Finset.sum_nonneg hd, ⟨?_,?_⟩⟩
  · intro hz
    rw [eq] at hz
    exact FinDist.ext _ _ fun a =>
      (ht a).2 ((Finset.sum_eq_zero_iff_of_nonneg hd).mp hz a (Finset.mem_univ _))
  · rintro rfl
    simp [entropy]

variable (μ : FinDist S) (v : S → A → ℝ) (k : ℝ)

/-- The unconditional choice distribution, a finite mixture of the rows. -/
abbrev marginal (q : S → FinDist A) := FinDist.finMixture μ q

def value (q : S → FinDist A) :=
  (∑ s, ∑ a, μ.pmf s * (q s).pmf a * v s a) -
  k * ∑ s, ∑ a, μ.pmf s * (q s).pmf a * log ((q s).pmf a / (marginal μ q).pmf a)

def partition (b : FinDist A) (s : S) :=
  ∑ a, b.pmf a * exp (v s a / k)

omit [Fintype S] in
theorem partition_pos (b : FinDist A) (s : S) : 0 < partition v k b s := by
  obtain ⟨a,ha⟩ := b.exists_pmf_pos
  exact Finset.sum_pos' (fun j _ => mul_nonneg (b.nonneg j) (exp_pos _).le)
    ⟨a, Finset.mem_univ _, mul_pos ha (exp_pos _)⟩

def tilt (b : FinDist A) (s : S) : FinDist A :=
  ⟨fun a => b.pmf a * exp (v s a / k) / partition v k b s,
    fun a => div_nonneg (mul_nonneg (b.nonneg a) (exp_pos _).le) (partition_pos v k b s).le,
    by simp only [div_eq_mul_inv,← Finset.sum_mul]; exact mul_inv_cancel₀ (partition_pos v k b s).ne'⟩

def potential (b : FinDist A) := ∑ s, μ.pmf s * (k * log (partition v k b s))

private def score (b : FinDist A) (q : S → FinDist A) :=
  ∑ s, μ.pmf s * (∑ a, (q s).pmf a * (v s a - k *
    (log ((q s).pmf a) - log (b.pmf a))))

variable {μ k}

theorem row_uses_marginal (hμ : ∀ s, 0 < μ.pmf s) (q : S → FinDist A) (s : S) :
    Uses (q s) (marginal μ q) := by
  intro a ha
  rw [marginal,FinDist.finMixture_pmf]
  exact Finset.sum_pos' (fun j _ => mul_nonneg (μ.nonneg j) ((q j).nonneg a))
    ⟨s,Finset.mem_univ _,mul_pos (hμ s) ha⟩

private theorem value_score (hμ : ∀ s, 0 < μ.pmf s) (k : ℝ) (q : S → FinDist A) :
    value μ v k q = score μ v k (marginal μ q) q := by
  unfold value score
  rw [Finset.mul_sum,← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro s _
  rw [Finset.mul_sum,← Finset.sum_sub_distrib,Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro a _
  rcases ((q s).nonneg a).eq_or_lt with h|h
  · rw [← h]
    ring
  rw [log_div h.ne' (row_uses_marginal hμ q s a h).ne']
  ring

/-- Updating the baseline improves the objective by the discrepancy
between the actual and the proposed marginal distributions. -/
private theorem recenter (hμ : ∀ s, 0 < μ.pmf s) (k : ℝ) (q : S → FinDist A) (b : FinDist A) :
    value μ v k q - score μ v k b q = k * entropy (marginal μ q) b := by
  rw [value_score v hμ]
  unfold score entropy
  rw [← Finset.sum_sub_distrib, Finset.mul_sum]
  conv_rhs =>
    arg 2
    ext a
    rw [marginal, FinDist.finMixture_pmf, Finset.sum_mul, Finset.mul_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro s _
  rw [← mul_sub, ← Finset.sum_sub_distrib, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro a _
  rw [marginal, FinDist.finMixture_pmf]
  ring

omit [Fintype S] in
private theorem row_gap (hk : 0 < k) {p b : FinDist A} (h : Uses p b) (s : S) :
    k * log (partition v k b s) -
      (∑ a, p.pmf a * (v s a - k * (log (p.pmf a) - log (b.pmf a)))) =
      k * entropy p (tilt v k b s) := by
  have he : k * log (partition v k b s) =
      ∑ a, p.pmf a * (k * log (partition v k b s)) := by
    rw [← Finset.sum_mul,p.sum_one,one_mul]
  rw [he,← Finset.sum_sub_distrib,entropy,Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro a _
  rcases (p.nonneg a).eq_or_lt with e|hp
  · rw [← e]
    ring
  have hb := h a hp
  have e : log ((tilt v k b s).pmf a) =
      log (b.pmf a) + v s a / k - log (partition v k b s) := by
    change log (b.pmf a * exp (v s a / k) / partition v k b s) = _
    rw [log_div (mul_pos hb (exp_pos _)).ne' (partition_pos v k b s).ne',
      log_mul hb.ne' (exp_pos _).ne',log_exp]
  rw [e]
  field_simp
  ring

omit [Fintype S] in
private theorem tilt_support (k : ℝ) (b : FinDist A) (s : S) (a : A) :
    0 < (tilt v k b s).pmf a ↔ 0 < b.pmf a := by
  change 0 < b.pmf a * exp (v s a / k) / partition v k b s ↔ _
  rw [lt_div_iff₀ (partition_pos v k b s),zero_mul]
  exact ⟨fun h => pos_of_mul_pos_left h (exp_pos _).le,fun h => mul_pos h (exp_pos _)⟩

/-- For a fixed baseline, the tilted channel is the unique best response.
This includes the case in which the original channel has zeros. -/
private theorem score_bound (hμ : ∀ s, 0 < μ.pmf s) (hk : 0 < k)
    {b : FinDist A} {q : S → FinDist A} (h : ∀ s, Uses (q s) b) :
    score μ v k b q ≤ potential μ v k b ∧
      (score μ v k b q = potential μ v k b ↔ q = tilt v k b) := by
  let D := fun s => μ.pmf s * (k * entropy (q s) (tilt v k b s))
  have G (s) := gibbs (p := q s) (b := tilt v k b s)
    (fun a ha => (tilt_support v k b s a).mpr (h s a ha))
  have hd (s) (_ : s ∈ Finset.univ) : 0 ≤ D s :=
    mul_nonneg (hμ s).le (mul_nonneg hk.le (G s).1)
  have eq : potential μ v k b - score μ v k b q = ∑ s, D s := by
    unfold potential score
    rw [← Finset.sum_sub_distrib]
    apply Finset.sum_congr rfl
    intro s _
    rw [← mul_sub,row_gap v hk (h s)]
  refine ⟨sub_nonneg.mp (eq.symm ▸ Finset.sum_nonneg hd), ?_⟩
  rw [eq_comm,← sub_eq_zero,eq]
  constructor
  · intro hz
    funext s
    have e := (Finset.sum_eq_zero_iff_of_nonneg hd).mp hz s (Finset.mem_univ _)
    exact (G s).2.mp ((mul_eq_zero.mp ((mul_eq_zero.mp e).resolve_left
      (hμ s).ne')).resolve_left hk.ne')
  · intro he
    apply Finset.sum_eq_zero
    intro s _
    unfold D
    rw [(G s).2.mpr (congrFun he s),mul_zero,mul_zero]

/-- The actual objective is bounded by the log partition value of the
channel's own marginal, with equality exactly at a fixed point. -/
theorem value_bound (hμ : ∀ s, 0 < μ.pmf s) (hk : 0 < k) (q : S → FinDist A) :
    value μ v k q ≤ potential μ v k (marginal μ q) ∧
      (value μ v k q = potential μ v k (marginal μ q) ↔ q = tilt v k (marginal μ q)) := by
  rw [value_score v hμ]
  exact score_bound v hμ hk (row_uses_marginal hμ q)

/-- The tilted channel can attain at least the proposed baseline's log
partition value because the decision maker may update that baseline. -/
theorem tilt_improves (hμ : ∀ s, 0 < μ.pmf s) (hk : 0 < k) (b : FinDist A) :
    potential μ v k b ≤ value μ v k (tilt v k b) := by
  let q := tilt v k b
  have hu (s) : Uses (q s) b := fun a => (tilt_support v k b s a).mp
  have hm : Uses (marginal μ q) b := by
    intro a ha
    rw [marginal, FinDist.finMixture_pmf] at ha
    obtain ⟨s,_,hs⟩ := (Finset.sum_pos_iff_of_nonneg
      (fun j _ => mul_nonneg (μ.nonneg j) ((q j).nonneg a))).mp ha
    exact hu s a (pos_of_mul_pos_right hs (μ.nonneg s))
  rw [← (score_bound v hμ hk hu).2.mpr rfl]
  exact sub_nonneg.mp (by rw [recenter v hμ]; exact mul_nonneg hk.le (gibbs hm).1)

/-- The book's choice formula, imposed only for actions with positive
unconditional mass. The marginal is computed from the channel itself. -/
def Rule (μ : FinDist S) (v : S → A → ℝ) (k : ℝ) (q : S → FinDist A) : Prop :=
  ∀ a, 0 < (marginal μ q).pmf a → ∀ s,
    (q s).pmf a = (marginal μ q).pmf a * exp (v s a / k) /
      (∑ j, (marginal μ q).pmf j * exp (v s j / k))

private theorem rule_iff (hμ : ∀ s, 0 < μ.pmf s) (k : ℝ) (q : S → FinDist A) :
    Rule μ v k q ↔ q = tilt v k (marginal μ q) := by
  constructor
  · intro rule
    funext s
    apply FinDist.ext
    intro a
    by_cases h : 0 < (marginal μ q).pmf a
    · exact rule a h s
    · have l := le_of_not_gt (mt (row_uses_marginal hμ q s a) h)
      have r := le_of_not_gt (mt (tilt_support v k (marginal μ q) s a).mp h)
      exact (l.antisymm ((q s).nonneg a)).trans
        (r.antisymm ((tilt v k (marginal μ q) s).nonneg a)).symm
  · intro eq a _ s
    exact congrArg (fun r : FinDist A => r.pmf a) (congrFun eq s)

/-- Necessity among all channels, with no interiority hypothesis. -/
theorem shannon_necessity (hμ : ∀ s, 0 < μ.pmf s) (hk : 0 < k) (q : S → FinDist A)
    (opt : ∀ r, value μ v k r ≤ value μ v k q) : Rule μ v k q := by
  have h := value_bound v hμ hk q
  exact (rule_iff v hμ k q).mpr (h.2.mp (h.1.antisymm
    ((tilt_improves v hμ hk _).trans (opt _))))

/-- On the candidate's active actions the marginal equation normalizes
the weighted likelihood ratios. -/
private theorem normalization {q : S → FinDist A} (rule : Rule μ v k q)
    (a : A) (ha : 0 < (marginal μ q).pmf a) :
    ∑ s, μ.pmf s * (exp (v s a / k) / partition v k (marginal μ q) s) = 1 := by
  apply mul_left_cancel₀ ha.ne'
  rw [mul_one, Finset.mul_sum]
  conv_rhs => rw [marginal,FinDist.finMixture_pmf]
  apply Finset.sum_congr rfl
  intro s _
  rw [rule a ha s]
  unfold partition
  ring

private theorem potential_support (hk : 0 < k) {q : S → FinDist A}
    (rule : Rule μ v k q) {p : FinDist A} (h : Uses p (marginal μ q)) :
    potential μ v k p ≤ potential μ v k (marginal μ q) := by
  let b := marginal μ q
  have norm : (∑ s, μ.pmf s * (partition v k p s / partition v k b s)) = 1 := by
    have eq (s : S) : μ.pmf s * (partition v k p s / partition v k b s) =
        ∑ a, p.pmf a * (μ.pmf s * (exp (v s a / k) / partition v k b s)) := by
      unfold partition
      rw [div_eq_mul_inv,Finset.sum_mul,Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro a _
      ring
    simp_rw [eq]
    rw [Finset.sum_comm]
    refine Eq.trans ?_ p.sum_one
    apply Finset.sum_congr rfl
    intro a _
    rw [← Finset.mul_sum]
    rcases (p.nonneg a).eq_or_lt with e|e
    · rw [← e,zero_mul]
    · rw [normalization v rule a (h a e),mul_one]
  have bound (s : S) : μ.pmf s * (k * log (partition v k p s)) -
      μ.pmf s * (k * log (partition v k b s)) ≤
      k * (μ.pmf s * (partition v k p s / partition v k b s) - μ.pmf s) := by
    have hp := partition_pos v k p s
    have hb := partition_pos v k b s
    have hs := log_le_sub_one_of_pos (div_pos hp hb)
    rw [log_div hp.ne' hb.ne'] at hs
    linarith [mul_le_mul_of_nonneg_left hs (mul_nonneg (μ.nonneg s) hk.le)]
  have hb := Finset.sum_le_sum (s := Finset.univ) fun s _ => bound s
  rw [Finset.sum_sub_distrib,← Finset.mul_sum,Finset.sum_sub_distrib,
    norm,μ.sum_one,sub_self,mul_zero] at hb
  exact sub_nonpos.mp hb

/-- Sufficiency on the active support. Competitors may drop any of the
candidate's actions, including in individual states. -/
theorem shannon_sufficiency (hμ : ∀ s, 0 < μ.pmf s) (hk : 0 < k)
    {q : S → FinDist A} (rule : Rule μ v k q) (r : S → FinDist A)
    (use : Uses (marginal μ r) (marginal μ q)) : value μ v k r ≤ value μ v k q := by
  rw [(value_bound v hμ hk q).2.mpr ((rule_iff v hμ k q).mp rule)]
  exact (value_bound v hμ hk r).1.trans (potential_support v hk rule use)

end
end Textbook.Shannon
