/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Topology.MetricSpace.PiNat
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Probability.Martingale.Convergence
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum

/-!
# Prefix-boundary scale reconstruction

This file formalizes the explicit symbolic boundary calculus of Section 8 of
`radial_differentiation_across_dimensions.pdf`. The actual `PiNat` ultrametric,
its cylinders, finite reconstruction, cylinder-supported probability averages,
and the exhausting coordinate filtration are proved statements. The metric is
the visual scale with base `1/2`, corresponding to epsilon `log 2`.

Reduced infinite words form a closed subspace of the symbolic space. Identifying
that subspace with the Gromov boundary of a Cayley graph, constructing its
canonical non-backtracking probability measure, and proving its Hausdorff
dimension are separate bridges and are not claimed by these declarations.
The probability-average theorem exposes its support and integrability premises.
-/

namespace GRWTSK.RadialDifferentiation.BoundaryScale

open Set Filter TopologicalSpace MeasureTheory
open scoped Topology BigOperators ENNReal

section SymbolicGeometry

variable {A : Type*}

/-- The actual first-difference ultrametric, with zero distance on the diagonal. -/
noncomputable def prefixDistance (x y : ℕ → A) : ℝ :=
  @dist (ℕ → A) (PiNat.dist (E := fun _ ↦ A)) x y

@[simp] theorem prefixDistance_self (x : ℕ → A) : prefixDistance x x = 0 :=
  PiNat.dist_self x

theorem prefixDistance_nonneg (x y : ℕ → A) : 0 ≤ prefixDistance x y :=
  PiNat.dist_nonneg x y

theorem prefixDistance_eq_of_ne {x y : ℕ → A} (hxy : x ≠ y) :
    prefixDistance x y = (1 / 2 : ℝ) ^ PiNat.firstDiff x y :=
  PiNat.dist_eq_of_ne hxy

theorem prefixDistance_ultrametric (x y z : ℕ → A) :
    prefixDistance x z ≤ max (prefixDistance x y) (prefixDistance y z) :=
  PiNat.dist_triangle_nonarch x y z

theorem mem_cylinder_iff_prefixDistance_le {x y : ℕ → A} {n : ℕ} :
    y ∈ PiNat.cylinder x n ↔ prefixDistance y x ≤ (1 / 2 : ℝ) ^ n :=
  PiNat.mem_cylinder_iff_dist_le

/-- Every pair in a depth-`n` cylinder has distance at most `2⁻ⁿ`. -/
theorem cylinder_diameter_bound {x y z : ℕ → A} {n : ℕ}
    (hy : y ∈ PiNat.cylinder x n) (hz : z ∈ PiNat.cylinder x n) :
    prefixDistance y z ≤ (1 / 2 : ℝ) ^ n := by
  apply mem_cylinder_iff_prefixDistance_le.mp
  intro i hi
  exact (hy i hi).trans (hz i hi).symm

/-- The no-immediate-cancellation constraint; the inverse map is an explicit input. -/
def reducedWords (inv : A → A) : Set (ℕ → A) :=
  {x | ∀ n, x (n + 1) ≠ inv (x n)}

/-- Reduced infinite words are closed in the discrete-alphabet product topology. -/
theorem isClosed_reducedWords [TopologicalSpace A] [DiscreteTopology A] (inv : A → A) :
    IsClosed (reducedWords inv) := by
  have heq : reducedWords inv =
      ⋂ n : ℕ, (fun x : ℕ → A ↦ (x (n + 1), inv (x n))) ⁻¹'
        {p : A × A | p.1 ≠ p.2} := by
    ext x
    simp [reducedWords]
  rw [heq]
  apply isClosed_iInter
  intro n
  apply (isClosed_discrete _).preimage
  exact (continuous_apply (n + 1)).prodMk
    ((continuous_of_discreteTopology : Continuous inv).comp (continuous_apply n))

