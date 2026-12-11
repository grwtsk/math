/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesFiniteBand
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesGaussianBridge
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesTwoNodeBridge
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesSpectralBridge
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilMultiNodeRounding
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilMultiNodeCutoffGrowth
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilMultiNodeConstants
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilGammaSeparatedBlocks
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilMultiNodeFourierWindow

/-!
# Multi-node compression of the arithmetic gamma tail

This entry point assembles the actual moment-inverse construction, its order and
uniform band convergence, the exact one- and two-node specializations, finite
Gaussian certificates, safe scalar rounding, and conditional cutoff budgets.

The construction theorem below has only the arithmetic cutoff assumption. The
Gaussian product theorem separately requires its stated finite moment certificate.
Cutoff-growth consumers retain their supported-test and trial-energy premises.
-/

namespace GRWTSK.WeilMultiNodeCompression

open GRWTSK.WeilStieltjesWindowDefect
open GRWTSK.WeilStieltjesMomentMatrix
open GRWTSK.WeilStieltjesCompressionOrder
open GRWTSK.WeilStieltjesFiniteBand

noncomputable section

/-- The constructed gamma compressions are lower, monotone, converge uniformly
on every finite squared-frequency band, and recover the existing one-node rule. -/
theorem construction {J : ℕ} (hJ : 1 ≤ J) :
    (∀ m : ℕ, ∀ x : ℝ, 0 ≤ x →
      0 ≤ compression J m x ∧ compression J m x ≤ gammaTail J x) ∧
    (∀ x : ℝ, 0 ≤ x → Monotone (fun m : ℕ => compression J m x)) ∧
    (∀ B : ℝ, 0 ≤ B →
      TendstoUniformlyOn (fun m : ℕ => compression J m) (gammaTail J)
        Filter.atTop (Set.Icc (0 : ℝ) B)) ∧
    (∀ x : ℝ, 0 ≤ x → compression J 1 x = compressedTail J x) := by
  exact ⟨fun m x hx => ⟨compression_nonneg hJ m hx, compression_le_gammaTail hJ m hx⟩,
    fun x hx => compression_monotone hJ hx,
    fun B hB => compression_tendstoUniformlyOn hJ hB,
    fun x hx => compression_one_eq_compressedTail hJ hx⟩

/-- The explicit block constant discharges the positivity and logarithmic-cost
premises of the sharp variable-node budget. The physical same-trial defect,
lower-energy sign, and trial upper bound remain the consumer's hypotheses. -/
theorem eventually_node_scale_with_explicit_constant {K κ : ℝ}
    (hK : 0 < K) (hκ : κ < Real.pi) (J m : ℕ → ℕ)
    (exactEnergy lowerEnergy : ℕ → ℝ)
    (hhead : ∀ ε : ℝ, 0 < ε →
      ∀ᶠ t : ℕ in Filter.atTop, Real.log (J t : ℝ) ≤ ε*(t : ℝ))
    (hdata : ∀ᶠ t : ℕ in Filter.atTop,
      0 < J t ∧ 1 ≤ m t ∧ 0 ≤ lowerEnergy t ∧
      GRWTSK.WeilMultiNodeConstants.windowConstant (m t) /
          ((t : ℝ)*J t)^(4*m t+2) ≤ exactEnergy t-lowerEnergy t ∧
      exactEnergy t ≤ K*(t : ℝ)^3*Real.exp (9*t/2-4*Real.pi*Real.exp t)) :
    ∀ᶠ t : ℕ in Filter.atTop, κ*Real.exp t ≤ (t : ℝ)*(m t : ℝ) := by
  apply GRWTSK.NumberTheory.WeilMultiNodeCutoffGrowth.eventually_node_scale
    hK hκ J m (fun t => GRWTSK.WeilMultiNodeConstants.windowConstant (m t))
    exactEnergy lowerEnergy hhead
  filter_upwards [hdata] with t ht
  obtain ⟨hJ, hm, hlo, hdef, htrial⟩ := ht
  exact ⟨hJ, hm, GRWTSK.WeilMultiNodeConstants.windowConstant_pos (m t), hlo,
    hdef, htrial, GRWTSK.WeilMultiNodeConstants.neg_log_windowConstant_le hm⟩

end

end GRWTSK.WeilMultiNodeCompression
