/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.DiscreteSatake
import Mathlib.NumberTheory.DirichletCharacter.Basic
import Mathlib.NumberTheory.Padics.PadicIntegers

/-! # Unramified characters of the multiplicative group of the p-adic field

Evaluation at the uniformizer classifies characters of `ℚ_[p]ˣ` that are trivial
on the image of `ℤ_[p]ˣ`. The spherical basis element in valuation class `n`
evaluates to the value of that character on `p ^ n`.
-/

noncomputable section

namespace GRWTSK.NumberTheory.PadicUnramifiedCharacter

open DiscreteSatake

variable (p : ℕ) [Fact p.Prime]

/-- The normalized valuation, restricted to the multiplicative group. -/
def valuation : ℚ_[p]ˣ →* Multiplicative ℤ where
  toFun x := Multiplicative.ofAdd (x : ℚ_[p]).valuation
  map_one' := congrArg Multiplicative.ofAdd Padic.valuation_one
  map_mul' x y := congrArg Multiplicative.ofAdd (Padic.valuation_mul x.ne_zero y.ne_zero)

/-- The rational prime as an element of the multiplicative group. -/
def uniformizer : ℚ_[p]ˣ := Units.mk0 (p : ℚ_[p]) (NeZero.ne _)

@[simp] theorem valuation_uniformizer :
    valuation p (uniformizer p) = Multiplicative.ofAdd 1 :=
  congrArg Multiplicative.ofAdd Padic.valuation_p

/-- Embed units of the ring of integers into the field's multiplicative group. -/
def integralUnits : ℤ_[p]ˣ →* ℚ_[p]ˣ := Units.map PadicInt.Coe.ringHom.toMonoidHom

theorem ker_valuation_eq_integralUnits : (valuation p).ker = (integralUnits p).range := by
  ext x
  change (x : ℚ_[p]).valuation = 0 ↔ ∃ u : ℤ_[p]ˣ, integralUnits p u = x
  have hp : (1 : ℝ) < p := by exact_mod_cast (Fact.out : p.Prime).one_lt
  have hv : ‖(x : ℚ_[p])‖ = 1 ↔ (x : ℚ_[p]).valuation = 0 := by
    rw [Padic.norm_eq_zpow_neg_valuation x.ne_zero,
      zpow_eq_one_iff_right₀ (by positivity) hp.ne', neg_eq_zero]
  constructor
  · intro h
    exact ⟨PadicInt.mkUnits (hv.mpr h), Units.ext rfl⟩
  · rintro ⟨u, hu⟩
    apply hv.mp
    rw [← hu]
    exact PadicInt.norm_units u

/-- Valuation identifies field units modulo integral units with the integer lattice. -/
def valuationClassEquiv : ℚ_[p]ˣ ⧸ (integralUnits p).range ≃* Multiplicative ℤ :=
  (QuotientGroup.quotientMulEquivOfEq (ker_valuation_eq_integralUnits p).symm).trans
    (valuationQuotient (valuation p) (uniformizer p) (valuation_uniformizer p))

/-- Unramified characters with values in the units of a commutative semiring. -/
abbrev Unramified (R : Type*) [CommSemiring R] :=
  {χ : ℚ_[p]ˣ →* Rˣ // (integralUnits p).range ≤ χ.ker}

variable {R : Type*} [CommSemiring R]

/-- A character trivial on integral units is determined on every valuation coset. -/
theorem character_eq_uniformizer_zpow (χ : Unramified p R) (x : ℚ_[p]ˣ) :
    χ.val x = χ.val (uniformizer p) ^ (x : ℚ_[p]).valuation := by
  have hx : x / uniformizer p ^ (x : ℚ_[p]).valuation ∈ (valuation p).ker := by
    change valuation p (x / uniformizer p ^ (x : ℚ_[p]).valuation) = 1
    rw [map_div, map_zpow, valuation_uniformizer, ← ofAdd_zsmul]
    simp [valuation]
  rw [ker_valuation_eq_integralUnits] at hx
  have hχ := χ.property hx
  change χ.val (x / uniformizer p ^ (x : ℚ_[p]).valuation) = 1 at hχ
  rwa [map_div, map_zpow, div_eq_one] at hχ

/-- The inverse sends a unit parameter `z` to the character `x ↦ z ^ v_p(x)`. -/
def parameterEquiv : Unramified p R ≃ Rˣ where
  toFun χ := χ.val (uniformizer p)
  invFun z := ⟨valuationCharacter (valuation p) z, by
    rw [← ker_valuation_eq_integralUnits]
    exact fun _ hx => valuationCharacter_kernel _ _ _ hx⟩
  left_inv χ := by
    apply Subtype.ext
    ext x : 1
    exact (character_eq_uniformizer_zpow p χ x).symm
  right_inv z := valuationCharacter_uniformizer _ _ _ (valuation_uniformizer p)

/-- Return a valuation-class spherical basis evaluation to the original character. -/
theorem characterEvaluation_delta_eq (χ : Unramified p R) (n : ℤ) :
    characterEvaluation (parameterEquiv p χ) (delta n) =
      (χ.val (uniformizer p ^ n)).val := by
  rw [characterEvaluation_delta, map_zpow]
  rfl

/-- The unramified character attached to the value of a Dirichlet character at a
prime away from its modulus. -/
def ofDirichlet {d : ℕ} (χ : DirichletCharacter R d) (hp : Nat.Coprime p d) :
    Unramified p R :=
  (parameterEquiv p).symm (χ.toUnitHom (ZMod.unitOfCoprime p hp))

/-- The spherical basis in valuation class `m` returns the original
Dirichlet prime-power coefficient. -/
theorem dirichlet_prime_power {d : ℕ} (χ : DirichletCharacter R d)
    (hp : Nat.Coprime p d) (m : ℕ) :
    characterEvaluation (parameterEquiv p (ofDirichlet p χ hp)) (delta (m : ℤ)) =
      χ ((p : ZMod d) ^ m) := by
  rw [characterEvaluation_delta, ofDirichlet, Equiv.apply_symm_apply, zpow_natCast,
    Units.val_pow_eq_pow_val, MulChar.coe_toUnitHom, ZMod.coe_unitOfCoprime, map_pow]

end GRWTSK.NumberTheory.PadicUnramifiedCharacter
