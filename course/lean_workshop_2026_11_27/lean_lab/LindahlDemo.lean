import HouseholdSupplied

/-!
Two members consume their own private numeraire and the same quantity of a
household public good. At a given date the two personal prices for that good
sum to its market price. The three steps below go from two Afriat certificates
to Pareto efficiency, then check both dates of the classroom example.
-/
set_option autoImplicit false
namespace LindahlDemo
open MathEconLib.RevealedPreference
noncomputable section

structure Allocation where
  a : ℝ
  b : ℝ
  q : ℝ

def bundle (c Q : ℝ) : Bundle 2 := ![c, Q]
def price (share : ℝ) : Bundle 2 := ![1, share]
def cost (P : ℝ) (x : Allocation) : ℝ := x.a + x.b + P * x.q

theorem personal_cost (share c Q : ℝ) :
    dot (price share) (bundle c Q) = c + share * Q := by
  simp [price, bundle, dot, dotProduct, Fin.sum_univ_two]

/-- Charge for the same shared quantity at two personal prices. -/
theorem add_personal_costs {pA pB P : ℝ} (split : pA + pB = P) (x : Allocation) :
    dot (price pA) (bundle x.a x.q) + dot (price pB) (bundle x.b x.q) = cost P x := by
  rw [personal_cost, personal_cost, ← split]
  unfold cost
  ring

def efficient (P : ℝ) (x : Allocation) (uA uB : Allocation → ℝ) : Prop :=
  0 ≤ x.a ∧ 0 ≤ x.b ∧ 0 ≤ x.q ∧
  ¬ ∃ y : Allocation, 0 ≤ y.a ∧ 0 ≤ y.b ∧ 0 ≤ y.q ∧ cost P y ≤ cost P x ∧
    uA x ≤ uA y ∧ uB x ≤ uB y ∧ (uA x < uA y ∨ uB x < uB y)

/-- A feasible strict Pareto improvement would increase this positive weighted sum. -/
theorem efficient_of_weighted_max {P a b : ℝ} {x : Allocation} {uA uB : Allocation → ℝ}
    (hx : 0 ≤ x.a ∧ 0 ≤ x.b ∧ 0 ≤ x.q) (ha : 0 < a) (hb : 0 < b)
    (hmax : ∀ y, cost P y ≤ cost P x → uA y / a + uB y / b ≤ uA x / a + uB x / b) :
    efficient P x uA uB := by
  refine ⟨hx.1, hx.2.1, hx.2.2, ?_⟩
  rintro ⟨y, _, _, _, hy, hA, hB, hstrict⟩
  have upper := hmax y hy
  have weakA := (div_le_div_iff_of_pos_right ha).2 hA
  have weakB := (div_le_div_iff_of_pos_right hb).2 hB
  rcases hstrict with better | better
  · have strictA := (div_lt_div_iff_of_pos_right ha).2 better
    linarith
  · have strictB := (div_lt_div_iff_of_pos_right hb).2 better
    linarith

variable {T : Type*} [Fintype T] [Nonempty T]

/-- Construct one stable utility function per member from their personal prices. -/
def utility (U lam share : T → ℝ) (privateUse : Allocation → ℝ)
    (data : T → Allocation) (y : Allocation) : ℝ :=
  globalAfriatUtility U lam (price ∘ share)
    (fun t => bundle (privateUse (data t)) (data t).q) (bundle (privateUse y) y.q)

/-- Normalize the two support inequalities by the positive multipliers and add. -/
theorem weighted_max {data : T → Allocation}
    {UA UB a b pA pB : T → ℝ} (t : T) (P : ℝ) (y : Allocation)
    (hA : AfriatInequalities UA a (price ∘ pA) (fun s => bundle (data s).a (data s).q))
    (hB : AfriatInequalities UB b (price ∘ pB) (fun s => bundle (data s).b (data s).q))
    (ha : 0 < a t) (hb : 0 < b t) (split : pA t + pB t = P)
    (budget : cost P y ≤ cost P (data t)) :
    utility UA a pA Allocation.a data y / a t + utility UB b pB Allocation.b data y / b t ≤
    utility UA a pA Allocation.a data (data t) / a t +
      utility UB b pB Allocation.b data (data t) / b t := by
  unfold utility
  rw [globalAfriatUtility_eq_observed _ _ _ _ hA t,
      globalAfriatUtility_eq_observed _ _ _ _ hB t]
  apply CollectiveAfriat.weighted_sum_bound ha hb
    (globalAfriatUtility_le_support _ _ _ _ t _) (globalAfriatUtility_le_support _ _ _ _ t _)
  simpa only [Function.comp_apply, add_personal_costs split] using budget

namespace Example
def data : Fin 2 → Allocation := ![⟨4,3,1⟩, ⟨4,3,3⟩]
def marketP : Fin 2 → ℝ := ![5,2]
def pA : Fin 2 → ℝ := ![3,1]
def pB : Fin 2 → ℝ := ![2,1]
def UA : Fin 2 → ℝ := ![7,11]
def UB : Fin 2 → ℝ := ![5,8]
def one : Fin 2 → ℝ := fun _ => 1

theorem price_split (t : Fin 2) : pA t + pB t = marketP t := by
  fin_cases t <;> norm_num [pA,pB,marketP]

theorem household_costs : cost (marketP 0) (data 0) = 12 ∧
    cost (marketP 1) (data 1) = 13 := by
  norm_num [cost,marketP,data]

theorem certificates :
    AfriatInequalities UA one (price ∘ pA) (fun t => bundle (data t).a (data t).q) ∧
    AfriatInequalities UB one (price ∘ pB) (fun t => bundle (data t).b (data t).q) := by
  constructor <;> intro s t <;> fin_cases s <;> fin_cases t <;>
    norm_num [globalAfriatSupport, Function.comp_apply, price, bundle, data, UA, UB, one, pA, pB]

theorem both_dates_efficient (t : Fin 2) :
    efficient (marketP t) (data t)
      (utility UA one pA Allocation.a data) (utility UB one pB Allocation.b data) := by
  apply efficient_of_weighted_max (a := one t) (b := one t)
  · fin_cases t <;> norm_num [data]
  · norm_num [one]
  · norm_num [one]
  · intro y budget
    exact weighted_max t _ y certificates.1 certificates.2 (by simp [one]) (by simp [one])
      (price_split t) budget

#print axioms both_dates_efficient
end Example
end
end LindahlDemo
