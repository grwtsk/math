/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.CenteredQuintic
import Mathlib.Analysis.Complex.Basic
import Mathlib.Algebra.Polynomial.Derivative
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# Exact radial recovery for a quintic

Six signed readings on one stationary needle extract the centered linear
coefficient exactly. The associated norm estimate retains six separate error
hypotheses and its explicit noise amplification. The same centered polynomial
also has an explicit difference bound on a disk. These are local consequences
of the quintic fulcrum in issue #1870; no smoothing or root-selection hypothesis
is added. See the adjacent provenance record for the analytic argument.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.FieldTheoryAndPolynomials.QuinticRadialRecovery

open CenteredQuintic

/-- The coefficient of displacement degree one, with the retained center explicit. -/
def linearCoefficient (a : Coefficients ℂ) (r : ℂ) : ℂ :=
  5 * r ^ 4 + 4 * a.a4 * r ^ 3 + 3 * a.a3 * r ^ 2 + 2 * a.a2 * r + a.a1

/-- The displayed linear coefficient is the derivative of the actual quintic. -/
theorem linearCoefficient_eq_derivative (a : Coefficients ℂ) (r : ℂ) :
    linearCoefficient a r = (polynomial a).derivative.eval r := by
  simp [linearCoefficient, polynomial, Polynomial.derivative_add,
    Polynomial.derivative_mul, Polynomial.derivative_pow]
  ring

/-- Polynomial observations at signed positions on one fixed direction. -/
def radialProfile (a : Coefficients ℂ) (r u : ℂ) (s : ℝ) : ℂ :=
  value a (r + (s : ℂ) * u)

/-- The symmetric six-point derivative functional. Its value is total at zero,
but exact derivative recovery below retains the necessary nonzero-step premise. -/
def sixPoint (f : ℝ → ℂ) (h : ℝ) : ℂ :=
  (45 * (f h - f (-h)) - 9 * (f (2 * h) - f (-(2 * h))) +
    (f (3 * h) - f (-(3 * h)))) / (60 * (h : ℂ))

/-- The stencil is exactly linear under subtraction of observation functions. -/
theorem sixPoint_sub (f g : ℝ → ℂ) (h : ℝ) :
    sixPoint f h - sixPoint g h = sixPoint (fun s => f s - g s) h := by
  unfold sixPoint
  ring

/-- Exact recovery of the linear angular signal from six radial observations.
Even degrees cancel by reflection; the remaining weights cancel degrees three
and five. No root premise is necessary, since the constant cancels too. -/
theorem sixPoint_radialProfile (a : Coefficients ℂ) (r u : ℂ) (h : ℝ)
    (hh : h ≠ 0) :
    sixPoint (radialProfile a r u) h = linearCoefficient a r * u := by
  have hhC : (h : ℂ) ≠ 0 := by exact_mod_cast hh
  simp only [sixPoint, radialProfile, value, linearCoefficient,
    Complex.ofReal_neg, Complex.ofReal_mul, Complex.ofReal_ofNat]
  field_simp
  ring

/-- The same exact result stated using the actual polynomial derivative. -/
theorem sixPoint_eq_derivative (a : Coefficients ℂ) (r u : ℂ) (h : ℝ)
    (hh : h ≠ 0) :
    sixPoint (radialProfile a r u) h = (polynomial a).derivative.eval r * u := by
  rw [sixPoint_radialProfile a r u h hh, linearCoefficient_eq_derivative]

/-- A pair of opposite errors contributes at most twice the pointwise budget. -/
theorem norm_pair_sub_le (x y : ℂ) (ε : ℝ)
    (hx : ‖x‖ ≤ ε) (hy : ‖y‖ ≤ ε) : ‖x - y‖ ≤ 2 * ε := by
  calc
    ‖x - y‖ ≤ ‖x‖ + ‖y‖ := norm_sub_le x y
    _ ≤ 2 * ε := by linarith

