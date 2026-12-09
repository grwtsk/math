import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Tactic

/-!
# Axial quadratic dynamics in real inner product spaces

Authors: grwtsk contributors

Direct formalization of Sections 4.1, 4.2, 4.4 and the orbit-plane identity
in `radial_differentiation_across_dimensions.pdf` (7 December 2026).
The mathematical consumer is the exact dimension-independent representation
used by radial differentiation.  `State H` has the ordinary product type;
`energy` explicitly records the squared Hilbert-sum norm, so no assertion
about the standard product's max norm is made.

These are algebraic and boundedness statements.  No boundary regularity,
infinite derivative limit, or polynomial iteration bound is asserted.
-/

namespace GRWTSK.Radial.Axial

variable {H K : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  [NormedAddCommGroup K] [InnerProductSpace ℝ K]

abbrev State (H : Type*) := ℝ × H

def quadratic (X : State H) : State H :=
  (X.1 ^ 2 - ‖X.2‖ ^ 2, (2 * X.1) • X.2)

def bilinear (X Y : State H) : State H :=
  (X.1 * Y.1 - inner ℝ X.2 Y.2, X.1 • Y.2 + Y.1 • X.2)

def energy (X : State H) : ℝ := X.1 ^ 2 + ‖X.2‖ ^ 2

theorem norm_real_smul_sq (t : ℝ) (v : H) :
    ‖t • v‖ ^ 2 = t ^ 2 * ‖v‖ ^ 2 := by
  rw [norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]

theorem quadratic_eq_bilinear (X : State H) : quadratic X = bilinear X X := by
  apply Prod.ext
  · simp [quadratic, bilinear, pow_two]
  · simp only [quadratic, bilinear]
    rw [two_mul, add_smul]

omit [InnerProductSpace ℝ H] in
theorem energy_nonneg (X : State H) : 0 ≤ energy X := by
  exact add_nonneg (sq_nonneg _) (sq_nonneg _)

theorem energy_quadratic (X : State H) : energy (quadratic X) = energy X ^ 2 := by
  simp only [energy, quadratic, norm_real_smul_sq]
  ring

theorem energy_bilinear_le (X Y : State H) :
    energy (bilinear X Y) ≤ energy X * energy Y := by
  have hs := real_inner_mul_inner_self_le Y.2 X.2
  rw [real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq] at hs
  simp only [energy, bilinear, norm_add_sq_real, norm_real_smul_sq,
    real_inner_smul_left, real_inner_smul_right, real_inner_comm Y.2 X.2]
  nlinarith only [hs]

def orbit (c : State H) : ℕ → State H
  | 0 => (0, 0)
  | n + 1 => quadratic (orbit c n) + c

def profile (a s : ℝ) : ℕ → ℝ × ℝ
  | 0 => (0, 0)
  | n + 1 =>
      let P := profile a s n
      (P.1 ^ 2 - s * P.2 ^ 2 + a, 2 * P.1 * P.2 + 1)

def realize (P : ℝ × ℝ) (b : H) : State H := (P.1, P.2 • b)

theorem profile_axis_hasDerivAt (a : ℝ) (n : ℕ) :
    HasDerivAt (fun x : ℝ => (profile x 0 n).1) (profile a 0 n).2 a := by
  induction n with
  | zero => simpa [profile] using (hasDerivAt_const a (0 : ℝ))
  | succ n ih =>
    simpa [profile] using! (ih.fun_pow 2).add (hasDerivAt_id a)

theorem orbit_eq_profile (a : ℝ) (b : H) (n : ℕ) :
    orbit (a, b) n = realize (profile a (‖b‖ ^ 2) n) b := by
  induction n with
  | zero => simp [orbit, profile, realize]
  | succ n ih =>
    rw [orbit, ih]
    apply Prod.ext
    · simp [quadratic, realize, profile, norm_real_smul_sq]
      ring
    · simp [quadratic, realize, profile, smul_smul, add_smul]

def lift (J : H →ₗᵢ[ℝ] K) (X : State H) : State K := (X.1, J X.2)

theorem energy_lift (J : H →ₗᵢ[ℝ] K) (X : State H) :
    energy (lift J X) = energy X := by
  simp [energy, lift]

theorem quadratic_lift (J : H →ₗᵢ[ℝ] K) (X : State H) :
    quadratic (lift J X) = lift J (quadratic X) := by
  simp [quadratic, lift]

theorem orbit_lift (J : H →ₗᵢ[ℝ] K) (c : State H) (n : ℕ) :
    orbit (lift J c) n = lift J (orbit c n) := by
  induction n with
  | zero => simp [orbit, lift]
  | succ n ih =>
    rw [orbit, ih, quadratic_lift]
    simp [orbit, lift]

def ofRealPair (a r : ℝ) : ℂ := ⟨a, r⟩

def complexOrbit (c : ℂ) : ℕ → ℂ
  | 0 => 0
  | n + 1 => complexOrbit c n ^ 2 + c

theorem complexOrbit_eq_profile (a r : ℝ) (n : ℕ) :
    complexOrbit (ofRealPair a r) n =
      ofRealPair (profile a (r ^ 2) n).1 ((profile a (r ^ 2) n).2 * r) := by
  induction n with
  | zero => apply Complex.ext <;> simp [complexOrbit, profile, ofRealPair]
  | succ n ih =>
    rw [complexOrbit, ih]
    apply Complex.ext <;>
      simp only [ofRealPair, profile, pow_two,
        Complex.add_re, Complex.add_im, Complex.mul_re, Complex.mul_im] <;> ring

theorem energy_orbit_eq_complex_normSq (a : ℝ) (b : H) (n : ℕ) :
    energy (orbit (a, b) n) =
      Complex.normSq (complexOrbit (ofRealPair a ‖b‖) n) := by
  rw [orbit_eq_profile, complexOrbit_eq_profile]
  simp only [energy, realize, norm_real_smul_sq,
    Complex.normSq_apply, ofRealPair]
  ring

def EnergyBounded (c : State H) : Prop :=
  ∃ C : ℝ, ∀ n : ℕ, energy (orbit c n) ≤ C

def ComplexBounded (c : ℂ) : Prop :=
  ∃ C : ℝ, ∀ n : ℕ, Complex.normSq (complexOrbit c n) ≤ C

theorem complexBounded_iff_norm_bounded (c : ℂ) :
    ComplexBounded c ↔ ∃ C : ℝ, ∀ n : ℕ, ‖complexOrbit c n‖ ≤ C := by
  constructor
  · rintro ⟨C, hC⟩
    have hC0 : 0 ≤ C := by simpa [complexOrbit] using hC 0
    refine ⟨C + 1, fun n => ?_⟩
    by_cases hn : ‖complexOrbit c n‖ ≤ 1
    · linarith
    · have hs := hC n
      rw [← Complex.sq_norm] at hs
      have hp := mul_nonneg (norm_nonneg (complexOrbit c n))
        (show 0 ≤ ‖complexOrbit c n‖ - 1 by linarith)
      nlinarith
  · rintro ⟨C, hC⟩
    have hC0 : 0 ≤ C := by simpa [complexOrbit] using hC 0
    refine ⟨C ^ 2, fun n => ?_⟩
    rw [← Complex.sq_norm]
    have hp := mul_nonneg (sub_nonneg.mpr (hC n))
      (add_nonneg hC0 (norm_nonneg (complexOrbit c n)))
    nlinarith

theorem energyBounded_iff_complexBounded (a : ℝ) (b : H) :
    EnergyBounded (a, b) ↔ ComplexBounded (ofRealPair a ‖b‖) := by
  simp only [EnergyBounded, ComplexBounded, energy_orbit_eq_complex_normSq]

theorem energyBounded_lift_iff (J : H →ₗᵢ[ℝ] K) (c : State H) :
    EnergyBounded (lift J c) ↔ EnergyBounded c := by
  simp only [EnergyBounded, orbit_lift, energy_lift]

end GRWTSK.Radial.Axial
