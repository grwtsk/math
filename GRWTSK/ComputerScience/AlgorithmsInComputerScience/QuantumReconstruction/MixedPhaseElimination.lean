/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.QuantumTheory.QuantumComputation.PathAmplitude
import Mathlib.Tactic

/-!
# Mixed weighted-degree phase elimination

Local attribution: grwtsk contributors. OpenAI ChatGPT formalization assistance.
SOURCE_PROOF_CANDIDATE: native elaboration and kernel/axiom audit NOT_RUN.
Uses the existing exact eighth-root character. The consumer is clean_reduce
and affine substitution in the recovered phase_contraction.py reference.
No Python refinement, universal contraction schedule, or operational runtime
bound is inferred from these finite algebraic identities.
-/

set_option autoImplicit false
open scoped BigOperators
noncomputable section
namespace GRWTSK.QuantumReconstruction.MixedPhaseElimination

open GRWTSK.QuantumComputation.PathAmplitude
open GRWTSK.QuantumComputation.CircuitSource (phaseReal)

def bit (b : Bool) : ZMod 8 := if b then 1 else 0

theorem bit_xor (a b : Bool) : bit (xor a b) = bit a + bit b - 2*bit a*bit b := by
  cases a <;> cases b <;> decide

theorem bit_idempotent (a : Bool) : bit a * bit a = bit a := by
  cases a <;> decide

theorem bit_not (a : Bool) : bit (!a) = 1-bit a := by
  cases a <;> decide

def parity : List Bool → Bool
  | [] => false
  | a :: as => xor a (parity as)

def linearPart : List Bool → ZMod 8
  | [] => 0
  | a :: as => bit a + linearPart as

def quadraticPart : List Bool → ZMod 8
  | [] => 0
  | a :: as => bit a * linearPart as + quadraticPart as

def cubicPart : List Bool → ZMod 8
  | [] => 0
  | a :: as => bit a * quadraticPart as + cubicPart as

/-- The recursive sums count each subset of positions once. -/
theorem parity_weighted_degree (as : List Bool) :
    bit (parity as) = linearPart as - 2*quadraticPart as + 4*cubicPart as := by
  induction as with
  | nil => decide
  | cons a as ih =>
    simp only [parity, bit_xor, ih, linearPart, quadraticPart, cubicPart]
    have hz : (8 : ZMod 8) = 0 := by decide
    calc
      _ = (bit a + linearPart as) -
          2*(bit a*linearPart as + quadraticPart as) +
          4*(bit a*quadraticPart as + cubicPart as) -
          8*bit a*cubicPart as := by ring
      _ = _ := by rw [hz]; ring

theorem affine_complement_expansion (as : List Bool) :
    bit (!(parity as)) = 1-linearPart as+2*quadraticPart as-4*cubicPart as := by
  rw [bit_not, parity_weighted_degree]
  ring

/-- Coefficient valuation of a degree-d Boolean monomial. -/
def Weighted (d : Nat) (a : Int) : Prop := (2 : Int)^(d-1) ∣ a

theorem weighted_add (d : Nat) (a b : Int)
    (ha : Weighted d a) (hb : Weighted d b) : Weighted d (a+b) :=
  dvd_add ha hb

theorem substitution_weighted (d j k : Nat) (a b : Int)
    (hd : 0 < d) (hk : k ≤ d-1+j)
    (ha : Weighted d a) (hb : Weighted j b) : Weighted k (a*b) := by
  obtain ⟨a', ha'⟩ := ha
  obtain ⟨b', hb'⟩ := hb
  have he : k-1 ≤ (d-1)+(j-1) := by omega
  let r := (d-1)+(j-1)-(k-1)
  have hr : (d-1)+(j-1) = (k-1)+r := by dsimp [r]; omega
  refine ⟨(2:Int)^r*a'*b', ?_⟩
  rw [ha', hb']
  calc
    _ = (2:Int)^((d-1)+(j-1))*a'*b' := by rw [pow_add]; ring
    _ = _ := by rw [hr, pow_add]; ring

theorem degree_four_vanishes (d : Nat) (a : Int) (hd : 4 ≤ d)
    (ha : Weighted d a) : (a : ZMod 8) = 0 := by
  obtain ⟨b, hb⟩ := ha
  have he : d-1 = 3+(d-4) := by omega
  rw [hb, he, pow_add]
  push_cast
  have h8 : (2:ZMod 8)^3 = 0 := by decide
  simp [h8]

def cleanFactor (a : ZMod 8) (m : Bool) : ℂ :=
  1 + root8 (a+4*bit m)

theorem clean_zero (m : Bool) :
    cleanFactor 0 m = if m = false then 2 else 0 := by
  cases m <;> apply Complex.ext <;>
    norm_num [cleanFactor, bit, root8, phaseReal, phaseImag]

theorem clean_four (m : Bool) :
    cleanFactor 4 m = if m = true then 2 else 0 := by
  cases m <;> apply Complex.ext <;>
    norm_num [cleanFactor, bit, root8, phaseReal, phaseImag]

