/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Algebra.ContinuedFractions.Computation.ApproximationCorollaries
import Mathlib.Algebra.ContinuedFractions.Computation.TerminatesIffRat
import Mathlib.NumberTheory.Real.Irrational
import Mathlib.Analysis.Normed.Field.Lemmas
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Continued-fraction errors at square roots of primes

This module uses Mathlib's actual continued-fraction algorithm `GenContFract.of`
and its convergents. For a prime `p`, the root `sqrt p` is irrational, so the
algorithm never terminates and no finite convergent equals the root.

The signed error is `convergent - root`. Its sign alternates strictly, its
limit is zero, and its reciprocal has the same alternating signs with norm
tending to infinity. The original continued-fraction denominators are positive;
the denominator tending to zero in the reciprocal chart is the signed error.

No periodicity of complete quotients or convergents is assumed or proved here.
The source correspondence, exact error formula, and verification evidence are
recorded in `PrimeRootContinuedFraction.md`.
-/

set_option autoImplicit false
noncomputable section

open scoped Topology
open Filter

namespace GRWTSK.NumberTheory.PrimeRootContinuedFraction

/-- The chosen interpretation of a root of a prime is its positive real square
root. The prime hypothesis belongs to the theorems, not to this definition. -/
def root (p : ℕ) : ℝ := Real.sqrt p

/-- The actual Mathlib continued fraction of the root, computed by repeated
integer-part extraction and inversion of the fractional part. -/
def continuedFraction (p : ℕ) : GenContFract ℝ := GenContFract.of (root p)

/-- The actual nth convergent supplied by Mathlib's continuant recurrence.
This is not a freely chosen or assumed approximation sequence. -/
def convergent (p n : ℕ) : ℝ := (continuedFraction p).convs n

/-- Signed displacement of a finite convergent from the retained root.
Source: the user's sign-error interpretation, with the sign convention explicit. -/
def signedError (p n : ℕ) : ℝ := convergent p n - root p

/-- Reciprocal error coordinate. For a prime, its denominator is proved
nonzero at every finite stage and tends to zero only in the limit. -/
def reciprocalError (p n : ℕ) : ℝ := (signedError p n)⁻¹

/-- Square roots of primes are irrational.
Source: pinned Mathlib `Nat.Prime.irrational_sqrt`, specialized to `root`. -/
theorem root_irrational (p : ℕ) (hp : p.Prime) : Irrational (root p) :=
  hp.irrational_sqrt

/-- The actual continued-fraction algorithm does not terminate at a prime
square root. Source: irrationality and Mathlib's termination/rationality equivalence. -/
theorem continuedFraction_not_terminates (p : ℕ) (hp : p.Prime) :
    ¬ (continuedFraction p).Terminates := by
  intro h
  obtain ⟨q, hq⟩ := (GenContFract.terminates_iff_rat (root p)).mp h
  exact (root_irrational p hp).ne_rat q hq

/-- No individual position terminates the continued fraction.
Source: termination at one position would witness `Terminates`. -/
theorem continuedFraction_not_terminatedAt (p : ℕ) (hp : p.Prime) (n : ℕ) :
    ¬ (continuedFraction p).TerminatedAt n := by
  intro h
  exact continuedFraction_not_terminates p hp ⟨n, h⟩

/-- Every actual convergent has a rational value.
Source: `GenContFract.exists_rat_eq_nth_conv`; primality is unnecessary here. -/
theorem convergent_rational (p n : ℕ) :
    ∃ q : ℚ, convergent p n = (q : ℝ) :=
  GenContFract.exists_rat_eq_nth_conv (root p) n

/-- Actual convergents admit integer numerators and positive natural
denominators. Source: the rational value's canonical numerator and denominator. -/
theorem convergent_integer_coordinates (p n : ℕ) :
    ∃ A : ℤ, ∃ B : ℕ, 0 < B ∧ convergent p n = (A : ℝ) / (B : ℝ) := by
  obtain ⟨q, hq⟩ := convergent_rational p n
  exact ⟨q.num, q.den, q.den_pos, hq.trans (Rat.cast_def q)⟩

/-- A finite convergent cannot equal the irrational prime root.
Source: the actual rational-convergent theorem and prime-root irrationality. -/
theorem convergent_ne_root (p : ℕ) (hp : p.Prime) (n : ℕ) :
    convergent p n ≠ root p := by
  obtain ⟨q, hq⟩ := convergent_rational p n
  intro h
  exact (root_irrational p hp).ne_rat q (h.symm.trans hq)

/-- The signed error has no finite zero.
Source: subtracting two unequal values cannot give zero. -/
theorem signedError_ne_zero (p : ℕ) (hp : p.Prime) (n : ℕ) :
    signedError p n ≠ 0 :=
  sub_ne_zero.mpr (convergent_ne_root p hp n)

