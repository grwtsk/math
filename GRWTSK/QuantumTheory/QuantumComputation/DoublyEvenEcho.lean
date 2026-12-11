/- Copyright (c) 2026 grwtsk contributors. Released under the MIT license. -/
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Data.List.OfFn
import Mathlib.GroupTheory.Coset.Basic
import Mathlib.LinearAlgebra.Pi
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.FieldSimp

/-!
# A doubly-even binary code for a cubic sign sum

The seven nonempty parities of three forms have weight four on every nonzero input.
Two copies of the three nonempty pair parities, and four copies of a single bit,
correct the lower-degree terms. Concatenation encodes a sum of terms in the
weight modulo eight. Each distinct codeword contributes once per kernel element
of the encoder when converting its weight count back to the source sign sum.
-/

namespace GRWTSK.QuantumComputation.DoublyEvenEcho

abbrev Bit := ZMod 2

/-- The seven nonempty parities of three inputs. -/
def seven {A : Type*} [Add A] (a b c : A) : List A :=
  [a, b, c, a + b, a + c, b + c, a + b + c]

/-- Two copies of each nonempty parity of two inputs. -/
def six {A : Type*} [Add A] (a b : A) : List A := [a, a, b, b, a + b, a + b]

def four {A : Type*} (a : A) : List A := [a, a, a, a]

theorem seven_weight (a b c : Bit) :
    (seven a b c).count 1 = if a = 0 ∧ b = 0 ∧ c = 0 then 0 else 4 := by decide +revert

theorem six_weight (a b : Bit) :
    (six a b).count 1 = if a = 0 ∧ b = 0 then 0 else 4 := by decide +revert

theorem four_weight (a : Bit) : (four a).count 1 = 4 * a.val := by decide +revert

/-- A term of positive degree at most three in binary linear forms. -/
inductive Term (A : Type*) where
  | linear (a : A)
  | quadratic (a b : A)
  | cubic (a b c : A)

/-- Correct the parity blocks so their quarter-weight signs are individual monomials. -/
def Term.columns {A : Type*} [Add A] : Term A → List A
  | .linear a => four a
  | .quadratic a b => six a b ++ four a ++ four b
  | .cubic a b c => seven a b c ++ six a b ++ six a c ++ six b c ++ four a ++ four b ++ four c

def Term.eval {A : Type*} (e : A → Bit) : Term A → Bit
  | .linear a => e a
  | .quadratic a b => e a * e b
  | .cubic a b c => e a * e b * e c

theorem quadratic_residue (a b : Bit) :
    ((Term.quadratic a b).columns.count 1) % 8 = 4 * (a * b).val := by decide +revert

theorem cubic_residue (a b c : Bit) :
    ((Term.cubic a b c).columns.count 1) % 8 = 4 * (a * b * c).val := by decide +revert

private theorem term_residue {A : Type*} [AddCommGroup A] (e : A →+ Bit) (t : Term A) :
    ((t.columns.map e).count 1) % 8 = 4 * (t.eval e).val := by
  cases t with
  | linear a =>
    change ((four a).map e).count 1 % 8 = 4 * (e a).val
    have h : ∀ b : Bit, (four b).count 1 % 8 = 4 * b.val := by decide
    exact h (e a)
  | quadratic a b =>
    simpa [Term.columns, Term.eval, six, four] using quadratic_residue (e a) (e b)
  | cubic a b c =>
    simpa [Term.columns, Term.eval, seven, six, four] using cubic_residue (e a) (e b) (e c)

private theorem add_residues {u v : ℕ} {a b : Bit}
    (hu : u % 8 = 4 * a.val) (hv : v % 8 = 4 * b.val) :
    (u + v) % 8 = 4 * (a + b).val := by
  rw [Nat.add_mod, hu, hv]
  exact (by decide : ∀ x y : Bit, (4 * x.val + 4 * y.val) % 8 = 4 * (x + y).val) a b

