/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.CompleteWeilCircuitComparison
import GRWTSK.ComputerScience.TheoryOfComputing.WeilCircuitWork
import GRWTSK.QuantumTheory.QuantumComputation.ScalarInterval

/-!
# Full Weil positivity, prospective work, and the scalar research contract

The energy in the conditional work theorems is the value of the declared
complete Weil form on actual admissible tests. Positivity is used only where
the proof invokes `HWeil`; the source comparison, initial budget and every
local progress/cost estimate remain explicit hypotheses.

`DeclaredWeilIntervalCondition` is only an auxiliary semantic condition.
Arbitrary cost fields do not measure a machine execution; this condition may be
satisfied without an efficient algorithm. The separate machine-level contract
is the relevant algorithmic obligation. No complexity-class equality is proved.

Contribution: OpenAI ChatGPT assisted mathematical derivation, implementation
and audit. See the adjacent provenance and conversation coverage record.
-/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.WeilSimulationContract

open CircuitSource ScalarInterval

open GRWTSK.NumberTheory.CompleteWeilCircuitComparison
open GRWTSK.Complexity.WeilCircuitWork

/-- Positivity supplies the terminal nonnegative energy, not the selector or
the upper initial bound. All local quadratic comparisons are explicit. -/
theorem weil_selected_refinements (A : WeilAnalyticInput) (hWeil : HWeil A)
    (tests : ℕ → Test) (n : ℕ) (initialBound comparison : ℝ)
    (atomEnergy magnitude cross : ℕ → ℝ)
    (hcomparison : 0 < comparison)
    (hinitial : A.value (tests 0) ≤ initialBound)
    (hatom : ∀ t < n, atomEnergy t ≤ 1)
    (hidentity : ∀ t < n, A.value (tests (t + 1)) =
      A.value (tests t) - 2 * cross t + magnitude t ^ 2 * atomEnergy t)
    (hcross : ∀ t < n,
      magnitude t ^ 2 - magnitude t * correlationTolerance comparison ≤ cross t)
    (hselected : ∀ t < n, selectionThreshold comparison ≤ magnitude t) :
    (n : ℝ) ≤ 8192 * initialBound * comparison ^ 2 := by
  apply fixed_precision_refinement_bound (fun t => A.value (tests t)) n
    initialBound comparison hcomparison hinitial (hWeil (tests n))
  intro t ht
  exact selected_energy_drop _ _ _ _ _ comparison hcomparison
    (hatom t ht) (hidentity t ht) (hcross t ht) (hselected t ht)

/-- Complete charged work for an actual Weil-valued potential. The rate,
injection, budget, and total-cost inequalities are premises to be constructed,
not consequences of positivity. The exponent includes every operation charged
in `htotal`. Any separately charged compilation/replay must be added explicitly. -/
theorem weil_polynomial_potential_cost (A : WeilAnalyticInput) (hWeil : HWeil A)
    (tests : ℕ → Test) (rate work injection : ℕ → ℝ)
    (n : ℕ) (base total : ℝ) (a r c : ℕ)
    (hbase : 0 < base)
    (hstep : ∀ t < n, A.value (tests (t + 1)) + rate t * work t ≤
      A.value (tests t) + injection t)
    (hwork : ∀ t < n, 0 ≤ work t)
    (hrate : ∀ t < n, (base ^ r)⁻¹ ≤ rate t)
    (hbudget : A.value (tests 0) + (∑ t ∈ Finset.range n, injection t) ≤ base ^ a)
    (htotal : total ≤ (∑ t ∈ Finset.range n, work t) * base ^ c) :
    total ≤ base ^ (a + r + c) := by
  exact polynomial_potential_cost (fun t => A.value (tests t)) rate work injection
    n base total a r c hbase hstep (hWeil (tests n)) hwork hrate hbudget htotal

/-- Exact rational probability enclosure with the common radius 1/32. -/
def centeredProbabilityInterval (center : ℚ) : RationalInterval where
  lower := center - 1 / 32
  upper := center + 1 / 32

/-- The source scalar enclosure uses the ORIGINAL Hadamard count. -/
def centeredScalarInterval (C : Circuit) (center : ℚ) : RationalInterval where
  lower := (2 : ℚ) ^ hadamards C.gates * (center - 1 / 32)
  upper := (2 : ℚ) ^ hadamards C.gates * (center + 1 / 32)

