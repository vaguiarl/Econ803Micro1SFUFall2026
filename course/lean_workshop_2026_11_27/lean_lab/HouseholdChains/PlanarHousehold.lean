import HouseholdChains.HouseholdGARP

/-!
# Two goods and positive prices

The planar induction adapts Victor Aguiar's proof that pairwise comparisons
imply GARP for two goods. It uses the budget relations from MathEconLib.
The final theorem applies this result to each member of the household.
-/
set_option autoImplicit false
namespace PlanarHousehold
open MathEconLib.RevealedPreference
noncomputable section
variable {ι : Type*} [Fintype ι] [Nonempty ι]
private def dotN (p x : Bundle 2) : ℝ := ∑ k, p k * x k
def PositivePrice (p : Bundle 2) : Prop := ∀ k, 0 < p k
abbrev DirectWeakRP (p x : ι → Bundle 2) := DirectlyRevealedPreferred p x
abbrev DirectStrictRP (p x : ι → Bundle 2) := StrictlyCheaperAt p x
def WGARP (p x : ι → Bundle 2) : Prop := ∀ t s, DirectWeakRP p x t s → ¬DirectStrictRP p x s t

/-- `between a b c` means that `b` lies in the closed interval with endpoints
`a` and `c`.  The disjunctive definition keeps all equality cases explicit. -/
private def between (a b c : ℝ) : Prop :=
  (a ≤ b ∧ b ≤ c) ∨ (c ≤ b ∧ b ≤ a)

private theorem between_symm {a b c : ℝ} :
    between a b c ↔ between c b a := by
  simp only [between]
  tauto

/-- A point between two real numbers is a convex combination of them. -/
private theorem between_exists_convexCombo {a b c : ℝ}
    (h : between a b c) :
    ∃ θ : ℝ, 0 ≤ θ ∧ θ ≤ 1 ∧ b = θ * a + (1 - θ) * c := by
  have hb : b ∈ Set.uIcc a c := by
    exact Set.mem_uIcc.mpr h
  have hbseg : b ∈ segment ℝ a c := by
    rw [segment_eq_uIcc]
    exact hb
  rcases hbseg with ⟨θ, μ, hθ, hμ, hsum, heq⟩
  refine ⟨θ, hθ, ?_, ?_⟩
  · linarith
  · have hμeq : μ = 1 - θ := by linarith
    simpa [hμeq, smul_eq_mul] using heq.symm

/-- A nonempty real-labelled list either stays on one side of a target or
has two adjacent entries which bracket the target. -/
private theorem list_sameSide_or_adjacent_between
    {α : Type*} (r : α → ℝ) (z : ℝ) :
    ∀ l : List α, l ≠ [] →
      (∀ a ∈ l, r a ≤ z) ∨
      (∀ a ∈ l, z ≤ r a) ∨
      ∃ left a b right,
        l = left ++ a :: b :: right ∧ between (r a) z (r b) := by
  intro l hl
  induction l with
  | nil => exact (hl rfl).elim
  | cons a tail ih =>
      cases tail with
      | nil =>
          rcases le_total (r a) z with haz | hza
          · left
            simpa using haz
          · right
            left
            simpa using hza
      | cons b rest =>
          rcases ih (by simp) with hlow | hhigh | hcross
          · by_cases ha : r a ≤ z
            · left
              intro u hu
              simp only [List.mem_cons] at hu
              rcases hu with rfl | hu
              · exact ha
              · exact hlow u (by simpa using hu)
            · right
              right
              refine ⟨[], a, b, rest, rfl, ?_⟩
              exact Or.inr ⟨hlow b (by simp), le_of_not_ge ha⟩
          · by_cases ha : z ≤ r a
            · right
              left
              intro u hu
              simp only [List.mem_cons] at hu
              rcases hu with rfl | hu
              · exact ha
              · exact hhigh u (by simpa using hu)
            · right
              right
              refine ⟨[], a, b, rest, rfl, ?_⟩
              exact Or.inl ⟨le_of_not_ge ha, hhigh b (by simp)⟩
          · right
            right
            rcases hcross with ⟨left, u, v, right, heq, huv⟩
            refine ⟨a :: left, u, v, right, ?_, huv⟩
            simp [heq]

