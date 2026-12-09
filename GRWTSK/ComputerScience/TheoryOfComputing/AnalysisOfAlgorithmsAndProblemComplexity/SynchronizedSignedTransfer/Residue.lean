/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Subgroup.Basic
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Linarith

/-!
# Conserved signed residue and declared future readouts

A represented value is a resolved part plus a signed residual. Resolving an
additional contribution is an exact change of that decomposition; it does not
create an independent numerical defect. A small residual bound is a separate
statement about a declared family of additive readouts.

The finite propagation theorems account for genuinely fresh defects. Their
nonamplifying version requires closure under pullback of every declared future
readout. The general version exposes a certified amplification factor at each
step and retains it in the recursively computed budget.

These results do not construct the readout families, an efficient state
representation, a circuit compiler, or a universal complexity bound. See the
adjacent provenance record for the comparison to the motivating sources.
-/

open scoped BigOperators

namespace GRWTSK.SynchronizedSignedTransfer.Residue

variable {V W : Type*} [AddCommGroup V] [AddCommGroup W]

/-- Two represented values agree on every member of the declared future family. -/
def FutureEquivalent (F : Set (V →+ ℝ)) (x y : V) : Prop :=
  ∀ φ ∈ F, φ x = φ y

/-- Residuals which are invisible to every declared future readout. -/
def continuationKernel (F : Set (V →+ ℝ)) : AddSubgroup V where
  carrier := {r | ∀ φ ∈ F, φ r = 0}
  zero_mem' := by
    intro φ hφ
    exact map_zero φ
  add_mem' := by
    intro x y hx hy φ hφ
    rw [map_add, hx φ hφ, hy φ hφ, zero_add]
  neg_mem' := by
    intro x hx φ hφ
    rw [map_neg, hx φ hφ, neg_zero]

/-- Exact retirement is membership in the kernel of the actual future family. -/
theorem futureEquivalent_iff_sub_mem (F : Set (V →+ ℝ)) (x y : V) :
    FutureEquivalent F x y ↔ x - y ∈ continuationKernel F := by
  constructor
  · intro h φ hφ
    rw [map_sub, h φ hφ, sub_self]
  · intro h φ hφ
    have hz : φ (x - y) = 0 := h φ hφ
    rw [map_sub] at hz
    exact sub_eq_zero.mp hz

/-- A signed residual may be discarded exactly precisely when it is future-null. -/
theorem retire_iff (F : Set (V →+ ℝ)) (x r : V) :
    FutureEquivalent F (x + r) x ↔ r ∈ continuationKernel F := by
  rw [futureEquivalent_iff_sub_mem]
  have hcancel : x + r - x = r := by abel
  rw [hcancel]

/-- A bound for the current residual, not a new error allowance. This predicate is
vacuous for an empty family and does not independently require `0 ≤ E`. -/
def ReadoutBound (F : Set (V →+ ℝ)) (r : V) (E : ℝ) : Prop :=
  ∀ φ ∈ F, |φ r| ≤ E

/-- Every future readout is already included after pullback to the present. -/
def TransferCompatible (F : Set (V →+ ℝ)) (G : Set (W →+ ℝ))
    (A : V →+ W) : Prop :=
  ∀ φ ∈ G, φ.comp A ∈ F

/-- A transfer may amplify a readout by a displayed factor. This hypothesis gives
an actual scalar decomposition of each pulled-back readout; it is not an assumed
residual bound. -/
def TransferDominated (F : Set (V →+ ℝ)) (G : Set (W →+ ℝ))
    (A : V →+ W) (κ : ℝ) : Prop :=
  ∀ φ ∈ G, ∃ ψ ∈ F, ∃ c : ℝ, |c| ≤ κ ∧ ∀ x, φ (A x) = c * ψ x

/-- Transfer followed by exact resolution preserves the complete signed value. -/
theorem exact_transfer_resolution (A : V →+ W) (x r : V) (d : W) :
    A (x + r) = (A x + d) + (A r - d) := by
  rw [map_add]
  abel

/-- A compatible transfer preserves equality for all declared future readouts. -/
theorem transfer_futureEquivalent {F : Set (V →+ ℝ)} {G : Set (W →+ ℝ)}
    {A : V →+ W} (hA : TransferCompatible F G A) {x y : V}
    (hxy : FutureEquivalent F x y) : FutureEquivalent G (A x) (A y) := by
  intro φ hφ
  exact hxy (φ.comp A) (hA φ hφ)

