/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Tactic
import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Basic.Real.Basic
import Mathlib.Data.Fintype.Pi

/-!
# Binary Fourier energy and affine-cell contraction

Local attribution: grwtsk contributors. OpenAI ChatGPT formalization assistance.
The concrete occurrence application is proved in MarkedTBounds.
Concrete binary characters are defined on Fin n → ZMod 2. The probability
bounds are explicit assumptions in the energy theorem; the adjacent source
module relates the transform to the actual finite Born pairing.
The aggregate bound keeps the cardinality of all unresolved cells.
-/

set_option autoImplicit false
open scoped BigOperators
noncomputable section
namespace GRWTSK.QuantumReconstruction.BinarySignatureFourier

abbrev Bits (n : Nat) := Fin n → ZMod 2

def binarySign (a : ZMod 2) : ℝ := if a = 0 then 1 else -1

def dot {n : Nat} (a b : Bits n) : ZMod 2 := ∑ i, a i * b i

def chi {n : Nat} (a b : Bits n) : ℝ := binarySign (dot a b)

def size (n : Nat) : ℝ := Fintype.card (Bits n)

theorem size_pos (n : Nat) : 0 < size n := by
  unfold size
  exact_mod_cast (Fintype.card_pos : 0 < Fintype.card (Bits n))

theorem size_eq (n : Nat) : size n = (2 : ℝ)^n := by
  simp [size, Bits, ZMod.card]

theorem binarySign_add (a b : ZMod 2) :
    binarySign (a+b) = binarySign a * binarySign b := by
  let v : ZMod 2 → ℤ := fun x => if x=0 then 1 else -1
  have table : ∀ x y : ZMod 2, (if x+y=0 then (1:ℤ) else -1) =
      (if x=0 then 1 else -1) * (if y=0 then 1 else -1) := by decide
  have hv (x : ZMod 2) : ((v x : ℤ) : ℝ) = binarySign x := by
    by_cases h : x=0 <;> simp [v,binarySign,h]
  rw [← hv, ← hv, ← hv, ← Int.cast_mul]
  exact congrArg (fun z : ℤ => (z : ℝ)) (table a b)

theorem binarySign_abs (a : ZMod 2) : |binarySign a| = 1 := by
  by_cases h : a = 0 <;> simp [binarySign, h]

theorem chi_abs {n : Nat} (a b : Bits n) : |chi a b| = 1 :=
  binarySign_abs _

theorem chi_symm {n : Nat} (a b : Bits n) : chi a b = chi b a := by
  unfold chi dot
  apply congrArg binarySign
  apply Finset.sum_congr rfl
  intro i _
  exact mul_comm (a i) (b i)

@[simp] theorem chi_zero_left {n : Nat} (a : Bits n) : chi 0 a = 1 := by
  simp [chi, dot, binarySign]

@[simp] theorem chi_zero_right {n : Nat} (a : Bits n) : chi a 0 = 1 := by
  rw [chi_symm, chi_zero_left]

theorem chi_add_left {n : Nat} (a b t : Bits n) :
    chi (a+b) t = chi a t * chi b t := by
  unfold chi dot
  rw [← binarySign_add, ← Finset.sum_add_distrib]
  apply congrArg binarySign
  apply Finset.sum_congr rfl
  intro i _
  simp [Pi.add_apply, add_mul]

theorem chi_add_right {n : Nat} (t a b : Bits n) :
    chi t (a+b) = chi t a * chi t b := by
  rw [chi_symm t (a+b), chi_add_left, chi_symm a t, chi_symm b t]

theorem self_add_zero {n : Nat} (a : Bits n) : a+a = 0 := by
  funext i
  change a i + a i = 0
  have h : ∀ b : ZMod 2, b+b=0 := by intro b; fin_cases b <;> decide
  exact h _

theorem add_zero_iff_equal {n : Nat} (a b : Bits n) :
    a+b=0 ↔ a=b := by
  constructor
  · intro h
    calc
      a = (a+b)+b := by rw [add_assoc, self_add_zero, add_zero]
      _ = b := by rw [h, zero_add]
  · rintro rfl
    exact self_add_zero a

