/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Algebra.GroupWithZero.Divisibility
import Mathlib.Algebra.Ring.Divisibility.Basic
import Mathlib.Algebra.Ring.Int.Defs
import Mathlib.Data.Nat.Init

/-! # Dyadic divisibility of mixed character-sum trees

The index counts remaining binary variables. The leaf constructors encode the
lower exponent bound on the integer gap of a quadratic Boolean phase. The theorem below
uses this leaf specification and the exact arithmetic of the reductions. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.DyadicBranchDepth

/-- A quadratic gap is zero or a signed power with exponent at least `⌈n/2⌉`.
A split fixes one variable. Character contractions have the indicated arities. -/
inductive Tree : ℕ → Type where
  | zero {n : ℕ} : Tree n
  | quadratic {n : ℕ} (negative : Bool) (k : ℕ) (bound : (n + 1) / 2 ≤ k) : Tree n
  | split {n : ℕ} (left right : Tree n) : Tree (n + 1)
  | free {n : ℕ} (child : Tree n) : Tree (n + 1)
  | pair {n : ℕ} (child : Tree n) : Tree (n + 2)
  | negate {n : ℕ} (child : Tree n) : Tree n

/-- Integer gap, before probability normalization. -/
def Tree.value {n : ℕ} : Tree n → ℤ
  | .zero => 0
  | .quadratic negative k _ => if negative then -(2 ^ k) else 2 ^ k
  | .split l r => l.value + r.value
  | .free t => 2 * t.value
  | .pair t => 2 * t.value
  | .negate t => -t.value

/-- Largest number of binary splits on one root-to-leaf path. -/
def Tree.depth {n : ℕ} : Tree n → ℕ
  | .zero | .quadratic .. => 0
  | .split l r => max l.depth r.depth + 1
  | .free t | .pair t | .negate t => t.depth

/-- `⌈(n−d)/2⌉` with subtraction truncated at zero. -/
def exponent (n d : ℕ) : ℕ := (n + 1 - d) / 2

private theorem dvd_double {g : ℤ} {a b : ℕ} (hg : (2 : ℤ) ^ a ∣ g) (h : b ≤ a + 1) :
    (2 : ℤ) ^ b ∣ 2 * g := by
  apply (pow_dvd_pow (2 : ℤ) h).trans
  simpa [pow_succ, mul_comm] using mul_dvd_mul_left (2 : ℤ) hg

/-- A depth-`d` computation on `n` variables can lose at most `d` variables
from the lower bound on twice the exponent of two dividing its gap. -/
theorem Tree.dvd_value {n : ℕ} (t : Tree n) : (2 : ℤ) ^ exponent n t.depth ∣ t.value := by
  induction t with
  | zero => exact ⟨0, (mul_zero _).symm⟩
  | quadratic negative k h =>
    have hk := pow_dvd_pow (2 : ℤ) h
    cases negative <;> simpa [Tree.depth, Tree.value, exponent] using hk
  | @split n l r hl hr =>
    apply dvd_add
    · apply (pow_dvd_pow (2 : ℤ) _).trans hl
      simp only [Tree.depth, exponent]; omega
    · apply (pow_dvd_pow (2 : ℤ) _).trans hr
      simp only [Tree.depth, exponent]; omega
  | free t ih =>
    apply dvd_double ih
    simp only [Tree.depth, exponent]; omega
  | pair t ih =>
    apply dvd_double ih
    simp only [Tree.depth, exponent]; omega
  | negate t ih => simpa [Tree.depth, Tree.value] using ih

/-- A gap failing divisibility by `2^(k+1)` forces at least `n−2k` splits
on some path of every mixed tree for that gap. -/
theorem Tree.depth_lower_bound {n k : ℕ} (t : Tree n) (h : ¬ (2 : ℤ) ^ (k + 1) ∣ t.value) :
    n - 2 * k ≤ t.depth := by
  by_contra! hlt
  apply h
  apply (pow_dvd_pow (2 : ℤ) _).trans t.dvd_value
  unfold exponent
  omega

/-- Extract the path bound from a signed odd numerator times a known power. -/
theorem Tree.depth_of_odd {n k : ℕ} (t : Tree n) {z : ℤ}
    (hvalue : t.value = 2 ^ k * z) (hodd : z % 2 = 1) : n - 2 * k ≤ t.depth := by
  apply t.depth_lower_bound
  rw [hvalue, pow_succ, mul_dvd_mul_iff_left (pow_ne_zero k (by decide : (2 : ℤ) ≠ 0))]
  omega

/-- The scaled numerator for the unmarked transfer in the companion argument. -/
def numerator : ℕ → ℤ
  | 0 => 1
  | 1 => 1
  | n + 2 => 3 * numerator (n + 1) - 4 * numerator n

theorem numerator_mod_two (n : ℕ) : numerator n % 2 = 1 := by
  induction n using Nat.twoStepInduction with
  | zero => rfl
  | one => rfl
  | more n _ ih => rw [numerator]; omega

end GRWTSK.QuantumComputation.DyadicBranchDepth