/-- A compatible transfer transports the same residual bound without a new charge. -/
theorem transfer_readoutBound {F : Set (V →+ ℝ)} {G : Set (W →+ ℝ)}
    {A : V →+ W} (hA : TransferCompatible F G A) {r : V} {E : ℝ}
    (hr : ReadoutBound F r E) : ReadoutBound G (A r) E := by
  intro φ hφ
  exact hr (φ.comp A) (hA φ hφ)

/-- Pullback compatibility is the special case with amplification factor one. -/
theorem TransferCompatible.dominated {F : Set (V →+ ℝ)} {G : Set (W →+ ℝ)}
    {A : V →+ W} (hA : TransferCompatible F G A) : TransferDominated F G A 1 := by
  intro φ hφ
  refine ⟨φ.comp A, hA φ hφ, 1, ?_, ?_⟩
  · simp
  · intro x
    simp

/-- A certified amplification factor is charged to the entire current residual. -/
theorem dominated_transfer_readoutBound {F : Set (V →+ ℝ)} {G : Set (W →+ ℝ)}
    {A : V →+ W} {κ E : ℝ} (hA : TransferDominated F G A κ)
    (hE : 0 ≤ E) {r : V} (hr : ReadoutBound F r E) :
    ReadoutBound G (A r) (κ * E) := by
  intro φ hφ
  obtain ⟨ψ, hψ, c, hc, hformula⟩ := hA φ hφ
  rw [hformula r, abs_mul]
  calc
    |c| * |ψ r| ≤ |c| * E :=
      mul_le_mul_of_nonneg_left (hr ψ hψ) (abs_nonneg c)
    _ ≤ κ * E := mul_le_mul_of_nonneg_right hc hE

/-- Exact zero residual has every nonnegative readout radius. -/
theorem zero_readoutBound (F : Set (V →+ ℝ)) {E : ℝ} (hE : 0 ≤ E) :
    ReadoutBound F 0 E := by
  intro φ hφ
  simpa only [map_zero, abs_zero] using hE

/-- Two contributions can be combined by the triangle inequality.
Use this for a genuinely additional defect, not for a refined bound on one residue. -/
theorem add_readoutBound {F : Set (V →+ ℝ)} {r e : V} {E η : ℝ}
    (hr : ReadoutBound F r E) (he : ReadoutBound F e η) :
    ReadoutBound F (r + e) (E + η) := by
  intro φ hφ
  rw [map_add]
  exact (abs_add_le (φ r) (φ e)).trans (add_le_add (hr φ hφ) (he φ hφ))

/-- The complete readout error is exactly the readout of the current signed residual. -/
theorem readout_error_bound {F : Set (V →+ ℝ)} {x xhat r : V} {E : ℝ}
    (hx : x = xhat + r) (hr : ReadoutBound F r E) {φ : V →+ ℝ}
    (hφ : φ ∈ F) : |φ x - φ xhat| ≤ E := by
  rw [hx, map_add, add_sub_cancel_left]
  exact hr φ hφ

/-- After resolving `d`, a newly certified bound on `r - d` replaces the old bound. -/
theorem resolution_readout_bound {F : Set (V →+ ℝ)} {x r d : V} {E : ℝ}
    (hr : ReadoutBound F (r - d) E) {φ : V →+ ℝ} (hφ : φ ∈ F) :
    |φ (x + r) - φ (x + d)| ≤ E := by
  have hdiff : φ (x + r) - φ (x + d) = φ (r - d) := by
    rw [map_add, map_add, map_sub]
    abel
  rw [hdiff]
  exact hr φ hφ

/-- A current residual certificate supplies a symmetric acceptance interval. -/
theorem readout_interval {F : Set (V →+ ℝ)} {x xhat r : V} {E : ℝ}
    (hx : x = xhat + r) (hr : ReadoutBound F r E) {φ : V →+ ℝ}
    (hφ : φ ∈ F) : φ xhat - E ≤ φ x ∧ φ x ≤ φ xhat + E := by
  obtain ⟨hl, hu⟩ := abs_le.mp (readout_error_bound hx hr hφ)
  constructor <;> linarith

/-- Radius `1/32` suffices for the target probability interval width `1/16`. -/
theorem readout_interval_width {center E : ℝ} (hE : E ≤ (1 / 32 : ℝ)) :
    (center + E) - (center - E) ≤ (1 / 16 : ℝ) := by
  linarith

/-- The exact recurrence of a residual transported with genuinely fresh defects. -/
def evolveResidual (A : ℕ → V →+ V) (e : ℕ → V) (r₀ : V) : ℕ → V
  | 0 => r₀
  | n + 1 => A n (evolveResidual A e r₀ n) + e n

