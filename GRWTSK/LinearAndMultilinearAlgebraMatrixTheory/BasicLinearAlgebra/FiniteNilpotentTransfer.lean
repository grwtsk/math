/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Algebra.Ring.GeomSum
import Mathlib.Tactic.NoncommRing

/-!
# Finite nilpotent inversion and acyclic perturbation

The finite sum is explicit. Its truncation index is an input with a proved
nilpotence equation, not a bound inferred from geometry or from local arity.
In an endomorphism ring, `d * d = 0` is the differential equation and
`d * h + h * d = 1` is a contraction of the entire acyclic complex.
The construction below gives a contraction after a supplied square-zero
perturbation and transports it along supplied comparison maps.

An ordinary sphere chain complex is not acyclic. A geometric application of
this theorem must identify an acyclic cone, kernel, or relative piece. The
single-ring comparison at the end acts on one carrier; `SplitContraction`
provides a separate typed comparison between distinct modules.

For a contraction onto a nonzero smaller complex, one must also perturb the
inclusion, projection, and small differential. That more general theorem and
the geometric seed/comparison/coverage bound are not asserted here.
-/

namespace GRWTSK.FiniteNilpotentTransfer

open Finset

variable {R : Type*} [Ring R]

/-- The finite alternating inverse candidate, with exactly `n` terms. -/
def finiteInverse (k : R) (n : ℕ) : R :=
  ∑ j ∈ range n, (-k) ^ j

/-- The exact truncation remainder on the left. -/
theorem left_remainder (k : R) (n : ℕ) :
    (1 + k) * finiteInverse k n = 1 - (-k) ^ n := by
  simpa [finiteInverse] using mul_neg_geom_sum (-k) n

/-- The exact truncation remainder on the right. -/
theorem right_remainder (k : R) (n : ℕ) :
    finiteInverse k n * (1 + k) = 1 - (-k) ^ n := by
  simpa [finiteInverse] using geom_sum_mul_neg (-k) n

theorem neg_pow_eq_zero {k : R} {n : ℕ} (hnil : k ^ n = 0) :
    (-k) ^ n = 0 := by
  rw [neg_pow, hnil, mul_zero]

/-- Nilpotence removes the truncation remainder. -/
theorem finiteInverse_left {k : R} {n : ℕ} (hnil : k ^ n = 0) :
    (1 + k) * finiteInverse k n = 1 := by
  rw [left_remainder, neg_pow_eq_zero hnil, sub_zero]

theorem finiteInverse_right {k : R} {n : ℕ} (hnil : k ^ n = 0) :
    finiteInverse k n * (1 + k) = 1 := by
  rw [right_remainder, neg_pow_eq_zero hnil, sub_zero]

/-- Two valid truncation bounds produce the same inverse. -/
theorem finiteInverse_independent {k : R} {n m : ℕ}
    (hn : k ^ n = 0) (hm : k ^ m = 0) :
    finiteInverse k n = finiteInverse k m := by
  calc
    finiteInverse k n = finiteInverse k n * ((1 + k) * finiteInverse k m) := by
      rw [finiteInverse_left hm, mul_one]
    _ = (finiteInverse k n * (1 + k)) * finiteInverse k m := by rw [mul_assoc]
    _ = finiteInverse k m := by rw [finiteInverse_right hn, one_mul]

/-- A square-zero perturbation intertwines with the original differential.
The contraction identity is essential in this calculation. -/
theorem perturbation_intertwining (d h delta : R)
    (hd : d * d = 0) (hpert : (d + delta) * (d + delta) = 0)
    (hcontract : d * h + h * d = 1) :
    (d + delta) * (1 + delta * h) = (1 + delta * h) * d := by
  calc
    (d + delta) * (1 + delta * h) =
        (1 + delta * h) * d +
          ((d + delta) * (d + delta) - d * d) * h +
          delta * (1 - (d * h + h * d)) := by noncomm_ring
    _ = (1 + delta * h) * d := by rw [hd, hpert, hcontract]; simp

