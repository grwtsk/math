/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilMomentBandTransfer
import Mathlib.Topology.MetricSpace.Pseudo.Basic

/-!
# Refinement and convergence of the actual one-node gamma approximants

The frequency variable `x` is squared angular frequency. The exact head and
the tail atoms are those of `WeilStieltjesWindowDefect` and
`WeilMomentBandTransfer`; no prime or pole term is changed here.

Removing the first atom from a compressed tail is a two-point Jensen
refinement. Its exact positive remainder proves monotonicity of the actual
one-node approximants. Tail summability proves pointwise and bounded-band
uniform convergence. These are scalar multiplier theorems. They do not
assert compactness, resolvent convergence, or positivity of an interval
operator without the separate analytic bridge.
-/

noncomputable section

open Filter
open scoped Topology

namespace GRWTSK.WeilStieltjesRefinement

open WeilStieltjesWindowDefect
open WeilMomentBandTransfer (gammaHead)

private theorem alpha_succ_shift (J i : ℕ) : alpha J (i + 1) = alpha (J + 1) i := by
  unfold alpha
  push_cast
  ring

private theorem weight_succ_shift (J i : ℕ) : weight J (i + 1) = weight (J + 1) i := by
  unfold weight
  rw [alpha_succ_shift]

private theorem node_succ_shift (J i : ℕ) : node J (i + 1) = node (J + 1) i := by
  unfold node
  rw [alpha_succ_shift]

private theorem alpha_reindex (J i : ℕ) : alpha J i = alpha 0 (i + J) := by
  unfold alpha
  push_cast
  ring

private theorem weight_reindex (J i : ℕ) : weight J i = weight 0 (i + J) :=
  congrArg (fun a : ℝ => (a ^ 3)⁻¹) (alpha_reindex J i)

private theorem node_reindex (J i : ℕ) : node J i = node 0 (i + J) :=
  congrArg (fun a : ℝ => (a ^ 2)⁻¹) (alpha_reindex J i)

private theorem weight_summable (J : ℕ) : Summable (weight J) := by
  by_cases hJ : 1 ≤ J
  · exact summable_weight hJ
  · have hzero : J = 0 := by omega
    subst J
    have hs : Summable (fun i : ℕ => weight 0 (i + 1)) := by
      simpa only [weight_succ_shift, Nat.zero_add] using
        (summable_weight (J := 1) (by decide))
    exact (summable_nat_add_iff 1).mp hs

private theorem first_summable (J : ℕ) :
    Summable (fun i => weight J i * node J i) := by
  by_cases hJ : 1 ≤ J
  · exact summable_first hJ
  · have hzero : J = 0 := by omega
    subst J
    have hs : Summable (fun i : ℕ => weight 0 (i + 1) * node 0 (i + 1)) := by
      simpa only [weight_succ_shift, node_succ_shift, Nat.zero_add] using
        (summable_first (J := 1) (by decide))
    exact (summable_nat_add_iff 1).mp hs

private theorem mass_positive (J : ℕ) : 0 < mass J :=
  (weight_summable J).tsum_pos (fun i => (weight_pos J i).le) 0 (weight_pos J 0)

private theorem mean_nonneg (J : ℕ) : 0 ≤ meanNode J := by
  unfold meanNode
  exact div_nonneg
    (tsum_nonneg fun i => mul_nonneg (weight_pos J i).le (node_pos J i).le)
    (mass_positive J).le

private theorem first_positive (J : ℕ) : 0 < firstMoment J :=
  (first_summable J).tsum_pos
    (fun i => mul_nonneg (weight_pos J i).le (node_pos J i).le) 0
    (mul_pos (weight_pos J 0) (node_pos J 0))

private theorem mean_positive (J : ℕ) : 0 < meanNode J :=
  div_pos (first_positive J) (mass_positive J)

/-- The first gamma atom and the remaining physical tail have their exact total mass. -/
theorem mass_split (J : ℕ) : mass J = weight J 0 + mass (J + 1) := by
  simpa only [mass, weight_succ_shift] using (weight_summable J).tsum_eq_zero_add

