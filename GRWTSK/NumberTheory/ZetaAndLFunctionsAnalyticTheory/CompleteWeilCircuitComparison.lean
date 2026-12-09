/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Analysis.Calculus.ContDiff.Defs
import Mathlib.Analysis.Convolution
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.NumberTheory.Harmonic.EulerMascheroni
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic

/-!
# The complete Weil form and finite observable comparisons

The actual additive test space and signed formula are defined here. Analytic
identifications and convergence are explicit fields of `WeilAnalyticInput`;
this file does not construct that input or assume an unguarded infinite sum
represents the form. `HWeil` is the separate full positivity hypothesis.

Finite comparison lemmas and assembly of the short-window inequality are
proved. The latter retains its concrete analytic estimates as premises.
No universal polynomial circuit conversion or complexity-class equality is
asserted. The adjacent provenance record specifies each boundary.

Source: Connes--Consani, *Weil positivity and Trace formula, the archimedean
place* (4 July 2021), equations (1)--(3), in additive coordinates; project
manuscript *Effective Weil comparison and controlled circuit profiles*
(8 December 2026), Appendix A. OpenAI ChatGPT assisted formalization and audit.
-/

namespace GRWTSK.NumberTheory.CompleteWeilCircuitComparison

open MeasureTheory Set
open scoped BigOperators Topology

noncomputable section

