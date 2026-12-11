/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesGaussianBridge
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilGammaSeparatedBlocks

/-!
# Actual pointwise gamma defect floors from positive moment certificates

The norm floor is derived on the actual countable gamma atoms, using the
separated blocks and factorial interpolation bound. Combining it with the
proved Gaussian product remainder gives a pointwise floor for the actual
moment-matrix compression. The remaining finite certificate premises are
positive distinct nodes in the original node range and the first `2m` raw
moment equations. No defect-floor inequality is assumed.
-/

namespace GRWTSK.WeilMultiNodeDefectFloor

open GRWTSK.WeilStieltjesWindowDefect
open GRWTSK.WeilStieltjesMultiNode
open GRWTSK.WeilStieltjesMultiNode.Gaussian
open GRWTSK.WeilStieltjesMomentMatrix
open GRWTSK.WeilStieltjesGaussianBridge
open GRWTSK.WeilMultiNodeConstants
open scoped BigOperators

noncomputable section

/-- The scalar kernel has a uniform small-frequency lower comparison on the
actual gamma-node interval. -/
theorem kernel_lower {x u : ℝ} (hx : 0 ≤ x) (hx1 : x ≤ 1)
    (hu : 0 ≤ u) (huU : u ≤ 4/25) :
    x*(25/29) ≤ kernel x u := by
  unfold kernel
  apply (le_div_iff₀ (by positivity : 0 < 1+x*u)).2
  have hp : x*u ≤ 4/25 := by
    simpa using mul_le_mul hx1 huU hu (by norm_num : (0:ℝ) ≤ 1)
  have hd : 1+x*u ≤ 29/25 := by linarith
  calc
    _ ≤ (x*(25/29))*(29/25) := mul_le_mul_of_nonneg_left hd (by positivity)
    _ = x := by ring

theorem kernel_product_lower {m : ℕ} (v : Fin m → ℝ)
    (hv : ∀ r, 0 ≤ v r) (hvU : ∀ r, v r ≤ 4/25)
    {x : ℝ} (hx : 0 ≤ x) (hx1 : x ≤ 1) :
    (x*(25/29))^m ≤ ∏ r : Fin m, kernel x (v r) := by
  have h := Finset.prod_le_prod₀ (s := Finset.univ)
    (f := fun _ : Fin m => x*(25/29)) (g := fun r => kernel x (v r))
    (fun _ _ => by positivity) (fun r _ => kernel_lower hx hx1 (hv r) (hvU r))
  simpa using h

/-- The common frequency factor in the product-kernel remainder. -/
def frequencyFactor (m : ℕ) (x : ℝ) : ℝ :=
  2*(25/29 : ℝ)^(2*m+1)*x^(2*m+1)