theorem clean_two (m : Bool) :
    cleanFactor 2 m = (1+root8 2)*root8 (-2*bit m) := by
  cases m <;> apply Complex.ext <;>
    norm_num [cleanFactor, bit, root8, phaseReal, phaseImag, Complex.mul_re, Complex.mul_im]

theorem clean_six (m : Bool) :
    cleanFactor 6 m = (1+root8 6)*root8 (-6*bit m) := by
  cases m <;> apply Complex.ext <;>
    norm_num [cleanFactor, bit, root8, phaseReal, phaseImag, Complex.mul_re, Complex.mul_im]

private theorem sum_bool_explicit {R : Type*} [AddCommMonoid R] (f : Bool → R) :
    (∑ b : Bool, f b) = f false + f true := by
  have h : (Finset.univ : Finset Bool) = {false, true} := by decide
  rw [h]
  simp

/-- P0 can contain arbitrary remaining cubic terms. -/
def mixedSum {Y : Type*} [Fintype Y] (P0 : Y → ZMod 8)
    (a : ZMod 8) (M : Y → Bool) : ℂ :=
  ∑ y : Y, ∑ x : Bool, root8 (P0 y + bit x * (a+4*bit (M y)))

theorem mixed_factor {Y : Type*} [Fintype Y] (P0 : Y → ZMod 8)
    (a : ZMod 8) (M : Y → Bool) :
    mixedSum P0 a M = ∑ y, root8 (P0 y) * cleanFactor a (M y) := by
  unfold mixedSum
  apply Finset.sum_congr rfl
  intro y _
  rw [sum_bool_explicit]
  change root8 (P0 y + 0 * (a+4*bit (M y))) +
    root8 (P0 y + 1 * (a+4*bit (M y))) = _
  rw [zero_mul, add_zero, one_mul, root8_add]
  unfold cleanFactor
  ring

theorem eliminate_zero {Y : Type*} [Fintype Y] (P0 : Y → ZMod 8) (M : Y → Bool) :
    mixedSum P0 0 M = 2 * ∑ y, if M y = false then root8 (P0 y) else 0 := by
  rw [mixed_factor, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro y _
  rw [clean_zero]
  split_ifs <;> ring

theorem eliminate_four {Y : Type*} [Fintype Y] (P0 : Y → ZMod 8) (M : Y → Bool) :
    mixedSum P0 4 M = 2 * ∑ y, if M y = true then root8 (P0 y) else 0 := by
  rw [mixed_factor, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro y _
  rw [clean_four]
  split_ifs <;> ring

theorem eliminate_two {Y : Type*} [Fintype Y] (P0 : Y → ZMod 8) (M : Y → Bool) :
    mixedSum P0 2 M = (1+root8 2) * ∑ y, root8 (P0 y-2*bit (M y)) := by
  rw [mixed_factor, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro y _
  rw [clean_two, sub_eq_add_neg, root8_add]
  rw [neg_mul]
  ring

theorem eliminate_six {Y : Type*} [Fintype Y] (P0 : Y → ZMod 8) (M : Y → Bool) :
    mixedSum P0 6 M = (1+root8 6) * ∑ y, root8 (P0 y-6*bit (M y)) := by
  rw [mixed_factor, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro y _
  rw [clean_six, sub_eq_add_neg, root8_add]
  rw [neg_mul]
  ring

/-- Exactly one x satisfies the remaining affine Boolean equation. -/
theorem solve_affine_bit {Y R : Type*} [Fintype Y] [AddCommMonoid R]
    (f : Bool → Y → R) (M : Y → Bool) (b : Bool) :
    (∑ y : Y, ∑ x : Bool, if xor x (M y) = b then f x y else 0) =
      ∑ y, f (xor b (M y)) y := by
  apply Finset.sum_congr rfl
  intro y _
  rw [sum_bool_explicit]
  cases hm : M y <;> cases b <;> simp [hm]

theorem bucket_eliminate {Y R : Type*} [Fintype Y] [CommSemiring R]
    (outside : Y → R) (bucket : Bool → Y → R) :
    (∑ y : Y, ∑ x : Bool, outside y * bucket x y) =
      ∑ y, outside y * (bucket false y + bucket true y) := by
  apply Finset.sum_congr rfl
  intro y _
  rw [sum_bool_explicit, mul_add]

theorem independent_components {X Y R : Type*} [Fintype X] [Fintype Y]
    [CommSemiring R] (f : X → R) (g : Y → R) :
    (∑ p : X × Y, f p.1 * g p.2) = (∑ x, f x)*(∑ y, g y) := by
  rw [Fintype.sum_prod_type]
  simp only [← Finset.mul_sum]
  rw [Finset.sum_mul]

theorem four_xor (a b : Bool) : 4*bit (xor a b) = 4*bit a+4*bit b := by
  cases a <;> cases b <;> decide

end GRWTSK.QuantumReconstruction.MixedPhaseElimination
