/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.Group.Finset.Piecewise
import Mathlib.Data.Rat.BigOperators
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Exact product-observable certificates

Consumers: the product-first source evaluator and its replay verifier. The
finite pivot test below has proved soundness and completeness for a nonzero
pivot. The product-readout theorem sums the entire coefficient expansion.
The replay theorem preserves the ordered update list from local semantic
equalities; it does not identify an unverified external program with that list.

No claim here bounds arithmetic bit complexity, proves the full Python
implementation correct, or covers arbitrary quantum circuits. In particular,
the rank-two block counterexample remains outside the one-site product family.
OpenAI ChatGPT assisted in derivation, implementation, and audit. Exact source
and declaration correspondence is recorded in the adjacent Markdown file.
-/

set_option autoImplicit false
open scoped BigOperators

namespace GRWTSK.QuantumComputation.ProductObservable

section Pivot

variable {ι κ K : Type*} [Field K]

def HasProduct (M : Matrix ι κ K) : Prop :=
  ∃ left : ι → K, ∃ right : κ → K, ∀ i j, M i j = left i * right j

/-- A nonzero pivot turns the complete family of minors into an explicit
factorization. Zero entries are included in the quantifiers. -/
theorem pivot_minors_iff (M : Matrix ι κ K) (a : ι) (b : κ)
    (hpivot : M a b ≠ 0) :
    (∀ i j, M i j * M a b = M i b * M a j) ↔
      (∀ i j, M i j = M i b * (M a j / M a b)) := by
  constructor
  · intro h i j
    rw [← mul_div_assoc]
    exact (eq_div_iff hpivot).2 (h i j)
  · intro h i j
    rw [h i j]
    field_simp

/-- Every outer product has every pivot minor equal to zero. -/
theorem product_has_pivot_minors (M : Matrix ι κ K) (a : ι) (b : κ)
    (h : HasProduct M) : ∀ i j, M i j * M a b = M i b * M a j := by
  rcases h with ⟨left, right, h⟩
  intro i j
  rw [h i j, h a b, h i b, h a j]
  ring

/-- The algebraic admission condition is exact for every nonzero pivot. -/
theorem hasProduct_iff_pivot_minors (M : Matrix ι κ K) (a : ι) (b : κ)
    (hpivot : M a b ≠ 0) :
    HasProduct M ↔ ∀ i j, M i j * M a b = M i b * M a j := by
  constructor
  · exact product_has_pivot_minors M a b
  · intro h
    exact ⟨fun i => M i b, fun j => M a j / M a b,
      (pivot_minors_iff M a b hpivot).1 h⟩

variable [Fintype ι] [Fintype κ] [DecidableEq K]

/-- A finite exact checker. Its field operations are not treated as unit-cost
bit operations by any theorem in this module. -/
def factorAtPivot (M : Matrix ι κ K) (a : ι) (b : κ) :
    Option ((ι → K) × (κ → K)) :=
  if M a b = 0 then none
  else if ∀ i j, M i j * M a b = M i b * M a j then
    some (fun i => M i b, fun j => M a j / M a b)
  else none

theorem factorAtPivot_sound (M : Matrix ι κ K) (a : ι) (b : κ)
    (left : ι → K) (right : κ → K)
    (h : factorAtPivot M a b = some (left, right)) :
    ∀ i j, M i j = left i * right j := by
  unfold factorAtPivot at h
  split_ifs at h with hpivot hminor
  cases h
  exact (pivot_minors_iff M a b hpivot).1 hminor

theorem factorAtPivot_complete (M : Matrix ι κ K) (a : ι) (b : κ)
    (hpivot : M a b ≠ 0) (hproduct : HasProduct M) :
    factorAtPivot M a b = some (fun i => M i b, fun j => M a j / M a b) := by
  simp [factorAtPivot, hpivot,
    product_has_pivot_minors M a b hproduct]

theorem factorAtPivot_failure_of_minor (M : Matrix ι κ K) (a : ι) (b : κ)
    (i : ι) (j : κ) (hminor : M i j * M a b ≠ M i b * M a j) :
    factorAtPivot M a b = none := by
  have hnot : ¬ ∀ i j, M i j * M a b = M i b * M a j :=
    fun h => hminor (h i j)
  simp [factorAtPivot, hnot]

end Pivot

section ProductReadout

variable {ι κ K : Type*} [Fintype ι] [DecidableEq ι] [Fintype κ] [CommSemiring K]

/-- The full expanded coefficient tensor. Its definition does not enumerate
the tensor in the retained product representation. -/
def coefficient (alpha : K) (factors : ι → κ → K) (word : ι → κ) : K :=
  alpha * ∏ i, factors i (word i)

