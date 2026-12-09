/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith

/-!
# What an exhausting signed-form comparison must supply

The target is a fixed real-valued form on an explicit test type. Finite models
may have a certified negative Schur defect. A complete comparison radius plus
that defect must vanish on the tail, and every test must eventually belong to
every subsequent window. These hypotheses imply positivity of the target.

This is a general comparison theorem. No identification of a Frobenius/Selmer
model with the complete Weil form, no Schur bound for that model, and no
algorithmic rate are supplied here. In particular a nonnegative model with
an unspecified discrepancy cannot be used to conclude target positivity.
-/

set_option autoImplicit false

namespace GRWTSK.SynchronizedSignedTransfer.Comparison

/-- A nonnegative real error bound becomes arbitrarily small on every
sufficiently late index. -/
def VanishesOnTail (error : ℕ → ℝ) : Prop :=
  (∀ n : ℕ, 0 ≤ error n) ∧
    ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n : ℕ, N ≤ n → error n ≤ ε

/-- A comparison of the complete signed quantity transfers a finite lower bound. -/
theorem lower_bound_of_comparison {target model radius defect : ℝ}
    (comparison : |target - model| ≤ radius)
    (lower : -defect ≤ model) : -(radius + defect) ≤ target := by
  have h := (abs_le.mp comparison).1
  linarith

/-- Positivity from an exhausting family of windows and a vanishing *total*
comparison/Schur defect. The hypotheses quantify over the same fixed test type
and the same target form throughout. -/
theorem nonnegative_of_exhausting_comparison
    {Test : Type*} (target : Test → ℝ) (model radius defect : ℕ → Test → ℝ)
    (covered : ℕ → Test → Prop)
    (exhausts : ∀ f : Test, ∃ N : ℕ, ∀ n : ℕ, N ≤ n → covered n f)
    (comparison : ∀ (n : ℕ) (f : Test), covered n f →
      |target f - model n f| ≤ radius n f)
    (schur : ∀ (n : ℕ) (f : Test), covered n f → -defect n f ≤ model n f)
    (vanishes : ∀ f : Test, VanishesOnTail (fun n => radius n f + defect n f)) :
    ∀ f : Test, 0 ≤ target f := by
  intro f
  by_contra h
  have negative : target f < 0 := lt_of_not_ge h
  obtain ⟨N, hN⟩ := exhausts f
  obtain ⟨M, hM⟩ := (vanishes f).2 (-target f / 2) (by linarith)
  have covered' := hN (max N M) (le_max_left _ _)
  have lower := lower_bound_of_comparison
    (comparison (max N M) f covered') (schur (max N M) f covered')
  have small := hM (max N M) (le_max_right _ _)
  linarith

/-- In the exactly nonnegative finite-model case only the comparison radius
has to vanish. This still requires a comparison for the original target. -/
theorem nonnegative_of_nonnegative_models
    {Test : Type*} (target : Test → ℝ) (model radius : ℕ → Test → ℝ)
    (covered : ℕ → Test → Prop)
    (exhausts : ∀ f : Test, ∃ N : ℕ, ∀ n : ℕ, N ≤ n → covered n f)
    (comparison : ∀ (n : ℕ) (f : Test), covered n f →
      |target f - model n f| ≤ radius n f)
    (positive : ∀ (n : ℕ) (f : Test), covered n f → 0 ≤ model n f)
    (vanishes : ∀ f : Test, VanishesOnTail (fun n => radius n f)) :
    ∀ f : Test, 0 ≤ target f := by
  apply nonnegative_of_exhausting_comparison target model radius (fun _ _ => 0)
    covered exhausts comparison
  · simpa only [neg_zero] using positive
  · simpa only [add_zero] using vanishes

/-- A verified quadratic domination estimate yields a readout bound only when
its entire right-hand side fits the squared error allowance. -/
theorem readout_bound_of_quadratic_certificate
    {readout energy condition tail ε : ℝ}
    (ε_nonnegative : 0 ≤ ε)
    (domination : readout ^ 2 ≤ condition * energy + tail)
    (budget : condition * energy + tail ≤ ε ^ 2) : |readout| ≤ ε := by
  apply abs_le.mpr
  constructor
  · nlinarith [sq_nonneg (readout + ε)]
  · nlinarith [sq_nonneg (readout - ε)]

end GRWTSK.SynchronizedSignedTransfer.Comparison
