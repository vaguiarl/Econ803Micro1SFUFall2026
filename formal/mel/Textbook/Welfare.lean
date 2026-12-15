import Textbook.Technology
import Textbook.Truncation

/-! Chapter 11. Regard a weakly preferred consumption plan as an input.
A price supporting zero net slack supports every firm and every household.
Only the final conversion from cost minimization to demand needs cheaper
consumption. All preferences and continuity conditions live on the orthant. -/
namespace Textbook.Welfare
open MathEconLib.RevealedPreference Textbook.Technology
variable {L : ℕ} {I J : Type*} [Fintype I] [Fintype J]
    {u : I → Utility L} {Y : J → Set (Bundle L)} {ω p : Bundle L}
    {x : I → Bundle L} {y : J → Bundle L}

/-- No feasible weak improvement can give anyone a strict gain.
The aggregate endowment ω and production plans are in physical units. -/
def EfficientAt (u : I → Utility L) (Y : J → Set (Bundle L)) (ω : Bundle L)
    (x : I → Bundle L) : Prop :=
  ∀ (z : I → Bundle L) (b : J → Bundle L), (∀ j, b j ∈ Y j) →
    (∑ i, z i) ≤ ω + ∑ j, b j → (∀ i, Nonnegative (z i) ∧ u i (x i) ≤ u i (z i)) →
    ∀ i, u i (z i) ≤ u i (x i)

def Slack (A : I → Set (Bundle L)) (Y : J → Set (Bundle L)) (ω : Bundle L) :
    Set (Bundle L) :=
  {r | ∃ (z : I → Bundle L) (b : J → Bundle L), (∀ i, z i ∈ A i) ∧
    (∀ j, b j ∈ Y j) ∧ ω + (∑ j, b j) - (∑ i, z i) = r}

theorem slack_convex {A : I → Set (Bundle L)} (ha : ∀ i, Convex ℝ (A i))
    (hy : ∀ j, Convex ℝ (Y j)) (ω : Bundle L) : Convex ℝ (Slack A Y ω) := by
  rintro _ ⟨z,b,hz,hb,rfl⟩ _ ⟨w,d,hw,hd,rfl⟩ a c h₁ h₂ he
  refine ⟨fun i => a • z i + c • w i,fun j => a • b j + c • d j,
    fun i => ha i (hz i) (hw i) h₁ h₂ he,fun j => hy j (hb j) (hd j) h₁ h₂ he,?_⟩
  simp only [Finset.sum_add_distrib, ← Finset.smul_sum, smul_sub, smul_add]
  have h : a • ω + c • ω = ω := by rw [← add_smul,he,one_smul]
  conv_lhs => rw [← h]
  abel

/-- If every commodity has slack, one household can improve locally while
all other consumptions and all production plans remain fixed. -/
theorem no_slack [Nonempty I] (hn : ∀ i, LocallyNonsatiated (u i))
    (eff : EfficientAt u Y ω x) (z : I → Bundle L) (b : J → Bundle L)
    (hz : ∀ i, Nonnegative (z i) ∧ u i (x i) ≤ u i (z i)) (hb : ∀ j, b j ∈ Y j) :
    ¬ ∀ k, (∑ i, z i) k < (ω + ∑ j, b j) k := by
  classical
  intro room
  obtain ⟨i⟩ := ‹Nonempty I›
  let V := {a : Bundle L | ∀ k, (∑ t, Function.update z i a t) k < (ω + ∑ j, b j) k}
  have hop : IsOpen V := by
    simp only [V,Finset.sum_update_of_mem (Finset.mem_univ i),Set.ofPred_forall]
    exact isOpen_iInter_of_finite fun k =>
      isOpen_lt ((continuous_apply k).add continuous_const) continuous_const
  have home : z i ∈ V := by simpa [V] using room
  obtain ⟨a,ha,na,better⟩ := hn i (z i) (hz i).1 V hop home
  have h := eff (Function.update z i a) b hb (fun k => (ha k).le) (by
    intro t
    by_cases e : t = i
    · subst t; simpa using And.intro na ((hz i).2.trans better.le)
    · simpa [Function.update_of_ne e] using hz t) i
  rw [Function.update_self] at h
  exact better.not_ge (h.trans (hz i).2)