/-- Applied to the list of all nodes before the terminal node, the preceding
lemma gives exactly the three cases in the Banerjee--Murphy induction:
the initial price lies between the penultimate and terminal prices, the
penultimate lies between the initial and terminal prices, or the terminal
price is bracketed by two adjacent earlier prices. -/
private theorem endpoint_or_adjacent_between
    {α : Type*} (r : α → ℝ) (a z : α) (middle : List α) :
    between (r (List.getLast (a :: middle) (by simp))) (r a) (r z) ∨
    between (r a) (r (List.getLast (a :: middle) (by simp))) (r z) ∨
    ∃ left u v right,
      a :: middle = left ++ u :: v :: right ∧
      between (r u) (r z) (r v) := by
  let j := List.getLast (a :: middle) (by simp)
  rcases list_sameSide_or_adjacent_between r (r z) (a :: middle) (by simp) with
    hlow | hhigh | hcross
  · have ha : r a ≤ r z := hlow a (by simp)
    have hj : r j ≤ r z := hlow j (List.getLast_mem _)
    rcases le_total (r a) (r j) with haj | hja
    · exact Or.inr <| Or.inl <| Or.inl ⟨haj, hj⟩
    · exact Or.inl <| Or.inl ⟨hja, ha⟩
  · have ha : r z ≤ r a := hhigh a (by simp)
    have hj : r z ≤ r j := hhigh j (List.getLast_mem _)
    rcases le_total (r a) (r j) with haj | hja
    · exact Or.inl <| Or.inr ⟨ha, haj⟩
    · exact Or.inr <| Or.inl <| Or.inr ⟨hj, hja⟩
  · exact Or.inr (Or.inr hcross)

/-- Relative price of good 1 after normalizing the price of good 2 to one. -/
private def priceSlope (p : ι → Bundle 2) (i : ι) : ℝ :=
  p i 0 / p i 1

/-- The expenditure difference between bundles `a` and `b`, evaluated at
the normalized price slope belonging to observation `i`. -/
private def planarGap (p : ι → Bundle 2) (x : ι → Bundle 2)
    (i a b : ι) : ℝ :=
  priceSlope p i * (x a 0 - x b 0) + (x a 1 - x b 1)

private theorem planarGap_self (p x : ι → Bundle 2) (i a : ι) :
    planarGap p x i a a = 0 := by
  simp [planarGap]

private theorem planarGap_add (p x : ι → Bundle 2) (i a b c : ι) :
    planarGap p x i a c = planarGap p x i a b + planarGap p x i b c := by
  simp only [planarGap]
  ring

private theorem planarGap_convexCombo
    (p x : ι → Bundle 2) (i j k a b : ι) (θ : ℝ)
    (hslope : priceSlope p i =
      θ * priceSlope p j + (1 - θ) * priceSlope p k) :
    planarGap p x i a b =
      θ * planarGap p x j a b + (1 - θ) * planarGap p x k a b := by
  simp only [planarGap]
  rw [hslope]
  ring

/-- Multiplication by the positive second price coordinate identifies the
normalized planar gap with the repository's dot product. -/
private theorem mul_planarGap_eq_dotN
    (p x : ι → Bundle 2) (i a b : ι)
    (hp : 0 < p i 1) :
    p i 1 * planarGap p x i a b =
      dotN (p i) (fun k ↦ x a k - x b k) := by
  simp only [planarGap, priceSlope, dotN, Fin.sum_univ_two]
  field_simp