/-- The entire concatenated word has residue zero or four according to the source bit. -/
theorem columns_residue {A : Type*} [AddCommGroup A] (e : A →+ Bit) (ts : List (Term A)) :
    ((((ts.flatMap Term.columns).map e).count 1) % 8) =
      4 * ((ts.map (Term.eval e)).sum).val := by
  induction ts with
  | nil => rfl
  | cons t ts ih =>
    simp only [List.flatMap_cons, List.map_append, List.count_append, List.map_cons, List.sum_cons]
    exact add_residues (term_residue e t) ih

variable {V : Type*} [AddCommGroup V] [Module Bit V]

/-- The coordinates of a binary word are counted with multiplicity. -/
def weight {k : ℕ} (w : Fin k → Bit) : ℕ := (List.ofFn w).count 1

/-- The finite list of linear forms gives an actual linear encoder, including repeated
and zero columns. -/
def encoder (cols : List (V →ₗ[Bit] Bit)) : V →ₗ[Bit] (Fin cols.length → Bit) :=
  LinearMap.pi (fun i ↦ cols.get i)

private def evalAt (x : V) : (V →ₗ[Bit] Bit) →+ Bit where
  toFun f := f x
  map_zero' := rfl
  map_add' _ _ := rfl

theorem encoder_residue (ts : List (Term (V →ₗ[Bit] Bit))) (x : V) :
    weight (encoder (ts.flatMap Term.columns) x) % 8 =
      4 * ((ts.map (Term.eval (fun f ↦ f x))).sum).val := by
  change (List.ofFn (fun i : Fin (ts.flatMap Term.columns).length ↦
    ((ts.flatMap Term.columns)[i.val]) x)).count 1 % 8 = _
  rw [List.ofFn_getElem_eq_map (ts.flatMap Term.columns) (fun f ↦ f x)]
  exact columns_residue (evalAt x) ts

/-- Every word in the image is doubly even, including images of dependent forms. -/
theorem encoder_doubly_even (ts : List (Term (V →ₗ[Bit] Bit)))
    (y : LinearMap.range (encoder (ts.flatMap Term.columns))) : 4 ∣ weight y.1 := by
  obtain ⟨x, hx⟩ := y.2
  rw [← hx]
  have h := encoder_residue ts x
  omega

section Counting

variable [Fintype V]