/-- Deterministic noise amplification of the six-point functional. Only the
six sampled values are bounded; no unobserved function value is constrained. -/
theorem sixPoint_norm_le (f : ℝ → ℂ) (h ε : ℝ) (hh : h ≠ 0)
    (h1 : ‖f h‖ ≤ ε) (hm1 : ‖f (-h)‖ ≤ ε)
    (h2 : ‖f (2 * h)‖ ≤ ε) (hm2 : ‖f (-(2 * h))‖ ≤ ε)
    (h3 : ‖f (3 * h)‖ ≤ ε) (hm3 : ‖f (-(3 * h))‖ ≤ ε) :
    ‖sixPoint f h‖ ≤ 11 * ε / (6 * |h|) := by
  have hp1 := norm_pair_sub_le (f h) (f (-h)) ε h1 hm1
  have hp2 := norm_pair_sub_le (f (2 * h)) (f (-(2 * h))) ε h2 hm2
  have hp3 := norm_pair_sub_le (f (3 * h)) (f (-(3 * h))) ε h3 hm3
  have hnum :
      ‖45 * (f h - f (-h)) - 9 * (f (2 * h) - f (-(2 * h))) +
          (f (3 * h) - f (-(3 * h)))‖ ≤ 110 * ε := by
    calc
      _ ≤ ‖(45 : ℂ) * (f h - f (-h))‖ +
          ‖(9 : ℂ) * (f (2 * h) - f (-(2 * h)))‖ +
          ‖f (3 * h) - f (-(3 * h))‖ :=
        (norm_add_le _ _).trans (add_le_add (norm_sub_le _ _) le_rfl)
      _ = 45 * ‖f h - f (-h)‖ + 9 * ‖f (2 * h) - f (-(2 * h))‖ +
          ‖f (3 * h) - f (-(3 * h))‖ := by norm_num [norm_mul]
      _ ≤ 110 * ε := by linarith
  have habs : 0 < |h| := abs_pos.mpr hh
  unfold sixPoint
  rw [norm_div, norm_mul, Complex.norm_real, Real.norm_eq_abs]
  norm_num only [Complex.norm_ofNat]
  calc
    _ ≤ (110 * ε) / (60 * |h|) :=
      div_le_div_of_nonneg_right hnum (by positivity)
    _ = 11 * ε / (6 * |h|) := by ring

/-- Six bounded measurement errors give the exact radial signal plus a
controlled complex error. -/
theorem sixPoint_error_le (a : Coefficients ℂ) (r u : ℂ)
    (f : ℝ → ℂ) (h ε : ℝ) (hh : h ≠ 0)
    (h1 : ‖f h - radialProfile a r u h‖ ≤ ε)
    (hm1 : ‖f (-h) - radialProfile a r u (-h)‖ ≤ ε)
    (h2 : ‖f (2 * h) - radialProfile a r u (2 * h)‖ ≤ ε)
    (hm2 : ‖f (-(2 * h)) - radialProfile a r u (-(2 * h))‖ ≤ ε)
    (h3 : ‖f (3 * h) - radialProfile a r u (3 * h)‖ ≤ ε)
    (hm3 : ‖f (-(3 * h)) - radialProfile a r u (-(3 * h))‖ ≤ ε) :
    ‖sixPoint f h - linearCoefficient a r * u‖ ≤ 11 * ε / (6 * |h|) := by
  rw [← sixPoint_radialProfile a r u h hh, sixPoint_sub]
  exact sixPoint_norm_le _ h ε hh h1 hm1 h2 hm2 h3 hm3

/-- The two labeled endpoints of the unit-parameter needle remove its center
and its pivot position exactly. -/
theorem endpoint_difference (r u : ℂ) (b : ℝ) :
    (r + ((1 - b : ℝ) : ℂ) * u) - (r + ((-b : ℝ) : ℂ) * u) = u := by
  simp only [Complex.ofReal_sub, Complex.ofReal_neg, Complex.ofReal_one]
  ring

/-- Independent endpoint error budgets add under subtraction. -/
theorem endpoint_error_le (r u zplus zminus : ℂ) (b εplus εminus : ℝ)
    (hp : ‖zplus - (r + ((1 - b : ℝ) : ℂ) * u)‖ ≤ εplus)
    (hm : ‖zminus - (r + ((-b : ℝ) : ℂ) * u)‖ ≤ εminus) :
    ‖(zplus - zminus) - u‖ ≤ εplus + εminus := by
  have h : (zplus - zminus) - u =
      (zplus - (r + ((1 - b : ℝ) : ℂ) * u)) -
      (zminus - (r + ((-b : ℝ) : ℂ) * u)) := by
    simp only [Complex.ofReal_sub, Complex.ofReal_neg, Complex.ofReal_one]
    ring
  rw [h]
  exact (norm_sub_le _ _).trans (add_le_add hp hm)

/-- The nonlinear coefficients of the actual centered quintic. -/
def quadraticCoefficient (a : Coefficients ℂ) (r : ℂ) : ℂ :=
  10 * r ^ 3 + 6 * a.a4 * r ^ 2 + 3 * a.a3 * r + a.a2