def translation {n : Nat} (z : Bits n) : Bits n ≃ Bits n where
  toFun x := x+z
  invFun x := x+z
  left_inv x := by change (x+z)+z=x; rw [add_assoc, self_add_zero, add_zero]
  right_inv x := by change (x+z)+z=x; rw [add_assoc, self_add_zero, add_zero]

theorem sum_chi {n : Nat} (t : Bits n) :
    (∑ x : Bits n, chi x t) = if t=0 then size n else 0 := by
  classical
  by_cases ht : t=0
  · simp [ht, size]
  · have hex : ∃ i, t i ≠ 0 := by
      by_contra h
      apply ht
      funext i
      by_contra hi
      exact h ⟨i,hi⟩
    obtain ⟨i,hi⟩ := hex
    let z : Bits n := fun j => if j=i then 1 else 0
    have hd : dot z t = t i := by
      simp [dot, z, ite_mul]
    have hz : chi z t = -1 := by simp [chi, hd, binarySign, hi]
    have hsum := Equiv.sum_comp (translation z) (fun x => chi x t)
    change (∑ x : Bits n, chi (x+z) t) = _ at hsum
    simp only [chi_add_left, hz, mul_neg, mul_one, Finset.sum_neg_distrib] at hsum
    simp only [ht, ite_false]
    linarith

theorem orthogonal {n : Nat} (a b : Bits n) :
    (∑ t : Bits n, chi t a * chi t b) = if a=b then size n else 0 := by
  simp_rw [← chi_add_right]
  simp only [sum_chi, add_zero_iff_equal]

def fourier {n : Nat} (W : Bits n → ℝ) (t : Bits n) : ℝ :=
  ∑ e, chi t e * W e

/-- Unnormalized inverse, using literal finite character orthogonality. -/
theorem inverse_raw {n : Nat} (W : Bits n → ℝ) (a : Bits n) :
    (∑ t : Bits n, chi t a * fourier W t) = size n * W a := by
  classical
  calc
    _ = ∑ t : Bits n, ∑ e : Bits n, chi t a * chi t e * W e := by
      apply Finset.sum_congr rfl
      intro t _
      unfold fourier
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro e _
      ring
    _ = ∑ e : Bits n, (∑ t : Bits n, chi t a * chi t e) * W e := by
      rw [Finset.sum_comm]
      simp_rw [Finset.sum_mul]
    _ = _ := by
      rw [Finset.sum_eq_single a]
      · simp [orthogonal]
      · intro b _ hb
        simp [orthogonal, Ne.symm hb]
      · simp

theorem sum_fourier {n : Nat} (W : Bits n → ℝ) :
    (∑ t, fourier W t) = size n * W 0 := by
  simpa using inverse_raw W 0

