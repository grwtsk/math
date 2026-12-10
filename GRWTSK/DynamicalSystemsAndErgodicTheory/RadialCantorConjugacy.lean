import GRWTSK.DynamicalSystemsAndErgodicTheory.RadialCantorTopology
import Mathlib.Topology.MetricSpace.PiNat
import Mathlib.Topology.Homeomorph.Lemmas

/-!
# Binary itinerary conjugacy for the escape frontier of z² - 3

Authors: grwtsk contributors

Extension of issue #1869. The domain is the actual complex escape frontier,
not an abstract Cantor model. The sign itinerary uses the existing real
survivor classification and inverse-branch contraction. Finite prefixes
are realized by backward iteration of the fixed point beta. Compactness
and the cylinder basis then give infinite realization; the quantitative
prefix estimate gives uniqueness.

Verification status at submission: source candidate, Lean build and
kernel replay pending. No new axioms or admitted proofs are intended.
-/

namespace GRWTSK.Radial.CantorConjugacy

noncomputable section

open GRWTSK.Radial.CantorJulia GRWTSK.Radial.CantorTopology
open Set Filter Metric
open scoped Topology

abbrev Binary := ℕ → Bool
abbrev Frontier := ↥(frontier escapeBasin)

def shift (s : Binary) : Binary := fun n => s (n + 1)

def realItinerary (x : ℝ) (n : ℕ) : Bool :=
  if 0 ≤ realOrbit x n then true else false

theorem realItinerary_succ (x : ℝ) (n : ℕ) :
    realItinerary x (n + 1) = realItinerary (x ^ 2 - 3) n := by
  unfold realItinerary
  rw [realOrbit_succ_start]

theorem realOrbit_sign_gap {x : ℝ} (hx : RealSurvivor x) (n : ℕ) :
    realOrbit x n ≤ -alpha ∨ alpha ≤ realOrbit x n := by
  have h : realOrbit x n ^ 2 - 3 ∈ Icc (-beta) beta := hx (n + 1)
  rcases (real_preimage_interval (realOrbit x n)).mp h with h | h
  · exact Or.inl h.2
  · exact Or.inr h.1

theorem realOrbit_ne_zero {x : ℝ} (hx : RealSurvivor x) (n : ℕ) :
    realOrbit x n ≠ 0 := by
  intro h
  rcases realOrbit_sign_gap hx n with h' | h' <;>
    rw [h] at h' <;> linarith [alpha_gt_half]

def bitBranch (b : Bool) (y : ℝ) : ℝ :=
  branchAt (if b then 1 else -1) y

theorem bitBranch_first (b : Bool) (y : ℝ) (hy : y ∈ Icc (-beta) beta) :
    realItinerary (bitBranch b y) 0 = b := by
  cases b
  · have h := negativeBranch_mem y hy
    have hn : ¬ 0 ≤ negativeBranch y := by linarith [h.2, alpha_gt_half]
    norm_num [realItinerary, realOrbit, bitBranch, branchAt, hn]
  · have h := positiveBranch_mem y hy
    have hp : 0 ≤ positiveBranch y := by linarith [h.1, alpha_gt_half]
    norm_num [realItinerary, realOrbit, bitBranch, branchAt, hp]

theorem bitBranch_step (b : Bool) (y : ℝ) (hy : y ∈ Icc (-beta) beta) :
    bitBranch b y ^ 2 - 3 = y :=
  branchAt_right_inverse _ y hy

theorem bitBranch_survivor (b : Bool) {y : ℝ} (hy : RealSurvivor y) :
    RealSurvivor (bitBranch b y) :=
  branchAt_survivor _ hy

/-- Finite inverse-branch decoder, with the fixed point beta as terminal seed. -/
def prefixApprox : ℕ → Binary → ℝ
  | 0, _ => beta
  | n + 1, s => bitBranch (s 0) (prefixApprox n (shift s))