/-- Every distinct image word carries exactly the same kernel multiplicity in a sum
pulled back to the source. -/
theorem fiber_sum {k : ℕ} (L : V →ₗ[Bit] (Fin k → Bit)) (v : (Fin k → Bit) → ℤ) :
    (∑ x : V, v (L x)) = (Nat.card (LinearMap.ker L) : ℤ) *
      ∑ y : LinearMap.range L, v y.1 := by
  classical
  let π : V → LinearMap.range L := L.rangeRestrict
  have hfib (y : LinearMap.range L) : Nat.card {x : V // π x = y} = Nat.card (LinearMap.ker L) := by
    obtain ⟨u, hu⟩ := y.2
    have he : {x : V // π x = y} ≃ (L.toAddMonoidHom ⁻¹' {L u} : Set V) :=
      Equiv.subtypeEquivRight (fun x ↦ by
        change π x = y ↔ L x = L u
        rw [hu]
        exact Subtype.ext_iff)
    exact Nat.card_congr (he.trans (L.toAddMonoidHom.fiberEquivKer u))
  calc
    _ = ∑ y : LinearMap.range L, ∑ _x : {x : V // π x = y}, v y.1 := by
      rw [← Fintype.sum_sigma (fun z : Σ y : LinearMap.range L, {x : V // π x = y} ↦ v z.1.1)]
      have h := (Equiv.sigmaFiberEquiv π).sum_comp (fun x : V ↦ v (L x))
      rw [← h]
      apply Finset.sum_congr rfl
      rintro ⟨y, x, hx⟩ _
      exact congrArg (fun t : LinearMap.range L ↦ v t.1) hx
    _ = _ := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro y _
      simp [← Nat.card_eq_fintype_card, hfib]

/-- The difference of positive and negative codeword counts, lifted to the source.
The count concerns distinct members of the image subspace. -/
theorem signed_source_of_code_count {k : ℕ} (L : V →ₗ[Bit] (Fin k → Bit))
    (phase : V → Bit) (hphase : ∀ x, weight (L x) % 8 = 4 * (phase x).val) :
    (∑ x : V, if phase x = 0 then (1 : ℤ) else -1) =
      (Nat.card (LinearMap.ker L) : ℤ) *
        (2 * (Nat.card {y : LinearMap.range L // 8 ∣ weight y.1} : ℤ) -
          Nat.card (LinearMap.range L)) := by
  classical
  have hz (x : V) : 8 ∣ weight (L x) ↔ phase x = 0 := by
    rw [Nat.dvd_iff_mod_eq_zero, hphase]
    exact (by decide : ∀ b : Bit, 4 * b.val = 0 ↔ b = 0) (phase x)
  let v (y : Fin k → Bit) : ℤ := if 8 ∣ weight y then 1 else -1
  have hsum := fiber_sum L v
  change (∑ x, if phase x = 0 then (1 : ℤ) else -1) = _
  calc
    _ = ∑ x : V, v (L x) := by simp only [v, hz]
    _ = _ := hsum.trans (by
      congr 1
      have hcount (y : LinearMap.range L) :
          v y.1 = 2 * (if 8 ∣ weight y.1 then (1 : ℤ) else 0) - 1 := by
        by_cases hy : 8 ∣ weight y.1 <;> simp [v, hy]
      simp_rw [hcount, Finset.sum_sub_distrib, ← Finset.mul_sum]
      simp [Nat.card_eq_fintype_card, Fintype.card_subtype])

/-- The code constructed from a concrete list of cubic, quadratic, and linear terms
recovers its signed source sum with the correct kernel multiplicity. -/
theorem encoded_gap_eq_count (ts : List (Term (V →ₗ[Bit] Bit))) :
    let L := encoder (ts.flatMap Term.columns)
    (∑ x : V, if (ts.map (Term.eval (fun f ↦ f x))).sum = 0 then (1 : ℤ) else -1) =
      (Nat.card (LinearMap.ker L) : ℤ) *
        (2 * (Nat.card {y : LinearMap.range L // 8 ∣ weight y.1} : ℤ) -
          Nat.card (LinearMap.range L)) :=
  signed_source_of_code_count _ _ (encoder_residue ts)

/-- After normalization the source gap is twice the fraction of distinct words of
weight divisible by eight, less one. -/
theorem normalized_gap {k : ℕ} (L : V →ₗ[Bit] (Fin k → Bit)) (phase : V → Bit)
    (hphase : ∀ x, weight (L x) % 8 = 4 * (phase x).val) :
    ((∑ x : V, if phase x = 0 then (1 : ℤ) else -1 : ℤ) : ℚ) / Fintype.card V =
      2 * (Nat.card {y : LinearMap.range L // 8 ∣ weight y.1} : ℚ) /
        Nat.card (LinearMap.range L) - 1 := by
  classical
  have hsize : (Fintype.card V : ℤ) = Nat.card (LinearMap.ker L) *
      (Nat.card (LinearMap.range L) : ℤ) := by
    simpa [Nat.card_eq_fintype_card] using fiber_sum L (fun _ ↦ 1)
  have hs : (Fintype.card V : ℚ) = Nat.card (LinearMap.ker L) *
      (Nat.card (LinearMap.range L) : ℚ) := by exact_mod_cast hsize
  rw [signed_source_of_code_count L phase hphase, hs]
  have hker : (Nat.card (LinearMap.ker L) : ℚ) ≠ 0 := by exact_mod_cast Nat.card_pos.ne'
  have hrange : (Nat.card (LinearMap.range L) : ℚ) ≠ 0 := by exact_mod_cast Nat.card_pos.ne'
  push_cast
  field_simp

end Counting

end GRWTSK.QuantumComputation.DoublyEvenEcho