theorem parseval_raw {n : Nat} (W : Bits n → ℝ) :
    (∑ t, (fourier W t)^2) = size n * ∑ e, (W e)^2 := by
  calc
    _ = ∑ t : Bits n, ∑ e : Bits n, W e * (chi t e * fourier W t) := by
      apply Finset.sum_congr rfl
      intro t _
      rw [pow_two]
      change (∑ e, chi t e * W e) * fourier W t = _
      rw [Finset.sum_mul]
      apply Finset.sum_congr rfl
      intro e _
      ring
    _ = ∑ e : Bits n, W e * (∑ t : Bits n, chi t e * fourier W t) := by
      rw [Finset.sum_comm]
      simp_rw [Finset.mul_sum]
    _ = _ := by
      simp_rw [inverse_raw, Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro e _
      ring

/-- Positivity and the upper probability bound are distinct. -/
def ProbabilitySpectrum {n : Nat} (W : Bits n → ℝ) : Prop :=
  ∀ t, 0 ≤ fourier W t ∧ fourier W t ≤ 1

theorem energy_le_zero {n : Nat} (W : Bits n → ℝ)
    (hp : ProbabilitySpectrum W) : (∑ e, (W e)^2) ≤ W 0 := by
  have h : (∑ t, (fourier W t)^2) ≤ ∑ t, fourier W t := by
    apply Finset.sum_le_sum
    intro t _
    have := mul_nonneg (hp t).1 (sub_nonneg.mpr (hp t).2)
    nlinarith
  rw [parseval_raw, sum_fourier] at h
  exact le_of_mul_le_mul_left h (size_pos n)

theorem zero_le_one {n : Nat} (W : Bits n → ℝ)
    (hp : ProbabilitySpectrum W) : W 0 ≤ 1 := by
  have h : (∑ t : Bits n, fourier W t) ≤ ∑ _t : Bits n, (1:ℝ) :=
    Finset.sum_le_sum (fun t _ => (hp t).2)
  rw [sum_fourier] at h
  have hn : (∑ _t : Bits n, (1:ℝ)) = size n := by simp [size]
  rw [hn] at h
  have hm : size n * W 0 ≤ size n * 1 := by simpa using h
  exact le_of_mul_le_mul_left hm (size_pos n)

theorem zero_nonneg {n : Nat} (W : Bits n → ℝ)
    (hp : ProbabilitySpectrum W) : 0 ≤ W 0 := by
  have h : 0 ≤ ∑ t, fourier W t := Finset.sum_nonneg (fun t _ => (hp t).1)
  rw [sum_fourier] at h
  have hn : size n * 0 ≤ size n * W 0 := by simpa using h
  exact le_of_mul_le_mul_left hn (size_pos n)

theorem cell_dominated {n : Nat} (W : Bits n → ℝ)
    (hp : ProbabilitySpectrum W) (a : Bits n) : |W a| ≤ W 0 := by
  have h : |∑ t : Bits n, chi t a * fourier W t| ≤ ∑ t, fourier W t := by
    calc
      _ ≤ ∑ t : Bits n, |chi t a * fourier W t| := by
        simpa [Real.norm_eq_abs] using norm_sum_le Finset.univ (fun t : Bits n => chi t a * fourier W t)
      _ = _ := by
        apply Finset.sum_congr rfl
        intro t _
        rw [abs_mul, chi_abs, abs_of_nonneg (hp t).1, one_mul]
  rw [inverse_raw, sum_fourier, abs_mul, abs_of_pos (size_pos n)] at h
  exact le_of_mul_le_mul_left h (size_pos n)

/-- Actual binary matrix and transpose actions, rather than untyped labels. -/
def matrixApply {n m : Nat} (L : Fin m → Fin n → ZMod 2) (e : Bits n) : Bits m :=
  fun j => ∑ i, L j i * e i

def transposeApply {n m : Nat} (L : Fin m → Fin n → ZMod 2) (t : Bits m) : Bits n :=
  fun i => ∑ j, L j i * t j

theorem dot_matrix {n m : Nat} (L : Fin m → Fin n → ZMod 2)
    (t : Bits m) (e : Bits n) :
    dot t (matrixApply L e) = dot (transposeApply L t) e := by
  unfold dot matrixApply transposeApply
  simp only [Finset.mul_sum, Finset.sum_mul]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  ring

def cellMass {n m : Nat} (L : Fin m → Fin n → ZMod 2)
    (W : Bits n → ℝ) (a : Bits m) : ℝ :=
  ∑ e, if matrixApply L e = a then W e else 0

/-- The pushforward groups the whole cell, including zero and negative weights.
No surjectivity premise is needed; unattained cells have zero mass. -/
theorem cell_fourier {n m : Nat} (L : Fin m → Fin n → ZMod 2)
    (W : Bits n → ℝ) (t : Bits m) :
    fourier (cellMass L W) t = fourier W (transposeApply L t) := by
  classical
  unfold fourier cellMass
  simp only [Finset.mul_sum, mul_ite, mul_zero]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro e _
  rw [Finset.sum_eq_single (matrixApply L e)]
  · simp [chi, dot_matrix]
  · intro a _ ha
    simp [Ne.symm ha]
  · simp

theorem cell_probabilitySpectrum {n m : Nat} (L : Fin m → Fin n → ZMod 2)
    (W : Bits n → ℝ) (hp : ProbabilitySpectrum W) :
    ProbabilitySpectrum (cellMass L W) := by
  intro t
  rw [cell_fourier]
  exact hp _

theorem affine_cell_bound {n m : Nat} (L : Fin m → Fin n → ZMod 2)
    (W : Bits n → ℝ) (hp : ProbabilitySpectrum W) (a : Bits m) :
    |cellMass L W a| ≤ cellMass L W 0 ∧ cellMass L W 0 ≤ 1 :=
  ⟨cell_dominated _ (cell_probabilitySpectrum L W hp) a,
    zero_le_one _ (cell_probabilitySpectrum L W hp)⟩

theorem affine_cell_energy {n m : Nat} (L : Fin m → Fin n → ZMod 2)
    (W : Bits n → ℝ) (hp : ProbabilitySpectrum W) :
    (∑ a, (cellMass L W a)^2) ≤ cellMass L W 0 :=
  energy_le_zero _ (cell_probabilitySpectrum L W hp)

/-- The full unresolved signed residue. K and R must partition all cells.
The squared bound avoids introducing a noncomputable square-root evaluator. -/
theorem remaining_energy_bound {n : Nat} (S : Bits n → ℝ)
    (hp : ProbabilitySpectrum S) (K R : Finset (Bits n))
    (hd : Disjoint K R) (hc : K ∪ R = Finset.univ) :
    (∑ a ∈ R, S a)^2 ≤ (R.card : ℝ) *
      (S 0 - ∑ a ∈ K, (S a)^2) := by
  have hs := energy_le_zero S hp
  have hpart : (∑ a ∈ K, (S a)^2) + (∑ a ∈ R, (S a)^2) =
      ∑ a, (S a)^2 := by rw [← Finset.sum_union hd, hc]
  have hr : (∑ a ∈ R, (S a)^2) ≤ S 0 - ∑ a ∈ K, (S a)^2 := by linarith
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq R (fun _ => (1:ℝ)) S
  have hcs' : (∑ a ∈ R, S a)^2 ≤ (R.card : ℝ) * (∑ a ∈ R, (S a)^2) := by
    simpa using hcs
  exact hcs'.trans (mul_le_mul_of_nonneg_left hr (by positivity))

/-- Uniform channel mass has a probability spectrum concentrated at zero. -/
def spikeWeights (n : Nat) : Bits n → ℝ := fun _ => 1/size n

theorem spike_fourier (n : Nat) (t : Bits n) :
    fourier (spikeWeights n) t = if t=0 then 1 else 0 := by
  unfold fourier spikeWeights
  rw [← Finset.sum_mul]
  simp_rw [chi_symm t]
  rw [sum_chi]
  by_cases h : t=0 <;> simp [h, ne_of_gt (size_pos n)]

theorem spike_probabilitySpectrum (n : Nat) :
    ProbabilitySpectrum (spikeWeights n) := by
  intro t
  rw [spike_fourier]
  split_ifs <;> norm_num

theorem spike_sum (n : Nat) : (∑ e, spikeWeights n e) = 1 := by
  unfold spikeWeights
  simp only [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  change size n * (1/size n) = 1
  field_simp [ne_of_gt (size_pos n)]

theorem spike_energy (n : Nat) : (∑ e, (spikeWeights n e)^2) = 1/size n := by
  unfold spikeWeights
  simp only [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  change size n * (1/size n)^2 = 1/size n
  field_simp [ne_of_gt (size_pos n)]

theorem spike_comparison_floor (n : Nat) (K : ℝ)
    (h : (∑ e, spikeWeights n e)^2 ≤ K * (∑ e, (spikeWeights n e)^2)) :
    (2:ℝ)^n ≤ K := by
  rw [spike_sum, spike_energy, one_pow, mul_one_div] at h
  have hh := (le_div_iff₀ (size_pos n)).mp h
  simpa [size_eq] using hh

end GRWTSK.QuantumReconstruction.BinarySignatureFourier
