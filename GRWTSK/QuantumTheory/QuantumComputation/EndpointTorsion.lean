/- Copyright (c) 2026 grwtsk contributors. Released under the MIT license. -/
import Mathlib.NumberTheory.NumberField.House
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! # Torsion and conjugates of a normalized probability

The field norm forces a nonzero algebraic integer to have a conjugate of
modulus at least one. On the real segment between `-1` and `1`, such a
conjugate is an endpoint. Centering by `2q - 1` then distinguishes the
three possible probabilities when `2q` is integral.
-/

namespace GRWTSK.QuantumComputation.EndpointTorsion

open scoped NumberField

variable {K : Type*} [Field K] [NumberField K]

/-- The hypotheses concern the conjugates of the element, so the ambient
number field may itself have nonreal embeddings. -/
theorem integral_endpoints {x : K} (hx : IsIntegral ℤ x)
    (hconj : ∀ σ : K →+* ℂ, ∃ r : ℝ, σ x = r ∧ |r| ≤ 1) :
    x = 0 ∨ x = 1 ∨ x = -1 := by
  by_cases hzero : x = 0
  · exact Or.inl hzero
  have hnonzero : (⟨x, hx⟩ : 𝓞 K) ≠ 0 := fun h =>
    hzero (congrArg (fun a : 𝓞 K => (a : K)) h)
  obtain ⟨σ, hσ⟩ := NumberField.exists_conjugate_one_le_norm hnonzero
  obtain ⟨r, hr, hle⟩ := hconj σ
  change 1 ≤ ‖σ x‖ at hσ
  rw [hr, Complex.norm_real, Real.norm_eq_abs] at hσ
  have habs : |r| = 1 := le_antisymm hle hσ
  obtain h | h := le_total 0 r
  · rw [abs_of_nonneg h] at habs
    right; left
    apply σ.injective
    simp [hr, habs]
  · rw [abs_of_nonpos h] at habs
    right; right
    apply σ.injective
    have : r = -1 := by linarith
    simp [hr, this]

/-- The three possibilities in the closed interval, assuming integrality
only of twice the probability. -/
theorem probability_endpoints {q : K} (hq : IsIntegral ℤ (2 * q))
    (hconj : ∀ σ : K →+* ℂ, ∃ r : ℝ, σ q = r ∧ 0 ≤ r ∧ r ≤ 1) :
    q = 0 ∨ q = 1 / 2 ∨ q = 1 := by
  have hcenter := integral_endpoints (hq.sub (isIntegral_one (R := ℤ)))
    (fun σ => by
      obtain ⟨r, hr, hlo, hhi⟩ := hconj σ
      refine ⟨2 * r - 1, ?_, abs_le.mpr ⟨by linarith, by linarith⟩⟩
      rw [map_sub, map_mul, map_ofNat, map_one, hr]
      norm_num)
  rcases hcenter with h | h | h
  · exact Or.inr (Or.inl (by linear_combination h / 2))
  · exact Or.inr (Or.inr (by linear_combination h / 2))
  · exact Or.inl (by linear_combination h / 2)

/-- Strictly interior conjugates exclude both endpoints. -/
theorem interior_half {q : K} (hq : IsIntegral ℤ (2 * q))
    (hconj : ∀ σ : K →+* ℂ, ∃ r : ℝ, σ q = r ∧ 0 < r ∧ r < 1) :
    q = 1 / 2 := by
  have h := probability_endpoints hq (fun σ => by
    obtain ⟨r, hr, hlo, hhi⟩ := hconj σ
    exact ⟨r, hr, hlo.le, hhi.le⟩)
  let σ : K →+* ℂ := Classical.arbitrary _
  obtain ⟨r, hr, hlo, hhi⟩ := hconj σ
  rcases h with h | h | h
  · rw [h, map_zero] at hr
    exact False.elim (hlo.ne (by exact_mod_cast hr))
  · exact h
  · rw [h, map_one] at hr
    exact False.elim (hhi.ne (by exact_mod_cast hr.symm))

