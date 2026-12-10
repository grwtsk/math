/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Prod
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

/-! Counting steps for the random-encoding bound and the odd-order modular-power
decoder of Schnorr, ECCC TR98-033, equation (1). See `EncodedLogBit.md` for the
group and encoding hypotheses. The oracle diagonalization is analytical. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.EncodedLogBit

/-- With the remaining coordinates fixed, an affine equation with a nonzero
coefficient in the chosen field coordinate has exactly one solution. -/
theorem affine_fiber_card {I K : Type*} [Fintype I] [Fintype K] [Field K]
    [DecidableEq K] (a b : I → K) (hb : ∀ i, b i ≠ 0) :
    Fintype.card {p : I × K // a p.1 + b p.1 * p.2 = 0} = Fintype.card I := by
  apply Fintype.card_congr
  refine ⟨fun p => p.val.1,
    fun i => ⟨(i, -(a i) / b i), ?_⟩, ?_, fun _ => rfl⟩
  · change a i + b i * (-(a i) / b i) = 0
    field_simp [hb i]
    simp
  · rintro ⟨⟨i, x⟩, h⟩
    apply Subtype.ext
    change (i, -(a i) / b i) = (i, x)
    congr 1
    apply (div_eq_iff (hb i)).2
    change a i + b i * x = 0 at h
    linear_combination -h

/-- Success in the coupled real view is bounded by the ideal success event
plus the union bound over possible equality collisions. -/
theorem coupled_success_card {Ω J : Type*} [DecidableEq Ω]
    (realSuccess idealSuccess : Finset Ω) (pairs : Finset J)
    (bad : J → Finset Ω) (fiber : ℕ)
    (agree : ∀ w ∈ realSuccess, w ∈ idealSuccess ∨ ∃ i ∈ pairs, w ∈ bad i)
    (small : ∀ i ∈ pairs, (bad i).card ≤ fiber) :
    realSuccess.card ≤ idealSuccess.card + pairs.card * fiber := by
  have contained : realSuccess ⊆ idealSuccess ∪ pairs.biUnion bad := by
    intro w hw
    rcases agree w hw with hi | he
    · exact Finset.mem_union_left _ hi
    · exact Finset.mem_union_right _ (Finset.mem_biUnion.mpr he)
  exact (Finset.card_le_card contained).trans <|
    (Finset.card_union_le _ _).trans <|
      Nat.add_le_add_left (pairs.card_biUnion_le_card_mul bad fiber small) _

/-- A canonical modular half for an odd modulus. -/
def half (q y : ℕ) : ℕ := (y + q * (y % 2)) / 2

theorem half_step {q : ℕ} (odd : q % 2 = 1) (y : ℕ) :
    2 * half q y = y + q * (y % 2) := by
  have hy : y % 2 = 0 ∨ y % 2 = 1 := by omega
  rcases hy with hy | hy <;> simp [half, hy] <;> omega

theorem half_lt {q y : ℕ} (bound : y < q) : half q y < q := by
  have hy : y % 2 = 0 ∨ y % 2 = 1 := by omega
  rcases hy with hy | hy <;> simp [half, hy] <;> omega

theorem half_eq_mod {q y : ℕ} (odd : q % 2 = 1) (bound : y < q) :
    half q y = (y * ((q + 1) / 2)) % q := by
  have hq : 2 * ((q + 1) / 2) = q + 1 := by omega
  have hy : 2 * (y / 2) + y % 2 = y := by omega
  have h : 2 * (y * ((q + 1) / 2)) = 2 * (q * (y / 2) + half q y) := calc
    _ = (2 * ((q + 1) / 2)) * y := by ring
    _ = (q + 1) * y := by rw [hq]
    _ = q * (2 * (y / 2) + y % 2) + y := by rw [hy]; ring
    _ = 2 * (q * (y / 2)) + (y + q * (y % 2)) := by ring
    _ = _ := by rw [← half_step odd]; ring
  have heq : y * ((q + 1) / 2) = q * (y / 2) + half q y := by omega
  rw [heq, Nat.mul_add_mod_self_left, Nat.mod_eq_of_lt (half_lt bound)]

/-- The binary word assembled from successive shift bits. -/
def shiftWord (b : ℕ → ℤ) : ℕ → ℤ
  | 0 => 0
  | j + 1 => shiftWord b j + 2^j * b j

theorem shift_telescope {q : ℤ} {y b : ℕ → ℤ}
    (step : ∀ j, 2 * y (j + 1) = y j + q * b j) (n : ℕ) :
    2^n * y n = y 0 + q * shiftWord b n := by
  induction n with
  | zero => simp [shiftWord]
  | succ j ih =>
    rw [pow_succ, mul_assoc, step, mul_add, ih, shiftWord]
    ring

/-- One nonadaptive list of low-bit answers determines the whole canonical
exponent when the width spans the group. -/
theorem decode_shift_word {q : ℤ} {y b : ℕ → ℤ}
    (step : ∀ j, 2 * y (j + 1) = y j + q * b j) (n : ℕ)
    (lo : 0 ≤ y 0) (hi : y 0 < 2^n) :
    (-q * shiftWord b n) % (2^n) = y 0 := by
  have h : -q * shiftWord b n = y 0 + 2^n * (-y n) := by
    linear_combination shift_telescope step n
  rw [h, Int.add_mul_emod_self_left, Int.emod_eq_of_lt lo hi]

/-- The representative reached by successive divisions by two in the cyclic group. -/
def orbit (q x : ℕ) : ℕ → ℕ
  | 0 => x
  | j + 1 => half q (orbit q x j)

/-- Canonical shift bits recover the initial exponent on every input. -/
theorem decode_canonical {q x n : ℕ} (odd : q % 2 = 1) (bound : x < 2^n) :
    (-(q : ℤ) * shiftWord (fun j => (orbit q x j % 2 : ℕ)) n) % (2^n) = x := by
  apply decode_shift_word (y := fun j => (orbit q x j : ℤ))
  · intro j
    exact_mod_cast half_step odd (orbit q x j)
  · change 0 ≤ (x : ℤ)
    exact Int.natCast_nonneg _
  · change (x : ℤ) < 2^n
    exact_mod_cast bound

theorem orbit_mod {q x : ℕ} (odd : q % 2 = 1) (bound : x < q) (j : ℕ) :
    orbit q x j = (x * ((q + 1) / 2)^j) % q := by
  induction j with
  | zero => simp [orbit, Nat.mod_eq_of_lt bound]
  | succ j ih =>
    have lt : orbit q x j < q := by
      rw [ih]
      exact Nat.mod_lt _ (by omega)
    rw [orbit, half_eq_mod odd lt, ih, Nat.mod_mul_mod, pow_succ, Nat.mul_assoc]

/-- Fixed-LSB answers for the actual nonadaptive modular powers determine x. -/
theorem decode_modular_powers {q x n : ℕ} (odd : q % 2 = 1)
    (bound : x < q) (width : q ≤ 2^n) :
    (-(q : ℤ) * shiftWord (fun j => (((x * ((q + 1) / 2)^j) % q) % 2 : ℕ)) n)
      % (2^n) = x := by
  simpa only [orbit_mod odd bound] using decode_canonical odd (bound.trans_le width)

end GRWTSK.QuantumComputation.EncodedLogBit
