/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalFourierTails
import GRWTSK.MeasureAndIntegration.FourierL1L2Bridge
import Mathlib.Topology.ContinuousMap.Bounded.ArzelaAscoli
import Mathlib.Topology.Order.ProjIcc
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.MeasureTheory.Function.LpSpace.Indicator
import Mathlib.Analysis.Normed.Operator.Compact.Basic

/-!
# Compact physical Fourier cutoffs

The cutoff is the actual L² Fourier multiplier by a finite band, followed by
zero extension from a bounded physical interval. Its compactness is proved
through the genuine inverse Fourier integral and Arzelà--Ascoli.
-/

noncomputable section

open MeasureTheory Filter Set FourierTransform
open scoped Topology FourierTransform ComplexInnerProductSpace ENNReal BoundedContinuousFunction

namespace GRWTSK.NumberTheory.WeilIntervalFourierCompact

open WeilIntervalSupport (PhysicalL2 SupportedOn window)
open WeilIntervalFourierTails (highBandMass)

private def intervalIndicator (p : ℝ≥0∞) (a b : ℝ) : Lp ℂ p (volume : Measure ℝ) :=
  indicatorConstLp (s := Icc a b) p measurableSet_Icc isCompact_Icc.measure_ne_top 1

private theorem intervalIndicator_ae (p : ℝ≥0∞) (a b : ℝ) :
    intervalIndicator p a b =ᵐ[volume] (Icc a b).indicator (fun _ : ℝ => (1 : ℂ)) :=
  indicatorConstLp_coeFn

/-- Multiplication by the actual interval indicator on real-line L². -/
def intervalCut (a b : ℝ) : PhysicalL2 →L[ℂ] PhysicalL2 :=
  (ContinuousLinearMap.mul ℂ ℂ).holderL volume ∞ 2 2 (intervalIndicator ∞ a b)

theorem intervalCut_apply_ae (a b : ℝ) (f : PhysicalL2) :
    intervalCut a b f =ᵐ[volume] (Icc a b).indicator f := by
  have hm := (ContinuousLinearMap.mul ℂ ℂ).coeFn_holder (r := 2)
    (intervalIndicator ∞ a b) f
  filter_upwards [hm, intervalIndicator_ae ∞ a b] with x hx hi
  change (intervalCut a b f) x = intervalIndicator ∞ a b x * f x at hx
  rw [hx, hi]
  by_cases h : x ∈ Icc a b <;> simp [h]

theorem intervalCut_norm_le (a b : ℝ) (f : PhysicalL2) :
    ‖intervalCut a b f‖ ≤ ‖f‖ := by
  apply Lp.norm_le_norm_of_ae_le
  filter_upwards [intervalCut_apply_ae a b f] with x hx
  rw [hx]
  by_cases h : x ∈ Icc a b <;> simp [h]

theorem intervalCut_eq_self {a b : ℝ} {f : PhysicalL2}
    (hf : SupportedOn (Icc a b) f) : intervalCut a b f = f := by
  apply Lp.ext
  filter_upwards [intervalCut_apply_ae a b f, hf] with x hx hs
  rw [hx]
  by_cases h : x ∈ Icc a b <;> simp [h, hs]

theorem intervalCut_supported (a b : ℝ) (f : PhysicalL2) :
    SupportedOn (Icc a b) (intervalCut a b f) := by
  filter_upwards [intervalCut_apply_ae a b f] with x hx hout
  simp [hx, hout]

/-- A finite frequency band turns L² data into genuine L¹ data by Hölder. -/
def bandToL1 (a b : ℝ) : PhysicalL2 →L[ℂ] Lp ℂ 1 (volume : Measure ℝ) :=
  (ContinuousLinearMap.mul ℂ ℂ).holderL volume 2 2 1 (intervalIndicator 2 a b)