/-- The displacement-cubic coefficient. -/
def cubicCoefficient (a : Coefficients ℂ) (r : ℂ) : ℂ :=
  10 * r ^ 2 + 4 * a.a4 * r + a.a3

/-- The displacement-quartic coefficient. -/
def quarticCoefficient (a : Coefficients ℂ) (r : ℂ) : ℂ := 5 * r + a.a4

/-- The higher-degree part after subtracting the centered linear term. -/
def nonlinearPart (a : Coefficients ℂ) (r w : ℂ) : ℂ :=
  quadraticCoefficient a r * w ^ 2 + cubicCoefficient a r * w ^ 3 +
    quarticCoefficient a r * w ^ 4 + w ^ 5

/-- Exact constant, linear, and nonlinear splitting; valid even before imposing
the root equation at the selected center. -/
theorem centered_linear_split (a : Coefficients ℂ) (r w : ℂ) :
    value a (r + w) = value a r + linearCoefficient a r * w + nonlinearPart a r w := by
  unfold value linearCoefficient nonlinearPart quadraticCoefficient cubicCoefficient
    quarticCoefficient
  ring

/-- Elementary power-difference bound on a closed disk, proved by induction. -/
theorem norm_pow_sub_pow_le (w v : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hw : ‖w‖ ≤ R) (hv : ‖v‖ ≤ R) (n : ℕ) :
    ‖w ^ (n + 1) - v ^ (n + 1)‖ ≤ ((n + 1 : ℕ) : ℝ) * R ^ n * ‖w - v‖ := by
  induction n with
  | zero => simp
  | succ n ih =>
      have hpow : ‖v ^ (n + 1)‖ ≤ R ^ (n + 1) := by
        rw [norm_pow]
        gcongr
      have hid : w ^ (n + 1 + 1) - v ^ (n + 1 + 1) =
          w * (w ^ (n + 1) - v ^ (n + 1)) + (w - v) * v ^ (n + 1) := by
        ring
      change ‖w ^ (n + 1 + 1) - v ^ (n + 1 + 1)‖ ≤ _
      rw [hid]
      calc
        _ ≤ ‖w * (w ^ (n + 1) - v ^ (n + 1))‖ +
            ‖(w - v) * v ^ (n + 1)‖ := norm_add_le _ _
        _ = ‖w‖ * ‖w ^ (n + 1) - v ^ (n + 1)‖ +
            ‖w - v‖ * ‖v ^ (n + 1)‖ := by rw [norm_mul, norm_mul]
        _ ≤ R * (((n + 1 : ℕ) : ℝ) * R ^ n * ‖w - v‖) +
            ‖w - v‖ * R ^ (n + 1) := by gcongr
        _ = ((n.succ + 1 : ℕ) : ℝ) * R ^ n.succ * ‖w - v‖ := by
          push_cast
          simp only [pow_succ]
          ring

/-- A completely explicit Lipschitz bound for the nonlinear part on radius R. -/
def nonlinearBound (a : Coefficients ℂ) (r : ℂ) (R : ℝ) : ℝ :=
  2 * ‖quadraticCoefficient a r‖ * R +
    3 * ‖cubicCoefficient a r‖ * R ^ 2 +
    4 * ‖quarticCoefficient a r‖ * R ^ 3 + 5 * R ^ 4

/-- The nonlinear bound is nonnegative on nonnegative radii. -/
theorem nonlinearBound_nonneg (a : Coefficients ℂ) (r : ℂ) (R : ℝ)
    (hR : 0 ≤ R) : 0 ≤ nonlinearBound a r R := by
  unfold nonlinearBound
  positivity