/-- Direct revealed preference makes the source-normalized gap
nonnegative. -/
private theorem planarGap_nonneg_of_directRP
    (p x : ι → Bundle 2)
    (hp : ∀ i, PositivePrice (p i))
    {i j : ι} (hij : DirectlyRevealedPreferred p x i j) :
    0 ≤ planarGap p x i i j := by
  have hdot :
      0 ≤ dotN (p i) (fun k ↦ x i k - x j k) := by
    rw [show dotN (p i) (fun k ↦ x i k - x j k) =
        dotN (p i) (x i) - dotN (p i) (x j) by
      unfold dotN
      rw [← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro k _hk
      ring]
    exact sub_nonneg.mpr hij
  rw [← mul_planarGap_eq_dotN p x i i j (hp i 1)] at hdot
  exact nonneg_of_mul_nonneg_right hdot (hp i 1)

/-- WGARP supplies the reverse endpoint inequality for every directly
revealed pair. -/
private theorem planarGap_reverse_nonneg_of_directRP
    (p x : ι → Bundle 2)
    (hp : ∀ i, PositivePrice (p i))
    (hWGARP : WGARP p x)
    {i j : ι} (hij : DirectlyRevealedPreferred p x i j) :
    0 ≤ planarGap p x j i j := by
  have hweak : DirectWeakRP p x i j := by
    simpa [DirectlyRevealedPreferred, DirectWeakRP] using hij
  have hnstrict : ¬ DirectStrictRP p x j i := hWGARP i j hweak
  have hdot :
      0 ≤ dotN (p j) (fun k ↦ x i k - x j k) := by
    rw [show dotN (p j) (fun k ↦ x i k - x j k) =
        dotN (p j) (x i) - dotN (p j) (x j) by
      unfold dotN
      rw [← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro k _hk
      ring]
    exact sub_nonneg.mpr (le_of_not_gt hnstrict)
  rw [← mul_planarGap_eq_dotN p x j i j (hp j 1)] at hdot
  exact nonneg_of_mul_nonneg_right hdot (hp j 1)

/-- WGARP may be applied after a path calculation has established a new
direct affordability comparison, even when that comparison was not one of
the edges in the original path. -/
private theorem planarGap_reverse_nonneg
    (p x : ι → Bundle 2)
    (hp : ∀ i, PositivePrice (p i))
    (hWGARP : WGARP p x)
    (i j : ι) (hgap : 0 ≤ planarGap p x i i j) :
    0 ≤ planarGap p x j i j := by
  have hdot :
      0 ≤ dotN (p i) (fun k ↦ x i k - x j k) := by
    rw [← mul_planarGap_eq_dotN p x i i j (hp i 1)]
    exact mul_nonneg (hp i 1).le hgap
  have hij : DirectlyRevealedPreferred p x i j := by
    rw [show dotN (p i) (fun k ↦ x i k - x j k) =
        dotN (p i) (x i) - dotN (p i) (x j) by
      unfold dotN
      rw [← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro k _hk
      ring] at hdot
    exact sub_nonneg.mp hdot
  exact planarGap_reverse_nonneg_of_directRP p x hp hWGARP hij

private theorem isChain_append_singleton_edge
    {α : Type*} {R : α → α → Prop}
    (a : α) (middle : List α) (b : α)
    (hchain : (a :: middle ++ [b]).IsChain R) :
    R (List.getLast (a :: middle) (by simp)) b := by
  have hbridge := (List.isChain_append.mp hchain).2.2
  apply hbridge
  · rw [List.getLast?_eq_some_getLast (by simp)]
    simp
  · simp

private theorem convexCombo_right_nonneg
    {θ A B : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ ≤ 1)
    (hcombo : 0 ≤ θ * A + (1 - θ) * B) (hA : A < 0) :
    0 ≤ B := by
  by_contra hB
  have hB' : B < 0 := lt_of_not_ge hB
  by_cases hθ : θ = 0
  · subst θ
    have hBnonneg : 0 ≤ B := by simpa using hcombo
    exact (not_lt_of_ge hBnonneg hB').elim
  · have hθpos : 0 < θ := lt_of_le_of_ne hθ0 (Ne.symm hθ)
    have hfirst : θ * A < 0 := mul_neg_of_pos_of_neg hθpos hA
    have hsecond : (1 - θ) * B ≤ 0 :=
      mul_nonpos_of_nonneg_of_nonpos (sub_nonneg.mpr hθ1) hB'.le
    linarith

/-- **Planar path lemma.**  Under pairwise WGARP, every finite chain of
direct revealed-preference comparisons satisfies its GARP closing
inequality.  This is the full three-case relative-price induction. -/
private theorem planarGap_chain_nonneg
    (p x : ι → Bundle 2)
    (hp : ∀ i, PositivePrice (p i))
    (hWGARP : WGARP p x)
    {l : List ι} {a b : ι}
    (hhead : l.head? = some a)
    (hlast : l.getLast? = some b)
    (hchain : l.IsChain (DirectlyRevealedPreferred p x)) :
    0 ≤ planarGap p x b a b := by
  let P : ℕ → Prop := fun n ↦
    ∀ (l : List ι) (a b : ι),
      l.length = n →
      l.head? = some a →
      l.getLast? = some b →
      l.IsChain (DirectlyRevealedPreferred p x) →
      0 ≤ planarGap p x b a b
  have hP : ∀ n, P n := by
    intro n
    induction n using Nat.strong_induction_on with
    | h n ih =>
        intro l a b hlen hhead hlast hchain
        cases l with
        | nil => simp at hhead
        | cons first tail =>
            have hfirst : first = a := by simpa using hhead
            subst first
            rcases tail.eq_nil_or_concat with rfl | ⟨middle, last, rfl⟩
            ·
                have hab : a = b := by simpa using hlast
                subst b
                exact (planarGap_self p x a a).ge
            · simp only [List.concat_eq_append] at hlen hhead hlast hchain
              have hb : last = b := by
                have hlastLast :
                    (a :: middle ++ [last]).getLast? = some last := by
                  change ((a :: middle) ++ [last]).getLast? = some last
                  rw [List.getLast?_eq_some_getLast (by simp), List.getLast_concat]
                exact Option.some.inj (hlastLast.symm.trans hlast)
              subst last
              cases middle with
                | nil =>
                    have hab : DirectlyRevealedPreferred p x a b := by
                      simpa using hchain
                    exact planarGap_reverse_nonneg_of_directRP
                      p x hp hWGARP hab
                | cons c rest =>
                    let j : ι := List.getLast (a :: c :: rest) (by simp)
                    have hfull :
                        ((a :: c :: rest) ++ [b]).IsChain
                          (DirectlyRevealedPreferred p x) := by
                      simpa using hchain
                    have hprefix :
                        (a :: c :: rest).IsChain
                          (DirectlyRevealedPreferred p x) :=
                      hfull.left_of_append
                    have htail :
                        (c :: rest ++ [b]).IsChain
                          (DirectlyRevealedPreferred p x) := by
                      simpa using hfull.tail
                    have hfirstEdge : DirectlyRevealedPreferred p x a c := by
                      exact (List.isChain_cons_cons.mp hprefix).1
                    have hlastEdge : DirectlyRevealedPreferred p x j b := by
                      exact isChain_append_singleton_edge a (c :: rest) b hfull
                    have hprefixLen : (a :: c :: rest).length < n := by
                      simp only [List.length_cons, List.length_append] at hlen ⊢
                      omega
                    have htailLen : (c :: rest ++ [b]).length < n := by
                      simp only [List.length_cons, List.length_append] at hlen ⊢
                      omega
                    have hmiddleLen : (c :: rest).length < n := by
                      simp only [List.length_cons, List.length_append] at hlen ⊢
                      omega
                    have haj : 0 ≤ planarGap p x j a j := by
                      apply ih (a :: c :: rest).length hprefixLen
                        (a :: c :: rest) a j rfl
                      · simp
                      · simp [List.getLast?_eq_some_getLast, j]
                      · exact hprefix
                    have hcj : 0 ≤ planarGap p x j c j := by
                      apply ih (c :: rest).length hmiddleLen
                        (c :: rest) c j rfl
                      · simp
                      · simp [List.getLast?_eq_some_getLast, j, List.getLast_cons]
                      · exact hprefix.tail
                    have hcb : 0 ≤ planarGap p x b c b := by
                      apply ih (c :: rest ++ [b]).length htailLen
                        (c :: rest ++ [b]) c b rfl
                      · simp
                      · simp [List.getLast?_eq_some_getLast]
                      · exact htail
                    have hac : 0 ≤ planarGap p x a a c :=
                      planarGap_nonneg_of_directRP p x hp hfirstEdge
                    have hjb : 0 ≤ planarGap p x j j b :=
                      planarGap_nonneg_of_directRP p x hp hlastEdge
                    rcases endpoint_or_adjacent_between
                        (priceSlope p) a b (c :: rest) with
                      hcaseA | hcaseB | hcaseC
                    · rcases between_exists_convexCombo hcaseA with
                        ⟨θ, hθ0, hθ1, hslope⟩
                      have hjcb : 0 ≤ planarGap p x j c b := by
                        rw [planarGap_add p x j c j b]
                        exact add_nonneg hcj hjb
                      have hθc : 0 ≤ 1 - θ := sub_nonneg.mpr hθ1
                      have hcomb :
                          0 ≤ θ * planarGap p x j c b +
                            (1 - θ) * planarGap p x b c b :=
                        add_nonneg (mul_nonneg hθ0 hjcb) (mul_nonneg hθc hcb)
                      have hacb : 0 ≤ planarGap p x a c b := by
                        rw [planarGap_convexCombo p x a j b c b θ hslope]
                        exact hcomb
                      have haab : 0 ≤ planarGap p x a a b := by
                        rw [planarGap_add p x a a c b]
                        exact add_nonneg hac hacb
                      exact planarGap_reverse_nonneg p x hp hWGARP a b haab
                    · rcases between_exists_convexCombo hcaseB with
                        ⟨θ, hθ0, hθ1, hslope⟩
                      have hjab : 0 ≤ planarGap p x j a b := by
                        rw [planarGap_add p x j a j b]
                        exact add_nonneg haj hjb
                      have hcombo :
                          0 ≤ θ * planarGap p x a a b +
                            (1 - θ) * planarGap p x b a b := by
                        rw [← planarGap_convexCombo p x j a b a b θ hslope]
                        exact hjab
                      by_cases haa : 0 ≤ planarGap p x a a b
                      · exact planarGap_reverse_nonneg p x hp hWGARP a b haa
                      · exact convexCombo_right_nonneg hθ0 hθ1 hcombo
                          (lt_of_not_ge haa)
                    · rcases hcaseC with
                        ⟨left, u, v, right, hearlier, huvBetween⟩
                      have hprefix' :
                          (left ++ u :: v :: right).IsChain
                            (DirectlyRevealedPreferred p x) := by
                        simpa [hearlier] using hprefix
                      have hfull' :
                          ((left ++ u :: v :: right) ++ [b]).IsChain
                            (DirectlyRevealedPreferred p x) := by
                        simpa [hearlier] using hfull
                      have hpreU :
                          (left ++ [u]).IsChain
                            (DirectlyRevealedPreferred p x) := by
                        apply (show
                          ((left ++ [u]) ++ (v :: right)).IsChain
                            (DirectlyRevealedPreferred p x) by
                              simpa [List.append_assoc] using hprefix').left_of_append
                      have hpreV :
                          (left ++ [u, v]).IsChain
                            (DirectlyRevealedPreferred p x) := by
                        apply (show
                          ((left ++ [u, v]) ++ right).IsChain
                            (DirectlyRevealedPreferred p x) by
                              simpa [List.append_assoc] using hprefix').left_of_append
                      have huvChain :
                          (u :: v :: right).IsChain
                            (DirectlyRevealedPreferred p x) := by
                        apply (show
                          (left ++ (u :: v :: right)).IsChain
                            (DirectlyRevealedPreferred p x) by
                              simpa [List.append_assoc] using hprefix').right_of_append
                      have huv : DirectlyRevealedPreferred p x u v :=
                        (List.isChain_cons_cons.mp huvChain).1
                      have hsuffix :
                          (v :: right ++ [b]).IsChain
                            (DirectlyRevealedPreferred p x) := by
                        apply (show
                          ((left ++ [u]) ++ (v :: right ++ [b])).IsChain
                            (DirectlyRevealedPreferred p x) by
                              simpa [List.append_assoc] using hfull').right_of_append
                      have hheadU : (left ++ [u]).head? = some a := by
                        cases left with
                        | nil => simp_all
                        | cons d ds => simp_all
                      have hheadV : (left ++ [u, v]).head? = some a := by
                        cases left with
                        | nil => simp_all
                        | cons d ds => simp_all
                      have hlenEarlier := congrArg List.length hearlier
                      have hpreULen : (left ++ [u]).length < n := by
                        simp only [List.length_cons, List.length_append] at hlen hlenEarlier ⊢
                        omega
                      have hpreVLen : (left ++ [u, v]).length < n := by
                        simp only [List.length_cons, List.length_append] at hlen hlenEarlier ⊢
                        omega
                      have hsuffixLen : (v :: right ++ [b]).length < n := by
                        simp only [List.length_cons, List.length_append] at hlen hlenEarlier ⊢
                        omega
                      have hau : 0 ≤ planarGap p x u a u := by
                        apply ih (left ++ [u]).length hpreULen
                          (left ++ [u]) a u rfl hheadU
                        · simp
                        · exact hpreU
                      have hav : 0 ≤ planarGap p x v a v := by
                        apply ih (left ++ [u, v]).length hpreVLen
                          (left ++ [u, v]) a v rfl hheadV
                        · simp
                        · exact hpreV
                      have hvb : 0 ≤ planarGap p x b v b := by
                        apply ih (v :: right ++ [b]).length hsuffixLen
                          (v :: right ++ [b]) v b rfl
                        · simp
                        · simp [List.getLast?_eq_some_getLast]
                        · exact hsuffix
                      have huvGap : 0 ≤ planarGap p x u u v :=
                        planarGap_nonneg_of_directRP p x hp huv
                      rcases between_exists_convexCombo huvBetween with
                        ⟨θ, hθ0, hθ1, hslope⟩
                      have hauv : 0 ≤ planarGap p x u a v := by
                        rw [planarGap_add p x u a u v]
                        exact add_nonneg hau huvGap
                      have hθc : 0 ≤ 1 - θ := sub_nonneg.mpr hθ1
                      have hcomb :
                          0 ≤ θ * planarGap p x u a v +
                            (1 - θ) * planarGap p x v a v :=
                        add_nonneg (mul_nonneg hθ0 hauv) (mul_nonneg hθc hav)
                      have hbav : 0 ≤ planarGap p x b a v := by
                        rw [planarGap_convexCombo p x b u v a v θ hslope]
                        exact hcomb
                      rw [planarGap_add p x b a v b]
                      exact add_nonneg hbav hvb
  exact hP l.length l a b rfl hhead hlast hchain

/-- **Banerjee--Murphy theorem (two-good direction).**

For any finite dataset in two goods with strictly positive prices, WGARP
implies GARP.  The definitions are exactly the repository's `DirectRP`,
`RevealedPref`, `StrictlyCheaperAt`, and `WGARP`; no generic relation is
substituted for the economic inequalities. -/
theorem twoGoodWGARP_implies_GARP
    (p x : ι → Bundle 2)
    (hp : ∀ i, PositivePrice (p i))
    (hWGARP : WGARP p x) :
    GraphGARP p x := by
  intro i j hrevealed hstrict
  obtain ⟨l, hchain, hlast⟩ :=
    List.exists_isChain_cons_of_relationReflTransGen hrevealed
  have hlast? : (i :: l).getLast? = some j := by
    rw [List.getLast?_eq_some_getLast (by simp), hlast]
  have hgap : 0 ≤ planarGap p x j i j :=
    planarGap_chain_nonneg p x hp hWGARP (by simp) hlast? hchain
  have hdot :
      0 ≤ dotN (p j) (fun k ↦ x i k - x j k) := by
    rw [← mul_planarGap_eq_dotN p x j i j (hp j 1)]
    exact mul_nonneg (hp j 1).le hgap
  have hdot' : dotN (p j) (x j) ≤ dotN (p j) (x i) := by
    rw [show dotN (p j) (fun k ↦ x i k - x j k) =
        dotN (p j) (x i) - dotN (p j) (x j) by
      unfold dotN
      rw [← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro k _hk
      ring] at hdot
    exact sub_nonneg.mp hdot
  exact (not_lt_of_ge hdot') hstrict

/-- In two goods, WGARP and GARP are equivalent.  The reverse implication is
dimension-free and follows by viewing a direct comparison as a one-edge
revealed-preference path. -/
theorem twoGoodWGARP_iff_GARP
    (p x : ι → Bundle 2)
    (hp : ∀ i, PositivePrice (p i)) :
    WGARP p x ↔ GraphGARP p x := by
  constructor
  · exact twoGoodWGARP_implies_GARP p x hp
  · intro hGARP i j hweak hstrict
    have hdirect : DirectlyRevealedPreferred p x i j := by
      simpa [DirectlyRevealedPreferred, DirectWeakRP] using hweak
    have hrevealed : RevealedPreferred p x i j :=
      directlyRevealedPreferred_revealedPreferred p x hdirect
    have hcheaper : StrictlyCheaperAt p x j i := by
      simpa [StrictlyCheaperAt, DirectStrictRP] using hstrict
    exact hGARP i j hrevealed hcheaper


/-- One price split over all dates supports both planar, tie-aware pair tests
exactly when the course household admits a Lindahl-supported rationalization. -/
theorem pairwise_iff_supported (R : HouseholdGARP.RawObservations ι) :
    (∃ σ : HouseholdGARP.PositiveSplit R,
      WGARP (R.withSplit σ).memberA.price (R.withSplit σ).memberA.choice ∧
      WGARP (R.withSplit σ).memberB.price (R.withSplit σ).memberB.choice) ↔
    (∃ σ : HouseholdGARP.PositiveSplit R, HouseholdProofLab.EfficientRationalization (R.withSplit σ)) := by
  constructor
  · rintro ⟨σ, a, b⟩
    let H := R.withSplit σ
    exact ⟨σ, HouseholdGARP.efficient_of_member_garp H
      (twoGoodWGARP_implies_GARP _ _ H.memberA.price_pos a)
      (twoGoodWGARP_implies_GARP _ _ H.memberB.price_pos b)⟩
  · rintro ⟨σ, h⟩
    let H := R.withSplit σ
    obtain ⟨a,b⟩ := HouseholdGARP.member_garp_of_efficient H h
    exact ⟨σ, (twoGoodWGARP_iff_GARP _ _ H.memberA.price_pos).mpr a,
      (twoGoodWGARP_iff_GARP _ _ H.memberB.price_pos).mpr b⟩

end
end PlanarHousehold