theorem bandToL1_apply_ae (a b : ℝ) (f : PhysicalL2) :
    bandToL1 a b f =ᵐ[volume] (Icc a b).indicator f := by
  have hm := (ContinuousLinearMap.mul ℂ ℂ).coeFn_holder (r := 1)
    (intervalIndicator 2 a b) f
  filter_upwards [hm, intervalIndicator_ae 2 a b] with x hx hi
  change (bandToL1 a b f) x = intervalIndicator 2 a b x * f x at hx
  rw [hx, hi]
  by_cases h : x ∈ Icc a b <;> simp [h]

/-- The actual bounded Fourier cutoff on the full physical line. -/
def lowPass (T : ℝ) : PhysicalL2 →L[ℂ] PhysicalL2 :=
  (Lp.fourierTransformₗᵢ ℝ ℂ).symm.toContinuousLinearEquiv.toContinuousLinearMap ∘L
    intervalCut (-T) T ∘L
      (Lp.fourierTransformₗᵢ ℝ ℂ).toContinuousLinearEquiv.toContinuousLinearMap

/-- The physical low-band map, compressed to the centered interval of length L. -/
def compressedLowPass (L T : ℝ) : PhysicalL2 →L[ℂ] PhysicalL2 :=
  intervalCut (-L / 2) (L / 2) ∘L lowPass T

theorem lowPass_apply (T : ℝ) (f : PhysicalL2) :
    lowPass T f = 𝓕⁻ (intervalCut (-T) T (𝓕 f)) := rfl

private theorem norm_sq_eq_integral (f : PhysicalL2) :
    ‖f‖ ^ 2 = ∫ x : ℝ, ‖f x‖ ^ 2 := by
  calc
    ‖f‖ ^ 2 = (inner ℂ f f).re := by
      rw [inner_self_eq_norm_sq_to_K]
      norm_cast
    _ = (∫ x : ℝ, inner ℂ (f x) (f x)).re := by rw [L2.inner_def]
    _ = ∫ x : ℝ, (inner ℂ (f x) (f x)).re := by
      simpa using (integral_re (𝕜 := ℂ) (L2.integrable_inner (𝕜 := ℂ) f f)).symm
    _ = _ := by
      congr 1
      ext x
      rw [inner_self_eq_norm_sq_to_K]
      norm_cast

theorem lowPass_error_sq (T : ℝ) (f : PhysicalL2) :
    ‖f - lowPass T f‖ ^ 2 = highBandMass T f := by
  have he : 𝓕 (f - lowPass T f) = 𝓕 f - intervalCut (-T) T (𝓕 f) := by
    change (Lp.fourierTransformₗᵢ ℝ ℂ) (f -
      (Lp.fourierTransformₗᵢ ℝ ℂ).symm (intervalCut (-T) T (𝓕 f))) = _
    rw [map_sub, LinearIsometryEquiv.apply_symm_apply]
    rfl
  rw [← Lp.norm_fourier_eq, he, norm_sq_eq_integral]
  rw [highBandMass, ← integral_indicator measurableSet_Icc.compl]
  apply integral_congr_ae
  filter_upwards [Lp.coeFn_sub (𝓕 f) (intervalCut (-T) T (𝓕 f)),
    intervalCut_apply_ae (-T) T (𝓕 f)] with x hs hc
  rw [hs, Pi.sub_apply, hc]
  by_cases h : x ∈ Icc (-T) T <;> simp [h]

theorem compressedLowPass_error_sq_le {L T : ℝ} {f : PhysicalL2}
    (hf : f ∈ window L) :
    ‖f - compressedLowPass L T f‖ ^ 2 ≤ highBandMass T f := by
  have he : f - compressedLowPass L T f =
      intervalCut (-L / 2) (L / 2) (f - lowPass T f) := by
    rw [map_sub, intervalCut_eq_self hf]
    rfl
  rw [he, ← lowPass_error_sq]
  exact pow_le_pow_left₀ (norm_nonneg _) (intervalCut_norm_le _ _ _) 2

private def extensionFn (a b : ℝ) (hab : a ≤ b) (g : Icc a b →ᵇ ℂ) : ℝ → ℂ :=
  (Icc a b).indicator (fun x => g (projIcc a b hab x))

