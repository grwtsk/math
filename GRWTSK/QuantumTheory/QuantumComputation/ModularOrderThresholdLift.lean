/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Algebra.QuadraticAlgebra.Basic
import Mathlib.Algebra.Ring.Prod
import Mathlib.Data.ZMod.Basic
import Mathlib.GroupTheory.OrderOfElement
import Mathlib.Tactic.Ring

/-! # A residue specialization retaining the full modular order

The positive Pell generator specializes to the supplied unit without dividing
by two in the residue ring. A second specialization to one distinguishes the
two signs of the integral coordinate in the fiber product.
-/

namespace GRWTSK.QuantumComputation.ModularOrderThresholdLift

abbrev PellRing (B : ℤ) := QuadraticAlgebra ℤ (B ^ 2 - 1) 0

/-- Evaluation of the radical at `a - B` under the trace congruence. -/
def residueMap {n : ℕ} (B : ℤ) (a : (ZMod n)ˣ)
    (htrace : 2 * (B : ZMod n) = (a : ZMod n) + (↑a⁻¹ : ZMod n)) :
    PellRing B →ₐ[ℤ] ZMod n :=
  QuadraticAlgebra.lift ⟨(a : ZMod n) - B, by
    have hpair : (a : ZMod n) * (2 * B - (a : ZMod n)) = 1 := by
      rw [htrace, add_sub_cancel_left]
      exact a.mul_inv
    simp only [zsmul_eq_mul, Int.cast_sub, Int.cast_pow, Int.cast_one, Int.cast_zero,
      zero_mul, add_zero, mul_one]
    calc
      _ = (B : ZMod n) ^ 2 - a * (2 * B - (a : ZMod n)) := by ring
      _ = _ := by rw [hpair]⟩

/-- The specialization evaluates the actual Pell generator at the given unit. -/
theorem residueMap_generator {n : ℕ} (B : ℤ) (a : (ZMod n)ˣ) (ht)
    : residueMap B a ht (⟨B, 1⟩ : PellRing B) = a := by
  change B • (1 : ZMod n) + (1 : ℤ) • ((a : ZMod n) - B) = _
  simp [zsmul_eq_mul]

/-- The order in the product algebra defined by the two residue conditions. -/
def anchorOrder {O : Type*} [CommRing O] {n h : ℕ}
    (π : O →+* ZMod n) (σ : O →+* ZMod h) : Subring (ℤ × O) :=
  ((Int.castRingHom (ZMod n)).comp (RingHom.fst ℤ O)).eqLocus (π.comp (RingHom.snd ℤ O)) ⊓
  ((Int.castRingHom (ZMod h)).comp (RingHom.fst ℤ O)).eqLocus (σ.comp (RingHom.snd ℤ O))

/-- Reducing integral units modulo an integer greater than two retains their sign. -/
theorem intUnit_cast_injective {h : ℕ} (hh : 2 < h) :
    Function.Injective (fun u : ℤˣ => ((u : ℤ) : ZMod h)) := by
  let : Fact (2 < h) := ⟨hh⟩
  intro u v eq
  rcases Int.units_eq_one_or u with rfl | rfl <;>
    rcases Int.units_eq_one_or v with rfl | rfl <;>
    simp_all [ZMod.neg_one_ne_one, Ne.symm (ZMod.neg_one_ne_one (n := h))]

/-- All nonnegative powers in the signed product satisfy the two congruences
exactly when the signs agree and the full modular order divides the exponent. -/
theorem signed_power_mem_iff {O : Type*} [CommRing O] {n h : ℕ} (hh : 2 < h)
    (π : O →+* ZMod n) (σ : O →+* ZMod h) (g : O) (a : (ZMod n)ˣ)
    (hn : π g = a) (hs : σ g = 1) (z s : ℤˣ) (j : ℕ) :
    ((z : ℤ), ((s : ℤ) : O) * g ^ j) ∈ anchorOrder π σ ↔ z = s ∧ orderOf a ∣ j := by
  change (((z : ℤ) : ZMod n) = π (((s : ℤ) : O) * g ^ j) ∧
    ((z : ℤ) : ZMod h) = σ (((s : ℤ) : O) * g ^ j)) ↔ _
  simp only [map_mul, map_intCast, map_pow, hn, hs, one_pow, mul_one]
  have he : ((z : ℤ) : ZMod h) = ((s : ℤ) : ZMod h) ↔ z = s :=
    (intUnit_cast_injective hh).eq_iff
  rw [he, and_comm]
  apply and_congr_right
  rintro rfl
  rw [orderOf_dvd_iff_pow_eq_one, ← Units.val_inj, Units.val_pow_eq_pow_val, Units.val_one]
  rcases Int.units_eq_one_or z with rfl | rfl <;> simp [eq_comm]

/-- Specialize the generator to one at the auxiliary odd modulus. -/
def guardMap {h : ℕ} (B : ℤ) (hg : (B : ZMod h) = 1) :
    PellRing B →ₐ[ℤ] ZMod h :=
  residueMap B 1 (by simp [hg, one_add_one_eq_two])

/-- The explicit quadratic residue map and sign guard retain every power of
the original unit required in the regulator comparison. -/
theorem pell_anchor_power_mem_iff {n h : ℕ} (hh : 2 < h) (B : ℤ)
    (a : (ZMod n)ˣ) (ht) (hg : (B : ZMod h) = 1) (z s : ℤˣ) (j : ℕ) :
    ((z : ℤ), ((s : ℤ) : PellRing B) * (⟨B, 1⟩ : PellRing B) ^ j) ∈
      anchorOrder (residueMap B a ht).toRingHom (guardMap B hg).toRingHom ↔
      z = s ∧ orderOf a ∣ j :=
  signed_power_mem_iff hh _ _ _ a (residueMap_generator B a ht)
    (residueMap_generator B 1 _) z s j

end GRWTSK.QuantumComputation.ModularOrderThresholdLift