/-- Precisely the smooth compactly supported complex-valued functions on `ℝ`. -/
def Test := {f : ℝ → ℂ // ContDiff ℝ ⊤ f ∧ HasCompactSupport f}

/-- The additive convolution convention, with Lebesgue measure. -/
def additiveConvolution (f k : ℝ → ℂ) (t : ℝ) : ℂ :=
  ∫ u : ℝ, f u * k (t - u)

/-- The involution paired with additive convolution. -/
def involution (f : ℝ → ℂ) (t : ℝ) : ℂ := star (f (-t))

/-- The autocorrelation used in every arithmetic term. -/
def autocorrelation (f : Test) : ℝ → ℂ :=
  additiveConvolution f.1 (involution f.1)

/-- Fourier--Laplace transform with the positive exponential convention. -/
def transform (f : ℝ → ℂ) (z : ℂ) : ℂ :=
  ∫ t : ℝ, f t * Complex.exp (z * (t : ℂ))

/-- Transform of the actual autocorrelation, not an unrelated positive form. -/
def autocorrelationTransform (f : Test) (z : ℂ) : ℂ :=
  transform (autocorrelation f) z

/-- The true entire completion. The regularized Mathlib completion avoids
spurious zero values at the poles of the meromorphic completion. -/
def xi (s : ℂ) : ℂ :=
  (1 + s * (s - 1) * completedRiemannZeta₀ s) / 2

@[simp] theorem xi_zero : xi 0 = 1 / 2 := by simp [xi]

@[simp] theorem xi_one : xi 1 = 1 / 2 := by simp [xi]

/-- Agreement with `s(s-1)Λ(s)/2` is asserted only away from the two poles. -/
theorem xi_eq_completed (s : ℂ) (h0 : s ≠ 0) (h1 : s ≠ 1) :
    xi s = s * (s - 1) * completedRiemannZeta s / 2 := by
  rw [completedRiemannZeta_eq]
  have hsub : 1 - s ≠ 0 := sub_ne_zero.mpr (Ne.symm h1)
  unfold xi
  field_simp
  ring

/-- Entireness follows from the existing regularized-completion theorem. -/
theorem xi_differentiable : Differentiable ℂ xi := by
  have h := differentiable_completedZeta₀
  unfold xi
  fun_prop

theorem xi_analyticAt (s : ℂ) : AnalyticAt ℂ xi s :=
  xi_differentiable.analyticAt s

/-- Actual zeros of the entire completion, excluding its regular pole values. -/
def ZetaZero := {ρ : ℂ // xi ρ = 0}

/-- Multiplicity is the analytic order of the actual function. Finiteness and
positivity are explicitly required by `WeilAnalyticInput`. -/
def zeroMultiplicity (ρ : ZetaZero) : ℕ := analyticOrderNatAt xi ρ.1

theorem zero_ne_zero (ρ : ZetaZero) : ρ.1 ≠ 0 := by
  intro h
  have hz := ρ.2
  rw [h, xi_zero] at hz
  norm_num at hz

theorem zero_ne_one (ρ : ZetaZero) : ρ.1 ≠ 1 := by
  intro h
  have hz := ρ.2
  rw [h, xi_one] at hz
  norm_num at hz

/-- One spectral summand with multiplicity and the centered zero coordinate. -/
def spectralTerm (f : Test) (ρ : ZetaZero) : ℂ :=
  (zeroMultiplicity ρ : ℂ) * autocorrelationTransform f (ρ.1 - 1 / 2)

/-- A prime and a positive power, represented by the successor of a natural. -/
def PrimePower := {p : ℕ // Nat.Prime p} × ℕ

def primeLogCoordinate (v : PrimePower) : ℝ :=
  ((v.2 + 1 : ℕ) : ℝ) * Real.log (v.1.1 : ℝ)

/-- `log(p) p^(-m/2)`, with `m ≥ 1`, written using real exponential/log. -/
def primePowerWeight (v : PrimePower) : ℝ :=
  Real.log (v.1.1 : ℝ) * Real.exp (-primeLogCoordinate v / 2)

def primePowerTerm (f : Test) (v : PrimePower) : ℂ :=
  (primePowerWeight v : ℂ) *
    (autocorrelation f (primeLogCoordinate v) +
      autocorrelation f (-primeLogCoordinate v))

/-- This sum is used as an analytic value only together with the explicit
`prime_summable` obligation in `WeilAnalyticInput`. -/
def primeSum (f : Test) : ℂ := ∑' v : PrimePower, primePowerTerm f v

def polePair (f : Test) : ℂ :=
  autocorrelationTransform f (1 / 2) + autocorrelationTransform f (-1 / 2)

def archimedeanConstant : ℝ :=
  Real.log (4 * Real.pi) + Real.eulerMascheroniConstant

/-- The integral is taken on `t > 0`; its point value at zero is immaterial. -/
def archimedeanKernel (f : Test) (t : ℝ) : ℂ :=
  ((autocorrelation f t + autocorrelation f (-t)) * (Real.exp (t / 2) : ℂ) -
    2 * autocorrelation f 0) / ((Real.exp t - Real.exp (-t) : ℝ) : ℂ)

def archimedeanIntegral (f : Test) : ℂ :=
  ∫ t in Ioi (0 : ℝ), archimedeanKernel f t

/-- Every signed term of the complete explicit formula. -/
def explicitFormula (f : Test) : ℂ :=
  polePair f - primeSum f -
    (archimedeanConstant : ℂ) * autocorrelation f 0 - archimedeanIntegral f

def normSq (f : Test) : ℝ := ∫ t : ℝ, ‖f.1 t‖ ^ 2

theorem normSq_nonneg (f : Test) : 0 ≤ normSq f :=
  integral_nonneg (fun _ => sq_nonneg _)

/-- Analytic facts needed to identify the actual full form. This is input,
not a theorem constructing it. No nonsummable `tsum` or nonintegrable integral
is accepted as evidence for a spectral/explicit-formula identity. -/
structure WeilAnalyticInput where
  value : Test → ℝ
  finite_zero_order : ∀ ρ : ZetaZero, analyticOrderAt xi ρ.1 ≠ ⊤
  positive_zero_multiplicity : ∀ ρ : ZetaZero, 0 < zeroMultiplicity ρ
  norm_integrable : ∀ f : Test, Integrable (fun t : ℝ => ‖f.1 t‖ ^ 2)
  convolution_integrable : ∀ (f : Test) (t : ℝ),
    Integrable (fun u : ℝ => f.1 u * involution f.1 (t - u))
  transform_integrable : ∀ (f : Test) (z : ℂ),
    Integrable (fun t : ℝ => f.1 t * Complex.exp (z * (t : ℂ)))
  autocorrelation_transform_integrable : ∀ (f : Test) (z : ℂ),
    Integrable (fun t : ℝ => autocorrelation f t * Complex.exp (z * (t : ℂ)))
  autocorrelation_transform : ∀ (f : Test) (z : ℂ),
    autocorrelationTransform f z =
      transform f.1 z * star (transform f.1 (-star z))
  autocorrelation_zero : ∀ f : Test, autocorrelation f 0 = (normSq f : ℂ)
  prime_summable : ∀ f : Test, Summable (primePowerTerm f)
  archimedean_integrable : ∀ f : Test,
    IntegrableOn (archimedeanKernel f) (Ioi 0)
  spectral_norm_summable : ∀ f : Test, Summable (fun ρ => ‖spectralTerm f ρ‖)
  spectral_hasSum : ∀ f : Test, HasSum (spectralTerm f) (value f : ℂ)
  explicit_formula : ∀ f : Test, (value f : ℂ) = explicitFormula f

/-- Full completed-zeta Weil positivity on the declared test space. -/
def HWeil (A : WeilAnalyticInput) : Prop := ∀ f : Test, 0 ≤ A.value f

/-- The spectral expression is used only after a `HasSum` witness is supplied. -/
theorem value_eq_spectral_sum (A : WeilAnalyticInput) (f : Test) :
    (A.value f : ℂ) = ∑' ρ : ZetaZero, spectralTerm f ρ :=
  (A.spectral_hasSum f).tsum_eq.symm

/-- Different valid analytic records give the same actual quadratic value. -/
theorem value_unique (A B : WeilAnalyticInput) (f : Test) : A.value f = B.value f := by
  exact_mod_cast (A.spectral_hasSum f).unique (B.spectral_hasSum f)

/-- The real-valued version retains the signs of all complete-form terms. -/
theorem value_eq_signed_terms (A : WeilAnalyticInput) (f : Test) :
    A.value f = (polePair f).re - (primeSum f).re -
      archimedeanConstant * normSq f - (archimedeanIntegral f).re := by
  have h := congrArg Complex.re (A.explicit_formula f)
  simpa [explicitFormula, A.autocorrelation_zero f] using h

def supportedInWindow (f : Test) (a : ℝ) : Prop :=
  ∃ c : ℝ, Function.support f.1 ⊆ Icc (c - a / 2) (c + a / 2)

/-- The actual convolution vanishes beyond the support-difference window.
This pointwise proof does not appeal to a spectral or quadrature approximation. -/
theorem autocorrelation_zero_outside_window (f : Test) (a t : ℝ)
    (hs : supportedInWindow f a) (ht : a < |t|) : autocorrelation f t = 0 := by
  classical
  rcases hs with ⟨c, hc⟩
  unfold autocorrelation additiveConvolution
  apply integral_eq_zero_of_ae
  filter_upwards [] with u
  simp only [involution, neg_sub]
  by_cases hu : f.1 u = 0
  · simp [hu]
  by_cases hv : f.1 (u - t) = 0
  · simp [hv]
  have huc := hc hu
  have hvc := hc hv
  have hbound : |t| ≤ a := abs_le.mpr ⟨by linarith [huc.1, hvc.2],
    by linarith [huc.2, hvc.1]⟩
  exact (not_lt_of_ge hbound ht).elim

theorem log_two_le_primeLogCoordinate (v : PrimePower) :
    Real.log 2 ≤ primeLogCoordinate v := by
  have hp : (2 : ℝ) ≤ v.1.1 := by exact_mod_cast v.1.2.two_le
  have hlog : Real.log 2 ≤ Real.log (v.1.1 : ℝ) :=
    Real.log_le_log (by norm_num) hp
  have hnonneg : 0 ≤ Real.log (v.1.1 : ℝ) :=
    (Real.log_nonneg (by norm_num : (1 : ℝ) ≤ 2)).trans hlog
  have hm : (1 : ℝ) ≤ ((v.2 + 1 : ℕ) : ℝ) := by
    exact_mod_cast Nat.succ_le_succ (Nat.zero_le v.2)
  exact hlog.trans (by simpa [primeLogCoordinate] using
    mul_le_mul_of_nonneg_right hm hnonneg)

/-- Every complete prime-power term is zero on the short support window. -/
theorem primePowerTerm_zero_of_short_support (f : Test) (a : ℝ)
    (hs : supportedInWindow f a) (ha : a < Real.log 2) (v : PrimePower) :
    primePowerTerm f v = 0 := by
  have hn : 0 ≤ primeLogCoordinate v :=
    (Real.log_nonneg (by norm_num : (1 : ℝ) ≤ 2)).trans (log_two_le_primeLogCoordinate v)
  have hlt : a < |primeLogCoordinate v| := by
    rw [abs_of_nonneg hn]
    exact ha.trans_le (log_two_le_primeLogCoordinate v)
  have hpos := autocorrelation_zero_outside_window f a (primeLogCoordinate v) hs hlt
  have hneg := autocorrelation_zero_outside_window f a (-primeLogCoordinate v) hs
    (by simpa using hlt)
  simp [primePowerTerm, hpos, hneg]

/-- The full prime sum vanishes, not merely a finite truncation. -/
theorem primeSum_zero_of_short_support (f : Test) (a : ℝ)
    (hs : supportedInWindow f a) (ha : a < Real.log 2) : primeSum f = 0 := by
  simp [primeSum, primePowerTerm_zero_of_short_support f a hs ha]

def archimedeanInterior (f : Test) (a : ℝ) : ℂ :=
  ∫ t in Ioc (0 : ℝ) a, archimedeanKernel f t

def archimedeanExterior (f : Test) (a : ℝ) : ℂ :=
  ∫ t in Ioi a, archimedeanKernel f t

/-- `log(coth(a/2))` in exponential coordinates. -/
def exteriorLog (a : ℝ) : ℝ := Real.log ((Real.exp a + 1) / (Real.exp a - 1))

def coercivityCoefficient (a : ℝ) : ℝ :=
  Real.log (2 / a) - archimedeanConstant - (5 * a / 2) * Real.exp (a / 2)

/-- Concrete analytical obligations of the short-window argument. In
particular, the signed exterior equality is retained; it is not discarded
as an unsigned numerical remainder. Existence of these estimates for all
supported tests is not claimed by this Lean module. -/
structure ShortWindowEstimates (f : Test) (a : ℝ) : Prop where
  width_pos : 0 < a
  width_lt_log_two : a < Real.log 2
  support : supportedInWindow f a
  prime_zero : primeSum f = 0
  pole_lower : -2 * a * Real.exp (a / 2) * normSq f ≤ (polePair f).re
  archimedean_split : archimedeanIntegral f =
    archimedeanInterior f a + archimedeanExterior f a
  interior_upper : (archimedeanInterior f a).re ≤
    (a / 2) * Real.exp (a / 2) * normSq f
  exterior_exact : (archimedeanExterior f a).re = -normSq f * exteriorLog a
  logarithmic_lower : Real.log (2 / a) ≤ exteriorLog a

/-- Algebraic assembly of the complete signed short-window estimate, with
every unformalized analytic estimate explicit in `h`. No `HWeil` is needed. -/
theorem shortWindow_coercivity (A : WeilAnalyticInput) (f : Test) (a : ℝ)
    (h : ShortWindowEstimates f a) :
    coercivityCoefficient a * normSq f ≤ A.value f := by
  have hv := value_eq_signed_terms A f
  rw [h.prime_zero, h.archimedean_split] at hv
  simp only [Complex.zero_re, sub_zero, Complex.add_re, h.exterior_exact] at hv
  have hlog := mul_le_mul_of_nonneg_left h.logarithmic_lower (normSq_nonneg f)
  unfold coercivityCoefficient
  nlinarith [h.pole_lower, h.interior_upper]

/-- The unit coercivity conclusion also requires the numerical coefficient
bound, besides the concrete analytic estimates. -/
theorem normSq_le_value_of_shortWindow (A : WeilAnalyticInput) (f : Test) (a : ℝ)
    (h : ShortWindowEstimates f a) (hc : 1 ≤ coercivityCoefficient a) :
    normSq f ≤ A.value f := by
  calc
    normSq f = 1 * normSq f := (one_mul _).symm
    _ ≤ coercivityCoefficient a * normSq f :=
      mul_le_mul_of_nonneg_right hc (normSq_nonneg f)
    _ ≤ A.value f := shortWindow_coercivity A f a h

/-- The numerical constant at `a = 1/128` is proved using existing explicit
logarithm, pi, and Euler-constant bounds. This does not discharge the separate
pole and archimedean integral estimates. -/
theorem one_le_coercivityCoefficient_small : 1 ≤ coercivityCoefficient (1 / 128) := by
  have hl2 : (2 / 3 : ℝ) < Real.log 2 := by
    linarith [Real.log_two_gt_d9]
  have he : Real.exp (1 / 256 : ℝ) < 2 := by
    rw [← Real.exp_log (by norm_num : (0 : ℝ) < 2)]
    exact Real.exp_lt_exp.mpr (by linarith)
  have hp : Real.log (4 * Real.pi) < 4 * Real.log 2 := by
    calc
      Real.log (4 * Real.pi) < Real.log ((2 : ℝ) ^ 4) :=
        Real.log_lt_log (by positivity) (by nlinarith [Real.pi_lt_four])
      _ = 4 * Real.log 2 := by rw [Real.log_pow]; norm_num
  have h256 : Real.log (256 : ℝ) = 8 * Real.log 2 := by
    rw [show (256 : ℝ) = 2 ^ 8 by norm_num, Real.log_pow]
    norm_num
  unfold coercivityCoefficient archimedeanConstant
  norm_num
  rw [h256]
  nlinarith [Real.eulerMascheroniConstant_lt_two_thirds]

/-- Unit coercivity at the fixed window, conditional only on the explicitly
listed analytic inputs and window estimates; no Weil positivity hypothesis. -/
theorem normSq_le_value_small (A : WeilAnalyticInput) (f : Test)
    (h : ShortWindowEstimates f (1 / 128)) : normSq f ≤ A.value f :=
  normSq_le_value_of_shortWindow A f (1 / 128) h one_le_coercivityCoefficient_small

/-- Squared Euclidean norm for an explicit finite real coordinate vector. -/
def finiteNormSq {ι : Type*} [Fintype ι] (r : ι → ℝ) : ℝ := ∑ i, r i ^ 2

def finiteReadout {ι : Type*} [Fintype ι] (b r : ι → ℝ) : ℝ := ∑ i, b i * r i

theorem finiteNormSq_nonneg {ι : Type*} [Fintype ι] (r : ι → ℝ) :
    0 ≤ finiteNormSq r := Finset.sum_nonneg (fun _ _ => sq_nonneg _)

/-- A genuine finite comparison. The source-to-test map and its lower bound
remain hypotheses; positivity alone does not construct them. -/
theorem finite_readout_comparison {ι : Type*} [Fintype ι]
    (A : WeilAnalyticInput) (J : (ι → ℝ) → Test)
    (hlower : ∀ r, finiteNormSq r ≤ A.value (J r)) (b r : ι → ℝ) :
    finiteReadout b r ^ 2 ≤ finiteNormSq b * A.value (J r) := by
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ b r
  exact hcs.trans (mul_le_mul_of_nonneg_left (hlower r) (finiteNormSq_nonneg b))

/-- The all-coordinate sum has the dimension factor explicitly present. -/
theorem finite_sum_comparison {ι : Type*} [Fintype ι]
    (A : WeilAnalyticInput) (J : (ι → ℝ) → Test)
    (hlower : ∀ r, finiteNormSq r ≤ A.value (J r)) (r : ι → ℝ) :
    (∑ i, r i) ^ 2 ≤ (Fintype.card ι : ℝ) * A.value (J r) := by
  simpa [finiteReadout, finiteNormSq] using
    finite_readout_comparison A J hlower (fun _ => 1) r

/-- Any full-coordinate sum-readout constant is at least `D/Θ` under a
quadratic upper bound. This is a representation obstruction, not a running-time
lower bound. -/
theorem dimension_le_dual_constant {ι : Type*} [Fintype ι]
    (A : WeilAnalyticInput) (J : (ι → ℝ) → Test) (Θ K : ℝ)
    (hdim : 0 < Fintype.card ι) (hK : 0 ≤ K)
    (hupper : ∀ r, A.value (J r) ≤ Θ * finiteNormSq r)
    (hreadout : ∀ r, (∑ i, r i) ^ 2 ≤ K * A.value (J r)) :
    (Fintype.card ι : ℝ) ≤ K * Θ := by
  have hu := hupper (fun _ => 1)
  have hr := hreadout (fun _ => 1)
  simp [finiteNormSq] at hu hr
  have hd : (0 : ℝ) < Fintype.card ι := by exact_mod_cast hdim
  have hm := mul_le_mul_of_nonneg_left hu hK
  nlinarith

/-- Explicit quotient form of the preceding obstruction; no inverse or
smallest-eigenvalue oracle is assumed. -/
theorem dimension_div_le_dual_constant {ι : Type*} [Fintype ι]
    (A : WeilAnalyticInput) (J : (ι → ℝ) → Test) (Θ K : ℝ)
    (hdim : 0 < Fintype.card ι) (hΘ : 0 < Θ) (hK : 0 ≤ K)
    (hupper : ∀ r, A.value (J r) ≤ Θ * finiteNormSq r)
    (hreadout : ∀ r, (∑ i, r i) ^ 2 ≤ K * A.value (J r)) :
    (Fintype.card ι : ℝ) / Θ ≤ K := by
  exact (div_le_iff₀ hΘ).mpr (dimension_le_dual_constant A J Θ K hdim hK hupper hreadout)

end

end GRWTSK.NumberTheory.CompleteWeilCircuitComparison