/-- Every integer/fractional state in the actual algorithm exists.
Source: nontermination and Mathlib's stream/continued-fraction translation. -/
theorem stream_exists (p : ℕ) (hp : p.Prime) (n : ℕ) :
    ∃ s : GenContFract.IntFractPair ℝ,
      GenContFract.IntFractPair.stream (root p) n = some s := by
  cases n with
  | zero => exact ⟨GenContFract.IntFractPair.of (root p), rfl⟩
  | succ n =>
      apply Option.ne_none_iff_exists'.mp
      intro h
      exact continuedFraction_not_terminatedAt p hp n
        (GenContFract.of_terminatedAt_n_iff_succ_nth_intFractPair_stream_eq_none.mpr h)

/-- Every occurring fractional part is strictly positive. A zero would stop
the algorithm at the next state, contrary to prime-root nontermination. -/
theorem stream_fractionalPart_pos (p : ℕ) (hp : p.Prime) (n : ℕ)
    {s : GenContFract.IntFractPair ℝ}
    (hs : GenContFract.IntFractPair.stream (root p) n = some s) : 0 < s.fr := by
  have hnonneg := GenContFract.IntFractPair.nth_stream_fr_nonneg hs
  have hne : s.fr ≠ 0 := by
    intro hzero
    have hnone := GenContFract.IntFractPair.stream_eq_none_of_fr_eq_zero hs hzero
    exact continuedFraction_not_terminatedAt p hp n
      (GenContFract.of_terminatedAt_n_iff_succ_nth_intFractPair_stream_eq_none.mpr hnone)
  exact lt_of_le_of_ne hnonneg hne.symm

/-- The original continued-fraction denominators are positive, so they are
not the vanishing denominator of the reciprocal-error coordinate.
Source: Mathlib bounds them below by the positive successor Fibonacci number. -/
theorem denominator_pos (p : ℕ) (hp : p.Prime) (n : ℕ) :
    0 < (continuedFraction p).dens n := by
  have hbound := GenContFract.succ_nth_fib_le_of_nth_den
    (v := root p) (n := n)
    (Or.inr (continuedFraction_not_terminatedAt p hp (n-1)))
  have hfib : (0 : ℝ) < Nat.fib (n+1) := by
    exact_mod_cast Nat.fib_pos.mpr (Nat.succ_pos n)
  exact hfib.trans_le hbound

/-- The actual adjacent continuants have alternating determinant.
Source: `SimpContFract.determinant`, with its nontermination premise proved. -/
theorem adjacent_determinant (p : ℕ) (hp : p.Prime) (n : ℕ) :
    (continuedFraction p).nums n * (continuedFraction p).dens (n+1) -
      (continuedFraction p).dens n * (continuedFraction p).nums (n+1) =
        (-1 : ℝ) ^ (n+1) :=
  (SimpContFract.of (root p)).determinant
    (continuedFraction_not_terminatedAt p hp n)