theorem prefixApprox_spec (n : ℕ) (s : Binary) :
    RealSurvivor (prefixApprox n s) ∧
      ∀ k < n, realItinerary (prefixApprox n s) k = s k := by
  induction n generalizing s with
  | zero =>
    refine ⟨realSurvivor_beta, ?_⟩
    intro k hk
    omega
  | succ n ih =>
    obtain ⟨hy, hp⟩ := ih (shift s)
    have hyI := realSurvivor_mem_interval hy
    have hstep := bitBranch_step (s 0) (prefixApprox n (shift s)) hyI
    change RealSurvivor (bitBranch (s 0) (prefixApprox n (shift s))) ∧
      ∀ k < n + 1, realItinerary (bitBranch (s 0) (prefixApprox n (shift s))) k = s k
    refine ⟨bitBranch_survivor _ hy, ?_⟩
    intro k hk
    cases k with
    | zero => exact bitBranch_first _ _ hyI
    | succ k =>
      rw [realItinerary_succ, hstep]
      exact hp k (by omega)

/-- Every finite binary word extends to the itinerary of a real survivor. -/
theorem exists_real_prefix (n : ℕ) (s : Binary) :
    ∃ x : ℝ, RealSurvivor x ∧ ∀ k < n, realItinerary x k = s k :=
  ⟨prefixApprox n s, prefixApprox_spec n s⟩

theorem branchAt_eq_of_first_bit {x y : ℝ}
    (h : realItinerary x 0 = realItinerary y 0) :
    branchAt x = branchAt y := by
  funext t
  by_cases hx : 0 ≤ x <;> by_cases hy : 0 ≤ y <;>
    simp [realItinerary, realOrbit, hx, hy] at h <;>
    simp [branchAt, hx, hy]

/-- Agreement on n symbols implies an explicit geometric error bound. -/
theorem real_prefix_bound (n : ℕ) {x y : ℝ}
    (hx : RealSurvivor x) (hy : RealSurvivor y)
    (hp : ∀ k < n, realItinerary x k = realItinerary y k) :
    |x - y| ≤ 2 * beta * contraction ^ n := by
  induction n generalizing x y with
  | zero =>
    have hxI := realSurvivor_mem_interval hx
    have hyI := realSurvivor_mem_interval hy
    simp only [pow_zero, mul_one]
    exact abs_le.mpr ⟨by linarith [hxI.1, hyI.2], by linarith [hxI.2, hyI.1]⟩
  | succ n ih =>
    have hbranch := branchAt_eq_of_first_bit (hp 0 (by omega))
    have hxq := realSurvivor_forward hx
    have hyq := realSurvivor_forward hy
    have ht : ∀ k < n, realItinerary (x ^ 2 - 3) k =
        realItinerary (y ^ 2 - 3) k := by
      intro k hk
      rw [← realItinerary_succ x k, ← realItinerary_succ y k]
      exact hp (k + 1) (by omega)
    have hd := ih hxq hyq ht
    have hby : branchAt x (y ^ 2 - 3) = y := by
      rw [hbranch, branchAt_left_inverse]
    have hc : 0 ≤ contraction := inverse_branch_contraction_constant.1.le
    calc
      |x - y| = |branchAt x (x ^ 2 - 3) - branchAt x (y ^ 2 - 3)| := by
        rw [branchAt_left_inverse, hby]
      _ ≤ contraction * |(x ^ 2 - 3) - (y ^ 2 - 3)| :=
        branchAt_lipschitz x _ _ (realSurvivor_mem_interval hxq)
          (realSurvivor_mem_interval hyq)
      _ ≤ contraction * (2 * beta * contraction ^ n) :=
        mul_le_mul_of_nonneg_left hd hc
      _ = 2 * beta * contraction ^ (n + 1) := by rw [pow_succ]; ring