private theorem extensionFn_memLp (a b : ℝ) (hab : a ≤ b) (g : Icc a b →ᵇ ℂ) :
    MemLp (extensionFn a b hab g) 2 (volume : Measure ℝ) := by
  have hg : MemLp (fun x : ℝ => g (projIcc a b hab x)) ∞ volume :=
    memLp_top_of_bound (g.continuous.comp continuous_projIcc).aestronglyMeasurable
      ‖g‖ (Eventually.of_forall fun x => g.norm_coe_le_norm _)
  have hi : MemLp ((Icc a b).indicator (fun _ : ℝ => (1 : ℂ))) 2 volume :=
    memLp_indicator_const 2 measurableSet_Icc 1 (Or.inr isCompact_Icc.measure_ne_top)
  convert hg.mul (r := 2) hi using 1
  ext x
  by_cases hx : x ∈ Icc a b <;> simp [extensionFn, hx]

private def extensionLp (a b : ℝ) (hab : a ≤ b) (g : Icc a b →ᵇ ℂ) : PhysicalL2 :=
  (extensionFn_memLp a b hab g).toLp (extensionFn a b hab g)

private theorem extensionLp_ae (a b : ℝ) (hab : a ≤ b) (g : Icc a b →ᵇ ℂ) :
    extensionLp a b hab g =ᵐ[volume] extensionFn a b hab g :=
  (extensionFn_memLp a b hab g).coeFn_toLp

/-- Continuous zero extension from continuous interval data to full-line L². -/
def intervalExtension (a b : ℝ) (hab : a ≤ b) : (Icc a b →ᵇ ℂ) →L[ℂ] PhysicalL2 :=
  LinearMap.mkContinuous
    { toFun := extensionLp a b hab
      map_add' g h := by
        apply Lp.ext
        filter_upwards [extensionLp_ae a b hab (g + h), extensionLp_ae a b hab g,
          extensionLp_ae a b hab h, Lp.coeFn_add (extensionLp a b hab g)
            (extensionLp a b hab h)] with x hs hg hh ha
        rw [hs, ha, Pi.add_apply, hg, hh]
        by_cases hx : x ∈ Icc a b <;> simp [extensionFn, hx]
      map_smul' c g := by
        apply Lp.ext
        filter_upwards [extensionLp_ae a b hab (c • g), extensionLp_ae a b hab g,
          Lp.coeFn_smul c (extensionLp a b hab g)] with x hs hg hm
        simp only [RingHom.id_apply]
        rw [hs, hm, Pi.smul_apply, hg]
        by_cases hx : x ∈ Icc a b <;> simp [extensionFn, hx] }
    ‖intervalIndicator 2 a b‖ (fun g => by
      change ‖extensionLp a b hab g‖ ≤ _
      rw [mul_comm]
      apply Lp.norm_le_mul_norm_of_ae_le_mul
      filter_upwards [extensionLp_ae a b hab g, intervalIndicator_ae 2 a b] with x hg hi
      rw [hg, hi]
      by_cases hx : x ∈ Icc a b
      · simpa [extensionFn, hx] using g.norm_coe_le_norm (projIcc a b hab x)
      · simp [extensionFn, hx])

theorem intervalExtension_apply_ae (a b : ℝ) (hab : a ≤ b) (g : Icc a b →ᵇ ℂ) :
    intervalExtension a b hab g =ᵐ[volume]
      (Icc a b).indicator (fun x => g (projIcc a b hab x)) :=
  extensionLp_ae a b hab g

/-- The actual inverse Fourier integral of band-limited L² data, restricted to
a compact physical interval. -/
def bandInverseContinuous (a b T : ℝ) : PhysicalL2 →L[ℂ] (Icc a b →ᵇ ℂ) :=
  BoundedContinuousFunction.compContinuousCLM ℂ ℂ
      ⟨Subtype.val, continuous_subtype_val⟩ ∘L
    Real.Lp.fourierTransformInvCLM ℝ ℂ ∘L bandToL1 (-T) T

