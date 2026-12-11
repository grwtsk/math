/- Copyright (c) 2026 grwtsk contributors. Released under the MIT license. -/
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.GroupWithZero.Finset
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith

/-!
# Pruning probabilities of complementary messages

Each row consists of two independent bits with success probabilities `p` and `q`.
A valid message chooses one of the two complementary outcomes in every row.
For independent rows, the total square-root mass of these messages is at most one.
Consequently an arbitrary selected event loses at most `ε` when its messages of
probability below `ε²` are discarded.
-/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.PairedProbability

/-- The probabilities of the two complementary outcomes, indexed by the first bit. -/
noncomputable def rowMass (p q : ℝ) (b : Bool) : ℝ :=
  if b then p * (1 - q) else (1 - p) * q

private theorem sqrt_mul_le_mean {x y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) :
    Real.sqrt (x * y) ≤ (x + y) / 2 :=
  Real.sqrt_le_iff.mpr ⟨by linarith, by nlinarith [sq_nonneg (x - y)]⟩

/-- A pair of independent bits contributes at most one unit of square-root mass. -/
theorem row_sqrt_bound {p q : ℝ} (hp : p ∈ Set.Icc 0 1) (hq : q ∈ Set.Icc 0 1) :
    Real.sqrt (p * (1 - q)) + Real.sqrt ((1 - p) * q) ≤ 1 := by
  linarith [sqrt_mul_le_mean hp.1 (sub_nonneg.mpr hq.2),
    sqrt_mul_le_mean (sub_nonneg.mpr hp.2) hq.1]

private theorem row_nonneg {p q : ℝ} (hp : p ∈ Set.Icc 0 1) (hq : q ∈ Set.Icc 0 1)
    (b : Bool) : 0 ≤ rowMass p q b := by
  cases b
  · exact mul_nonneg (sub_nonneg.mpr hp.2) hq.1
  · exact mul_nonneg hp.1 (sub_nonneg.mpr hq.2)

variable {ι : Type*} [Fintype ι]
variable (p q : ι → ℝ)

/-- Probability of the string of row pairs `(x i, !x i)`, under independence. -/
noncomputable def messageMass (x : ι → Bool) : ℝ := ∏ i, rowMass (p i) (q i) (x i)

variable (hp : ∀ i, p i ∈ Set.Icc 0 1) (hq : ∀ i, q i ∈ Set.Icc 0 1)

include hp hq

private theorem message_nonneg (x : ι → Bool) : 0 ≤ messageMass p q x :=
  Finset.prod_nonneg fun i _ ↦ row_nonneg (hp i) (hq i) (x i)

variable [DecidableEq ι]

/-- The total square-root mass of all valid messages in any finite set of rows. -/
theorem sum_sqrt_messageMass : (∑ x : ι → Bool, Real.sqrt (messageMass p q x)) ≤ 1 := by
  classical
  have hfactor (x : ι → Bool) : Real.sqrt (messageMass p q x) =
      ∏ i, Real.sqrt (rowMass (p i) (q i) (x i)) :=
    Real.sqrt_prod Finset.univ fun i _ ↦ row_nonneg (hp i) (hq i) (x i)
  simp_rw [hfactor]
  rw [← Fintype.prod_sum (fun i b ↦ Real.sqrt (rowMass (p i) (q i) b))]
  apply Finset.prod_le_one₀ (fun i _ ↦ Finset.sum_nonneg fun b _ ↦ Real.sqrt_nonneg _)
  intro i _
  simpa [Fintype.sum_bool, rowMass, add_comm] using row_sqrt_bound (hp i) (hq i)

private theorem subset_sqrt_mass (s : Finset (ι → Bool)) :
    (∑ x ∈ s, Real.sqrt (messageMass p q x)) ≤ 1 := by
  calc
    _ ≤ ∑ x : ι → Bool, Real.sqrt (messageMass p q x) :=
      Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ s) (fun _ _ _ ↦ Real.sqrt_nonneg _)
    _ ≤ _ := sum_sqrt_messageMass p q hp hq

