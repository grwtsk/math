/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.Algebraic.Basic
import Mathlib.Logic.Encodable.Pi
import Mathlib.Data.Rat.Defs

/-!
# Exact arithmetic with one retained quintic root

This module formalizes the conversation's corrected reading: one unknown root is
retained as an exact algebraic generator. The quotient is `AdjoinRoot P`, not an
axiom asserting a numerical value or a radical expression. Monicity and degree
five supply the five-coordinate representation; irreducibility is retained
where the quotient is asserted to be a field.

The coordinate round trips and the natural-number encoding are mathematical
correctness statements. They do not assert a particular complexity bound or an
executable numerical root-selection procedure. The five coordinates describe
`AdjoinRoot P`, not necessarily the entire splitting field.

Source correspondence, the independent algebraic argument, exact Mathlib pins,
and the actual verification status are recorded in `RetainedRootField.md`.
-/

noncomputable section

open Module Polynomial
open scoped BigOperators

namespace GRWTSK.FieldTheoryAndPolynomials.RetainedRootField

variable (P : ℚ[X])

/-- Conversation R1: adjoining an irreducible polynomial gives a field.
Adaptation of `AdjoinRoot.isField_iff_irreducible`; irreducibility is explicit. -/
theorem quotient_isField (hirr : Irreducible P) : IsField (AdjoinRoot P) :=
  AdjoinRoot.isField_iff_irreducible.mpr hirr

/-- Conversation R1: the retained generator satisfies its defining polynomial.
This is the defining quotient relation, via `AdjoinRoot.aeval_eq` and `mk_self`. -/
theorem root_relation : aeval (AdjoinRoot.root P) P = 0 := by
  rw [AdjoinRoot.aeval_eq, AdjoinRoot.mk_self]

/-- Conversation R1: a retained root of a nonzero rational polynomial is algebraic.
Adaptation of `AdjoinRoot.isAlgebraic_root`; this excludes a transcendence inference. -/
theorem root_isAlgebraic (hP : P ≠ 0) : IsAlgebraic ℚ (AdjoinRoot.root P) :=
  AdjoinRoot.isAlgebraic_root hP

/-- Conversation R1: leaving a root unevaluated does not make it transcendental.
Proof: apply the defining negation of algebraicity to `root_isAlgebraic`. -/
theorem root_not_transcendental (hP : P ≠ 0) :
    ¬ Transcendental ℚ (AdjoinRoot.root P) := by
  intro h
  exact h (root_isAlgebraic P hP)

/-- Conversation R2: equality of retained-root expressions is divisibility by the
defining polynomial. Adaptation of `AdjoinRoot.mk_eq_mk`, with no approximation. -/
theorem expression_eq_iff (u v : ℚ[X]) :
    aeval (AdjoinRoot.root P) u = aeval (AdjoinRoot.root P) v ↔ P ∣ u - v := by
  simp only [AdjoinRoot.aeval_eq, AdjoinRoot.mk_eq_mk]

/-- Conversation R2: reduction modulo the monic polynomial preserves the exact
quotient value. This is `AdjoinRoot.mk_leftInverse` on a polynomial class. -/
theorem mk_remainder (hP : P.Monic) (u : ℚ[X]) :
    AdjoinRoot.mk P (u %ₘ P) = AdjoinRoot.mk P u := by
  simpa only [AdjoinRoot.modByMonicHom_mk] using
    (AdjoinRoot.mk_leftInverse hP) (AdjoinRoot.mk P u)

/-- Conversation R2: addition followed by polynomial remainder computes the
same exact sum. Proof: `mk_remainder` and the quotient ring homomorphism law. -/
theorem mk_add_remainder (hP : P.Monic) (u v : ℚ[X]) :
    AdjoinRoot.mk P ((u + v) %ₘ P) = AdjoinRoot.mk P u + AdjoinRoot.mk P v := by
  rw [mk_remainder P hP, map_add]

/-- Conversation R2: multiplication followed by polynomial remainder computes
the same exact product. No bound on coefficient growth is inferred. -/
theorem mk_mul_remainder (hP : P.Monic) (u v : ℚ[X]) :
    AdjoinRoot.mk P ((u * v) %ₘ P) = AdjoinRoot.mk P u * AdjoinRoot.mk P v := by
  rw [mk_remainder P hP, map_mul]