/-- Separate once. The same finite sum lemma gives firms' profit maximization
at p and households' expenditure minimization by valuing inputs at −p. -/
theorem common_support {A : I → Set (Bundle L)} (ha : ∀ i, Convex ℝ (A i))
    (hc : ∀ j, Convex ℝ (Y j)) (hx : ∀ i, x i ∈ A i) (hy : ∀ j, y j ∈ Y j)
    (clear : (∑ i, x i) = ω + ∑ j, y j)
    (room : ∀ (z : I → Bundle L) (b : J → Bundle L), (∀ i, z i ∈ A i) → (∀ j, b j ∈ Y j) →
      ¬ ∀ k, (∑ i, z i) k < (ω + ∑ j, b j) k) :
    ∃ p : Bundle L, p ≠ 0 ∧ Nonnegative p ∧ (∀ j, y j ∈ supply (Y j) p) ∧
      ∀ i, ∀ a ∈ A i, dot p (x i) ≤ dot p a := by
  have orig : (0 : Bundle L) ∈ Slack A Y ω := ⟨x,y,hx,hy,by rw [clear,sub_self]⟩
  have boundary : ∀ r ∈ Slack A Y ω, ¬ ∀ k, (0 : Bundle L) k < r k := by
    rintro _ ⟨z,b,hz,hb,rfl⟩ h
    exact room z b hz hb fun k => sub_pos.mp (h k)
  obtain ⟨p,nz,pos,_,maxim⟩ := supporting_price_weak (slack_convex ha hc ω) orig boundary
  have cost (z : I → Bundle L) (b : J → Bundle L) (hz : ∀ i, z i ∈ A i) (hb : ∀ j, b j ∈ Y j) :
      dot p ω + dot p (∑ j, b j) ≤ dot p (∑ i, z i) := by
    have h := maxim _ ⟨z,b,hz,hb,rfl⟩
    simpa only [dot,dotProduct_sub,dotProduct_add,dotProduct_zero,sub_nonpos] using h
  have val : dot p (∑ i, x i) = dot p ω + dot p (∑ j, y j) := by
    rw [clear]; exact dotProduct_add _ _ _
  refine ⟨p,nz,pos,?_,?_⟩
  · have ind := (profitAggregation p Y y hy).mp (by
      intro b hb
      exact le_of_add_le_add_left ((cost x b hx hb).trans_eq val))
    exact fun j => ⟨hy j,ind j⟩
  · have ind := (profitAggregation (-p) A x hx).mp (by
      intro z hz
      simpa only [dot,neg_dotProduct,neg_le_neg_iff] using val.trans_le (cost z y hz hy))
    intro i a h
    simpa only [dot,neg_dotProduct,neg_le_neg_iff] using ind i a h

/-- Weak support plus a cheaper bundle rules out a strictly preferred tie
in cost. With nonnegative prices the origin itself is then strictly cheaper. -/
theorem supported_demand {f : Utility L} {a : Bundle L}
    (hu : ContinuousOn f {z | Nonnegative z}) (hp : Nonnegative p)
    (hx : Hicksian f p (f a) a)
    (cheap : ∃ b, Nonnegative b ∧ dot p b < dot p a) :
    Marshallian f p (dot p a) a := by
  obtain ⟨b,hb,hcheap⟩ := cheap
  have income : 0 < dot p a := lt_of_le_of_lt
    (Finset.sum_nonneg fun i _ => mul_nonneg (hp i) (hb i)) hcheap
  refine ⟨hx.1,le_rfl,?_⟩
  intro z hz affordable
  by_contra! h
  obtain ⟨t,ht,small,better⟩ := contract_above_target hu hz h
  apply (hx.2.2 (t • z) (fun i => mul_nonneg ht.le (hz i)) better.le).not_gt
  rw [dot,dotProduct_smul,smul_eq_mul]
  exact (mul_le_mul_of_nonneg_left affordable ht.le).trans_lt
    (mul_lt_of_lt_one_left income small)

/-- Second welfare theorem. Exact feasibility, convex upper contours,
local nonsatiation and continuity suffice. Neither compact technologies
nor unique choices are necessary. The supporting inequality even covers
indifferent bundles. A finite economy may have no firms. -/
theorem second_welfare_with_transfers [Nonempty I] (hu : ∀ i, ContinuousOn (u i) {z | Nonnegative z})
    (hn : ∀ i, LocallyNonsatiated (u i))
    (hq : ∀ i, Convex ℝ {z | Nonnegative z ∧ u i (x i) ≤ u i z})
    (hc : ∀ j, Convex ℝ (Y j)) (hx : ∀ i, Nonnegative (x i)) (hy : ∀ j, y j ∈ Y j)
    (clear : (∑ i, x i) = ω + ∑ j, y j) (eff : EfficientAt u Y ω x) :
    ∃ (p : Bundle L) (w : I → ℝ), p ≠ 0 ∧ Nonnegative p ∧
      (∀ j, y j ∈ supply (Y j) p) ∧ (∑ i, x i) = ω + ∑ j, y j ∧
      (∀ i, w i = dot p (x i)) ∧ (∑ i, w i) = dot p ω + ∑ j, dot p (y j) ∧
      (∀ i a, Nonnegative a → u i (x i) ≤ u i a → w i ≤ dot p a) ∧
      ((∀ k, 0 < p k) → (∀ i, ∃ a, Nonnegative a ∧ dot p a < w i) →
        ∀ i, Marshallian (u i) p (w i) (x i)) := by
  obtain ⟨p,nz,hp,firm,least⟩ := common_support hq hc (fun i => ⟨hx i,le_rfl⟩) hy clear
    (no_slack hn eff)
  refine ⟨p,fun i => dot p (x i),nz,hp,firm,clear,fun i => rfl,?_,
    fun i a ha better => least i a ⟨ha,better⟩,fun _ cheap i =>
      supported_demand (hu i) hp ⟨hx i,le_rfl,fun z hz h => least i z ⟨hz,h⟩⟩ (cheap i)⟩
  simp only [dot,← dotProduct_sum,clear,dotProduct_add]

end Textbook.Welfare
