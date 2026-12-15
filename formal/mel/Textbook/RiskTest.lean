import Textbook.RiskDemand

/-! Chapter 5. Revealed expected utility with a common Bernoulli utility. -/
namespace Textbook.Risk
open MathEconLib.RevealedPreference Set

/-- Two supporting lines order their slopes whenever the quantities differ. -/
theorem slope_order {u : ℝ → ℝ} {x y b c : ℝ} (hx : 0 < x) (hy : 0 < y)
    (hb : Supports u x b) (hc : Supports u y c) (h : y < x) : b ≤ c := by
  apply le_of_mul_le_mul_right _ (sub_pos.mpr h)
  linarith [hb y hy, hc x hx]

/-- Add supporting lines from right to left. At a tie, add the steeper
line last. The growth bound ensures that the new line leaves all previous
interpolation points in place. -/
private theorem insert_slopes {ι : Type*} (x b : ι → ℝ) (hb : ∀ i, 0 < b i)
    (ho : ∀ i j, x j < x i → b i ≤ b j) (s : Finset ι)
    (K : ℝ) (hK : 0 < K) (hmax : ∀ i ∈ s, b i ≤ K) :
    ∃ u : ℝ → ℝ, Continuous u ∧ StrictMono u ∧ ConcaveOn ℝ (Ioi 0) u ∧
      (∀ y z, y ≤ z → u z - u y ≤ K * (z - y)) ∧
      ∀ i ∈ s, Supports u (x i) (b i) := by
  classical
  induction s using Finset.strongInductionOn generalizing K with
  | _ s ih =>
    rcases s.eq_empty_or_nonempty with e|ne
    · subst s
      refine ⟨fun z => K * z, continuous_const.mul continuous_id,
        fun _ _ h => mul_lt_mul_of_pos_left h hK, ⟨convex_Ioi _, ?_⟩,
        fun y z _ => by simp [mul_sub], by simp⟩
      intro y _ z _ a c _ _ _
      simp only [smul_eq_mul]
      exact le_of_eq (by ring)
    obtain ⟨m,hm,lo⟩ := s.exists_min_image x ne
    let A := s.filter (fun i => x i = x m)
    have hA : A.Nonempty := ⟨m,Finset.mem_filter.mpr ⟨hm,rfl⟩⟩
    obtain ⟨i,hi,hbi⟩ := A.exists_max_image b hA
    obtain ⟨his,ei⟩ := Finset.mem_filter.mp hi
    have mx (j) (hj : j ∈ s.erase i) : b j ≤ b i := by
      have hs := Finset.mem_of_mem_erase hj
      rcases (lo j hs).eq_or_lt with h|h
      · exact hbi j (Finset.mem_filter.mpr ⟨hs,h.symm⟩)
      · exact ho j i (ei.symm ▸ h : x i < x j)
    obtain ⟨v,cv,iv,hv,bv,sv⟩ := ih _ (Finset.erase_ssubset his) _ (hb i) mx
    let f := fun z => v (x i) + b i * (z - x i)
    have cf : Continuous f := continuous_const.add (continuous_const.mul
      (continuous_id.sub continuous_const))
    have inc : StrictMono f := fun _ _ h =>
      add_lt_add_right (mul_lt_mul_of_pos_left (sub_lt_sub_right h _) (hb i)) _
    have hf : ConcaveOn ℝ (Ioi 0) f := by
      refine ⟨convex_Ioi _, ?_⟩
      intro y _ z _ a c _ _ hac
      simp only [smul_eq_mul,f]
      apply le_of_eq
      linear_combination (v (x i) - b i * x i) * hac
    have keep (j) (hj : j ∈ s) : min (v (x j)) (f (x j)) = v (x j) := by
      apply min_eq_left
      have h : x i ≤ x j := ei.symm ▸ lo j hj
      dsimp [f]
      linarith [bv _ _ h]
    refine ⟨fun z => min (v z) (f z), cv.min cf, ?_, hv.inf hf, ?_, ?_⟩
    · intro y z h
      exact lt_min ((min_le_left _ _).trans_lt (iv h)) ((min_le_right _ _).trans_lt (inc h))
    · intro y z h
      dsimp only
      have H := mul_le_mul_of_nonneg_right (hmax i his) (sub_nonneg.mpr h)
      rcases le_total (v y) (f y) with e|e
      · rw [min_eq_left e]
        linarith [min_le_left (v z) (f z), bv y z h]
      · rw [min_eq_right e]
        have hfz : f z - f y = b i * (z-y) := by dsimp [f]; ring
        linarith [min_le_right (v z) (f z)]
    · intro j hj y hy
      dsimp only
      rw [keep j hj]
      by_cases h : j = i
      · subst j
        exact sub_le_iff_le_add'.mpr (min_le_right _ _)
      · exact (sub_le_sub (min_le_left (v y) (f y)) le_rfl).trans
          (sv j (Finset.mem_erase.mpr ⟨h,hj⟩) y hy)

