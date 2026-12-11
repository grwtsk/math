/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesWindowDefect
import Mathlib.Algebra.BigOperators.Ring.Finset

/-!
# Certified rounding of positive multi-node Stieltjes tails

The scalar variable `x` is squared angular frequency. Decreasing a nonnegative
weight and increasing its nonnegative node gives a lower transfer for every
`x ≥ 0`. On the finite band `x ≤ X`, the error is charged by the lost mass and
the weighted upward node displacement. No uniform error bound on the entire
frequency axis is asserted.

The kernel is the actual kernel used by `WeilStieltjesWindowDefect`. This file
does not assume a quadrature rule exists: its finite input may be any positive
node representation, including the one supplied by a Gaussian moment rule.
-/

namespace GRWTSK.WeilStieltjesMultiNode.Rounding

open GRWTSK.WeilStieltjesWindowDefect

noncomputable section

variable {ι : Type*}

/-- Finite positive-node transfer, in the source gamma normalization. -/
def tail (s : Finset ι) (w u : ι → ℝ) (x : ℝ) : ℝ :=
  ∑ i ∈ s, 2 * w i * kernel x (u i)

/-- Exact displacement identity for a Stieltjes node. -/
theorem kernel_sub_eq {x u v : ℝ} (hx : 0 ≤ x) (hu : 0 ≤ u) (hv : 0 ≤ v) :
    kernel x u - kernel x v = (v - u) * kernel x u * kernel x v := by
  unfold kernel
  field_simp [show 0 < 1 + x * u by positivity,
    show 0 < 1 + x * v by positivity]
  ring

/-- Raising a node decreases its transfer at every nonnegative frequency. -/
theorem kernel_antitone_node {x u v : ℝ} (hx : 0 ≤ x) (hu : 0 ≤ u)
    (huv : u ≤ v) : kernel x v ≤ kernel x u := by
  have hv : 0 ≤ v := hu.trans huv
  rw [← sub_nonneg, kernel_sub_eq hx hu hv]
  exact mul_nonneg
    (mul_nonneg (sub_nonneg.mpr huv) (kernel_nonneg hx hu))
    (kernel_nonneg hx hv)

/-- A finite-band upper bound on the error caused by raising one node. -/
theorem kernel_sub_le {x X u v : ℝ} (hx : 0 ≤ x) (hxX : x ≤ X)
    (hu : 0 ≤ u) (huv : u ≤ v) :
    kernel x u - kernel x v ≤ X ^ 2 * (v - u) := by
  have hv : 0 ≤ v := hu.trans huv
  have hX : 0 ≤ X := hx.trans hxX
  have hku : kernel x u ≤ X := (kernel_le_frequency hx hu).trans hxX
  have hkv : kernel x v ≤ X := (kernel_le_frequency hx hv).trans hxX
  rw [kernel_sub_eq hx hu hv]
  calc
    (v-u) * kernel x u * kernel x v
        ≤ (v-u) * X * X := by
          exact mul_le_mul
            (mul_le_mul_of_nonneg_left hku (sub_nonneg.mpr huv)) hkv
            (kernel_nonneg hx hv) (mul_nonneg (sub_nonneg.mpr huv) hX)
    _ = X ^ 2 * (v-u) := by ring

