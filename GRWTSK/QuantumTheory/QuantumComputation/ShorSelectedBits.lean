/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Basic.Real.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.GroupTheory.OrderOfElement
import Mathlib.Tactic.Ring

/-! # Orders and product error for selected Fourier bits

Repeated squaring removes exactly the available powers of two from the order.
The odd component survives at every bit position. For a finite set of selected
positions the sum of the local errors bounds the error of a product.
-/

namespace GRWTSK.QuantumComputation.ShorSelectedBits

variable {G : Type*} [Monoid G]

private theorem remove_twos (a : G) (s m : ℕ) (hr : orderOf a = 2 ^ s * m) :
    orderOf (a ^ (2 ^ s)) = m := by
  have hs : 0 < (2 : ℕ) ^ s := pow_pos (by decide) _
  rw [orderOf_pow_of_dvd hs.ne' (hr ▸ dvd_mul_right _ _), hr, Nat.mul_div_cancel_left m hs]

/-- Exact order after any number of squarings. Subtraction truncates at zero. -/
theorem order_after_squarings (a : G) (v u s : ℕ) (hr : orderOf a = 2 ^ v * u)
    (hu : Odd u) : orderOf (a ^ (2 ^ s)) = 2 ^ (v-s) * u := by
  rcases le_total s v with hsv | hvs
  · obtain ⟨j, rfl⟩ := Nat.exists_eq_add_of_le hsv
    rw [Nat.add_sub_cancel_left]
    exact remove_twos a s (2 ^ j * u) (by simpa only [pow_add, Nat.mul_assoc] using hr)
  · obtain ⟨j, rfl⟩ := Nat.exists_eq_add_of_le hvs
    rw [Nat.sub_eq_zero_of_le (Nat.le_add_right v j), pow_zero, one_mul, pow_add, pow_mul]
    have h := remove_twos a v u hr
    have hc : (orderOf (a ^ (2 ^ v))).Coprime (2 ^ j) := by
      rw [h]
      exact hu.coprime_two_right.pow_right j
    exact hc.orderOf_pow.trans h

/-- At or past the two-adic valuation, the remaining order is the odd part. -/
theorem order_after_valuation (a : G) (v u s : ℕ) (hr : orderOf a = 2 ^ v * u)
    (hu : Odd u) (hs : v ≤ s) : orderOf (a ^ (2 ^ s)) = u := by
  rw [order_after_squarings a v u s hr hu, Nat.sub_eq_zero_of_le hs, pow_zero, one_mul]

/-- Every selected position retains the whole odd component in its order. -/
theorem odd_part_dvd_order (a : G) (v u s : ℕ) (hr : orderOf a = 2 ^ v * u)
    (hu : Odd u) : u ∣ orderOf (a ^ (2 ^ s)) := by
  rw [order_after_squarings a v u s hr hu]
  exact dvd_mul_left _ _

/-- Product errors add for any finite selection of real factors of absolute
value at most one. This includes probabilities and signed factors in [-1,1]. -/
theorem product_error {ι : Type*} (s : Finset ι) (f g : ι → ℝ)
    (hf : ∀ i ∈ s, |f i| ≤ 1) (hg : ∀ i ∈ s, |g i| ≤ 1) :
    |(∏ i ∈ s, f i) - ∏ i ∈ s, g i| ≤ ∑ i ∈ s, |f i - g i| := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert a s ha ih =>
    have hfs i (hi : i ∈ s) := hf i (Finset.mem_insert_of_mem hi)
    have hgs i (hi : i ∈ s) := hg i (Finset.mem_insert_of_mem hi)
    have hprod : |∏ i ∈ s, f i| ≤ 1 := by
      rw [Finset.abs_prod]
      exact Finset.prod_le_one₀ (fun i _ => abs_nonneg (f i)) hfs
    have hga := hg a (Finset.mem_insert_self ..)
    rw [Finset.prod_insert ha, Finset.prod_insert ha, Finset.sum_insert ha]
    let F := ∏ i ∈ s, f i
    let H := ∏ i ∈ s, g i
    change |f a * F - g a * H| ≤ _
    calc
      _ = |(f a - g a) * F + g a * (F-H)| := by rw [show
          (f a - g a) * F + g a * (F-H) = f a * F - g a * H by ring]
      _ ≤ |(f a - g a) * F| + |g a * (F-H)| := abs_add_le _ _
      _ ≤ |f a - g a| + |F-H| := by
        simp only [abs_mul]
        exact add_le_add (mul_le_of_le_one_right (abs_nonneg _) hprod)
          (mul_le_of_le_one_left (abs_nonneg _) hga)
      _ ≤ _ := add_le_add_right (ih hfs hgs) _

end GRWTSK.QuantumComputation.ShorSelectedBits