theorem bandInverseContinuous_apply (a b T : ℝ) (f : PhysicalL2) (x : Icc a b) :
    bandInverseContinuous a b T f x =
      𝓕⁻ ((bandToL1 (-T) T f : Lp ℂ 1 volume) : ℝ → ℂ) x := by
  simp [bandInverseContinuous]

private theorem norm_exp_imag_sub_le (a b : ℝ) :
    ‖Complex.exp ((a : ℂ) * Complex.I) - Complex.exp ((b : ℂ) * Complex.I)‖ ≤
      |a - b| := by
  have he : Complex.exp ((a : ℂ) * Complex.I) - Complex.exp ((b : ℂ) * Complex.I) =
      Complex.exp ((b : ℂ) * Complex.I) *
        (Complex.exp (((a - b : ℝ) : ℂ) * Complex.I) - 1) := by
    rw [mul_sub, mul_one, ← Complex.exp_add]
    congr 2
    push_cast
    ring
  rw [he, norm_mul, Complex.norm_exp_ofReal_mul_I, one_mul]
  simpa only [mul_comm, Real.norm_eq_abs] using
    (Real.norm_exp_I_mul_ofReal_sub_one_le (x := a - b))

private theorem inverseIntegrand_integrable (g : Lp ℂ 1 (volume : Measure ℝ)) (x : ℝ) :
    Integrable (fun v : ℝ => Complex.exp (((2 * Real.pi * (v * x) : ℝ) : ℂ) *
      Complex.I) * g v) := by
  apply (L1.integrable_coeFn g).bdd_mul (c := 1)
  · fun_prop
  · exact Eventually.of_forall fun v => (Complex.norm_exp_ofReal_mul_I _).le

private theorem bandInverse_lipschitz (T : ℝ) (_hT : 0 ≤ T) (f : PhysicalL2) (x y : ℝ) :
    ‖𝓕⁻ ((bandToL1 (-T) T f : Lp ℂ 1 volume) : ℝ → ℂ) x -
      𝓕⁻ ((bandToL1 (-T) T f : Lp ℂ 1 volume) : ℝ → ℂ) y‖ ≤
      (2 * Real.pi * T) * ‖bandToL1 (-T) T f‖ * |x - y| := by
  let g := bandToL1 (-T) T f
  simp only [Real.fourierInv_eq', RCLike.inner_apply, conj_trivial,
    smul_eq_mul, mul_comm x, mul_comm y]
  change ‖(∫ v : ℝ, Complex.exp (((2 * Real.pi * (v * x) : ℝ) : ℂ) * Complex.I) * g v) -
    ∫ v : ℝ, Complex.exp (((2 * Real.pi * (v * y) : ℝ) : ℂ) * Complex.I) * g v‖ ≤ _
  rw [← integral_sub (inverseIntegrand_integrable g x) (inverseIntegrand_integrable g y)]
  have hi : Integrable (fun v : ℝ => ((2 * Real.pi * T) * |x - y|) * ‖g v‖) :=
    (L1.integrable_coeFn g).norm.const_mul _
  calc
    _ ≤ ∫ v : ℝ, ((2 * Real.pi * T) * |x - y|) * ‖g v‖ := by
      apply norm_integral_le_of_norm_le hi
      filter_upwards [bandToL1_apply_ae (-T) T f] with v hv
      change g v = (Icc (-T) T).indicator f v at hv
      rw [← sub_mul, norm_mul]
      by_cases hm : v ∈ Icc (-T) T
      · have habs : |v| ≤ T := abs_le.mpr hm
        apply mul_le_mul_of_nonneg_right _ (norm_nonneg _)
        calc
          _ ≤ |2 * Real.pi * (v * x) - 2 * Real.pi * (v * y)| :=
            norm_exp_imag_sub_le _ _
          _ = (2 * Real.pi * |v|) * |x - y| := by
            rw [show 2 * Real.pi * (v * x) - 2 * Real.pi * (v * y) =
              (2 * Real.pi) * v * (x - y) by ring, abs_mul, abs_mul,
              abs_of_pos (by positivity : 0 < 2 * Real.pi)]
          _ ≤ _ := by gcongr
      · simp [hv, hm]
    _ = _ := by rw [integral_const_mul, ← L1.norm_eq_integral_norm]; ring