/-- Safe rounding preserves the lower order for an individual weighted node. -/
theorem weighted_rounded_le {w w' u u' x : ℝ} (hw' : 0 ≤ w') (hww' : w' ≤ w)
    (hu : 0 ≤ u) (huu' : u ≤ u') (hx : 0 ≤ x) :
    2 * w' * kernel x u' ≤ 2 * w * kernel x u := by
  have h2w : 0 ≤ 2 * w := mul_nonneg (by norm_num) (hw'.trans hww')
  exact mul_le_mul (mul_le_mul_of_nonneg_left hww' (by norm_num))
    (kernel_antitone_node hx hu huu')
    (kernel_nonneg hx (hu.trans huu')) h2w

/-- Exact splitting of weight-rounding loss and node-rounding loss. -/
theorem weighted_gap_eq (w w' u u' x : ℝ) :
    2*w*kernel x u - 2*w'*kernel x u' =
      2*(w-w')*kernel x u + 2*w'*(kernel x u-kernel x u') := by
  ring

/-- A computable error budget for one safely rounded node. -/
theorem weighted_rounded_error {w w' u u' x X : ℝ} (hw' : 0 ≤ w')
    (hww' : w' ≤ w) (hu : 0 ≤ u) (huu' : u ≤ u')
    (hx : 0 ≤ x) (hxX : x ≤ X) :
    2*w*kernel x u - 2*w'*kernel x u' ≤
      2*X*(w-w') + 2*X^2*(w'*(u'-u)) := by
  rw [weighted_gap_eq]
  have hweight : 2*(w-w')*kernel x u ≤ 2*(w-w')*X :=
    mul_le_mul_of_nonneg_left ((kernel_le_frequency hx hu).trans hxX)
      (mul_nonneg (by norm_num) (sub_nonneg.mpr hww'))
  have hnode : 2*w'*(kernel x u-kernel x u') ≤ 2*w'*(X^2*(u'-u)) :=
    mul_le_mul_of_nonneg_left (kernel_sub_le hx hxX hu huu')
      (mul_nonneg (by norm_num) hw')
  calc
    _ ≤ 2*(w-w')*X + 2*w'*(X^2*(u'-u)) := add_le_add hweight hnode
    _ = _ := by ring

/-- Summed safe rounding is a lower approximation at every nonnegative frequency. -/
theorem tail_rounded_le (s : Finset ι) (w w' u u' : ι → ℝ) {x : ℝ}
    (hw' : ∀ i ∈ s, 0 ≤ w' i) (hww' : ∀ i ∈ s, w' i ≤ w i)
    (hu : ∀ i ∈ s, 0 ≤ u i) (huu' : ∀ i ∈ s, u i ≤ u' i)
    (hx : 0 ≤ x) : tail s w' u' x ≤ tail s w u x := by
  unfold tail
  exact Finset.sum_le_sum fun i hi =>
    weighted_rounded_le (hw' i hi) (hww' i hi) (hu i hi) (huu' i hi) hx

/-- Explicit finite-band loss in the same finite coordinate representation. -/
theorem tail_rounded_error (s : Finset ι) (w w' u u' : ι → ℝ) {x X : ℝ}
    (hw' : ∀ i ∈ s, 0 ≤ w' i) (hww' : ∀ i ∈ s, w' i ≤ w i)
    (hu : ∀ i ∈ s, 0 ≤ u i) (huu' : ∀ i ∈ s, u i ≤ u' i)
    (hx : 0 ≤ x) (hxX : x ≤ X) :
    0 ≤ tail s w u x - tail s w' u' x ∧
      tail s w u x - tail s w' u' x ≤
        2*X*(∑ i ∈ s, (w i-w' i)) +
        2*X^2*(∑ i ∈ s, w' i*(u' i-u i)) := by
  constructor
  · exact sub_nonneg.mpr (tail_rounded_le s w w' u u' hw' hww' hu huu' hx)
  · unfold tail
    rw [← Finset.sum_sub_distrib]
    calc
      _ ≤ ∑ i ∈ s, (2*X*(w i-w' i) + 2*X^2*(w' i*(u' i-u i))) := by
        exact Finset.sum_le_sum fun i hi =>
          weighted_rounded_error (hw' i hi) (hww' i hi) (hu i hi) (huu' i hi) hx hxX
      _ = _ := by rw [Finset.sum_add_distrib, Finset.mul_sum, Finset.mul_sum]

/-- An aggregate rounding budget can be charged directly to a scalar floor. -/
theorem tail_rounded_error_of_budgets (s : Finset ι) (w w' u u' : ι → ℝ)
    {x X massLoss nodeLoss : ℝ}
    (hw' : ∀ i ∈ s, 0 ≤ w' i) (hww' : ∀ i ∈ s, w' i ≤ w i)
    (hu : ∀ i ∈ s, 0 ≤ u i) (huu' : ∀ i ∈ s, u i ≤ u' i)
    (hx : 0 ≤ x) (hxX : x ≤ X)
    (hmass : (∑ i ∈ s, (w i-w' i)) ≤ massLoss)
    (hnode : (∑ i ∈ s, w' i*(u' i-u i)) ≤ nodeLoss) :
    tail s w u x - tail s w' u' x ≤ 2*X*massLoss + 2*X^2*nodeLoss := by
  have hX : 0 ≤ X := hx.trans hxX
  apply (tail_rounded_error s w w' u u' hw' hww' hu huu' hx hxX).2.trans
  exact add_le_add
    (mul_le_mul_of_nonneg_left hmass (mul_nonneg (by norm_num) hX))
    (mul_le_mul_of_nonneg_left hnode (by positivity))

/-- Lower order survives composition with an already established exact-tail bound. -/
theorem rounded_le_exact (s : Finset ι) (w w' u u' : ι → ℝ) {x exactTail : ℝ}
    (hw' : ∀ i ∈ s, 0 ≤ w' i) (hww' : ∀ i ∈ s, w' i ≤ w i)
    (hu : ∀ i ∈ s, 0 ≤ u i) (huu' : ∀ i ∈ s, u i ≤ u' i)
    (hx : 0 ≤ x) (hexact : tail s w u x ≤ exactTail) :
    tail s w' u' x ≤ exactTail :=
  (tail_rounded_le s w w' u u' hw' hww' hu huu' hx).trans hexact

end

end GRWTSK.WeilStieltjesMultiNode.Rounding
