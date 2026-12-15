import Textbook.FixedPoints
import Textbook.CappedDemand
import Textbook.Truncation
import Textbook.FreeGoods
import Textbook.Markets
import Textbook.Ordinal
import Textbook.Hicksian

/-! Chapter 11 and Appendix B. Two ways to get the same price and demand
certificate. The price adjustment, boundary argument, removal of the cap
and market clearing are shared. -/
namespace Textbook.Exchange
open MathEconLib.RevealedPreference
variable {L : ℕ} {I : Type*} [Fintype I]
    {ω : I → Bundle L} {u : I → Utility L} {p : Bundle L} {x : I → Bundle L}

noncomputable def excessAt (ω x : I → Bundle L) : Bundle L := (∑ i, x i) - ∑ i, ω i

def Sample (u : I → Utility L) (ω : I → Bundle L) (B p : Bundle L) (x : I → Bundle L) :=
  ∀ i, x i ∈ capped (u i) (ω i) B p

def Clears (u : I → Utility L) (ω : I → Bundle L) (p : Bundle L) (x : I → Bundle L) :=
  InPriceSimplex p ∧ (∀ k, 0 < p k) ∧
  (∀ i, Marshallian (u i) p (dot p (ω i)) (x i)) ∧ (∑ i, x i) = ∑ i, ω i

theorem affordable {B : Bundle L} (sel : Sample u ω B p x) :
    dot p (excessAt ω x) ≤ 0 := by
  rw [excessAt, dot_sub, sub_nonpos]
  simp only [dot, dotProduct_sum]
  exact Finset.sum_le_sum fun i _ => (sel i).2.2.1

variable [NeZero L] [Nonempty I]

omit [NeZero L] in
theorem resources_pos (hw : ∀ i k, 0 < ω i k) (k : Fin L) : 0 < (∑ i, ω i) k := by
  rw [Finset.sum_apply]
  exact Finset.sum_pos (fun i _ => hw i k) Finset.univ_nonempty

/-- A feasible capped selection is already unrestricted. In particular, a
fixed point cannot leave any price at zero, even with nonunique demand. -/
theorem from_price_update (hw : ∀ i k, 0 < ω i k) (hu : ∀ i, Continuous (u i))
    (hm : ∀ i, StrictMonoOn (u i) {a | Nonnegative a})
    (hq : ∀ i, QuasiconcaveOn ℝ {a | Nonnegative a} (u i))
    (hp : InPriceSimplex p) (sel : Sample u ω ((2:ℝ) • ∑ i, ω i) p x)
    (fix : priceUpdate p (excessAt ω x) = p) : Clears u ω p x := by
  have hle : (∑ i, x i) ≤ ∑ i, ω i :=
    sub_nonpos.mp (show excessAt ω x ≤ 0 from priceUpdate_fixed_nonpos fix (affordable sel))
  have best (i : I) : Marshallian (u i) p (dot p (ω i)) (x i) := by
    have bound : x i ≤ ∑ j, ω j := le_trans
      (Finset.single_le_sum (f := x) (fun j _ => (show 0 ≤ x j from (sel j).1))
        (Finset.mem_univ i)) hle
    exact (remove_cap (resources_pos hw) bound (hu i).continuousOn (hq i)
      (orthant_lns (hm i)) (endowment_income_pos hp (hw i))
      (sel i).1 (sel i).2.2.1 (sel i).2.2.2).1
  obtain ⟨i⟩ := ‹Nonempty I›
  have pos := no_free_goods (hm i) (best i)
  have bal := (Markets.excess_budget_and_bound (u := u) (ω := ω) (z := excessAt ω x)
    (p := p) (fun j => orthant_lns (hm j)) ⟨x,best,rfl⟩).1
  exact ⟨hp,pos,best,sub_eq_zero.mp (priceUpdate_fixed_clears fix pos bal)⟩