end SymbolicGeometry

section Telescoping

variable {Ω V : Type*} [AddCommGroup V]

/-- A depth difference; it is not a classical derivative along a smooth radius. -/
def scaleIncrement (F : ℕ → Ω → V) (n : ℕ) (x : Ω) : V := F (n + 1) x - F n x

/-- Exact finite reconstruction, with no convergence or probability assumptions. -/
theorem reconstruction_finite (F : ℕ → Ω → V) (N : ℕ) (x : Ω) :
    F N x = F 0 x + ∑ n ∈ Finset.range N, scaleIncrement F n x := by
  induction N with
  | zero => simp
  | succ N ih =>
      rw [Finset.sum_range_succ, ← add_assoc, ← ih]
      simp [scaleIncrement]

/-- Once an approximation is exactly the observable, all later scale increments vanish. -/
theorem increment_zero_of_eventually_exact (F : ℕ → Ω → V) (f : Ω → V) (N : ℕ)
    (hF : ∀ n, N ≤ n → F n = f) {n : ℕ} (hn : N ≤ n) (x : Ω) :
    scaleIncrement F n x = 0 := by
  simp [scaleIncrement, hF n hn, hF (n + 1) (hn.trans (Nat.le_succ n))]

end Telescoping

section CylinderAverages

variable {A Ω : Type*} [MeasurableSpace Ω]

/-- Cylinder membership transported through any supplied symbolic coding. -/
def codedCylinder (code : Ω → ℕ → A) (x : Ω) (n : ℕ) : Set Ω :=
  code ⁻¹' PiNat.cylinder (code x) n

/-- The actual probability average, rather than an axiom specifying its error. -/
noncomputable def cylinderAverage (κ : ℕ → Ω → Measure Ω) (f : Ω → ℝ)
    (n : ℕ) (x : Ω) : ℝ := ∫ y, f y ∂κ n x

/-- A function constant on a cylinder is recovered by every probability average supported there. -/
theorem cylinderAverage_eq_of_constant (code : Ω → ℕ → A)
    (κ : ℕ → Ω → Measure Ω) (f : Ω → ℝ) (n : ℕ) (x : Ω)
    [IsProbabilityMeasure (κ n x)]
    (hsupport : ∀ᵐ y ∂κ n x, y ∈ codedCylinder code x n)
    (hconstant : ∀ y ∈ codedCylinder code x n, f y = f x) :
    cylinderAverage κ f n x = f x := by
  apply integral_eq_const
  filter_upwards [hsupport] with y hy using hconstant y hy

/--
The report's uniform cylinder bound, proved by integrating the Hölder bound.
The measure may be any probability measure supported on the relevant cylinder.
-/
theorem cylinderAverage_holder_error (code : Ω → ℕ → A)
    (κ : ℕ → Ω → Measure Ω) (f : Ω → ℝ) {C α : ℝ}
    (hC : 0 ≤ C) (hα : 0 ≤ α)
    (hf : ∀ x y, |f y - f x| ≤ C * prefixDistance (code y) (code x) ^ α)
    (n : ℕ) (x : Ω) [IsProbabilityMeasure (κ n x)]
    (hsupport : ∀ᵐ y ∂κ n x, y ∈ codedCylinder code x n)
    (hint : Integrable f (κ n x)) :
    |cylinderAverage κ f n x - f x| ≤ C * ((1 / 2 : ℝ) ^ n) ^ α := by
  have hb : ∀ᵐ y ∂κ n x, ‖f y - f x‖ ≤ C * ((1 / 2 : ℝ) ^ n) ^ α := by
    filter_upwards [hsupport] with y hy
    calc
      ‖f y - f x‖ = |f y - f x| := Real.norm_eq_abs _
      _ ≤ C * prefixDistance (code y) (code x) ^ α := hf x y
      _ ≤ C * ((1 / 2 : ℝ) ^ n) ^ α := mul_le_mul_of_nonneg_left
        (Real.rpow_le_rpow (prefixDistance_nonneg _ _)
          (mem_cylinder_iff_prefixDistance_le.mp hy) hα) hC
  have hi := norm_integral_le_of_norm_le_const hb
  simpa [cylinderAverage, integral_sub hint (integrable_const (f x)), Real.norm_eq_abs]
    using hi