/-- Conversation R2: every power of the retained root has the exact reduced
polynomial representative. Proof: the quotient homomorphism preserves powers. -/
theorem mk_power_remainder (hP : P.Monic) (n : ℕ) :
    AdjoinRoot.mk P ((X ^ n) %ₘ P) = AdjoinRoot.root P ^ n := by
  rw [mk_remainder P hP, map_pow, AdjoinRoot.mk_X]

/-- Conversation R2: a polynomial Bezout identity supplies a multiplicative
inverse certificate in the quotient. It does not assume the inverse conclusion. -/
theorem bezout_inverse_certificate (u v w : ℚ[X])
    (h : u * v + w * P = 1) :
    AdjoinRoot.mk P u * AdjoinRoot.mk P v = 1 := by
  have hm := congrArg (AdjoinRoot.mk P) h
  simpa only [map_add, map_mul, AdjoinRoot.mk_self, mul_zero, add_zero, map_one] using hm

/-- Conversation R2: changing the dependent degree index to `Fin 5` changes no
exponent. The equivalence is explicit and does not choose a numerical root. -/
def degreeIndexEquiv (hdeg : P.natDegree = 5) : Fin P.natDegree ≃ Fin 5 where
  toFun i := ⟨i.val, by simpa only [hdeg] using i.isLt⟩
  invFun i := ⟨i.val, by simpa only [hdeg] using i.isLt⟩
  left_inv _ := rfl
  right_inv _ := rfl