/-- All coefficients are accounted for in the exact product readout. -/
theorem expanded_readout_eq_product (alpha : K) (factors weights : ι → κ → K) :
    (∑ word : ι → κ, coefficient alpha factors word * ∏ i, weights i (word i)) =
      alpha * ∏ i, ∑ j, factors i j * weights i j := by
  classical
  simp_rw [coefficient, mul_assoc, ← Finset.prod_mul_distrib]
  rw [← Finset.mul_sum]
  exact congrArg (fun x => alpha * x)
    (Fintype.prod_sum (fun (i : ι) (j : κ) => factors i j * weights i j)).symm

end ProductReadout

section PauliReadout

variable {ι K : Type*} [Fintype ι] [DecidableEq ι] [CommRing K]

/-- The signed weight must distinguish the two selected basis values. -/
def pauliBasisWeight (bit : Bool) : Fin 4 → K :=
  ![1, 0, 0, if bit then -1 else 1]

theorem local_pauli_readout (factor : Fin 4 → K) (bit : Bool) :
    (∑ j, factor j * pauliBasisWeight bit j) =
      factor 0 + (if bit then -1 else 1) * factor 3 := by
  cases bit <;> simp [pauliBasisWeight, Fin.sum_univ_succ]

/-- This is the computational-basis readout of the entire Pauli expansion,
including all signed terms rather than a sample of them. -/
theorem pauli_product_readout (alpha : K) (factors : ι → Fin 4 → K) (input : ι → Bool) :
    (∑ word : ι → Fin 4,
      coefficient alpha factors word * ∏ i, pauliBasisWeight (input i) (word i)) =
      alpha * ∏ i, (factors i 0 + (if input i then -1 else 1) * factors i 3) := by
  rw [expanded_readout_eq_product]
  simp_rw [local_pauli_readout]

end PauliReadout

section CanonicalCoordinates

variable {ι κ K : Type*} [Fintype ι] [Field K]

theorem pivot_coefficient (alpha : K) (factors : ι → κ → K) (pivot : ι → κ)
    (hnormalized : ∀ i, factors i (pivot i) = 1) :
    coefficient alpha factors pivot = alpha := by
  simp [coefficient, hnormalized]

variable [DecidableEq ι]

/-- Holding all other labels at their canonical unit pivots makes a local
factor coefficient a ratio of two genuine global coefficients. -/
theorem one_coordinate_coefficient (alpha : K) (factors : ι → κ → K)
    (pivot : ι → κ) (q : ι) (j : κ)
    (hnormalized : ∀ i, factors i (pivot i) = 1) :
    coefficient alpha factors (Function.update pivot q j) = alpha * factors q j := by
  unfold coefficient
  congr 1
  rw [Finset.prod_eq_single q]
  · simp
  · intro i _ hi
    rw [Function.update_of_ne hi]
    exact hnormalized i
  · intro h
    exact False.elim (h (Finset.mem_univ q))

theorem canonical_factor_ratio (alpha : K) (factors : ι → κ → K)
    (pivot : ι → κ) (q : ι) (j : κ) (halpha : alpha ≠ 0)
    (hnormalized : ∀ i, factors i (pivot i) = 1) :
    factors q j = coefficient alpha factors (Function.update pivot q j) /
      coefficient alpha factors pivot := by
  rw [one_coordinate_coefficient alpha factors pivot q j hnormalized,
    pivot_coefficient alpha factors pivot hnormalized]
  field_simp

end CanonicalCoordinates

section OrderedReplay

variable {State Rep : Type*}

/-- Process a supplied ordered list of semantic updates, stopping at the first
failed local representation check. -/
def checkedRun (step : (State → State) → Rep → Option Rep) :
    List (State → State) → Rep → Option Rep
  | [], r => some r
  | update :: updates, r => (step update r).bind (checkedRun step updates)

/-- Local exact conversions suffice for complete ordered replay. The initial
state may have arbitrary correlations; no product-state premise is present. -/
theorem checkedRun_sound (decode : Rep → State)
    (step : (State → State) → Rep → Option Rep)
    (hstep : ∀ update before after,
      step update before = some after → decode after = update (decode before))
    (updates : List (State → State)) (initial result : Rep)
    (h : checkedRun step updates initial = some result) :
    decode result = updates.foldl (fun state update => update state) (decode initial) := by
  induction updates generalizing initial with
  | nil =>
    simp only [checkedRun, Option.some.injEq] at h
    subst result
    rfl
  | cons update updates ih =>
    cases hfirst : step update initial with
    | none => simp [checkedRun, hfirst] at h
    | some next =>
      have htail : checkedRun step updates next = some result := by
        simpa only [checkedRun, hfirst, Option.bind_some] using h
      have hlocal := hstep update initial next hfirst
      simpa only [List.foldl_cons, hlocal] using ih next htail