/-- A finite set of positive slopes need only be ordered at distinct
quantities. Equal observations can share a kink. -/
theorem interpolate_slopes {ι : Type*} [Finite ι] (x b : ι → ℝ)
    (hb : ∀ i, 0 < b i) (ho : ∀ i j, x j < x i → b i ≤ b j) :
    ∃ u : ℝ → ℝ, Continuous u ∧ StrictMono u ∧ ConcaveOn ℝ (Ioi 0) u ∧
      ∀ i, Supports u (x i) (b i) := by
  classical
  let := Fintype.ofFinite ι
  let K := 1 + ∑ i, b i
  have hK : 0 < K := add_pos_of_pos_of_nonneg one_pos
    (Finset.sum_nonneg fun i _ => (hb i).le)
  have bound (i) (hi : i ∈ Finset.univ) : b i ≤ K := by
    exact (Finset.single_le_sum (f := b) (fun j _ => (hb j).le) hi).trans
      (le_add_of_nonneg_left zero_le_one)
  obtain ⟨u,c,i,h,_,p⟩ := insert_slopes x b hb ho _ _ hK bound
  exact ⟨u,c,i,h,fun j => p j (Finset.mem_univ _)⟩

variable {n : ℕ} {T : Type*}

def Rationalizable (π : Bundle n) (D : Dataset n T) : Prop :=
  ∃ u : ℝ → ℝ, ContinuousOn u (Ioi 0) ∧ StrictMonoOn u (Ioi 0) ∧
    ConcaveOn ℝ (Ioi 0) u ∧ ∀ t, Optimal π u (D.price t) (expenditure D t (D.choice t)) (D.choice t)

/-- Finite-data characterization for strictly positive contingent plans.
The same probability weights apply at every observation. -/
theorem risk_data_iff [Finite T] [NeZero n] (D : Dataset n T)
    (hx : ∀ t i, 0 < D.choice t i) {π : Bundle n} (hπ : ∀ i, 0 < π i) :
    Rationalizable π D ↔
      ∃ (b : T → Bundle n) (l : T → ℝ), (∀ t, 0 < l t) ∧
        (∀ t i, 0 < b t i ∧ π i * b t i = l t * D.price t i) ∧
        ∀ t i r j, D.choice r j < D.choice t i → b t i ≤ b r j := by
  constructor
  · rintro ⟨u,_,hi,hc,ho⟩
    choose b l hl hs using fun t =>
      (optimal_support (D.price_pos t) hπ (hx t) hc hi (ho t)).2
    refine ⟨b,l,hl,fun t i => ⟨(hs t i).1,(hs t i).2.1⟩,fun t i r j =>
      slope_order (hx t i) (hx r j) (hs t i).2.2 (hs r j).2.2⟩
  · rintro ⟨b,l,hl,he,hm⟩
    obtain ⟨u,hu,hi,hc,hs⟩ := interpolate_slopes
      (fun a : T × Fin n => D.choice a.1 a.2) (fun a => b a.1 a.2)
      (fun a => (he a.1 a.2).1) (fun a c => hm a.1 a.2 c.1 c.2)
    exact ⟨u,hu.continuousOn,hi.strictMonoOn _,hc,fun t =>
      optimal_of_support (b := b t) hπ rfl (hl t) (fun i => (he t i).2)
        (fun i => hs (t,i))⟩

end Textbook.Risk
