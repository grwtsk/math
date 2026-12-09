/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Algebra.CharP.Lemmas

/-!
# Explicit finite periods from supplied nilpotence

Local source attribution: grwtsk contributors.

These results hold in a possibly noncommutative ring of prime characteristic.
A supplied nilpotence bound dominated by a prime power gives an explicit
period. The only binomial expansion involves an element and the identity,
which commute without requiring the entire ring to be commutative.

Nilpotence, the domination bound, and any commutation assumptions are inputs.
No geometric filtration, seed relation, coverage theorem, or uniform bound on
geometric data is inferred here.
-/

namespace GRWTSK.UnipotentPeriod

variable {R : Type*} [Ring R]

/-- A supplied nilpotence bound gives a prime-power period for a unipotent element. -/
theorem unipotent_period (p r : ℕ) [Fact p.Prime] [CharP R p]
    {u : R} {N : ℕ} (hnil : (u - 1) ^ N = 0) (hbound : N ≤ p ^ r) :
    u ^ (p ^ r) = 1 := by
  have hzero : (u - 1) ^ (p ^ r) = 0 := pow_eq_zero_of_le hbound hnil
  rw [sub_pow_char_pow_of_commute p r (Commute.one_right u), one_pow] at hzero
  exact sub_eq_zero.mp hzero

/-- The same bound in the explicit `1 + k` presentation. -/
theorem one_add_nilpotent_period (p r : ℕ) [Fact p.Prime] [CharP R p]
    {k : R} {N : ℕ} (hnil : k ^ N = 0) (hbound : N ≤ p ^ r) :
    (1 + k) ^ (p ^ r) = 1 := by
  rw [add_pow_char_pow_of_commute p r (Commute.one_left k), one_pow,
    pow_eq_zero_of_le hbound hnil, add_zero]

/-- A supplied relation on `u ^ q` gives the explicit period `q * p ^ r`. -/
theorem powered_unipotent_period (p r q : ℕ) [Fact p.Prime] [CharP R p]
    {u : R} {s : ℕ} (hnil : (u ^ q - 1) ^ s = 0) (hbound : s ≤ p ^ r) :
    u ^ (q * p ^ r) = 1 := by
  rw [pow_mul]
  exact unipotent_period p r hnil hbound

/-- Commuting elements with a common supplied period retain that period under multiplication. -/
theorem commuting_product_period {u v : R} {period : ℕ}
    (hcomm : Commute u v) (hu : u ^ period = 1) (hv : v ^ period = 1) :
    (u * v) ^ period = 1 := by
  rw [hcomm.mul_pow, hu, hv, mul_one]

/-- A common prime-power domination bound gives a period for two commuting unipotents. -/
theorem commuting_unipotent_product_period (p r : ℕ) [Fact p.Prime] [CharP R p]
    {u v : R} {N M : ℕ} (hcomm : Commute u v)
    (hu : (u - 1) ^ N = 0) (hv : (v - 1) ^ M = 0)
    (hN : N ≤ p ^ r) (hM : M ≤ p ^ r) :
    (u * v) ^ (p ^ r) = 1 :=
  commuting_product_period hcomm (unipotent_period p r hu hN)
    (unipotent_period p r hv hM)

/-- The numerical bound `1022 ≤ 2 ^ 10` gives period `1024` in characteristic two. -/
theorem period_1024_of_nilpotence_1022 [CharP R 2] {u : R}
    (hnil : (u - 1) ^ 1022 = 0) : u ^ 1024 = 1 := by
  simpa using unipotent_period 2 10 hnil (by decide : 1022 ≤ 2 ^ 10)

/-- The corresponding explicit bound for a supplied `q`-th-power relation. -/
theorem period_mul_1024_of_powered_nilpotence_1022 [CharP R 2] {u : R} (q : ℕ)
    (hnil : (u ^ q - 1) ^ 1022 = 0) : u ^ (q * 1024) = 1 := by
  simpa using powered_unipotent_period 2 10 q hnil (by decide : 1022 ≤ 2 ^ 10)

end GRWTSK.UnipotentPeriod