/-- Difference estimate obtained from the actual four higher-degree terms. -/
theorem nonlinearPart_sub_le (a : Coefficients ℂ) (r w v : ℂ) (R : ℝ)
    (hR : 0 ≤ R) (hw : ‖w‖ ≤ R) (hv : ‖v‖ ≤ R) :
    ‖nonlinearPart a r w - nonlinearPart a r v‖ ≤
      nonlinearBound a r R * ‖w - v‖ := by
  have h2 := norm_pow_sub_pow_le w v R hR hw hv 1
  have h3 := norm_pow_sub_pow_le w v R hR hw hv 2
  have h4 := norm_pow_sub_pow_le w v R hR hw hv 3
  have h5 := norm_pow_sub_pow_le w v R hR hw hv 4
  norm_num only [Nat.reduceAdd, Nat.cast_ofNat, pow_one] at h2 h3 h4 h5
  have hid : nonlinearPart a r w - nonlinearPart a r v =
      quadraticCoefficient a r * (w ^ 2 - v ^ 2) +
      cubicCoefficient a r * (w ^ 3 - v ^ 3) +
      quarticCoefficient a r * (w ^ 4 - v ^ 4) + (w ^ 5 - v ^ 5) := by
    unfold nonlinearPart
    ring
  rw [hid]
  calc
    _ ≤ ‖quadraticCoefficient a r * (w ^ 2 - v ^ 2)‖ +
        ‖cubicCoefficient a r * (w ^ 3 - v ^ 3)‖ +
        ‖quarticCoefficient a r * (w ^ 4 - v ^ 4)‖ + ‖w ^ 5 - v ^ 5‖ := by
      exact (norm_add_le _ _).trans
        (add_le_add ((norm_add_le _ _).trans
          (add_le_add (norm_add_le _ _) le_rfl)) le_rfl)
    _ = ‖quadraticCoefficient a r‖ * ‖w ^ 2 - v ^ 2‖ +
        ‖cubicCoefficient a r‖ * ‖w ^ 3 - v ^ 3‖ +
        ‖quarticCoefficient a r‖ * ‖w ^ 4 - v ^ 4‖ + ‖w ^ 5 - v ^ 5‖ := by
      simp only [norm_mul]
    _ ≤ ‖quadraticCoefficient a r‖ * (2 * R * ‖w - v‖) +
        ‖cubicCoefficient a r‖ * (3 * R ^ 2 * ‖w - v‖) +
        ‖quarticCoefficient a r‖ * (4 * R ^ 3 * ‖w - v‖) +
        5 * R ^ 4 * ‖w - v‖ := by gcongr
    _ = nonlinearBound a r R * ‖w - v‖ := by unfold nonlinearBound; ring

/-- Uniform lower difference bound for the actual quintic on the centered disk.
A positive right coefficient certifies injectivity throughout that disk. -/
theorem centered_difference_lower (a : Coefficients ℂ) (r w v : ℂ) (R : ℝ)
    (hR : 0 ≤ R) (hw : ‖w‖ ≤ R) (hv : ‖v‖ ≤ R) :
    (‖linearCoefficient a r‖ - nonlinearBound a r R) * ‖w - v‖ ≤
      ‖value a (r + w) - value a (r + v)‖ := by
  have htail := nonlinearPart_sub_le a r w v R hR hw hv
  have hid : linearCoefficient a r * (w - v) =
      (value a (r + w) - value a (r + v)) -
        (nonlinearPart a r w - nonlinearPart a r v) := by
    rw [centered_linear_split, centered_linear_split]
    ring
  have htri := norm_sub_le (value a (r + w) - value a (r + v))
    (nonlinearPart a r w - nonlinearPart a r v)
  rw [← hid, norm_mul] at htri
  nlinarith

/-- Certified inverse Lipschitz estimate, retaining the explicit positive margin. -/
theorem centered_inverse_bound (a : Coefficients ℂ) (r w v : ℂ) (R : ℝ)
    (hR : 0 ≤ R) (hw : ‖w‖ ≤ R) (hv : ‖v‖ ≤ R)
    (hmargin : nonlinearBound a r R < ‖linearCoefficient a r‖) :
    ‖w - v‖ ≤ ‖value a (r + w) - value a (r + v)‖ /
      (‖linearCoefficient a r‖ - nonlinearBound a r R) := by
  apply (le_div_iff₀ (sub_pos.mpr hmargin)).mpr
  simpa only [mul_comm] using centered_difference_lower a r w v R hR hw hv

/-- The certified disk contains no two distinct displacements with the same reading. -/
theorem centered_injective_on_disk (a : Coefficients ℂ) (r : ℂ) (R : ℝ)
    (hR : 0 ≤ R) (hmargin : nonlinearBound a r R < ‖linearCoefficient a r‖) :
    Set.InjOn (fun w : ℂ => value a (r + w)) {w | ‖w‖ ≤ R} := by
  intro w hw v hv heq
  change value a (r + w) = value a (r + v) at heq
  have h := centered_inverse_bound a r w v R hR hw hv hmargin
  rw [heq, sub_self, norm_zero, zero_div] at h
  exact sub_eq_zero.mp (norm_eq_zero.mp (le_antisymm h (norm_nonneg _)))

end GRWTSK.FieldTheoryAndPolynomials.QuinticRadialRecovery