end OrderedReplay

section CoverageObstruction

/-- The unscaled two-site coefficient matrix ZI + YX in the order I,X,Y,Z. -/
def rankTwoBlock : Matrix (Fin 4) (Fin 4) ℚ :=
  !![0, 0, 0, 0; 0, 0, 0, 0; 0, 1, 0, 0; 1, 0, 0, 0]

theorem rankTwoBlock_minor :
    rankTwoBlock 2 1 * rankTwoBlock 3 0 ≠
      rankTwoBlock 2 0 * rankTwoBlock 3 1 := by
  norm_num [rankTwoBlock]

theorem rankTwoBlock_not_product : ¬ HasProduct rankTwoBlock := by
  intro h
  exact rankTwoBlock_minor (product_has_pivot_minors rankTwoBlock 3 0 h 2 1)

theorem rankTwoBlock_rejected : factorAtPivot rankTwoBlock 3 0 = none :=
  factorAtPivot_failure_of_minor rankTwoBlock 3 0 2 1 rankTwoBlock_minor

/-- The two distinct nonzero Pauli labels of each block. -/
def blockLabel (choice : Bool) : Fin 4 × Fin 4 :=
  if choice then (2, 1) else (3, 0)

theorem blockLabel_injective : Function.Injective blockLabel := by
  intro a b h
  cases a <;> cases b <;> simp_all [blockLabel]

def blockWord (m : ℕ) (choices : Fin m → Bool) : Fin m → Fin 4 × Fin 4 :=
  fun i => blockLabel (choices i)

theorem blockWord_injective (m : ℕ) : Function.Injective (blockWord m) := by
  intro a b h
  funext i
  exact blockLabel_injective (congrFun h i)

/-- The formal expanded label count is exponential. This is not a lower bound
for a different representation or a scalar evaluator. -/
theorem blockWord_count (m : ℕ) :
    (Finset.univ.image (blockWord m)).card = 2 ^ m := by
  classical
  rw [Finset.card_image_of_injective _ (blockWord_injective m)]
  simp

/-- The two listed coefficients, including their signs, are the full support
of one unscaled block. -/
theorem rankTwoBlock_ne_zero_iff (i j : Fin 4) :
    rankTwoBlock i j ≠ 0 ↔ (i, j) = (2, 1) ∨ (i, j) = (3, 0) := by
  fin_cases i <;> fin_cases j <;> norm_num [rankTwoBlock]

/-- The expanded coefficient of the tensor product of all two-site blocks. -/
def blockCoefficient (m : ℕ) (word : Fin m → Fin 4 × Fin 4) : ℚ :=
  ∏ i, rankTwoBlock (word i).1 (word i).2

theorem blockCoefficient_at_word (m : ℕ) (choices : Fin m → Bool) :
    blockCoefficient m (blockWord m choices) = 1 := by
  apply Finset.prod_eq_one
  intro i _
  cases h : choices i <;> simp [blockWord, blockLabel, h, rankTwoBlock]

/-- No additional expanded coefficients are hidden outside the indexed
choices. The support comparison is exact in both directions. -/
theorem blockCoefficient_ne_zero_iff (m : ℕ) (word : Fin m → Fin 4 × Fin 4) :
    blockCoefficient m word ≠ 0 ↔ ∃ choices, word = blockWord m choices := by
  classical
  constructor
  · intro h
    have hlocal := Finset.prod_ne_zero_iff.mp h
    refine ⟨fun i => decide (word i = (2, 1)), ?_⟩
    funext i
    have hi := (rankTwoBlock_ne_zero_iff (word i).1 (word i).2).1
      (hlocal i (Finset.mem_univ i))
    rcases hi with hi | hi
    · have hw : word i = (2, 1) := hi
      simp [blockWord, blockLabel, hw]
    · have hw : word i = (3, 0) := hi
      simp [blockWord, blockLabel, hw]
  · rintro ⟨choices, rfl⟩
    rw [blockCoefficient_at_word]
    norm_num

theorem blockCoefficient_support_count (m : ℕ) :
    (Finset.univ.filter (fun word : Fin m → Fin 4 × Fin 4 =>
      blockCoefficient m word ≠ 0)).card = 2 ^ m := by
  classical
  have hset : Finset.univ.filter (fun word : Fin m → Fin 4 × Fin 4 =>
      blockCoefficient m word ≠ 0) = Finset.univ.image (blockWord m) := by
    ext word
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_image]
    rw [blockCoefficient_ne_zero_iff]
    constructor <;> rintro ⟨choices, h⟩ <;> exact ⟨choices, h.symm⟩
  rw [hset, blockWord_count]