/-- Band-limited inverse transforms are compact when observed on a bounded
physical interval. The proof uses the uniform inverse-integral Lipschitz bound. -/
theorem bandInverseContinuous_isCompact (a b T : ℝ) (hT : 0 ≤ T) :
    IsCompactOperator (bandInverseContinuous a b T) := by
  let A := bandInverseContinuous a b T
  let S : Set (Icc a b →ᵇ ℂ) := A '' Metric.closedBall 0 1
  apply (isCompactOperator_iff_isCompact_closure_image_closedBall
    (A : PhysicalL2 →ₗ[ℂ] (Icc a b →ᵇ ℂ)) zero_lt_one).mpr
  change IsCompact (closure S)
  apply BoundedContinuousFunction.arzela_ascoli (Metric.closedBall 0 ‖A‖)
    (isCompact_closedBall 0 ‖A‖) S
  · intro g x hg
    obtain ⟨f, hf, rfl⟩ := hg
    have hnorm : ‖f‖ ≤ 1 := by simpa using hf
    simp only [Metric.mem_closedBall, dist_zero_right]
    calc
      ‖A f x‖ ≤ ‖A f‖ := (A f).norm_coe_le_norm x
      _ ≤ ‖A‖ * ‖f‖ := A.le_opNorm f
      _ ≤ ‖A‖ := by nlinarith [norm_nonneg A]
  · let C : ℝ := (2 * Real.pi * T) * ‖bandToL1 (-T) T‖
    apply Metric.equicontinuous_of_continuity_modulus (fun r => C * r)
      (by simpa only [mul_zero, id_eq] using
        (tendsto_id.const_mul C : Tendsto (fun r : ℝ => C * r) (𝓝 0) (𝓝 (C * 0))))
    intro x y g
    obtain ⟨f, hf, hfg⟩ := g.property
    have hnorm : ‖f‖ ≤ 1 := by simpa using hf
    have hb : ‖bandToL1 (-T) T f‖ ≤ ‖bandToL1 (-T) T‖ :=
      (bandToL1 (-T) T).le_opNorm f |>.trans (by nlinarith [norm_nonneg (bandToL1 (-T) T)])
    change dist ((g : Icc a b →ᵇ ℂ) x) ((g : Icc a b →ᵇ ℂ) y) ≤ _
    rw [← hfg]
    change dist (bandInverseContinuous a b T f x) (bandInverseContinuous a b T f y) ≤ _
    rw [dist_eq_norm, bandInverseContinuous_apply, bandInverseContinuous_apply]
    calc
      _ ≤ (2 * Real.pi * T) * ‖bandToL1 (-T) T f‖ * |(x : ℝ) - (y : ℝ)| :=
        bandInverse_lipschitz T hT f x y
      _ ≤ C * dist x y := by
        change _ ≤ ((2 * Real.pi * T) * ‖bandToL1 (-T) T‖) * |(x : ℝ) - (y : ℝ)|
        gcongr

theorem lowPass_apply_ae (T : ℝ) (f : PhysicalL2) :
    lowPass T f =ᵐ[volume]
      𝓕⁻ ((bandToL1 (-T) T (𝓕 f) : Lp ℂ 1 volume) : ℝ → ℂ) := by
  let g := bandToL1 (-T) T (𝓕 f)
  have he : (intervalCut (-T) T (𝓕 f) : ℝ → ℂ) =ᵐ[volume] g :=
    (intervalCut_apply_ae (-T) T (𝓕 f)).trans
      (bandToL1_apply_ae (-T) T (𝓕 f)).symm
  have hg : MemLp (g : ℝ → ℂ) 2 volume :=
    MemLp.ae_eq he (Lp.memLp (intervalCut (-T) T (𝓕 f)))
  have ht : hg.toLp g = intervalCut (-T) T (𝓕 f) := by
    apply Lp.ext
    exact hg.coeFn_toLp.trans he.symm
  have hh := FourierL1L2BridgeScratch.fourierInv_toLp_ae g
    (L1.integrable_coeFn g) hg
  rwa [ht, ← lowPass_apply] at hh

