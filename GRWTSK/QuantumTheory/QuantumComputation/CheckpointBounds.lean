/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import GRWTSK.QuantumTheory.QuantumComputation.CircuitSource
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# Source schedule retirement and the transported star envelope

The schedule predicate inspects the entire declared suffix and the selected
output address. It cannot authorize reattaching a returning body from its
marginal. The geometric star envelope is proved exactly, while its identity
with a particular density-matrix defect remains the checkpoint's separate
source comparison. No numerical prefix count replaces that comparison.
-/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.CheckpointBounds

open CircuitSource

def touches {n : ℕ} (g : Gate n) (body : Fin n) : Bool :=
  match g with
  | .one _ q => decide (body = q)
  | .two _ q r _ => decide (body = q ∨ body = r)

def unusedInSuffix {n : ℕ} (suffix : List (Gate n)) (selected body : Fin n) : Bool :=
  decide (body ≠ selected) && !(suffix.any (fun g => touches g body))

theorem unusedInSuffix_iff {n : ℕ} (suffix : List (Gate n)) (selected body : Fin n) :
    unusedInSuffix suffix selected body = true ↔
      body ≠ selected ∧ ∀ g ∈ suffix, touches g body = false := by
  simp [unusedInSuffix, List.any_eq_false]

theorem unused_tail {n : ℕ} (initial suffix : List (Gate n)) (selected body : Fin n)
    (h : unusedInSuffix (initial ++ suffix) selected body = true) :
    unusedInSuffix suffix selected body = true := by
  rw [unusedInSuffix_iff] at h ⊢
  exact ⟨h.1, fun g hg => h.2 g (List.mem_append_right _ hg)⟩

theorem returning_body_rejected {n : ℕ} (suffix : List (Gate n))
    (selected body : Fin n) (g : Gate n) (hmem : g ∈ suffix)
    (htouch : touches g body = true) : unusedInSuffix suffix selected body = false := by
  apply Bool.eq_false_iff.mpr
  intro h
  have hfalse := (unusedInSuffix_iff suffix selected body).mp h
  rw [hfalse.2 g hmem] at htouch
  contradiction

theorem selected_body_rejected {n : ℕ} (suffix : List (Gate n)) (selected : Fin n) :
    unusedInSuffix suffix selected selected = false := by simp [unusedInSuffix]

noncomputable def starCoherence (k : ℕ) : ℝ := (1 / Real.sqrt 2) ^ k
noncomputable def starResidue (k : ℕ) : ℝ := starCoherence k / 2

theorem inverse_sqrt_two_nonneg : 0 ≤ (1 / Real.sqrt 2 : ℝ) := by positivity

theorem inverse_sqrt_two_le_one : (1 / Real.sqrt 2 : ℝ) ≤ 1 := by
  have hs : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have he : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  apply (div_le_iff₀ hs).mpr
  nlinarith

theorem starResidue_nonneg (k : ℕ) : 0 ≤ starResidue k := by
  unfold starResidue starCoherence
  positivity

theorem starResidue_succ (k : ℕ) :
    starResidue (k + 1) = starResidue k * (1 / Real.sqrt 2) := by
  unfold starResidue starCoherence
  rw [pow_succ]
  ring

theorem starResidue_antitone : Antitone starResidue := by
  apply antitone_nat_of_succ_le
  intro k
  rw [starResidue_succ]
  exact mul_le_of_le_one_right (starResidue_nonneg k) inverse_sqrt_two_le_one

theorem starResidue_eight : starResidue 8 = 1 / 32 := by
  have hs : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hp : Real.sqrt 2 ^ 8 = 16 := by
    calc
      Real.sqrt 2 ^ 8 = (Real.sqrt 2 ^ 2) ^ 4 := by ring
      _ = 16 := by rw [hs]; norm_num
  norm_num [starResidue, starCoherence, div_pow, hp]

theorem starResidue_le_one_thirtysecond (k : ℕ) (hk : 8 ≤ k) :
    starResidue k ≤ 1 / 32 := by
  rw [← starResidue_eight]
  exact starResidue_antitone hk

/-- The same transported defect may replace its previous enclosure. This
theorem adds no new-noise charge at subsequent prefixes. -/
theorem transported_star_readout (k : ℕ) (error : ℝ) (hk : 8 ≤ k)
    (hcomparison : |error| ≤ starResidue k) : |error| ≤ 1 / 32 :=
  hcomparison.trans (starResidue_le_one_thirtysecond k hk)

end GRWTSK.QuantumComputation.CheckpointBounds