theorem frequencyFactor_nonneg (m : ℕ) {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ frequencyFactor m x := by unfold frequencyFactor; positivity

theorem atom_product_floor {J m : ℕ} (hJ : 1 ≤ J) (v : Fin m → ℝ)
    (hv : ∀ r, 0 ≤ v r) (hvU : ∀ r, v r ≤ 4/25)
    {x : ℝ} (hx : 0 ≤ x) (hx1 : x ≤ 1) (i : ℕ) :
    frequencyFactor m x * (weight J i * (nodalValue v (node J i))^2) ≤
      productResidual (weight J) (node J) v x i := by
  have hw : 0 ≤ 2*weight J i*(nodalValue v (node J i))^2 := by
    have := weight_pos J i
    positivity
  have hk := kernel_lower hx hx1 (node_pos J i).le (node_le hJ i)
  have hp := kernel_product_lower v hv hvU hx hx1
  have ha : 0 ≤ x*(25/29 : ℝ) := by positivity
  have he : frequencyFactor m x * (weight J i * (nodalValue v (node J i))^2) =
      (2*weight J i*(nodalValue v (node J i))^2) * (x*(25/29)) *
        ((x*(25/29))^m)^2 := by
    unfold frequencyFactor
    rw [show 2*m+1 = m*2+1 by omega]
    simp only [pow_succ, pow_mul, mul_pow]
    ring
  rw [he]
  exact mul_le_mul (mul_le_mul_of_nonneg_left hk hw)
    (pow_le_pow_left₀ (pow_nonneg ha m) hp 2) (sq_nonneg _)
    (mul_nonneg hw (kernel_nonneg hx (node_pos J i).le))

/-- The actual gamma norm floor for the monic nodal polynomial of a finite
rule. Its degree and leading coefficient are proved by the product construction. -/
theorem nodal_norm_floor {J m : ℕ} (hJ : 1 ≤ J) (v : Fin m → ℝ) :
    normConstant m / (J:ℝ)^(4*m+2) ≤
      ∑' i, weight J i*(nodalValue v (node J i))^2 := by
  let P : Polynomial ℝ := Lagrange.nodal Finset.univ v
  have hP : P.Monic := Lagrange.nodal_monic
  have hd : P.natDegree = m := by simp [P]
  have h := GRWTSK.WeilGammaSeparatedBlocks.gamma_polynomial_norm_floor hJ P hP hd
  simpa only [P, Lagrange.eval_nodal, nodalValue] using h

theorem summable_nodal_norm {J m : ℕ} (hJ : 1 ≤ J) (v : Fin m → ℝ) :
    Summable (fun i => weight J i*(nodalValue v (node J i))^2) := by
  have h := GRWTSK.WeilMultiNodeSeparatedFloor.summable_gamma_polynomial_square hJ
    (Lagrange.nodal Finset.univ v)
  simpa only [Lagrange.eval_nodal, nodalValue] using h

/-- Pointwise lower loss for the actual gamma compression at squared
frequencies `0 ≤ x ≤ 1`. The norm floor is derived, not assumed. -/
theorem pointwise_defect_floor {J m : ℕ} (hJ : 1 ≤ J) (hm : 0 < m)
    (W v : Fin m → ℝ) (hW : ∀ r, 0 ≤ W r) (hv : ∀ r, 0 ≤ v r)
    (hvU : ∀ r, v r ≤ 4/25) (hinj : Function.Injective v)
    (hmatch : ∀ k < 2*m, moment (weight J) (node J) k = moment W v k)
    {x : ℝ} (hx : 0 ≤ x) (hx1 : x ≤ 1) :
    2*(25/29 : ℝ)^(2*m+1)*normConstant m*x^(2*m+1)/(J:ℝ)^(4*m+2) ≤
      gammaTail J x-compression J m x := by
  have hn := nodal_norm_floor hJ v
  have hs := summable_nodal_norm hJ v
  have hp := summable_productResidual hm (fun i => (weight_pos J i).le)
    (fun i => (node_pos J i).le) v hv hinj hx (fun k _ => summable_moment hJ k)
  calc
    _ = frequencyFactor m x * (normConstant m/(J:ℝ)^(4*m+2)) := by
      unfold frequencyFactor
      ring
    _ ≤ frequencyFactor m x * (∑' i, weight J i*(nodalValue v (node J i))^2) :=
      mul_le_mul_of_nonneg_left hn (frequencyFactor_nonneg m hx)
    _ = ∑' i, frequencyFactor m x * (weight J i*(nodalValue v (node J i))^2) :=
      (hs.hasSum.mul_left (frequencyFactor m x)).tsum_eq.symm
    _ ≤ ∑' i, productResidual (weight J) (node J) v x i :=
      (hs.mul_left (frequencyFactor m x)).tsum_le_tsum
        (atom_product_floor hJ v hv hvU hx hx1) hp
    _ = gammaTail J x-compression J m x :=
      (gammaTail_sub_compression_product hJ hm W v hW hv hinj hmatch hx).symm

/-- Monotonicity of the proved product remainder carries the small-frequency
floor to every higher squared frequency. -/
theorem pointwise_floor_above {J m : ℕ} (hJ : 1 ≤ J) (hm : 0 < m)
    (W v : Fin m → ℝ) (hW : ∀ r, 0 ≤ W r) (hv : ∀ r, 0 ≤ v r)
    (hvU : ∀ r, v r ≤ 4/25) (hinj : Function.Injective v)
    (hmatch : ∀ k < 2*m, moment (weight J) (node J) k = moment W v k)
    {x y : ℝ} (hx : 0 ≤ x) (hx1 : x ≤ 1) (hxy : x ≤ y) :
    2*(25/29 : ℝ)^(2*m+1)*normConstant m*x^(2*m+1)/(J:ℝ)^(4*m+2) ≤
      gammaTail J y-compression J m y :=
  (pointwise_defect_floor hJ hm W v hW hv hvU hinj hmatch hx hx1).trans
    (compression_defect_frequency_mono hJ hm W v hW hv hinj hmatch hx hxy)

/-- The pointwise floor at the physical low-band threshold `|t| = 1/L`,
already normalized with the exponent `4m+2`. -/
theorem window_frequency_floor {J m : ℕ} (hJ : 1 ≤ J) (hm : 0 < m)
    (W v : Fin m → ℝ) (hW : ∀ r, 0 ≤ W r) (hv : ∀ r, 0 ≤ v r)
    (hvU : ∀ r, v r ≤ 4/25) (hinj : Function.Injective v)
    (hmatch : ∀ k < 2*m, moment (weight J) (node J) k = moment W v k)
    {L y : ℝ} (hL : 1 ≤ L) (hLy : L⁻¹^2 ≤ y) :
    2*(25/29 : ℝ)^(2*m+1)*normConstant m/(L*(J:ℝ))^(4*m+2) ≤
      gammaTail J y-compression J m y := by
  have hLp : 0 < L := by linarith
  have hi : 0 ≤ L⁻¹ := by positivity
  have hi1 : L⁻¹ ≤ 1 := by
    simpa using inv_anti₀ (show (0:ℝ) < 1 by norm_num) hL
  have hx1 : L⁻¹^2 ≤ 1 := pow_le_one₀ hi hi1
  calc
    _ = 2*(25/29 : ℝ)^(2*m+1)*normConstant m*(L⁻¹^2)^(2*m+1)/(J:ℝ)^(4*m+2) := by
      rw [← pow_mul, show 2*(2*m+1) = 4*m+2 by omega, inv_pow, mul_pow]
      ring
    _ ≤ _ := pointwise_floor_above hJ hm W v hW hv hvU hinj hmatch
      (sq_nonneg _) hx1 hLy

end

end GRWTSK.WeilMultiNodeDefectFloor
