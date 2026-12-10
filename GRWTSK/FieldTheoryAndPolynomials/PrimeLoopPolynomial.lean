/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.ConvexAndDiscreteGeometry.TypedCircleDecomposition
import GRWTSK.ConvexAndDiscreteGeometry.PrimeShellDecomposition
import GRWTSK.FieldTheoryAndPolynomials.TypedPolynomialDecomposition
import GRWTSK.NumberTheory.PrimeRootLoops
import Mathlib.Data.Finsupp.Multiset
import Mathlib.Data.Finsupp.Option
import Mathlib.Data.Finsupp.ToDFinsupp

/-!
# Polynomials as typed inventories of loop pieces

This module composes the circle-piece, prime-shell, and polynomial equivalences.
It also reorganizes the finite root multiset into exact multiplicities at the
center, in each prime shell, at each retained loop radius, and in each signed
branch or boundary. All reorganizations have two inverse laws.

The final equivalence covers every univariate complex polynomial, including zero
and constants. The full real radius and signed parameter remain part of the data;
this is not a finite integer encoding of arbitrary complex coefficients or a
radical formula. Actual continued-fraction samples retain the earlier sign and
vanishing-point meanings. See `PrimeLoopPolynomial.md` for scope and provenance.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.FieldTheoryAndPolynomials.PrimeLoopPolynomial

open Polynomial
open GRWTSK.ConvexAndDiscreteGeometry
open GRWTSK.NumberTheory


/-- P1. A complex root is central, or lies on one canonically typed loop piece. -/
abbrev RootCode := PrimeShellDecomposition.RootCode TypedCircleDecomposition.Code

/-- P2. The exact complex coordinate represented by the root code. -/
def rootEquiv (c : ℂ) : RootCode ≃ ℂ := PrimeShellDecomposition.rootEquiv c TypedCircleDecomposition.equiv

/-- P3. All complex polynomials represented by scalar and typed root multiset. -/
abbrev Data := TypedPolynomialDecomposition.Data ℂ RootCode

/-- P4. The complete polynomial equivalence for the chosen fulcrum. -/
def polynomialEquiv (c : ℂ) : Data ≃ ℂ[X] := TypedPolynomialDecomposition.typedEquiv (rootEquiv c)

/-- P5. Encoding and decoding preserve every complex polynomial. -/
theorem polynomial_decode_encode (c : ℂ) (f : ℂ[X]) :
    polynomialEquiv c ((polynomialEquiv c).symm f) = f :=
  (polynomialEquiv c).apply_symm_apply f

/-- P6. Decoding and encoding preserve every permitted typed polynomial datum. -/
theorem polynomial_encode_decode (c : ℂ) (d : Data) :
    (polynomialEquiv c).symm (polynomialEquiv c d) = d :=
  (polynomialEquiv c).symm_apply_apply d

/-- P7. Explicit reconstruction from scalar and root data. -/
theorem polynomialEquiv_some (c : ℂ) (a : TypedPolynomialDecomposition.NonzeroCoefficient ℂ)
    (M : Multiset RootCode) :
    polynomialEquiv c (some (a, M)) =
      C (a : ℂ) * (M.map fun k => X - C (rootEquiv c k)).prod := by
  simp [polynomialEquiv, TypedPolynomialDecomposition.assemble]

/-- P8. The empty outer datum represents the zero polynomial. -/
@[simp] theorem polynomialEquiv_none (c : ℂ) : polynomialEquiv c none = 0 := by
  simp [polynomialEquiv]

/-- P9. An empty root multiset represents the indicated nonzero constant. -/
@[simp] theorem polynomialEquiv_constant (c : ℂ) (a : TypedPolynomialDecomposition.NonzeroCoefficient ℂ) :
    polynomialEquiv c (some (a, 0)) = C (a : ℂ) := by
  simp [polynomialEquiv]