theorem centered_probability_contains (p : ℝ) (center : ℚ)
    (herror : |p - (center : ℝ)| ≤ 1 / 32) :
    Contains (centeredProbabilityInterval center) p ∧
    WidthAtMost (centeredProbabilityInterval center) (1 / 16) := by
  have he := abs_le.mp herror
  constructor
  · constructor <;> simp only [centeredProbabilityInterval, Rat.cast_sub,
      Rat.cast_add, Rat.cast_div, Rat.cast_one, Rat.cast_ofNat] <;> linarith
  · unfold WidthAtMost centeredProbabilityInterval
    push_cast
    linarith

/-- A bound on the WHOLE current residual plus all new rounding/comparison
defects supplies the original exact-rational scalar interval contract. -/
theorem whole_residual_scalar_interval (C : Circuit) (center : ℚ)
    (residual newDefect : ℝ)
    (hidentity : sourceProbability C = (center : ℝ) + residual + newDefect)
    (hbudget : |residual| + |newDefect| ≤ 1 / 32) :
    Contains (centeredScalarInterval C center) (sourceScalar C) ∧
    WidthAtMost (centeredScalarInterval C center)
      ((2 : ℝ) ^ hadamards C.gates / 16) := by
  have he : |sourceProbability C - (center : ℝ)| ≤ 1 / 32 := by
    rw [hidentity]
    have hadd := abs_add_le residual newDefect
    have hid : (center : ℝ) + residual + newDefect - center = residual + newDefect := by ring
    rw [hid]
    exact hadd.trans hbudget
  obtain ⟨hc, _⟩ := centered_probability_contains (sourceProbability C) center he
  have hp : 0 ≤ (2 : ℝ) ^ hadamards C.gates := by positivity
  have hl := mul_le_mul_of_nonneg_left hc.1 hp
  have hu := mul_le_mul_of_nonneg_left hc.2 hp
  have hs : (2 : ℝ) ^ hadamards C.gates * sourceProbability C = sourceScalar C := by
    unfold sourceProbability
    field_simp
  rw [hs] at hl hu
  constructor
  · constructor
    · simpa [centeredScalarInterval, centeredProbabilityInterval] using hl
    · simpa [centeredScalarInterval, centeredProbabilityInterval] using hu
  · unfold WidthAtMost centeredScalarInterval
    push_cast
    ring_nf
    exact le_rfl

/-- An auxiliary DECLARED-COST condition, deliberately weaker than the genuine
conversion claim. Arbitrary semantic functions and artificially zero costs can
satisfy such a condition without efficient evaluation. The certificate length
is the actual bit-list length. For operational use, `N` must be
refined to the complete encoded source length and the cost fields to a classical
bit-machine implementation before this becomes the requested algorithmic target.
No custom axiom is introduced. This condition alone cannot imply a complexity
bound; see the separate machine-level contract. -/
def DeclaredWeilIntervalCondition (A : WeilAnalyticInput) (N : Circuit → ℕ) : Prop :=
  HWeil A → ∃ procedure : ScalarProcedure (List Bool),
    (∀ certificate, procedure.certificateLength certificate = certificate.length) ∧
    UniversalIntervalContract N procedure

/-- Conditional SEMANTIC closure on a promised generated family. The supplied
condition remains a named argument; actual execution is not inferred and this
does not prove P=BQP. -/
theorem promised_decision_of_conversion {Input : Type*}
    (A : WeilAnalyticInput) (hWeil : HWeil A) (N : Circuit → ℕ)
    (conversion : DeclaredWeilIntervalCondition A N)
    (generate : Input → Circuit) (language : Input → Prop)
    (hyes : ∀ x, language x → 2 / 3 ≤ sourceProbability (generate x))
    (hno : ∀ x, ¬ language x → sourceProbability (generate x) ≤ 1 / 3) :
    ∃ procedure : ScalarProcedure (List Bool),
      (∀ certificate, procedure.certificateLength certificate = certificate.length) ∧
      UniversalIntervalContract N procedure ∧
      ∀ x, sourceDecision procedure (generate x) = true ↔ language x := by
  obtain ⟨procedure, hlength, hcontract⟩ := conversion hWeil
  refine ⟨procedure, hlength, hcontract, ?_⟩
  exact promised_language_decision procedure hcontract.1 hcontract.2.1 generate language hyes hno

end GRWTSK.QuantumComputation.WeilSimulationContract