/-- Exact signed-error parity with a proved positive denominator.
Source: Mathlib's `sub_convs_eq`, the positive fractional part, and positive
continuant denominators. The displayed sign convention is convergent minus root. -/
theorem signedError_eq_neg_one_pow_div (p : ℕ) (hp : p.Prime) (n : ℕ) :
    ∃ D : ℝ, 0 < D ∧ signedError p n = (-1 : ℝ) ^ (n+1) / D := by
  obtain ⟨s, hs⟩ := stream_exists p hp n
  have hfr := stream_fractionalPart_pos p hp n hs
  let B := ((continuedFraction p).contsAux (n+1)).b
  let pB := ((continuedFraction p).contsAux n).b
  let D := B * (s.fr⁻¹ * B + pB)
  have hB : 0 < B := denominator_pos p hp n
  have hpB : 0 ≤ pB := GenContFract.zero_le_of_contsAux_b
  have hD : 0 < D := mul_pos hB
    (add_pos_of_pos_of_nonneg (mul_pos (inv_pos.mpr hfr) hB) hpB)
  have he : root p - convergent p n = (-1 : ℝ)^n / D := by
    simpa [convergent, continuedFraction, D, B, pB, hfr.ne'] using
      (GenContFract.sub_convs_eq hs)
  refine ⟨D, hD, ?_⟩
  calc
    signedError p n = -(root p - convergent p n) := by unfold signedError; ring
    _ = -((-1 : ℝ)^n / D) := by rw [he]
    _ = (-1 : ℝ)^(n+1) / D := by rw [pow_succ]; ring

/-- Multiplying the signed error by its prescribed parity sign is strictly
positive. Source: the exact positive-denominator representation above. -/
theorem signedError_signed_pos (p : ℕ) (hp : p.Prime) (n : ℕ) :
    0 < (-1 : ℝ)^(n+1) * signedError p n := by
  obtain ⟨D, hD, he⟩ := signedError_eq_neg_one_pow_div p hp n
  rw [he, ← mul_div_assoc, ← mul_pow]
  norm_num
  exact hD

/-- Consecutive actual errors have opposite nonzero signs.
Source: consecutive parity powers multiply to minus one, and both exact
denominators are positive. No finite zero crossing is asserted. -/
theorem signedError_alternates (p : ℕ) (hp : p.Prime) (n : ℕ) :
    signedError p n * signedError p (n+1) < 0 := by
  obtain ⟨D, hD, he⟩ := signedError_eq_neg_one_pow_div p hp n
  obtain ⟨E, hE, hf⟩ := signedError_eq_neg_one_pow_div p hp (n+1)
  have hsign : (-1 : ℝ)^(n+1) * (-1 : ℝ)^(n+1+1) = -1 := by
    rw [pow_succ (-1 : ℝ) (n+1), ← mul_assoc, ← mul_pow]
    norm_num
  rw [he, hf, div_mul_div_comm, hsign]
  exact div_neg_of_neg_of_pos (by norm_num) (mul_pos hD hE)

/-- The actual convergent denominators bound the absolute error.
Source: Mathlib's `abs_sub_convs_le`; absolute value removes the sign convention. -/
theorem signedError_abs_le (p : ℕ) (hp : p.Prime) (n : ℕ) :
    |signedError p n| ≤
      1 / ((continuedFraction p).dens n * (continuedFraction p).dens (n+1)) := by
  simpa only [signedError, convergent, continuedFraction, abs_sub_comm] using
    GenContFract.abs_sub_convs_le (continuedFraction_not_terminatedAt p hp n)

/-- Actual convergent errors tend to zero. Primality is unnecessary for this
limit; it is needed to show that the limiting value is never attained finitely.
Source: `GenContFract.of_convergence` and subtraction of the limiting constant. -/
theorem signedError_tendsto_zero (p : ℕ) :
    Tendsto (signedError p) atTop (𝓝 0) := by
  have h := (GenContFract.of_convergence (root p)).sub
    (tendsto_const_nhds (x := root p))
  change Tendsto (fun n => (GenContFract.of (root p)).convs n - root p) atTop (𝓝 0)
  simpa only [sub_self] using h

/-- Every reciprocal error is defined at a nonzero finite real argument.
Source: prime-root error nonvanishing and the field inverse law. -/
theorem reciprocalError_ne_zero (p : ℕ) (hp : p.Prime) (n : ℕ) :
    reciprocalError p n ≠ 0 := inv_ne_zero (signedError_ne_zero p hp n)

/-- The reciprocal error has the same prescribed parity sign as the error.
Source: inversion preserves strict positivity and fixes the parity signs ±1. -/
theorem reciprocalError_signed_pos (p : ℕ) (hp : p.Prime) (n : ℕ) :
    0 < (-1 : ℝ)^(n+1) * reciprocalError p n := by
  have h := inv_pos.mpr (signedError_signed_pos p hp n)
  simpa only [mul_inv, ← inv_pow, inv_neg_one, reciprocalError] using h

/-- Consecutive reciprocal errors also have opposite nonzero signs.
Source: the inverse of a negative product is negative. -/
theorem reciprocalError_alternates (p : ℕ) (hp : p.Prime) (n : ℕ) :
    reciprocalError p n * reciprocalError p (n+1) < 0 := by
  change (signedError p n)⁻¹ * (signedError p (n+1))⁻¹ < 0
  rw [← mul_inv]
  exact inv_lt_zero.mpr (signedError_alternates p hp n)

/-- The prime-root error approaches zero through nonzero values.
Source: the proved limit and finite nonvanishing, expressed in a punctured neighborhood. -/
theorem signedError_tendsto_punctured_zero (p : ℕ) (hp : p.Prime) :
    Tendsto (signedError p) atTop (𝓝[≠] 0) := by
  apply tendsto_nhdsWithin_iff.mpr
  refine ⟨signedError_tendsto_zero p, Filter.Eventually.of_forall ?_⟩
  intro n
  exact signedError_ne_zero p hp n

/-- The reciprocal error's norm tends to infinity as its nonzero denominator
tends to zero. Source: `tendsto_norm_inv_nhdsNE_zero_atTop`. This is a filter
limit of real values, not an assignment of a real value to division by zero. -/
theorem reciprocalError_norm_tendsto_atTop (p : ℕ) (hp : p.Prime) :
    Tendsto (fun n => ‖reciprocalError p n‖) atTop atTop := by
  exact tendsto_norm_inv_nhdsNE_zero_atTop.comp
    (signedError_tendsto_punctured_zero p hp)

end GRWTSK.NumberTheory.PrimeRootContinuedFraction