/-- This explicit finite budget keeps every amplification and fresh error term.
Effective numerical evaluation additionally requires effective inputs. -/
def errorBudget (κ η : ℕ → ℝ) (E₀ : ℝ) : ℕ → ℝ
  | 0 => E₀
  | n + 1 => κ n * errorBudget κ η E₀ n + η n

theorem errorBudget_nonneg {κ η : ℕ → ℝ} {E₀ : ℝ} (hE₀ : 0 ≤ E₀)
    (hκ : ∀ n, 0 ≤ κ n) (hη : ∀ n, 0 ≤ η n) (n : ℕ) :
    0 ≤ errorBudget κ η E₀ n := by
  induction n with
  | zero => exact hE₀
  | succ n ih => exact add_nonneg (mul_nonneg (hκ n) ih) (hη n)

/-- Complete finite propagation with certified amplification factors. A later
contraction never erases the obligation to bound an earlier requested level. -/
theorem evolveResidual_bound {F : ℕ → Set (V →+ ℝ)} {A : ℕ → V →+ V}
    {e : ℕ → V} {r₀ : V} {κ η : ℕ → ℝ} {E₀ : ℝ}
    (hE₀ : 0 ≤ E₀) (hκ : ∀ n, 0 ≤ κ n) (hη : ∀ n, 0 ≤ η n)
    (hA : ∀ n, TransferDominated (F n) (F (n + 1)) (A n) (κ n))
    (hr₀ : ReadoutBound (F 0) r₀ E₀)
    (he : ∀ n, ReadoutBound (F (n + 1)) (e n) (η n)) (n : ℕ) :
    ReadoutBound (F n) (evolveResidual A e r₀ n) (errorBudget κ η E₀ n) := by
  induction n with
  | zero => exact hr₀
  | succ n ih =>
    exact add_readoutBound
      (dominated_transfer_readoutBound (hA n) (errorBudget_nonneg hE₀ hκ hη n) ih)
      (he n)

/-- With unit amplification the recursive budget is exactly the finite sum of
fresh errors plus the one initial residual radius. -/
theorem errorBudget_unit (η : ℕ → ℝ) (E₀ : ℝ) (n : ℕ) :
    errorBudget (fun _ => 1) η E₀ n = E₀ + ∑ i ∈ Finset.range n, η i := by
  induction n with
  | zero => simp [errorBudget]
  | succ n ih => simp [errorBudget, ih, Finset.sum_range_succ, add_assoc]

/-- A declared future family closed under pullback gives a nonamplifying finite
bound. The sum contains only genuinely fresh defects. -/
theorem evolveResidual_compatible_bound {F : ℕ → Set (V →+ ℝ)}
    {A : ℕ → V →+ V} {e : ℕ → V} {r₀ : V} {η : ℕ → ℝ} {E₀ : ℝ}
    (hA : ∀ n, TransferCompatible (F n) (F (n + 1)) (A n))
    (hr₀ : ReadoutBound (F 0) r₀ E₀)
    (he : ∀ n, ReadoutBound (F (n + 1)) (e n) (η n)) (n : ℕ) :
    ReadoutBound (F n) (evolveResidual A e r₀ n)
      (E₀ + ∑ i ∈ Finset.range n, η i) := by
  induction n with
  | zero => simpa [evolveResidual] using hr₀
  | succ n ih =>
    have hs := add_readoutBound (transfer_readoutBound (hA n) ih) (he n)
    simpa [evolveResidual, Finset.sum_range_succ, add_assoc] using hs

/-- With no fresh defect the same initial certificate holds at every level. -/
theorem evolveResidual_no_fresh_error {F : ℕ → Set (V →+ ℝ)}
    {A : ℕ → V →+ V} {r₀ : V} {E₀ : ℝ}
    (hA : ∀ n, TransferCompatible (F n) (F (n + 1)) (A n))
    (hr₀ : ReadoutBound (F 0) r₀ E₀) (n : ℕ) :
    ReadoutBound (F n) (evolveResidual A (fun _ => 0) r₀ n) E₀ := by
  have hz : ∀ i, ReadoutBound (F (i + 1)) (0 : V) (0 : ℝ) := by
    intro i
    exact zero_readoutBound _ (le_refl 0)
  simpa using evolveResidual_compatible_bound hA hr₀ hz n

end GRWTSK.SynchronizedSignedTransfer.Residue