theorem compressedLowPass_factorization {L : ℝ} (hL : 0 ≤ L) (T : ℝ) :
    compressedLowPass L T =
      intervalExtension (-L / 2) (L / 2) (by linarith) ∘L
        bandInverseContinuous (-L / 2) (L / 2) T ∘L
          (Lp.fourierTransformₗᵢ ℝ ℂ).toContinuousLinearEquiv.toContinuousLinearMap := by
  ext f
  have he := intervalExtension_apply_ae (-L / 2) (L / 2) (by linarith : -L / 2 ≤ L / 2)
    (bandInverseContinuous (-L / 2) (L / 2) T (𝓕 f))
  have hc := intervalCut_apply_ae (-L / 2) (L / 2) (lowPass T f)
  filter_upwards [he, hc, lowPass_apply_ae T f] with x he hc hf
  change (intervalCut (-L / 2) (L / 2) (lowPass T f)) x = _
  rw [hc]
  change _ = (intervalExtension (-L / 2) (L / 2) _
    (bandInverseContinuous (-L / 2) (L / 2) T (𝓕 f))) x
  rw [he]
  by_cases hx : x ∈ Icc (-L / 2) (L / 2)
  · simp only [indicator_of_mem hx, projIcc_of_mem _ hx, bandInverseContinuous_apply]
    exact hf
  · simp [hx]

/-- The actual time-compressed Fourier band operator is compact on full-line L². -/
theorem compressedLowPass_isCompact {L T : ℝ} (hL : 0 ≤ L) (hT : 0 ≤ T) :
    IsCompactOperator (compressedLowPass L T) := by
  rw [compressedLowPass_factorization hL T]
  exact ((bandInverseContinuous_isCompact (-L / 2) (L / 2) T hT).comp_clm
    (Lp.fourierTransformₗᵢ ℝ ℂ).toContinuousLinearEquiv.toContinuousLinearMap).clm_comp
      (intervalExtension (-L / 2) (L / 2) (by linarith))

def windowLowPass (L T : ℝ) : (window L) →L[ℂ] (window L) :=
  ((compressedLowPass L T).codRestrict (window L)
    (fun f => intervalCut_supported (-L / 2) (L / 2) (lowPass T f))).comp
      (window L).subtypeL

theorem windowLowPass_isCompact {L T : ℝ} (hL : 0 ≤ L) (hT : 0 ≤ T) :
    IsCompactOperator (windowLowPass L T) := by
  have hclosed : IsClosed (window L : Set PhysicalL2) :=
    WeilIntervalSupport.isClosed_supportedSubmodule _
  exact ((compressedLowPass_isCompact hL hT).codRestrict
    (fun f => intervalCut_supported (-L / 2) (L / 2) (lowPass T f)) hclosed).comp_clm
      (window L).subtypeL

theorem windowLowPass_error_sq_le (L T : ℝ) (f : window L) :
    ‖f - windowLowPass L T f‖ ^ 2 ≤ highBandMass T (f : PhysicalL2) :=
  compressedLowPass_error_sq_le f.property

/-- Actual compact low-band approximations on the physical interval, with the
exact high-frequency mass controlling the error. -/
theorem exists_compact_lowBand {L : ℝ} (hL : 0 < L) {T : ℝ} (hT : 0 < T) :
    ∃ K : (window L) →L[ℂ] (window L), IsCompactOperator K ∧
      ∀ f : window L, ‖f - K f‖ ^ 2 ≤ highBandMass T (f : PhysicalL2) :=
  ⟨windowLowPass L T, windowLowPass_isCompact hL.le hT.le,
    windowLowPass_error_sq_le L T⟩

end GRWTSK.NumberTheory.WeilIntervalFourierCompact