/-- P10. The number of roots with multiplicity is the reconstructed degree. -/
theorem polynomialEquiv_natDegree (c : ℂ) (a : TypedPolynomialDecomposition.NonzeroCoefficient ℂ)
    (M : Multiset RootCode) :
    (polynomialEquiv c (some (a, M))).natDegree = M.card :=
  TypedPolynomialDecomposition.typedEquiv_natDegree (rootEquiv c) a M

/-- P11. Separate exact multiplicities in both open branches and at both endpoints. -/
abbrev PieceInventory :=
  (({e : ℝ // 0 < e} →₀ ℕ) × ({e : ℝ // e < 0} →₀ ℕ)) ×
    (TypedCircleDecomposition.BoundaryPoint →₀ ℕ)

/-- P12. Counting a sum type is exactly the product of its branch counts. -/
def pieceInventoryEquiv : (TypedCircleDecomposition.Code →₀ ℕ) ≃+ PieceInventory :=
  Finsupp.sumFinsuppAddEquivProdFinsupp.trans
    (Finsupp.sumFinsuppAddEquivProdFinsupp.prodCongr (AddEquiv.refl _))

/-- P13. The root inventory within one shell has only finitely many occupied radii. -/
abbrev ShellInventory (p : Nat.Primes) := PrimeShellDecomposition.ShellRadius p →₀ PieceInventory

/-- P14. Reindex a shell's root counts by exact radius and then by loop piece. -/
def shellInventoryEquiv (p : Nat.Primes) :
    (PrimeShellDecomposition.ShellRadius p × TypedCircleDecomposition.Code →₀ ℕ) ≃+ ShellInventory p :=
  Finsupp.curryAddEquiv.trans (Finsupp.mapRange.addEquiv pieceInventoryEquiv)

/-- P15. A root multiset occupies finitely many prime shells, radii, and piece positions. -/
abbrev Inventory := ℕ × (Π₀ p : Nat.Primes, ShellInventory p)

/-- P16. Exact nested decomposition of a finite root multiset into all its loop types. -/
def inventoryEquiv : Multiset RootCode ≃ Inventory := by
  classical
  exact Multiset.toFinsupp.toEquiv |>.trans Finsupp.optionEquiv |>.trans
    ((Equiv.refl ℕ).prodCongr
      (sigmaFinsuppEquivDFinsupp.trans
        (DFinsupp.mapRange.addEquiv shellInventoryEquiv).toEquiv))

/-- P16a. The exact multiplicity of a typed root in a finite multiset. -/
def rootMultiplicity (M : Multiset RootCode) (k : RootCode) : ℕ := by
  classical
  exact M.count k

/-- P17. The central inventory entry is exactly the center root's multiplicity. -/
theorem inventory_center_count (M : Multiset RootCode) :
    (inventoryEquiv M).1 = rootMultiplicity M none := by
  classical
  rfl

/-- P18. The positive-branch entry counts exactly that typed root, including repeats. -/
theorem inventory_upper_count (M : Multiset RootCode) (p : Nat.Primes)
    (r : PrimeShellDecomposition.ShellRadius p) (e : {e : ℝ // 0 < e}) :
    (((inventoryEquiv M).2 p r).1.1 e) =
      rootMultiplicity M (some ⟨p, (r, Sum.inl (Sum.inl e))⟩) := by
  classical
  rfl

/-- P19. The negative-branch entry counts exactly that typed root, including repeats. -/
theorem inventory_lower_count (M : Multiset RootCode) (p : Nat.Primes)
    (r : PrimeShellDecomposition.ShellRadius p) (e : {e : ℝ // e < 0}) :
    (((inventoryEquiv M).2 p r).1.2 e) =
      rootMultiplicity M (some ⟨p, (r, Sum.inl (Sum.inr e))⟩) := by
  classical
  rfl

/-- P20. Each boundary retains its own exact multiplicity. -/
theorem inventory_boundary_count (M : Multiset RootCode) (p : Nat.Primes)
    (r : PrimeShellDecomposition.ShellRadius p) (b : TypedCircleDecomposition.BoundaryPoint) :
    (((inventoryEquiv M).2 p r).2 b) =
      rootMultiplicity M (some ⟨p, (r, Sum.inr b)⟩) := by
  classical
  rfl

/-- P21. Recombining the inventory recovers the complete root multiset. -/
theorem inventory_reconstruct (M : Multiset RootCode) :
    inventoryEquiv.symm (inventoryEquiv M) = M :=
  inventoryEquiv.symm_apply_apply M

/-- P22. Decomposing a reconstructed inventory preserves every stored count. -/
theorem inventory_roundtrip (I : Inventory) :
    inventoryEquiv (inventoryEquiv.symm I) = I :=
  inventoryEquiv.apply_symm_apply I

/-- P23. The fully decomposed polynomial type has a zero case and a scalar/inventory case. -/
abbrev DecomposedData := Option (TypedPolynomialDecomposition.NonzeroCoefficient ℂ × Inventory)

/-- P24. Conversion from a nested inventory to the ordinary typed root data. -/
def dataInventoryEquiv : DecomposedData ≃ Data :=
  Equiv.optionCongr ((Equiv.refl (TypedPolynomialDecomposition.NonzeroCoefficient ℂ)).prodCongr inventoryEquiv.symm)

/-- P25. Every complex polynomial corresponds to exactly one fully typed decomposition. -/
def decomposedEquiv (c : ℂ) : DecomposedData ≃ ℂ[X] :=
  dataInventoryEquiv.trans (polynomialEquiv c)

/-- P26. Decompose and reconstruct every polynomial exactly. -/
theorem decomposed_decode_encode (c : ℂ) (f : ℂ[X]) :
    decomposedEquiv c ((decomposedEquiv c).symm f) = f :=
  (decomposedEquiv c).apply_symm_apply f

/-- P27. Reconstruct and decompose every typed polynomial inventory exactly. -/
theorem decomposed_encode_decode (c : ℂ) (d : DecomposedData) :
    (decomposedEquiv c).symm (decomposedEquiv c d) = d :=
  (decomposedEquiv c).symm_apply_apply d

/-- P28. The prior prime-root error parameter occupies its prime's boundary circle. -/
def primeErrorCode (p : Nat.Primes) (e : ℝ) : RootCode :=
  some ⟨p, (PrimeShellDecomposition.primeBoundary p, TypedCircleDecomposition.finiteCode e)⟩

/-- P29. The new type decodes to the previously proved signed-error loop point. -/
theorem primeErrorCode_decode (c : ℂ) (p : Nat.Primes) (e : ℝ) :
    rootEquiv c (primeErrorCode p e) = PrimeRootLoops.position c p e := by
  rw [rootEquiv, primeErrorCode, PrimeShellDecomposition.rootEquiv_primeBoundary]
  change c + (Real.sqrt (p : ℝ) : ℂ) * (TypedCircleDecomposition.decode (TypedCircleDecomposition.finiteCode e) : ℂ) = _
  rw [TypedCircleDecomposition.decode_finiteCode]
  simp only [PrimeRootLoops.position, FixedFulcrumNeedle.point, PrimeRootContinuedFraction.root]

/-- P30. Actual continued-fraction samples receive the exact prime-loop code. -/
def sampleCode (p : Nat.Primes) (n : ℕ) : RootCode :=
  primeErrorCode p (PrimeRootContinuedFraction.signedError p n)

/-- P31. Decoding the typed sample returns the original continued-fraction sample. -/
theorem sampleCode_decode (c : ℂ) (p : Nat.Primes) (n : ℕ) :
    rootEquiv c (sampleCode p n) = PrimeRootLoops.sample c p n :=
  primeErrorCode_decode c p (PrimeRootContinuedFraction.signedError p n)

/-- P32. No finite prime-root continued-fraction error receives a boundary branch tag. -/
theorem sample_branch_ne_none (p : Nat.Primes) (n : ℕ) :
    TypedCircleDecomposition.branch (TypedCircleDecomposition.finiteCode (PrimeRootContinuedFraction.signedError p n)) ≠ none := by
  intro h
  exact PrimeRootContinuedFraction.signedError_ne_zero p p.2 n
    ((TypedCircleDecomposition.branch_finiteCode_none_iff _).mp h)

/-- P33. Consecutive actual continued-fraction samples receive opposite open-branch tags. -/
theorem sample_branch_alternates (p : Nat.Primes) (n : ℕ) :
    TypedCircleDecomposition.branch (TypedCircleDecomposition.finiteCode (PrimeRootContinuedFraction.signedError p n)) ≠
      TypedCircleDecomposition.branch (TypedCircleDecomposition.finiteCode (PrimeRootContinuedFraction.signedError p (n + 1))) := by
  have hprod := PrimeRootContinuedFraction.signedError_alternates p p.2 n
  rcases mul_neg_iff.mp hprod with h | h
  · rw [(TypedCircleDecomposition.branch_finiteCode_upper_iff _).2 h.1,
      (TypedCircleDecomposition.branch_finiteCode_lower_iff _).2 h.2]
    intro h
    cases h
  · rw [(TypedCircleDecomposition.branch_finiteCode_lower_iff _).2 h.1,
      (TypedCircleDecomposition.branch_finiteCode_upper_iff _).2 h.2]
    intro h
    cases h

/-- P34. Vanishing error is retained as the appropriate boundary point of the same loop. -/
theorem primeErrorCode_zero (c : ℂ) (p : Nat.Primes) :
    rootEquiv c (primeErrorCode p 0) = PrimeRootLoops.vanishingPoint c p := by
  rw [primeErrorCode_decode, PrimeRootLoops.position_zero]

/-- P35. The typed sample has exactly the earlier reciprocal-error projective coordinate. -/
theorem sampleCode_reciprocal_chart (c : ℂ) (p : Nat.Primes) (n : ℕ) :
    (PrimeRootContinuedFraction.root p +
        (rootEquiv c (sampleCode p n) - c).re) /
      (rootEquiv c (sampleCode p n) - c).im =
        PrimeRootContinuedFraction.reciprocalError p n := by
  rw [sampleCode_decode]
  exact PrimeRootLoops.sample_reciprocal_chart c p p.2 n

/-- P36. Multiplying polynomials concatenates their exact typed roots and multiplies scalars. -/
theorem polynomialEquiv_mul (c : ℂ) (a b : TypedPolynomialDecomposition.NonzeroCoefficient ℂ)
    (M N : Multiset RootCode) :
    polynomialEquiv c (some (⟨a * b, mul_ne_zero a.2 b.2⟩, M + N)) =
      polynomialEquiv c (some (a, M)) * polynomialEquiv c (some (b, N)) :=
  TypedPolynomialDecomposition.typedEquiv_mul (rootEquiv c) a b M N

/-- P37. Any decidable choice of loop pieces or loop families gives an exact binary factorization. -/
theorem polynomial_partition (c : ℂ) (a : TypedPolynomialDecomposition.NonzeroCoefficient ℂ)
    (M : Multiset RootCode) (P : RootCode → Prop) [DecidablePred P] :
    polynomialEquiv c (some (a, M)) =
      polynomialEquiv c (some (a, M.filter P)) *
        polynomialEquiv c (some (⟨1, one_ne_zero⟩, M.filter (fun k => ¬P k))) := by
  simpa only [polynomialEquiv, TypedPolynomialDecomposition.typedEquiv_apply,
    TypedPolynomialDecomposition.decode_some] using
      TypedPolynomialDecomposition.assemble_partition (rootEquiv c) a P M

end GRWTSK.FieldTheoryAndPolynomials.PrimeLoopPolynomial