/-- Conversation R2: the actual power basis of the quotient, reindexed by five
positions. Its existence follows from `AdjoinRoot.powerBasisAux'`, not a new premise. -/
def quinticBasis (hP : P.Monic) (hdeg : P.natDegree = 5) :
    Basis (Fin 5) ℚ (AdjoinRoot P) :=
  (AdjoinRoot.powerBasisAux' hP).reindex (degreeIndexEquiv P hdeg)

/-- Conversation R2: the five basis vectors are literally `1,r,r^2,r^3,r^4`.
Proof: reindex the established Mathlib power-basis identity. -/
theorem quinticBasis_apply (hP : P.Monic) (hdeg : P.natDegree = 5) (i : Fin 5) :
    quinticBasis P hP hdeg i = AdjoinRoot.root P ^ i.val := by
  rw [quinticBasis, Basis.reindex_apply]
  exact (AdjoinRoot.powerBasis' hP).basis_eq_pow ((degreeIndexEquiv P hdeg).symm i)

/-- Conversation R2: the root algebra has dimension five. This is a dimension
statement about the quotient, not about the whole splitting field. -/
theorem finrank_eq_five (hP : P.Monic) (hdeg : P.natDegree = 5) :
    Module.finrank ℚ (AdjoinRoot P) = 5 := by
  simpa only [AdjoinRoot.powerBasis'_dim, hdeg] using
    (AdjoinRoot.powerBasis' hP).finrank

/-- Conversation R2: extract the five exact rational coordinates using the
constructed basis. A coordinate is a rational number, not a floating-point value. -/
def coordinates (hP : P.Monic) (hdeg : P.natDegree = 5)
    (z : AdjoinRoot P) : Fin 5 → ℚ :=
  (quinticBasis P hP hdeg).equivFun z

/-- Conversation R2: reconstruct an element from its four powers and constant.
All scalar actions are the canonical rational scalar actions on `AdjoinRoot P`. -/
def reconstruct (c : Fin 5 → ℚ) : AdjoinRoot P :=
  ∑ i : Fin 5, c i • AdjoinRoot.root P ^ i.val

/-- Conversation R2: reconstruction is precisely the inverse basis map.
Proof: expand `Basis.equivFun_symm_apply` and identify each power-basis vector. -/
theorem reconstruct_eq_basis_inverse (hP : P.Monic) (hdeg : P.natDegree = 5)
    (c : Fin 5 → ℚ) :
    reconstruct P c = (quinticBasis P hP hdeg).equivFun.symm c := by
  simp only [reconstruct, Basis.equivFun_symm_apply, quinticBasis_apply]

/-- Conversation R2: extracting and reconstructing coordinates preserves every
root-algebra element. This proves the absence of information loss in this encoding. -/
theorem reconstruct_coordinates (hP : P.Monic) (hdeg : P.natDegree = 5)
    (z : AdjoinRoot P) : reconstruct P (coordinates P hP hdeg z) = z := by
  rw [reconstruct_eq_basis_inverse P hP hdeg]
  exact (quinticBasis P hP hdeg).equivFun.symm_apply_apply z

/-- Conversation R2: reconstructing and extracting coordinates returns the
original coefficient vector. This is the converse, uniqueness-bearing round trip. -/
theorem coordinates_reconstruct (hP : P.Monic) (hdeg : P.natDegree = 5)
    (c : Fin 5 → ℚ) : coordinates P hP hdeg (reconstruct P c) = c := by
  rw [reconstruct_eq_basis_inverse P hP hdeg]
  exact (quinticBasis P hP hdeg).equivFun.apply_symm_apply c

/-- Conversation R2: every quotient element has one and only one five-coordinate
representation. Existence and uniqueness are both derived from the two round trips. -/
theorem existsUnique_coordinates (hP : P.Monic) (hdeg : P.natDegree = 5)
    (z : AdjoinRoot P) : ∃! c : Fin 5 → ℚ, reconstruct P c = z := by
  refine ⟨coordinates P hP hdeg z, reconstruct_coordinates P hP hdeg z, ?_⟩
  intro c hc
  have h := congrArg (coordinates P hP hdeg) hc
  simpa only [coordinates_reconstruct] using h

/-- Conversation R2: exact coordinates are injective. This is stronger than
merely asserting that every value has some integer description. -/
theorem coordinates_injective (hP : P.Monic) (hdeg : P.natDegree = 5) :
    Function.Injective (coordinates P hP hdeg) :=
  (quinticBasis P hP hdeg).equivFun.injective

/-- Conversation R2: coordinates of a polynomial class are the coefficients of
its Euclidean remainder. This ties the abstract basis to actual rational polynomial arithmetic. -/
theorem coordinates_mk (hP : P.Monic) (hdeg : P.natDegree = 5)
    (u : ℚ[X]) (i : Fin 5) :
    coordinates P hP hdeg (AdjoinRoot.mk P u) i = (u %ₘ P).coeff i.val := by
  change (quinticBasis P hP hdeg).repr (AdjoinRoot.mk P u) i = _
  rw [quinticBasis, Basis.repr_reindex_apply]
  change (AdjoinRoot.powerBasisAux' hP).repr (AdjoinRoot.mk P u)
    ((degreeIndexEquiv P hdeg).symm i) = _
  rw [AdjoinRoot.powerBasisAux'_repr_apply_to_fun, AdjoinRoot.modByMonicHom_mk]
  rfl

/-- Conversation R2: the retained root itself is the exact coordinate vector
with coefficient one at exponent one. No numerical evaluation enters this result. -/
theorem coordinates_root (hP : P.Monic) (hdeg : P.natDegree = 5) :
    coordinates P hP hdeg (AdjoinRoot.root P) =
      fun i : Fin 5 => if i = 1 then 1 else 0 := by
  have hr : quinticBasis P hP hdeg (1 : Fin 5) = AdjoinRoot.root P := by
    rw [quinticBasis_apply]
    simp
  funext i
  change (quinticBasis P hP hdeg).equivFun (AdjoinRoot.root P) i = _
  rw [← hr, Basis.equivFun_self]
  simp only [eq_comm]

/-- Conversation R2: coefficientwise addition agrees with addition in the root
algebra. The calculation uses the linearity of the actual coordinate equivalence. -/
theorem coordinates_add (hP : P.Monic) (hdeg : P.natDegree = 5)
    (x y : AdjoinRoot P) :
    coordinates P hP hdeg (x + y) = coordinates P hP hdeg x + coordinates P hP hdeg y :=
  (quinticBasis P hP hdeg).equivFun.map_add x y

/-- Conversation R2: a nonzero polynomial of degree below five cannot annihilate
the formal quintic generator. Proof: a monic degree-five polynomial cannot divide it. -/
theorem no_lower_degree_relation (hP : P.Monic) (hdeg : P.natDegree = 5)
    (u : ℚ[X]) (hu : u ≠ 0) (hdegree : u.natDegree < 5) :
    aeval (AdjoinRoot.root P) u ≠ 0 := by
  rw [AdjoinRoot.aeval_eq]
  exact AdjoinRoot.mk_ne_zero_of_natDegree_lt hP hu (by simpa only [hdeg] using hdegree)

/-- Conversation R3: an exact rational word consists of an integer numerator
and a natural denominator. The write operation always supplies a positive denominator. -/
abbrev RationalWord := ℤ × ℕ

/-- Conversation R3: write the canonical numerator and denominator of a rational.
These are integer data from Lean's normalized rational representation. -/
def writeRational (q : ℚ) : RationalWord := (q.num, q.den)

/-- Conversation R3: read an integer word as its exact rational quotient.
Arbitrary invalid words are permitted here; only the write/read round trip is asserted. -/
def readRational (w : RationalWord) : ℚ := Rat.divInt w.1 (w.2 : ℤ)

/-- Conversation R3: the rational word encoding has an exact left inverse.
Adaptation of the core rational identity `Rat.num_divInt_den`. -/
theorem read_writeRational (q : ℚ) : readRational (writeRational q) = q := by
  exact Rat.num_divInt_den q

/-- Conversation R3: canonical rational words have nonzero denominators.
Adaptation of `Rat.den_ne_zero`; no validity is claimed for arbitrary input words. -/
theorem writeRational_den_ne_zero (q : ℚ) : (writeRational q).2 ≠ 0 :=
  Rat.den_ne_zero q

/-- Conversation R3: retain all five coordinates as canonical integer words.
This description does not include a choice of embedding into the complex numbers. -/
def integerCoordinates (hP : P.Monic) (hdeg : P.natDegree = 5)
    (z : AdjoinRoot P) : Fin 5 → RationalWord :=
  fun i => writeRational (coordinates P hP hdeg z i)

/-- Conversation R3: read five integer words and reconstruct their exact
root-algebra value. The fixed polynomial `P` remains part of the decoding context. -/
def readIntegerCoordinates (w : Fin 5 → RationalWord) : AdjoinRoot P :=
  reconstruct P (fun i => readRational (w i))

/-- Conversation R3: integer-coordinate decoding recovers every original value.
Proof: rational word round trips followed by the power-basis round trip. -/
theorem read_integerCoordinates (hP : P.Monic) (hdeg : P.natDegree = 5)
    (z : AdjoinRoot P) :
    readIntegerCoordinates P (integerCoordinates P hP hdeg z) = z := by
  simp only [readIntegerCoordinates, integerCoordinates, read_writeRational,
    reconstruct_coordinates]

/-- Conversation R3: no two different root-algebra elements share the same
canonical five-word integer representation. Proof: apply the established decoder. -/
theorem integerCoordinates_injective (hP : P.Monic) (hdeg : P.natDegree = 5) :
    Function.Injective (integerCoordinates P hP hdeg) := by
  intro x y h
  have hh := congrArg (readIntegerCoordinates P) h
  simpa only [read_integerCoordinates] using hh

/-- Conversation R3: pack the finite integer-coordinate description into one
natural number with Mathlib's constructive encoding of finite products and vectors. -/
def naturalCode (hP : P.Monic) (hdeg : P.natDegree = 5) (z : AdjoinRoot P) : ℕ :=
  Encodable.encode (integerCoordinates P hP hdeg z)

/-- Conversation R3: decode a natural-number word in the fixed polynomial
context. Failure to decode the underlying vector is reported by `none`. -/
def decodeNatural (n : ℕ) : Option (AdjoinRoot P) :=
  (Encodable.decode n : Option (Fin 5 → RationalWord)).map (readIntegerCoordinates P)

/-- Conversation R3: the single-natural-number representation is lossless.
Proof: `Encodable.encodek` followed by the integer-coordinate decoder identity. -/
theorem decode_naturalCode (hP : P.Monic) (hdeg : P.natDegree = 5)
    (z : AdjoinRoot P) : decodeNatural P (naturalCode P hP hdeg z) = some z := by
  simp only [decodeNatural, naturalCode, Encodable.encodek, Option.map_some,
    read_integerCoordinates]

/-- Conversation R3: the natural-number representation is injective. This
establishes representation, not radical expressibility or a numerical root-selection algorithm. -/
theorem naturalCode_injective (hP : P.Monic) (hdeg : P.natDegree = 5) :
    Function.Injective (naturalCode P hP hdeg) := by
  intro x y h
  apply integerCoordinates_injective P hP hdeg
  exact Encodable.encode_injective h

end GRWTSK.FieldTheoryAndPolynomials.RetainedRootField
