/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.FunctionalAnalysis.ConvergentSchur
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesRefinement

/-!
# Spectral certificates with the actual Weil one-node plateau

The complementary floor is the proved gamma plateau minus the fixed signed
perturbation and kernel-projection budgets. Its divergence is supplied by the
actual Stieltjes family. Convergence of the certified spectral lower bounds is
then a conclusion of the compactness/variational argument.

The interval realization still has to supply the physical quadratic forms,
their compact approximation estimates, and the block inequalities. In
particular, a retained finite matrix does not supply the full-space block
estimate by itself. The constants `p` and `η` must pay for the prime block and
compact-kernel projection residual respectively. No arithmetic sign is assumed
except in the explicitly conditional positive-certificate corollary.

The scalar cutoff `J` here denotes `lowerGamma J`; the physical stage numbered
`J` in `WeilIntervalGammaForms` uses `lowerGamma (J + 1)`. A concrete block
specialization must reindex or prove the conservative block bound it supplies.
Also, this file's positive `contact` parameter is the negative of the signed
contact coefficient added in `WeilIntervalSignedOperator`.
-/

noncomputable section

open Filter Set
open scoped Topology

namespace GRWTSK.WeilSchurSpectralConvergence

open GRWTSK.FunctionalAnalysis.MonotoneFormFloor
open GRWTSK.FunctionalAnalysis.ConvergentSchur
open WeilStieltjesRefinement

/-- The fixed signed contact and the two complementary-block budgets are all
subtracted. The input `contact` is the positive normalization subtracted from
the nonnegative gamma multiplier. -/
def complementFloor (contact p η : ℝ) (J : ℕ) : ℝ :=
  lowerPlateau J - (contact + p + η)

/-- The actual one-node gamma plateau pays any fixed complementary-block debt. -/
theorem complementFloor_tendsto_atTop (contact p η : ℝ) :
    Tendsto (complementFloor contact p η) atTop atTop :=
  lowerPlateau_sub_tendsto_atTop (contact + p + η)

/-- An everywhere-valid lower certificate, with a known baseline used only
until the complementary floor is larger than the retained endpoint. -/
def certifiedLower (contact p η : ℝ) (a baseline : ℕ → ℝ) (J : ℕ) : ℝ :=
  safeSchurFloor (a J) (complementFloor contact p η J) (p + η) (baseline J)

variable {E : Type*} [NormedAddCommGroup E]

/-- A certificate bounds the full form, with both the complementary block and
the cross term retained. -/
theorem certifiedLower_le_form {q : ℕ → E → ℝ} {x y : ℕ → E → ℝ}
    {contact p η : ℝ} {a baseline : ℕ → ℝ}
    (hbase : ∀ J f, baseline J * ‖f‖ ^ 2 ≤ q J f)
    (hsplit : ∀ J f, ‖f‖ ^ 2 = (x J f) ^ 2 + (y J f) ^ 2)
    (hblock : ∀ J f,
      a J * (x J f) ^ 2 - 2 * (p + η) * x J f * y J f +
        complementFloor contact p η J * (y J f) ^ 2 ≤ q J f)
    (J : ℕ) (f : E) : certifiedLower contact p η a baseline J * ‖f‖ ^ 2 ≤ q J f :=
  safeSchurFloor_le_form (hbase J) (hsplit J) (hblock J) f

/-- The spectral-floor convergence input of the centered interval consumer is
derived from bounded-energy compactness. Neither a spectral limit nor escape
of the actual complementary floor is an assumption. -/
theorem certifiedLower_tendsto {q : ℕ → E → ℝ} {x y : ℕ → E → ℝ}
    {bottom a baseline ε : ℕ → ℝ} {β contact p η E₀ : ℝ}
    (hmono : ∀ f, Monotone (fun J => q J f))
    (hcont : ∀ J, Continuous (q J)) (hcompact : UnitEnergyCompact q)
    (hbottom : ∀ J, IsUnitBottom (q J) Set.univ (bottom J))
    (hexact : IsUnitBottom (limitValue q) (limitDomain q) β)
    (herror : Tendsto ε atTop (𝓝 0))
    (hnear : ∀ J, bottom J - ε J ≤ a J) (htrial : ∀ J, a J ≤ E₀)
    (hsplit : ∀ J f, ‖f‖ ^ 2 = (x J f) ^ 2 + (y J f) ^ 2)
    (hblock : ∀ J f,
      a J * (x J f) ^ 2 - 2 * (p + η) * x J f * y J f +
        complementFloor contact p η J * (y J f) ^ 2 ≤ q J f) :
    Tendsto (certifiedLower contact p η a baseline) atTop (𝓝 β) := by
  exact tendsto_safeSchurFloor
    (tendsto_schurFloor_of_unitEnergyCompact hmono hcont hcompact hbottom hexact
      herror (complementFloor_tendsto_atTop contact p η) hnear htrial hsplit hblock)
    (complementFloor_tendsto_atTop contact p η) htrial

/-- A positive exact spectral bottom produces an actual positive finite-stage
full-space certificate. The positivity of the exact bottom is stated openly. -/
theorem exists_positive_stage {q : ℕ → E → ℝ} {x y : ℕ → E → ℝ}
    {bottom a baseline ε : ℕ → ℝ} {β contact p η E₀ : ℝ}
    (hmono : ∀ f, Monotone (fun J => q J f))
    (hcont : ∀ J, Continuous (q J)) (hcompact : UnitEnergyCompact q)
    (hbottom : ∀ J, IsUnitBottom (q J) Set.univ (bottom J))
    (hexact : IsUnitBottom (limitValue q) (limitDomain q) β)
    (herror : Tendsto ε atTop (𝓝 0))
    (hnear : ∀ J, bottom J - ε J ≤ a J) (htrial : ∀ J, a J ≤ E₀)
    (hbase : ∀ J f, baseline J * ‖f‖ ^ 2 ≤ q J f)
    (hsplit : ∀ J f, ‖f‖ ^ 2 = (x J f) ^ 2 + (y J f) ^ 2)
    (hblock : ∀ J f,
      a J * (x J f) ^ 2 - 2 * (p + η) * x J f * y J f +
        complementFloor contact p η J * (y J f) ^ 2 ≤ q J f)
    (hpositive : 0 < β) :
    ∃ J : ℕ, 1 ≤ J ∧ ∃ μ : ℝ, 0 < μ ∧ ∀ f, μ * ‖f‖ ^ 2 ≤ q J f := by
  have hlim := certifiedLower_tendsto (baseline := baseline)
    hmono hcont hcompact hbottom hexact herror hnear htrial hsplit hblock
  have hpos : ∀ᶠ J in atTop, 0 < certifiedLower contact p η a baseline J :=
    hlim.eventually_const_lt hpositive
  obtain ⟨J, hJ, hcert⟩ := ((eventually_ge_atTop 1).and hpos).exists
  exact ⟨J, hJ, certifiedLower contact p η a baseline J, hcert,
    certifiedLower_le_form hbase hsplit hblock J⟩

end GRWTSK.WeilSchurSpectralConvergence