/-- The first moment is reindexed with the same atom and the same remainder. -/
theorem firstMoment_split (J : ℕ) :
    firstMoment J = weight J 0 * node J 0 + firstMoment (J + 1) := by
  simpa only [firstMoment, weight_succ_shift, node_succ_shift] using
    (first_summable J).tsum_eq_zero_add

private theorem mass_mul_mean (J : ℕ) : mass J * meanNode J = firstMoment J := by
  unfold meanNode
  field_simp [(mass_positive J).ne']

/-- The old mean is the weighted mean of the removed atom and the new tail mean. -/
theorem meanNode_split (J : ℕ) :
    meanNode J =
      (weight J 0 * node J 0 + mass (J + 1) * meanNode (J + 1)) /
        (weight J 0 + mass (J + 1)) := by
  rw [mass_mul_mean, ← firstMoment_split, ← mass_split]
  rfl

/-- Exact two-atom Jensen refinement. The hypotheses guarantee every denominator
is positive. The right-hand side displays the signed refinement remainder. -/
theorem two_atom_refinement {w W u v x : ℝ}
    (hw : 0 < w) (hW : 0 < W) (hu : 0 ≤ u) (hv : 0 ≤ v) (hx : 0 ≤ x) :
    2 * w * kernel x u + 2 * W * kernel x v -
        2 * (w + W) * kernel x ((w * u + W * v) / (w + W)) =
      (2 * w * W / (w + W)) * (u - v) ^ 2 * x ^ 3 /
        ((1 + x * u) * (1 + x * v) *
          (1 + x * ((w * u + W * v) / (w + W)))) := by
  have hmass : 0 < w + W := by positivity
  have hmean : 0 ≤ (w * u + W * v) / (w + W) := by positivity
  have hdu : 0 < 1 + x * u := by positivity
  have hdv : 0 < 1 + x * v := by positivity
  have hdm : 0 < 1 + x * ((w * u + W * v) / (w + W)) := by positivity
  unfold kernel
  field_simp [hmass.ne', hdu.ne', hdv.ne', hdm.ne']
  ring

/-- Splitting a positive two-atom measure can only raise the Jensen lower value. -/
theorem two_atom_refinement_nonneg {w W u v x : ℝ}
    (hw : 0 < w) (hW : 0 < W) (hu : 0 ≤ u) (hv : 0 ≤ v) (hx : 0 ≤ x) :
    2 * (w + W) * kernel x ((w * u + W * v) / (w + W)) ≤
      2 * w * kernel x u + 2 * W * kernel x v := by
  have he := two_atom_refinement hw hW hu hv hx
  have hmean : 0 ≤ (w * u + W * v) / (w + W) := by positivity
  have hr : 0 ≤
      (2 * w * W / (w + W)) * (u - v) ^ 2 * x ^ 3 /
        ((1 + x * u) * (1 + x * v) *
          (1 + x * ((w * u + W * v) / (w + W)))) := by positivity
  linarith

/-- The complete scalar gamma correction, before adding the shared contact constant. -/
def fullGamma (x : ℝ) : ℝ := gammaTail 0 x

/-- Exact gamma head followed by the actual one-node moment lower tail. -/
def lowerGamma (J : ℕ) (x : ℝ) : ℝ := gammaHead J x + compressedTail J x

private theorem gammaHead_succ (J : ℕ) (x : ℝ) :
    gammaHead (J + 1) x = gammaHead J x + 2 * weight J 0 * kernel x (node J 0) := by
  unfold gammaHead
  rw [Finset.sum_range_succ]
  have hw : weight J 0 = weight 0 J := by simpa using weight_reindex J 0
  have hu : node J 0 = node 0 J := by simpa using node_reindex J 0
  rw [hw, hu]

/-- Exact increment of the physical one-node family when the cutoff increases by one. -/
theorem lowerGamma_succ_sub (J : ℕ) {x : ℝ} (hx : 0 ≤ x) :
    lowerGamma (J + 1) x - lowerGamma J x =
      (2 * weight J 0 * mass (J + 1) / (weight J 0 + mass (J + 1))) *
        (node J 0 - meanNode (J + 1)) ^ 2 * x ^ 3 /
        ((1 + x * node J 0) * (1 + x * meanNode (J + 1)) *
          (1 + x * meanNode J)) := by
  have he := two_atom_refinement (weight_pos J 0) (mass_positive (J + 1))
    (node_pos J 0).le (mean_nonneg (J + 1)) hx
  rw [← meanNode_split J] at he
  unfold lowerGamma
  rw [gammaHead_succ]
  unfold compressedTail
  rw [mass_split J]
  linarith only [he]

/-- The actual lower gamma symbols increase with their cutoff. -/
theorem lowerGamma_monotone {x : ℝ} (hx : 0 ≤ x) :
    Monotone (fun J : ℕ => lowerGamma J x) := by
  apply monotone_nat_of_le_succ
  intro J
  apply sub_nonneg.mp
  rw [lowerGamma_succ_sub J hx]
  have hw := weight_pos J 0
  have hmass := mass_positive (J + 1)
  have hu := (node_pos J 0).le
  have hv := mean_nonneg (J + 1)
  have hm := mean_nonneg J
  positivity

private theorem gammaAtom_summable (J : ℕ) {x : ℝ} (hx : 0 ≤ x) :
    Summable (fun i => 2 * weight J i * kernel x (node J i)) := by
  apply Summable.of_nonneg_of_le
  · intro i
    exact mul_nonneg (by have := weight_pos J i; positivity)
      (kernel_nonneg hx (node_pos J i).le)
  · intro i
    exact mul_le_mul_of_nonneg_left (kernel_le_frequency hx (node_pos J i).le)
      (by have := weight_pos J i; positivity)
  · exact ((weight_summable J).mul_left 2).mul_right x

/-- The finite exact head and the reindexed exact tail sum to the same full symbol. -/
theorem gammaHead_add_gammaTail (J : ℕ) {x : ℝ} (hx : 0 ≤ x) :
    gammaHead J x + gammaTail J x = fullGamma x := by
  have he := (gammaAtom_summable 0 hx).sum_add_tsum_nat_add J
  have htail :
      (∑' i : ℕ, 2 * weight 0 (i + J) * kernel x (node 0 (i + J))) = gammaTail J x := by
    apply tsum_congr
    intro i
    rw [← weight_reindex J i, ← node_reindex J i]
  rw [htail] at he
  exact he

/-- The exact-minus-lower error is precisely the previously proved Jensen tail defect. -/
theorem fullGamma_sub_lowerGamma (J : ℕ) {x : ℝ} (hx : 0 ≤ x) :
    fullGamma x - lowerGamma J x = gammaTail J x - compressedTail J x := by
  rw [← gammaHead_add_gammaTail J hx, lowerGamma]
  ring

/-- Both bounds concern the same actual cutoff, rather than an unrelated lower symbol. -/
theorem lowerGamma_sandwich {J : ℕ} (hJ : 1 ≤ J) {x : ℝ} (hx : 0 ≤ x) :
    gammaHead J x ≤ lowerGamma J x ∧ lowerGamma J x ≤ fullGamma x := by
  constructor
  · have hc : 0 ≤ compressedTail J x := by
      unfold compressedTail
      exact mul_nonneg (by have := mass_positive J; positivity)
        (kernel_nonneg hx (mean_nonneg J))
    unfold lowerGamma
    linarith
  · apply sub_nonneg.mp
    rw [fullGamma_sub_lowerGamma J hx, gammaTail_sub_compressed hJ hx]
    exact tsum_nonneg fun i => atomDefect_nonneg (weight_pos J i).le
      (node_pos J i).le hx

private theorem gammaTail_le_frequency (J : ℕ) {x : ℝ} (hx : 0 ≤ x) :
    gammaTail J x ≤ 2 * mass J * x := by
  have he := (gammaAtom_summable J hx).tsum_le_tsum
    (fun i => mul_le_mul_of_nonneg_left (kernel_le_frequency hx (node_pos J i).le)
      (by have := weight_pos J i; positivity : 0 ≤ 2 * weight J i))
    (((weight_summable J).mul_left 2).mul_right x)
  simpa only [gammaTail, tsum_mul_right, tsum_mul_left, mass] using he

/-- A uniform bounded-band error bound. Its coefficient is an actual summable tail. -/
theorem fullGamma_sub_lowerGamma_le {J : ℕ} (hJ : 1 ≤ J)
    {x X : ℝ} (hx : 0 ≤ x) (hxX : x ≤ X) :
    0 ≤ fullGamma x - lowerGamma J x ∧
      fullGamma x - lowerGamma J x ≤ 2 * mass J * X := by
  refine ⟨sub_nonneg.mpr (lowerGamma_sandwich hJ hx).2, ?_⟩
  rw [fullGamma_sub_lowerGamma J hx]
  have hc : 0 ≤ compressedTail J x := by
    unfold compressedTail
    exact mul_nonneg (by have := mass_positive J; positivity)
      (kernel_nonneg hx (mean_nonneg J))
  have hm : 0 ≤ 2 * mass J := by have := mass_positive J; positivity
  calc
    gammaTail J x - compressedTail J x ≤ gammaTail J x := sub_le_self _ hc
    _ ≤ 2 * mass J * x := gammaTail_le_frequency J hx
    _ ≤ 2 * mass J * X := mul_le_mul_of_nonneg_left hxX hm

/-- The remaining third-moment mass tends to zero as the physical cutoff diverges. -/
theorem mass_tendsto_zero : Tendsto mass atTop (𝓝 0) := by
  have he (J : ℕ) : mass J = ∑' i : ℕ, weight 0 (i + J) :=
    tsum_congr fun i => weight_reindex J i
  simpa only [← he] using (tendsto_sum_nat_add (weight 0))

/-- The remaining fifth moment tends to zero under the same actual reindexing. -/
theorem firstMoment_tendsto_zero : Tendsto firstMoment atTop (𝓝 0) := by
  have he (J : ℕ) : firstMoment J =
      ∑' i : ℕ, weight 0 (i + J) * node 0 (i + J) := by
    apply tsum_congr
    intro i
    rw [weight_reindex J i, node_reindex J i]
  simpa only [← he] using
    (tendsto_sum_nat_add (fun i : ℕ => weight 0 i * node 0 i))

/-- Pointwise convergence of the actual lower symbols to the complete gamma multiplier. -/
theorem lowerGamma_tendsto {x : ℝ} (hx : 0 ≤ x) :
    Tendsto (fun J : ℕ => lowerGamma J x) atTop (𝓝 (fullGamma x)) := by
  have hb : Tendsto (fun J : ℕ => 2 * mass J * x) atTop (𝓝 0) := by
    simpa using ((tendsto_const_nhds (x := (2 : ℝ))).mul mass_tendsto_zero).mul_const x
  have hnonneg : ∀ᶠ J : ℕ in atTop, 0 ≤ fullGamma x - lowerGamma J x :=
    (eventually_ge_atTop 1).mono fun J hJ => (fullGamma_sub_lowerGamma_le hJ hx le_rfl).1
  have hbound : ∀ᶠ J : ℕ in atTop,
      fullGamma x - lowerGamma J x ≤ 2 * mass J * x :=
    (eventually_ge_atTop 1).mono fun J hJ => (fullGamma_sub_lowerGamma_le hJ hx le_rfl).2
  have hg := squeeze_zero' hnonneg hbound hb
  simpa only [sub_sub_cancel, sub_zero] using
    (tendsto_const_nhds (x := fullGamma x)).sub hg

/-- Uniform convergence on every bounded interval of squared angular frequencies. -/
theorem lowerGamma_tendstoUniformlyOn (X : ℝ) :
    TendstoUniformlyOn lowerGamma fullGamma atTop (Set.Icc 0 X) := by
  apply Metric.tendstoUniformlyOn_iff.mpr
  intro ε hε
  have hb : Tendsto (fun J : ℕ => 2 * mass J * X) atTop (𝓝 0) := by
    simpa using ((tendsto_const_nhds (x := (2 : ℝ))).mul mass_tendsto_zero).mul_const X
  have hsmall : ∀ᶠ J : ℕ in atTop, 2 * mass J * X < ε :=
    (tendsto_order.mp hb).2 ε hε
  filter_upwards [eventually_ge_atTop 1, hsmall] with J hJ hsmall
  intro x hx
  obtain ⟨hn, he⟩ := fullGamma_sub_lowerGamma_le hJ hx.1 hx.2
  rw [Real.dist_eq, abs_of_nonneg hn]
  exact he.trans_lt hsmall

/-- The seventh-moment estimate at an arbitrary cutoff. This is the same
remainder bound used by the existing fixed-cutoff transfer theorem. -/
theorem fullGamma_sub_lowerGamma_le_seventh {J : ℕ} (hJ : 1 ≤ J)
    {x : ℝ} (hx : 0 ≤ x) :
    fullGamma x - lowerGamma J x ≤
      2 * x ^ 3 * (1 / (alpha J 0) ^ 7 + 1 / (12 * (alpha J 0) ^ 6)) := by
  rw [fullGamma_sub_lowerGamma J hx]
  have hgap := WeilMomentBandTransfer.tail_gap_le_seventh hJ hx
  have hnodes (i : ℕ) : weight J i * (node J i) ^ 2 =
      1 / (alpha J 0 + 2 * i) ^ 7 := by
    have he : alpha J i = alpha J 0 + 2 * i := by unfold alpha; simp; ring
    unfold weight node
    rw [he]
    field_simp [show alpha J 0 + 2 * (i : ℝ) ≠ 0 by unfold alpha; positivity]
  simp_rw [hnodes] at hgap
  exact hgap.trans (mul_le_mul_of_nonneg_left
    (WeilMomentBandTransfer.seventh_moment_bound (b := alpha J 0)
      (by unfold alpha; positivity)) (by positivity))

/-- The existing cutoff-100000 lower symbol is the corresponding member of this family,
with exactly its existing contact normalization. -/
theorem lowerArch_eq_lowerGamma (t : ℝ) :
    WeilMomentBandTransfer.lowerArch t =
      lowerGamma 100000 (t ^ 2) - WeilMomentBandTransfer.normalization := rfl

/-- The existing cutoff-100000 exact symbol is the complete gamma multiplier,
with exactly its existing contact normalization. -/
theorem exactArch_eq_fullGamma (t : ℝ) :
    WeilMomentBandTransfer.exactArch t =
      fullGamma (t ^ 2) - WeilMomentBandTransfer.normalization := by
  unfold WeilMomentBandTransfer.exactArch
  rw [gammaHead_add_gammaTail 100000 (sq_nonneg t)]

/-- The high-frequency scalar value of the finite exact gamma head. -/
def headPlateau (J : ℕ) : ℝ := ∑ i ∈ Finset.range J, 2 / alpha 0 i

/-- The high-frequency scalar value of the exact head and the one-node tail. -/
def lowerPlateau (J : ℕ) : ℝ :=
  headPlateau J + 2 * (mass J) ^ 2 / firstMoment J

/-- The Stieltjes kernel approaches the reciprocal of its positive node. -/
theorem kernel_tendsto_atTop {u : ℝ} (hu : 0 < u) :
    Tendsto (fun x : ℝ => kernel x u) atTop (𝓝 (1 / u)) := by
  have hi : Tendsto (fun x : ℝ => x⁻¹ + u) atTop (𝓝 u) := by
    simpa using (tendsto_inv_atTop_zero.add_const u)
  have hlim : Tendsto (fun x : ℝ => 1 / (x⁻¹ + u)) atTop (𝓝 (1 / u)) :=
    tendsto_const_nhds.div hi hu.ne'
  apply hlim.congr'
  filter_upwards [eventually_gt_atTop (0 : ℝ)] with x hx
  unfold kernel
  have hd : 0 < 1 + x * u := by positivity
  have he : 0 < x⁻¹ + u := by positivity
  field_simp [hx.ne', hd.ne', he.ne']

/-- The ordinary head saturates at the explicitly diverging harmonic scalar. -/
theorem gammaHead_tendsto_plateau (J : ℕ) :
    Tendsto (gammaHead J) atTop (𝓝 (headPlateau J)) := by
  unfold gammaHead headPlateau
  apply tendsto_finsetSum
  intro i _
  have he : 2 * weight 0 i * (1 / node 0 i) = 2 / alpha 0 i := by
    have ha : 0 < alpha 0 i := by unfold alpha; positivity
    unfold weight node
    field_simp [ha.ne']
  simpa only [he] using
    (tendsto_const_nhds (x := 2 * weight 0 i)).mul
      (kernel_tendsto_atTop (node_pos 0 i))

/-- The actual one-node tail saturates at its physical moment ratio. -/
theorem compressedTail_tendsto_plateau (J : ℕ) :
    Tendsto (compressedTail J) atTop (𝓝 (2 * (mass J) ^ 2 / firstMoment J)) := by
  change Tendsto (fun x : ℝ => 2 * mass J * kernel x (meanNode J)) atTop
    (𝓝 (2 * (mass J) ^ 2 / firstMoment J))
  have he : 2 * mass J * (1 / meanNode J) = 2 * (mass J) ^ 2 / firstMoment J := by
    unfold meanNode
    field_simp [(mass_positive J).ne', (first_positive J).ne']
  simpa only [he] using
    (tendsto_const_nhds (x := 2 * mass J)).mul
      (kernel_tendsto_atTop (mean_positive J))

/-- This family has the exact bounded high-frequency plateau used in its
scalar-minus-prime-plus-compact interval decomposition. -/
theorem lowerGamma_tendsto_plateau (J : ℕ) :
    Tendsto (lowerGamma J) atTop (𝓝 (lowerPlateau J)) := by
  exact (gammaHead_tendsto_plateau J).add (compressedTail_tendsto_plateau J)

/-- The ordinary saturation constants dominate the ordinary harmonic sums. -/
theorem harmonic_le_headPlateau (J : ℕ) :
    (∑ i ∈ Finset.range J, (1 / ((i : ℝ) + 1))) ≤ headPlateau J := by
  apply Finset.sum_le_sum
  intro i _
  have hi : 0 < (i : ℝ) + 1 := by positivity
  have ha : 0 < alpha 0 i := by unfold alpha; positivity
  apply (div_le_div_iff₀ hi ha).mpr
  unfold alpha
  norm_num
  linarith

/-- The actual ordinary head plateaus diverge, without a spectral assumption. -/
theorem headPlateau_tendsto_atTop : Tendsto headPlateau atTop atTop :=
  tendsto_atTop_mono harmonic_le_headPlateau Real.tendsto_sum_range_one_div_nat_succ_atTop

/-- The one-node plateaus also diverge; the additional moment ratio is nonnegative. -/
theorem lowerPlateau_tendsto_atTop : Tendsto lowerPlateau atTop atTop := by
  apply tendsto_atTop_mono (fun J => ?_) headPlateau_tendsto_atTop
  unfold lowerPlateau
  have hp : 0 ≤ 2 * (mass J) ^ 2 / firstMoment J := by
    have := first_positive J
    positivity
  linarith

/-- Any fixed contact normalization or fixed prime-norm allowance preserves
escape of the actual scalar plateau to positive infinity. -/
theorem lowerPlateau_sub_tendsto_atTop (c : ℝ) :
    Tendsto (fun J : ℕ => lowerPlateau J - c) atTop atTop := by
  apply tendsto_atTop.mpr
  intro b
  exact ((tendsto_atTop.mp lowerPlateau_tendsto_atTop) (b + c)).mono
    fun J hJ => by linarith

end GRWTSK.WeilStieltjesRefinement