/-- Convex preferences allow ties. Keep the chosen bundles in the state
instead of assuming the existence of a continuous selection. -/
theorem via_kakutani (hw : ∀ i k, 0 < ω i k) (hu : ∀ i, Continuous (u i))
    (hm : ∀ i, StrictMonoOn (u i) {a | Nonnegative a})
    (hq : ∀ i, QuasiconcaveOn ℝ {a | Nonnegative a} (u i)) :
    ∃ p x, Clears u ω p x := by
  let B := (2:ℝ) • ∑ i, ω i
  have hB : Nonnegative B := fun k => mul_nonneg (by norm_num) (resources_pos hw k).le
  let box : Set (I → Bundle L) := Set.Icc 0 (fun _ => B)
  let K := PriceDomain L ×ˢ box
  obtain ⟨ck,cv,a,ha⟩ := price_domain (L := L)
  have hK : IsCompact K := ck.prod isCompact_Icc
  have hcv : Convex ℝ K := cv.prod (convex_Icc _ _)
  have ne : K.Nonempty := ⟨(a,0),ha,le_rfl,fun _ => hB⟩
  let step : K → Bundle L := fun s => priceUpdate s.val.1 (excessAt ω s.val.2)
  let F : K → Set (Bundle L × (I → Bundle L)) :=
    fun s => {b | b.1 = step s ∧ Sample u ω B s.val.1 b.2}
  have cs : Continuous step := by
    have cz : Continuous (fun s : K => excessAt ω s.val.2) := by
      unfold excessAt
      fun_prop
    have cp : Continuous (fun s : K => s.val.1) := continuous_subtype_val.fst
    exact continuous_price_update cp cz
  have cg : closedGraph F := by
    let A := {z : K × (Bundle L × (I → Bundle L)) | z.2.1 = step z.1}
    let D (i : I) := {z : K × (Bundle L × (I → Bundle L)) |
      InPriceSimplex z.1.val.1 ∧ z.2.2 i ∈ capped (u i) (ω i) B z.1.val.1}
    have hD (i : I) : IsClosed (D i) := (capped_closed (hu i) (hw i) hB).preimage
      (show Continuous (fun z : K × (Bundle L × (I → Bundle L)) =>
        (z.1.val.1, z.2.2 i)) by fun_prop)
    have hA : IsClosed A := isClosed_eq continuous_snd.fst (cs.comp continuous_fst)
    have eq : {z : K × (Bundle L × (I → Bundle L)) | z.2 ∈ F z.1} = A ∩ ⋂ i, D i := by
      ext z
      exact ⟨fun h => ⟨h.1,Set.mem_iInter.mpr fun i => ⟨z.1.property.1,h.2 i⟩⟩,
        fun h => ⟨h.1,fun i => (Set.mem_iInter.mp h.2 i).2⟩⟩
    unfold closedGraph
    rw [eq]
    exact hA.inter (isClosed_iInter hD)
  have vals (s : K) : F s ⊆ K ∧ Convex ℝ (F s) ∧ (F s).Nonempty := by
    refine ⟨?_,?_,?_⟩
    · intro b hb
      exact ⟨hb.1.symm ▸ priceUpdate_inSimplex s.property.1 (excessAt ω s.val.2),
        fun i => (hb.2 i).1,fun i => (hb.2 i).2.1⟩
    · intro b hb d hd r t hr ht ht1
      refine ⟨?_,fun i => capped_convex (hq i) (hb.2 i) (hd.2 i) hr ht ht1⟩
      change r • b.1 + t • d.1 = step s
      rw [hb.1,hd.1,← add_smul,ht1,one_smul]
    · choose q hq' using fun i => capped_nonempty (hu i) (fun k => (hw i k).le)
        hB s.property.1.1
      exact ⟨(step s,q),rfl,hq'⟩
  obtain ⟨s,hf⟩ := kakutani_fixed_point K hcv hK ne F cg vals
  exact ⟨_,_,from_price_update hw hu hm hq s.property.1 hf.2 hf.1.symm⟩


/-- With strict preferences, work on prices alone. We derive continuity of
each unique selection before composing it with the price rule. -/
theorem via_brouwer (hw : ∀ i k, 0 < ω i k) (hu : ∀ i, Continuous (u i))
    (hm : ∀ i, StrictMonoOn (u i) {a | Nonnegative a})
    (hq : ∀ i, QuasiconcaveOn ℝ {a | Nonnegative a} (u i))
    (hs : ∀ i, Consumer.StrictPreferences (u i)) :
    ∃ p x, Clears u ω p x := by
  let B := (2:ℝ) • ∑ i, ω i
  have hB : Nonnegative B := fun k => mul_nonneg (by norm_num) (resources_pos hw k).le
  choose d hd using fun i (q : PriceDomain L) =>
    capped_nonempty (hu i) (fun k => (hw i k).le) hB q.property.1
  have dc (i : I) : Continuous (d i) := capped_continuous (hu i) (hw i) hB
    (hd i) (fun _ => capped_subsingleton (hs i))
  let z (q : PriceDomain L) := excessAt ω (fun i => d i q)
  have cz : Continuous z := (continuous_finsetSum _ (fun i _ => dc i)).sub continuous_const
  have sel (q : PriceDomain L) : Sample u ω B q.val (fun i => d i q) := fun i => hd i q
  obtain ⟨q,hfix,_⟩ := price_with_no_shortage z cz (fun q => affordable (sel q))
  exact ⟨_,_,from_price_update hw hu hm hq q.property (sel q) hfix⟩

abbrev Orthant (L : ℕ) := {x : Bundle L // Nonnegative x}

/-- The ordinal statement of the general existence theorem. Starting with
preferences, construct utilities once and translate optimality back at the end. -/
theorem exchange_existence (R : I → Orthant L → Orthant L → Prop)
    (hw : ∀ i k, 0 < ω i k)
    (hc : ∀ i x y, R i x y ∨ R i y x)
    (ht : ∀ i x y z, R i x y → R i y z → R i x z)
    (hu : ∀ i y, IsClosed {x | R i x y}) (hl : ∀ i y, IsClosed {x | R i y x})
    (hm : ∀ i (x y : Orthant L), StrictDominates x.val y.val → R i x y ∧ ¬ R i y x)
    (hv : ∀ i y, Convex ℝ (Subtype.val '' {x | R i x y})) :
    ∃ (p : Bundle L) (x : I → Orthant L), InPriceSimplex p ∧ (∀ k, 0 < p k) ∧
      (∀ i, dot p (x i).val ≤ dot p (ω i) ∧ ∀ y : Orthant L,
        dot p y.val ≤ dot p (ω i) → R i (x i) y) ∧
      (∑ i, (x i).val) = ∑ i, ω i := by
  choose f cf mf qf rep using fun i =>
    ordinalUtility (R i) (hc i) (ht i) (hu i) (hl i) (hm i) (hv i)
  obtain ⟨q,a,hq,pos,best,clear⟩ := via_kakutani hw cf mf qf
  refine ⟨q,fun i => ⟨a i,(best i).1⟩,hq,pos,fun i => ⟨(best i).2.1,?_⟩,clear⟩
  intro y hy
  exact (rep i _ _).mpr ((best i).2.2 _ y.property hy)

end Textbook.Exchange