theorem realItinerary_injective_on_survivors {x y : ℝ}
    (hx : RealSurvivor x) (hy : RealSurvivor y)
    (h : realItinerary x = realItinerary y) : x = y := by
  by_contra hne
  have hpos : 0 < |x - y| := abs_pos.mpr (sub_ne_zero.mpr hne)
  have hc : 0 ≤ contraction := inverse_branch_contraction_constant.1.le
  have hc1 : contraction < 1 := inverse_branch_contraction_constant.2
  have ht : Tendsto (fun n : ℕ => 2 * beta * contraction ^ n) atTop (𝓝 0) := by
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one hc hc1).const_mul (2 * beta)
  obtain ⟨n, hn⟩ := (ht.eventually (Iio_mem_nhds hpos)).exists
  exact (not_lt_of_ge (real_prefix_bound n hx hy (fun k _ => congrFun h k))) hn

theorem frontier_survivor (z : Frontier) : RealSurvivor z.val.re :=
  ((bounded_iff_real_survivor z.val).mp
    ((mem_frontier_escapeBasin_iff z.val).mp z.property)).2

theorem frontier_real_eq (z : Frontier) : (z.val.re : ℂ) = z.val := by
  have him := im_eq_zero_of_bounded z.val
    ((mem_frontier_escapeBasin_iff z.val).mp z.property)
  apply Complex.ext <;> simp [him]

def frontierPoint (x : ℝ) (hx : RealSurvivor x) : Frontier :=
  ⟨(x : ℂ), by
    rw [frontier_escapeBasin]
    exact (realSurvivor_iff_filledSet x).mp hx⟩

def itinerary (z : Frontier) : Binary := realItinerary z.val.re

def frontierMap (z : Frontier) : Frontier :=
  frontierPoint (z.val.re ^ 2 - 3) (realSurvivor_forward (frontier_survivor z))

theorem frontierMap_val (z : Frontier) :
    (frontierMap z).val = z.val ^ 2 - 3 := by
  change ((z.val.re ^ 2 - 3 : ℝ) : ℂ) = z.val ^ 2 - 3
  calc
    _ = (z.val.re : ℂ) ^ 2 - 3 := by push_cast <;> rfl
    _ = _ := by rw [frontier_real_eq z]

theorem itinerary_shift (z : Frontier) :
    itinerary (frontierMap z) = shift (itinerary z) := by
  funext n
  change realItinerary ((frontierMap z).val.re) n =
    realItinerary z.val.re (n + 1)
  have hr : (frontierMap z).val.re = z.val.re ^ 2 - 3 := by
    simp [frontierMap, frontierPoint]
  rw [hr, realItinerary_succ]

theorem itinerary_injective : Function.Injective itinerary := by
  intro x y h
  have hre : x.val.re = y.val.re :=
    realItinerary_injective_on_survivors (frontier_survivor x) (frontier_survivor y) h
  apply Subtype.ext
  calc
    x.val = (x.val.re : ℂ) := (frontier_real_eq x).symm
    _ = (y.val.re : ℂ) := by rw [hre]
    _ = y.val := frontier_real_eq y

theorem realOrbit_continuous (n : ℕ) : Continuous (fun x : ℝ => realOrbit x n) := by
  induction n with
  | zero => simpa only [realOrbit] using (continuous_id : Continuous (fun x : ℝ => x))
  | succ n ih => simpa only [realOrbit] using! (ih.pow 2).sub continuous_const

/-- Every itinerary coordinate is locally constant because no orbit meets zero. -/
theorem continuous_itinerary : Continuous itinerary := by
  apply continuous_pi
  intro n
  rw [continuous_iff_continuousAt]
  intro z
  let g : Frontier → ℝ := fun w => realOrbit w.val.re n
  have hg : Continuous g :=
    (realOrbit_continuous n).comp (Complex.continuous_re.comp continuous_subtype_val)
  have hn : g z ≠ 0 := realOrbit_ne_zero (frontier_survivor z) n
  by_cases h : 0 < g z
  · have he : ∀ᶠ w in 𝓝 z, 0 < g w :=
      hg.continuousAt (Ioi_mem_nhds h)
    have hc : ContinuousAt (fun _ : Frontier => true) z := continuousAt_const
    apply hc.congr
    filter_upwards [he] with w hw
    change 0 < realOrbit w.val.re n at hw
    change true = realItinerary w.val.re n
    simp [realItinerary, le_of_lt hw]
  · have hneg : g z < 0 := lt_of_le_of_ne (le_of_not_gt h) hn
    have he : ∀ᶠ w in 𝓝 z, g w < 0 :=
      hg.continuousAt (Iio_mem_nhds hneg)
    have hc : ContinuousAt (fun _ : Frontier => false) z := continuousAt_const
    apply hc.congr
    filter_upwards [he] with w hw
    change realOrbit w.val.re n < 0 at hw
    change false = realItinerary w.val.re n
    simp [realItinerary, not_le.mpr hw]