/-- The spectral relation with a finite-order eigenvalue makes twice the
probability integral, in any field of characteristic zero. -/
theorem integral_of_torsion {F : Type*} [Field F] [CharZero F] {q ζ : F} {n : ℕ}
    (hn : 0 < n) (ht : ζ ^ n = 1) (hrel : 4 * q ^ 2 = 2 + ζ + ζ⁻¹) :
    IsIntegral ℤ (2 * q) := by
  have hζ : IsIntegral ℤ ζ := IsIntegral.of_pow hn (ht ▸ isIntegral_one)
  have hinv : ζ⁻¹ ^ n = 1 := by simp [inv_pow, ht]
  have hi : IsIntegral ℤ ζ⁻¹ := IsIntegral.of_pow hn (hinv ▸ isIntegral_one)
  apply IsIntegral.of_pow (n := 2) (by decide)
  rw [show (2 * q) ^ 2 = 4 * q ^ 2 by ring, hrel]
  exact ((isIntegral_natCast (R := ℤ) (B := F) 2).add hζ).add hi

private theorem order_three_of_relation {ζ : ℂ} (hζ : ζ ≠ 0)
    (hrel : 1 = 2 + ζ + ζ⁻¹) : orderOf ζ = 3 := by
  have hquad : ζ ^ 2 + ζ + 1 = 0 := by
    linear_combination -(hrel * ζ) - (inv_mul_cancel₀ hζ)
  have hone : ζ ≠ 1 := by rintro rfl; norm_num at hquad
  have hcube : ζ ^ 3 = 1 := by linear_combination (ζ - 1) * hquad
  exact orderOf_eq_prime hcube hone

/-- All three cases of the spectral relation. The torsion eigenvalue may
lie outside `K`: the relation is required under just one complex embedding. -/
theorem torsion_classification {q : K} (σ : K →+* ℂ) {ζ : ℂ} {n : ℕ}
    (hn : 0 < n) (ht : ζ ^ n = 1) (hrel : 4 * (σ q) ^ 2 = 2 + ζ + ζ⁻¹)
    (hconj : ∀ τ : K →+* ℂ, ∃ r : ℝ, τ q = r ∧ 0 ≤ r ∧ r ≤ 1) :
    (q = 0 ∧ ζ = -1) ∨ (q = 1 / 2 ∧ orderOf ζ = 3) ∨ (q = 1 ∧ ζ = 1) := by
  have hq : IsIntegral ℤ (2 * q) := by
    apply (isIntegral_algHom_iff σ.toIntAlgHom σ.injective).mp
    change IsIntegral ℤ (σ (2 * q))
    rw [map_mul, map_ofNat]
    exact integral_of_torsion hn ht hrel
  have hζ : ζ ≠ 0 := by rintro rfl; simp [hn.ne'] at ht
  rcases probability_endpoints hq hconj with h | h | h
  · refine Or.inl ⟨h, ?_⟩
    have h0 : (0 : ℂ) = 2 + ζ + ζ⁻¹ := by simpa [h] using hrel
    have hs : (ζ + 1) ^ 2 = 0 := by linear_combination -(h0 * ζ) - (inv_mul_cancel₀ hζ)
    linear_combination eq_zero_of_pow_eq_zero hs
  · refine Or.inr (Or.inl ⟨h, order_three_of_relation hζ ?_⟩)
    rw [h, map_div₀, map_one, map_ofNat] at hrel
    norm_num at hrel
    exact hrel
  · refine Or.inr (Or.inr ⟨h, ?_⟩)
    have h4 : (4 : ℂ) = 2 + ζ + ζ⁻¹ := by simpa [h] using hrel
    have hs : (ζ - 1) ^ 2 = 0 := by linear_combination -(h4 * ζ) - (inv_mul_cancel₀ hζ)
    linear_combination eq_zero_of_pow_eq_zero hs

end GRWTSK.QuantumComputation.EndpointTorsion
