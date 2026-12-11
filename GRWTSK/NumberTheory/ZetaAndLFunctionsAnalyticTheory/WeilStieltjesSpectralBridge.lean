/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesMomentMatrix
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesSpectral
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesGaussian

/-!
# Finite positive-node realization of the actual gamma compression

The actual gamma Gram matrix and shifted Gram matrix are both positive definite.
Their finite spectral realization gives a single family of positive nodes and
nonnegative weights valid for every nonnegative squared frequency. Repeated
nodes and zero weights are allowed, hence the representation uses at most the
specified number of active nodes. Gaussian distinctness and full moment
exactness are separate statements and are not asserted here.
-/

namespace GRWTSK.WeilStieltjesSpectralBridge

open GRWTSK.WeilStieltjesMomentMatrix
open GRWTSK.WeilStieltjesSpectral
open GRWTSK.WeilStieltjesWindowDefect
open GRWTSK.WeilStieltjesMultiNode.Gaussian
open Matrix
open scoped BigOperators

noncomputable section

/-- A fixed finite positive-node rule realizes the actual gamma moment inverse
at every nonnegative squared frequency. -/
theorem exists_positive_rule {J : ℕ} (hJ : 1 ≤ J) (m : ℕ) :
    ∃ v W : Fin m → ℝ,
      (∀ i, 0 < v i) ∧ (∀ i, 0 ≤ W i) ∧
      ∀ x : ℝ, 0 ≤ x → compression J m x = rule W v x := by
  obtain ⟨v, W, hv, hW, hrepr⟩ :=
    positive_pencil_representation (gram J m) (shiftedGram J m)
      (gram_posDef hJ m) (shiftedGram_posDef hJ m) (momentVector J m)
  refine ⟨v, W, hv, hW, ?_⟩
  intro x hx
  calc
    compression J m x = 2*x*(∑ i, W i/(1+x*v i)) := by
      unfold compression coefficients pencil
      rw [hrepr x hx]
    _ = rule W v x := by
      simp only [rule, Finset.mul_sum, kernel]
      apply Finset.sum_congr rfl
      intro i _
      ring

end

end GRWTSK.WeilStieltjesSpectralBridge