/-- The bound goes to zero for every positive Hölder exponent. -/
theorem holder_error_tendsto_zero (C : ℝ) {α : ℝ} (hα : 0 < α) :
    Tendsto (fun n : ℕ ↦ C * ((1 / 2 : ℝ) ^ n) ^ α) atTop (𝓝 0) := by
  have hp : Tendsto (fun n : ℕ ↦ ((1 / 2 : ℝ) ^ α) ^ n) atTop (𝓝 0) :=
    tendsto_pow_atTop_nhds_zero_of_lt_one (Real.rpow_nonneg (by norm_num) _)
      (Real.rpow_lt_one (by norm_num) (by norm_num) hα)
  have heq : (fun n : ℕ ↦ C * ((1 / 2 : ℝ) ^ n) ^ α) =
      (fun n : ℕ ↦ C * ((1 / 2 : ℝ) ^ α) ^ n) := by
    funext n
    rw [Real.rpow_pow_comm (by norm_num : (0 : ℝ) ≤ 1 / 2)]
  rw [heq]
  simpa only [mul_zero] using hp.const_mul C

/-- Hölder observables are reconstructed uniformly by cylinder-supported probability averages. -/
theorem cylinderAverage_tendstoUniformly (code : Ω → ℕ → A)
    (κ : ℕ → Ω → Measure Ω) (f : Ω → ℝ) {C α : ℝ}
    [∀ n x, IsProbabilityMeasure (κ n x)] (hC : 0 ≤ C) (hα : 0 < α)
    (hf : ∀ x y, |f y - f x| ≤ C * prefixDistance (code y) (code x) ^ α)
    (hsupport : ∀ n x, ∀ᵐ y ∂κ n x, y ∈ codedCylinder code x n)
    (hint : ∀ n x, Integrable f (κ n x)) :
    TendstoUniformly (cylinderAverage κ f) f atTop := by
  apply Metric.tendstoUniformly_iff.mpr
  intro ε hε
  filter_upwards [(holder_error_tendsto_zero C hα).eventually (Iio_mem_nhds hε)]
    with n hn
  intro x
  rw [Real.dist_eq, abs_sub_comm]
  exact (cylinderAverage_holder_error code κ f hC hα.le hf n x
    (hsupport n x) (hint n x)).trans_lt hn

/-- Finite-prefix observables are recovered exactly at every finer depth. -/
theorem cylinderAverage_exact_of_prefix_dependence (code : Ω → ℕ → A)
    (κ : ℕ → Ω → Measure Ω) (f : Ω → ℝ) (N : ℕ)
    [∀ n x, IsProbabilityMeasure (κ n x)]
    (hsupport : ∀ n x, ∀ᵐ y ∂κ n x, y ∈ codedCylinder code x n)
    (hfinite : ∀ x y, y ∈ codedCylinder code x N → f y = f x)
    {n : ℕ} (hn : N ≤ n) : cylinderAverage κ f n = f := by
  funext x
  apply cylinderAverage_eq_of_constant code κ f n x (hsupport n x)
  intro y hy
  exact hfinite x y (PiNat.cylinder_anti (code x) hn hy)

