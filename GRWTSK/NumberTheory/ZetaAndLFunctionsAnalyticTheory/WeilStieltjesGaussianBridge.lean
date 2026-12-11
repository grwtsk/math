/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesGaussian
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesCompressionOrder

/-!
# Identification of positive moment rules with the constructed gamma inverse

The equality below is derived from raw moment matching and variational
optimality. It is not an assumed identification between a source certificate
and an abstract operator. Positive distinct nodes and `2m` moment equations
are the explicit finite certificate inputs.
-/

namespace GRWTSK.WeilStieltjesGaussianBridge

open GRWTSK.WeilStieltjesWindowDefect
open GRWTSK.WeilStieltjesMultiNode
open GRWTSK.WeilStieltjesMultiNode.Gaussian
open GRWTSK.WeilStieltjesMomentMatrix
open GRWTSK.WeilStieltjesCompressionOrder
open scoped BigOperators

noncomputable section

/-- Any positive distinct-node rule matching the first `2m` gamma moments
is exactly the root-free moment inverse, at every nonnegative frequency. -/
theorem compression_eq_rule {J m : ℕ} (hJ : 1 ≤ J) (hm : 0 < m)
    (W v : Fin m → ℝ) (hW : ∀ r, 0 ≤ W r) (hv : ∀ r, 0 ≤ v r)
    (hinj : Function.Injective v)
    (hmatch : ∀ k < 2*m, moment (weight J) (node J) k = moment W v k)
    {x : ℝ} (hx : 0 ≤ x) : compression J m x = rule W v x := by
  have hs : ∀ k < 2*m, Summable (fun i => weight J i * node J i ^ k) :=
    fun k _ => summable_moment hJ k
  apply le_antisymm
  · calc
      compression J m x = trial (weight J) (node J)
          (fun i => evaluate (coefficients J m x) (node J i)) x :=
        compression_eq_trial hJ m hx
      _ = trial W v (fun r => evaluate (coefficients J m x) (v r)) x :=
        moment_matches_trial (weight J) (node J) W v (coefficients J m x) x hs hmatch
      _ ≤ target W v x := trial_le_target hW hv Summable.of_finite hx
        Summable.of_finite Summable.of_finite
      _ = rule W v x := by simp [target, rule, tsum_fintype]
  · obtain ⟨c, hc⟩ := exists_reciprocal_predictor hm v hv hinj hx
    have hn := normal_of_moments_and_interpolation (weight J) (node J) W v c x hs hmatch hc
    have he : rule W v x = trial (weight J) (node J)
        (fun i => evaluate c (node J i)) x := by
      rw [rule_eq_normal_value (weight J) (node J) W v c x hs hmatch hc, trial, hn]
      ring
    rw [he]
    exact trial_le_compression hJ c hx

/-- The exact Gaussian product remainder applies to the actual gamma matrix
inverse whenever its finite positive-moment certificate is supplied. -/
theorem gammaTail_sub_compression_product {J m : ℕ} (hJ : 1 ≤ J) (hm : 0 < m)
    (W v : Fin m → ℝ) (hW : ∀ r, 0 ≤ W r) (hv : ∀ r, 0 ≤ v r)
    (hinj : Function.Injective v)
    (hmatch : ∀ k < 2*m, moment (weight J) (node J) k = moment W v k)
    {x : ℝ} (hx : 0 ≤ x) :
    gammaTail J x - compression J m x = ∑' i, productResidual (weight J) (node J) v x i := by
  rw [compression_eq_rule hJ hm W v hW hv hinj hmatch hx]
  exact exact_product_error hm (fun i => (weight_pos J i).le) (fun i => (node_pos J i).le)
    W v hv hinj hx (fun k _ => summable_moment hJ k) hmatch

theorem compression_defect_frequency_mono {J m : ℕ} (hJ : 1 ≤ J) (hm : 0 < m)
    (W v : Fin m → ℝ) (hW : ∀ r, 0 ≤ W r) (hv : ∀ r, 0 ≤ v r)
    (hinj : Function.Injective v)
    (hmatch : ∀ k < 2*m, moment (weight J) (node J) k = moment W v k)
    {x y : ℝ} (hx : 0 ≤ x) (hxy : x ≤ y) :
    gammaTail J x - compression J m x ≤ gammaTail J y - compression J m y := by
  rw [compression_eq_rule hJ hm W v hW hv hinj hmatch hx,
    compression_eq_rule hJ hm W v hW hv hinj hmatch (hx.trans hxy)]
  exact defect_mono hm (fun i => (weight_pos J i).le) (fun i => (node_pos J i).le)
    W v hv hinj hx hxy (fun k _ => summable_moment hJ k) hmatch

/-- Transfer of a normalized nodal bound to the actual gamma compression on
an entire finite squared-frequency band. -/
theorem compression_finite_band_error {J m : ℕ} (hJ : 1 ≤ J) (hm : 0 < m)
    (W v : Fin m → ℝ) (hW : ∀ r, 0 ≤ W r) (hv : ∀ r, 0 ≤ v r)
    (hinj : Function.Injective v)
    (hmatch : ∀ k < 2*m, moment (weight J) (node J) k = moment W v k)
    {x X C : ℝ} (hx : 0 ≤ x) (hX : 0 < X) (hxX : x ≤ X)
    (hbound : ∀ i, (nodalValue v (node J i) / nodalValue v (-1/X))^2 ≤ C) :
    gammaTail J x - compression J m x ≤ C * gammaTail J X := by
  rw [compression_eq_rule hJ hm W v hW hv hinj hmatch hx]
  exact finite_band_error hm (fun i => (weight_pos J i).le) (fun i => (node_pos J i).le)
    W v hv hinj hx hX hxX (fun k _ => summable_moment hJ k) hmatch hbound

end

end GRWTSK.WeilStieltjesGaussianBridge
