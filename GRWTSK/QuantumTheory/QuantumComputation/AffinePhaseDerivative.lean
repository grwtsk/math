/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Basic.Complex.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# Affine phase derivatives for a Pauli expectation

An affine wire flips under a fixed XOR shift exactly when its linear part
pairs to one with the shift. Subtracting phase exponents at the two inputs
leaves a constant plus twice a signed sum of the flipped Boolean forms.
Their residues modulo four are quadratic with even cross coefficients.

The final lemmas split fourth-root phases into sign characters and eliminate
a coupled pair of bits in a quadratic sign sum. The accompanying note
`AffinePhaseDerivative.md` gives the circuit semantics and complexity analysis.
-/

namespace GRWTSK.QuantumComputation.AffinePhaseDerivative

def bit (b : Bool) : ℤ := if b then 1 else 0

/-- Subtracting the shifted phase drops unchanged gates and doubles the
variable part of each changed gate. The sign corresponds to bra at x XOR d. -/
theorem shifted_phase_difference {ι : Type*} (s : Finset ι)
    (weight : ι → ℤ) (wire flip : ι → Bool) :
    (∑ i ∈ s, weight i * bit (wire i)) -
        (∑ i ∈ s, weight i * bit (wire i ^^ flip i)) =
      (∑ i ∈ s, if flip i then -(weight i) else 0) +
        2 * ∑ i ∈ s, if flip i then weight i * bit (wire i) else 0 := by
  rw [← Finset.sum_sub_distrib, Finset.mul_sum, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  cases hf : flip i <;> cases hw : wire i <;> simp [bit]
  ring

/-- Sum of the selected bit values, in the phase ring modulo four. -/
def singles : List Bool → ZMod 4
  | [] => 0
  | b :: bs => (bit b : ZMod 4) + singles bs

/-- The sum of products over unordered pairs of distinct positions. -/
def pairs : List Bool → ZMod 4
  | [] => 0
  | b :: bs => (bit b : ZMod 4) * singles bs + pairs bs

private theorem xor_value (x y : Bool) :
    (bit (x ^^ y) : ZMod 4) =
      (bit x : ZMod 4) + (bit y : ZMod 4) - 2 * (bit x : ZMod 4) * (bit y : ZMod 4) := by
  cases x <;> cases y <;> decide

/-- A parity of any length represents a quadratic expression modulo four.
Including a constant true bit handles an affine offset. -/
theorem parity_mod_four (bs : List Bool) :
    (bit (bs.foldr Bool.xor false) : ZMod 4) = singles bs - 2 * pairs bs := by
  induction bs with
  | nil => decide
  | cons b bs ih =>
    rw [List.foldr_cons, xor_value, ih, singles, pairs]
    ring_nf
    simp [show (4 : ZMod 4) = 0 by decide]

def signBit (b : Bool) : ℤ := if b then -1 else 1

/-- Divide a fourth-root phase into its two real sign characters. -/
theorem fourth_root_split (lo hi : Bool) :
    Complex.I ^ (lo.toNat + 2 * hi.toNat) =
      ((1 + Complex.I) * (signBit hi : ℂ) +
       (1 - Complex.I) * (signBit (hi ^^ lo) : ℂ)) / 2 := by
  cases lo <;> cases hi <;> norm_num [signBit, pow_succ] <;> ring_nf

/-- Summing over a pair coupled by xy eliminates both variables and adds the
product of their two external Boolean linear forms to the remaining phase. -/
theorem signed_pair_elimination (a b c : Bool) :
    (∑ x : Bool, ∑ y : Bool, signBit ((x && y) ^^ (x && a) ^^ (y && b) ^^ c)) =
      2 * signBit (c ^^ (a && b)) := by
  cases a <;> cases b <;> cases c <;> decide

end GRWTSK.QuantumComputation.AffinePhaseDerivative