/-- No later increment is needed after a finite-prefix observable has been recovered. -/
theorem cylinderAverage_increment_zero (code : Ω → ℕ → A)
    (κ : ℕ → Ω → Measure Ω) (f : Ω → ℝ) (N : ℕ)
    [∀ n x, IsProbabilityMeasure (κ n x)]
    (hsupport : ∀ n x, ∀ᵐ y ∂κ n x, y ∈ codedCylinder code x n)
    (hfinite : ∀ x y, y ∈ codedCylinder code x N → f y = f x)
    {n : ℕ} (hn : N ≤ n) (x : Ω) :
    scaleIncrement (cylinderAverage κ f) n x = 0 := by
  apply increment_zero_of_eventually_exact (cylinderAverage κ f) f N _ hn x
  intro j hj
  exact cylinderAverage_exact_of_prefix_dependence code κ f N hsupport hfinite hj

end CylinderAverages

section CoordinateFiltration

variable {A : Type*} [MeasurableSpace A]

/-- Exactly the information in coordinates `0,...,n-1`, so depth zero is trivial. -/
def prefixFiltration : Filtration ℕ (MeasurableSpace.pi : MeasurableSpace (ℕ → A)) where
  seq n := ⨆ i < n, MeasurableSpace.comap (fun x : ℕ → A ↦ x i) inferInstance
  mono' _i _j hij := iSup₂_le fun k hk ↦ le_iSup_of_le k (le_iSup_of_le (hk.trans_le hij) le_rfl)
  le' _n := iSup₂_le fun i _ ↦ (measurable_pi_apply i).comap_le

/-- The finite-prefix information exhausts the entire product sigma-algebra. -/
theorem iSup_prefixFiltration :
    (⨆ n, prefixFiltration (A := A) n) = MeasurableSpace.pi := by
  apply le_antisymm (iSup_le fun n ↦ (prefixFiltration (A := A)).le n)
  change (⨆ i, MeasurableSpace.comap (fun x : ℕ → A ↦ x i) inferInstance) ≤ _
  refine iSup_le fun i ↦ ?_
  exact le_iSup_of_le (i + 1) (le_iSup_of_le i
    (le_iSup_of_le (Nat.lt_succ_self i) le_rfl))

@[simp] theorem prefixFiltration_zero : prefixFiltration (A := A) 0 = ⊥ := by
  simp [prefixFiltration]

variable (μ : Measure (ℕ → A)) [IsFiniteMeasure μ] {f : (ℕ → A) → ℝ}

/-- Every integrable symbolic observable is reconstructed almost everywhere by its prefix data. -/
theorem prefix_condExp_reconstruction_ae (hf : Integrable f μ) :
    ∀ᵐ x ∂μ, Tendsto (fun n ↦ (μ[f | prefixFiltration (A := A) n]) x)
      atTop (𝓝 (f x)) := by
  have heq : μ[f | ⨆ n, prefixFiltration (A := A) n] =ᵐ[μ] f := by
    rw [iSup_prefixFiltration]
    exact condExp_of_aestronglyMeasurable' le_rfl hf.aestronglyMeasurable hf
  filter_upwards [tendsto_ae_condExp (ℱ := prefixFiltration (A := A)) f, heq] with x hx heq
  simpa only [heq] using hx

/-- The same reconstruction converges in `L¹`, not only pointwise almost everywhere. -/
theorem prefix_condExp_reconstruction_L1 (hf : Integrable f μ) :
    Tendsto (fun n ↦ eLpNorm (μ[f | prefixFiltration (A := A) n] - f) 1 μ)
      atTop (𝓝 0) := by
  have heq : μ[f | ⨆ n, prefixFiltration (A := A) n] =ᵐ[μ] f := by
    rw [iSup_prefixFiltration]
    exact condExp_of_aestronglyMeasurable' le_rfl hf.aestronglyMeasurable hf
  apply (tendsto_eLpNorm_condExp (μ := μ) (ℱ := prefixFiltration (A := A)) f).congr
  intro n
  apply eLpNorm_congr_ae
  filter_upwards [heq] with x hx
  simp only [Pi.sub_apply, hx]

end CoordinateFiltration

end GRWTSK.RadialDifferentiation.BoundaryScale