/-- The inverse carries the perturbed differential back to the original one. -/
theorem inverse_intertwining (d h delta : R) (n : ℕ)
    (hd : d * d = 0) (hpert : (d + delta) * (d + delta) = 0)
    (hcontract : d * h + h * d = 1) (hnil : (delta * h) ^ n = 0) :
    finiteInverse (delta * h) n * (d + delta) =
      d * finiteInverse (delta * h) n := by
  let q := finiteInverse (delta * h) n
  have hl : (1 + delta * h) * q = 1 := finiteInverse_left hnil
  have hr : q * (1 + delta * h) = 1 := finiteInverse_right hnil
  have hi := perturbation_intertwining d h delta hd hpert hcontract
  change q * (d + delta) = d * q
  calc
    q * (d + delta) = q * (d + delta) * ((1 + delta * h) * q) := by
      rw [hl, mul_one]
    _ = q * ((d + delta) * (1 + delta * h)) * q := by noncomm_ring
    _ = q * ((1 + delta * h) * d) * q := by rw [hi]
    _ = (q * (1 + delta * h)) * d * q := by noncomm_ring
    _ = d * q := by rw [hr, one_mul]

/-- An explicitly finite contraction of the perturbed acyclic complex. -/
def perturbedContraction (h delta : R) (n : ℕ) : R :=
  h * finiteInverse (delta * h) n

/-- The finite alternating formula is a genuine contraction, under the full
square-zero and nilpotence hypotheses. No infinite convergence is used. -/
theorem perturbedContraction_identity (d h delta : R) (n : ℕ)
    (hd : d * d = 0) (hpert : (d + delta) * (d + delta) = 0)
    (hcontract : d * h + h * d = 1) (hnil : (delta * h) ^ n = 0) :
    (d + delta) * perturbedContraction h delta n +
      perturbedContraction h delta n * (d + delta) = 1 := by
  have hi := inverse_intertwining d h delta n hd hpert hcontract hnil
  have hf : (d + delta) * h + h * d = 1 + delta * h := by
    calc
      (d + delta) * h + h * d = (d * h + h * d) + delta * h := by noncomm_ring
      _ = 1 + delta * h := by rw [hcontract]
  unfold perturbedContraction
  calc
    (d + delta) * (h * finiteInverse (delta * h) n) +
        h * finiteInverse (delta * h) n * (d + delta) =
        ((d + delta) * h) * finiteInverse (delta * h) n +
        h * (finiteInverse (delta * h) n * (d + delta)) := by noncomm_ring
    _ = ((d + delta) * h) * finiteInverse (delta * h) n +
        h * (d * finiteInverse (delta * h) n) := by rw [hi]
    _ = ((d + delta) * h + h * d) * finiteInverse (delta * h) n := by noncomm_ring
    _ = 1 := by rw [hf, finiteInverse_left hnil]

/-- Transport of a contraction through a supplied split comparison on one
carrier. In composition notation, `inclusion` goes from the `d` complex to
the `e` complex and `projection` goes back; their product is the identity of
the target `e` complex. For distinct carriers use `SplitContraction`.
For a geometric application these maps and equations must be constructed
and bounded independently. -/
theorem contraction_transport (d e h inclusion projection : R)
    (hcontract : d * h + h * d = 1)
    (hleft : e * inclusion = inclusion * d)
    (hright : d * projection = projection * e)
    (hsplit : inclusion * projection = 1) :
    e * (inclusion * h * projection) + (inclusion * h * projection) * e = 1 := by
  calc
    e * (inclusion * h * projection) + (inclusion * h * projection) * e =
        (e * inclusion) * h * projection + inclusion * h * (projection * e) := by
      noncomm_ring
    _ = (inclusion * d) * h * projection + inclusion * h * (d * projection) := by
      rw [hleft, ← hright]
    _ = inclusion * (d * h + h * d) * projection := by noncomm_ring
    _ = 1 := by rw [hcontract, mul_one, hsplit]

end GRWTSK.FiniteNilpotentTransfer