/-- Any collection of low-probability valid messages has total probability at most `ε`. -/
theorem light_mass_le (s : Finset (ι → Bool)) {ε : ℝ} (hε : 0 ≤ ε)
    (hlight : ∀ x ∈ s, messageMass p q x ≤ ε ^ 2) :
    (∑ x ∈ s, messageMass p q x) ≤ ε := by
  calc
    _ ≤ ∑ x ∈ s, ε * Real.sqrt (messageMass p q x) := by
      apply Finset.sum_le_sum
      intro x hx
      have he := (Real.sqrt_le_left hε).mpr (hlight x hx)
      calc
        _ = Real.sqrt (messageMass p q x) * Real.sqrt (messageMass p q x) :=
          (Real.mul_self_sqrt (message_nonneg p q hp hq x)).symm
        _ ≤ _ := mul_le_mul_of_nonneg_right he (Real.sqrt_nonneg _)
    _ = ε * ∑ x ∈ s, Real.sqrt (messageMass p q x) := (Finset.mul_sum ..).symm
    _ ≤ ε * 1 := mul_le_mul_of_nonneg_left (subset_sqrt_mass p q hp hq s) hε
    _ = ε := mul_one ε

/-- Pruning any selected event at squared threshold `ε²` loses at most `ε` total mass. -/
theorem selected_pruning_error (selected : Finset (ι → Bool)) {ε : ℝ} (hε : 0 ≤ ε) :
    |(∑ x ∈ selected, messageMass p q x) -
      ∑ x ∈ selected.filter (fun x ↦ ε ^ 2 ≤ messageMass p q x), messageMass p q x| ≤ ε := by
  classical
  let heavy (x : ι → Bool) := ε ^ 2 ≤ messageMass p q x
  let light := selected.filter (fun x ↦ ¬heavy x)
  have hsplit : (∑ x ∈ selected.filter heavy, messageMass p q x) +
      (∑ x ∈ light, messageMass p q x) = ∑ x ∈ selected, messageMass p q x :=
    Finset.sum_filter_add_sum_filter_not selected heavy _
  have hn : 0 ≤ ∑ x ∈ light, messageMass p q x :=
    Finset.sum_nonneg fun x _ ↦ message_nonneg p q hp hq x
  have he := light_mass_le p q hp hq light hε (by
    intro x hx
    exact (lt_of_not_ge (Finset.mem_filter.mp hx).2).le)
  change |(∑ x ∈ selected, messageMass p q x) -
    (∑ x ∈ selected.filter heavy, messageMass p q x)| ≤ ε
  rw [← hsplit, add_sub_cancel_left, abs_of_nonneg hn]
  exact he

/-- The same error bound permits stopping before reaching a leaf. Each removed message
may be witnessed by a different low-mass set of already inspected rows. -/
theorem pruned_prefix_mass_le (removed : Finset (ι → Bool)) {ε : ℝ} (hε : 0 ≤ ε)
    (hstop : ∀ x ∈ removed, ∃ seen : Finset ι,
      (∏ i ∈ seen, rowMass (p i) (q i) (x i)) ≤ ε ^ 2) :
    (∑ x ∈ removed, messageMass p q x) ≤ ε := by
  apply light_mass_le p q hp hq removed hε
  intro x hx
  obtain ⟨seen, hseen⟩ := hstop x hx
  apply le_trans _ hseen
  apply Finset.prod_le_prod_of_subset_of_le_one₀ (Finset.subset_univ seen)
    (fun i _ ↦ row_nonneg (hp i) (hq i) (x i))
  intro i _ _
  cases x i
  · exact (mul_le_of_le_one_left (hq i).1 (sub_le_self _ (hp i).1)).trans (hq i).2
  · exact (mul_le_of_le_one_right (hp i).1 (sub_le_self _ (hq i).1)).trans (hp i).2

/-- At squared threshold `ε²`, the number of heavy messages times `ε` is at most one.
Apply to a prefix by taking `ι` to be its finite set of rows. -/
theorem heavy_count (s : Finset (ι → Bool)) {ε : ℝ}
    (hheavy : ∀ x ∈ s, ε ^ 2 ≤ messageMass p q x) : (s.card : ℝ) * ε ≤ 1 := by
  calc
    _ = ∑ _x ∈ s, ε := by simp
    _ ≤ ∑ x ∈ s, Real.sqrt (messageMass p q x) :=
      Finset.sum_le_sum fun x hx ↦ Real.le_sqrt_of_sq_le (hheavy x hx)
    _ ≤ 1 := subset_sqrt_mass p q hp hq s

end GRWTSK.QuantumComputation.PairedProbability