end CoverageObstruction

section BlockRepair

variable {ι K : Type*} [Fintype ι] [DecidableEq ι] [CommRing K]

/-- Retaining a two-site block preserves all sixteen local coefficients,
including a rank-two block rejected by the one-site factorization rule. -/
theorem block_product_readout (alpha : K)
    (blocks : ι → Matrix (Fin 4) (Fin 4) K) (leftInput rightInput : ι → Bool) :
    (∑ word : ι → Fin 4 × Fin 4,
      (alpha * ∏ i, blocks i (word i).1 (word i).2) *
        ∏ i, (pauliBasisWeight (leftInput i) (word i).1 *
          pauliBasisWeight (rightInput i) (word i).2)) =
      alpha * ∏ i, (∑ label : Fin 4 × Fin 4,
        blocks i label.1 label.2 *
          (pauliBasisWeight (leftInput i) label.1 *
            pauliBasisWeight (rightInput i) label.2)) :=
  expanded_readout_eq_product alpha
    (fun i (label : Fin 4 × Fin 4) => blocks i label.1 label.2)
    (fun i (label : Fin 4 × Fin 4) => pauliBasisWeight (leftInput i) label.1 *
      pauliBasisWeight (rightInput i) label.2)

/-- Exact contraction of two independently retained factors agrees with
merging their complete coefficient table into one block. -/
theorem merge_readout (left right leftWeight rightWeight : Fin 4 → K) :
    (∑ label : Fin 4 × Fin 4,
      (left label.1 * right label.2) *
        (leftWeight label.1 * rightWeight label.2)) =
      (∑ i, left i * leftWeight i) * (∑ j, right j * rightWeight j) := by
  rw [Fintype.sum_prod_type]
  simp_rw [show ∀ i j,
    (left i * right j) * (leftWeight i * rightWeight j) =
      (left i * leftWeight i) * (right j * rightWeight j) by intros; ring]
  simp_rw [← Finset.mul_sum]
  rw [← Finset.sum_mul]

end BlockRepair

section RankTwoBlockReadout

theorem rankTwoBlock_local_zero_readout :
    (∑ label : Fin 4 × Fin 4,
      rankTwoBlock label.1 label.2 *
        (pauliBasisWeight false label.1 * pauliBasisWeight false label.2)) = 1 := by
  rw [Fintype.sum_prod_type]
  norm_num [Fin.sum_univ_succ, rankTwoBlock, pauliBasisWeight]

/-- The formerly rejected block family has an exact scalar product readout
using its two-site representation, for every length and exact scalar alpha. -/
theorem rankTwoBlock_zero_readout (m : ℕ) (alpha : ℚ) :
    (∑ word : Fin m → Fin 4 × Fin 4,
      (alpha * blockCoefficient m word) *
        ∏ i, (pauliBasisWeight false (word i).1 *
          pauliBasisWeight false (word i).2)) = alpha := by
  unfold blockCoefficient
  rw [block_product_readout alpha (fun _ => rankTwoBlock)
    (fun _ => false) (fun _ => false)]
  simp only [rankTwoBlock_local_zero_readout, Finset.prod_const_one, mul_one]

/-- Real normalization is retained externally, so the repair also admits the
irrational factors occurring in odd-length Clifford+T examples. -/
theorem rankTwoBlock_real_zero_readout (m : ℕ) (alpha : ℝ) :
    (∑ word : Fin m → Fin 4 × Fin 4,
      (alpha * (blockCoefficient m word : ℝ)) *
        ∏ i, ((pauliBasisWeight false (word i).1 : ℝ) *
          pauliBasisWeight false (word i).2)) = alpha := by
  simp only [blockCoefficient, Rat.cast_prod]
  rw [block_product_readout alpha (fun _ i j => (rankTwoBlock i j : ℝ))
    (fun _ => false) (fun _ => false)]
  have hlocal : (∑ label : Fin 4 × Fin 4,
      (rankTwoBlock label.1 label.2 : ℝ) *
        (pauliBasisWeight false label.1 * pauliBasisWeight false label.2)) = 1 := by
    rw [Fintype.sum_prod_type]
    norm_num [Fin.sum_univ_succ, rankTwoBlock, pauliBasisWeight]
  simp only [hlocal, Finset.prod_const_one, mul_one]

/-- The complete retained local tables need sixteen slots per block; global
normalization, the source word and the replay certificate are separate data. -/
theorem block_representation_slots (m : ℕ) :
    Fintype.card (Fin m × (Fin 4 × Fin 4)) = 16 * m := by
  simp [Nat.mul_comm]

end RankTwoBlockReadout

end GRWTSK.QuantumComputation.ProductObservable