theorem isCompact_frontier : IsCompact (frontier escapeBasin) := by
  rw [frontier_escapeBasin]
  exact isCompact_filledSet

/-- Every infinite binary word is realized, by compactness and finite prefixes. -/
theorem itinerary_surjective : Function.Surjective itinerary := by
  letI : CompactSpace Frontier := isCompact_iff_compactSpace.mp isCompact_frontier
  have hclosed : IsClosed (range itinerary) := (isCompact_range continuous_itinerary).isClosed
  intro s
  have hmem : s ∈ range itinerary := by
    by_contra hn
    have hnot : s ∈ (range itinerary)ᶜ := hn
    obtain ⟨V, ⟨a, N, rfl⟩, hsV, hV⟩ :=
      (PiNat.isTopologicalBasis_cylinders (fun _ : ℕ => Bool)).mem_nhds_iff.mp
        (hclosed.isOpen_compl.mem_nhds hnot)
    obtain ⟨x, hx, hp⟩ := exists_real_prefix N a
    let z := frontierPoint x hx
    have hzV : itinerary z ∈ PiNat.cylinder a N := by
      intro k hk
      simpa [itinerary, z, frontierPoint] using hp k hk
    exact (hV hzV) ⟨z, rfl⟩
  exact hmem

def itineraryHomeomorph : Frontier ≃ₜ Binary := by
  letI : CompactSpace Frontier := isCompact_iff_compactSpace.mp isCompact_frontier
  let e : Frontier ≃ Binary :=
    Equiv.ofBijective itinerary ⟨itinerary_injective, itinerary_surjective⟩
  have he : Continuous e := continuous_itinerary
  exact he.homeoOfEquivCompactToT2

theorem itineraryHomeomorph_apply (z : Frontier) :
    itineraryHomeomorph z = itinerary z := rfl

/-- The decoder error is certified uniformly in the entire infinite tail. -/
theorem inverse_prefix_bound (s : Binary) (n : ℕ) :
    |(itineraryHomeomorph.symm s).val.re - prefixApprox n s| ≤
      2 * beta * contraction ^ n := by
  have hcode : itinerary (itineraryHomeomorph.symm s) = s := by
    rw [← itineraryHomeomorph_apply, Homeomorph.apply_symm_apply]
  have hp := prefixApprox_spec n s
  apply real_prefix_bound n (frontier_survivor _) hp.1
  intro k hk
  exact (congrFun hcode k).trans (hp.2 k hk).symm

/-- The actual escape frontier of z² - 3 is conjugate to the full
one-sided binary shift via its sign itinerary. -/
theorem binary_conjugacy :
    ∃ e : Frontier ≃ₜ Binary, ∀ z : Frontier,
      e (frontierMap z) = shift (e z) := by
  refine ⟨itineraryHomeomorph, fun z => ?_⟩
  simpa only [itineraryHomeomorph_apply] using itinerary_shift z

theorem binary_conjugacy_inverse (s : Binary) :
    frontierMap (itineraryHomeomorph.symm s) = itineraryHomeomorph.symm (shift s) := by
  apply itineraryHomeomorph.injective
  rw [Homeomorph.apply_symm_apply, itineraryHomeomorph_apply, itinerary_shift]
  rw [← itineraryHomeomorph_apply, Homeomorph.apply_symm_apply]

end

end GRWTSK.Radial.CantorConjugacy
