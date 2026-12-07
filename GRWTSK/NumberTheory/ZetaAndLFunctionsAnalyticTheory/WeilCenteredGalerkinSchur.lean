/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredWindowCriteria
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredTransfer
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Algebra.Order.Chebyshev

/-! # Whole-window Galerkin certificates for the centered arithmetic Weil form

Martone, *Exhausting support windows by certified Schur bounds*, 5 Dec 2026,
§6. The Galerkin projection acts only on the compact integral operator. The
prime translations remain in the retained, mixed and complementary blocks.
-/
noncomputable section
open Matrix Set Filter MeasureTheory
open scoped ComplexOrder ContDiff Topology
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur
open WeilQuadraticForm.SourcePrimeCorrelation WeilQuadraticForm.TransferRemainder

section Hilbert
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Contact/filter identity coefficient minus the prime operator plus the compact part. -/
def value (α : ℝ) (P V : H →L[ℂ] H) (x : H) : ℝ :=
  α * ‖x‖ ^ 2 - (inner ℂ x (P x)).re + (inner ℂ x (V x)).re

/-- For a symmetric compact part, bounding its output interpolation error
suffices for its two-sided compression (equation (6.2)). -/
theorem projection_error_le_twice (U : Submodule ℂ H) [U.HasOrthogonalProjection]
    (V : H →L[ℂ] H) (hsymm : V.adjoint = V) :
    ‖V - U.starProjection.comp (V.comp U.starProjection)‖ ≤
      2 * ‖V - U.starProjection.comp V‖ := by
  let π := U.starProjection
  have hπ : π.adjoint = π :=
    ((ContinuousLinearMap.eq_adjoint_iff π π).2 U.inner_starProjection_left_eq_right).symm
  have hn : ‖V - V.comp π‖ = ‖V - π.comp V‖ := by
    have he : (V - π.comp V).adjoint = V - V.comp π := by
      rw [map_sub, ContinuousLinearMap.adjoint_comp, hsymm, hπ]
    rw [← he]
    exact (ContinuousLinearMap.adjoint : (H →L[ℂ] H) ≃ₗᵢ⋆[ℂ] (H →L[ℂ] H)).norm_map _
  have hid : V - π.comp (V.comp π) = (V - π.comp V) + π.comp (V - V.comp π) := by
    ext x
    simp [ContinuousLinearMap.comp_apply]
  change ‖V - π.comp (V.comp π)‖ ≤ 2 * ‖V - π.comp V‖
  rw [hid]
  calc
    _ ≤ ‖V - π.comp V‖ + ‖π.comp (V - V.comp π)‖ := norm_add_le _ _
    _ ≤ _ := by
      have h := π.opNorm_comp_le (V - V.comp π)
      have hp := mul_le_mul_of_nonneg_right U.starProjection_norm_le (norm_nonneg (V - V.comp π))
      change ‖π‖ * _ ≤ _ at hp
      rw [hn] at h hp
      linarith

omit [CompleteSpace H] in
private theorem pairing_bound (P : H →L[ℂ] H) (x y : H) {p : ℝ} (hp : ‖P‖ ≤ p) :
    |(inner ℂ x (P y)).re| ≤ p * ‖x‖ * ‖y‖ := by
  calc
    _ ≤ ‖inner ℂ x (P y)‖ := Complex.abs_re_le_norm _
    _ ≤ ‖x‖ * ‖P y‖ := norm_inner_le_norm _ _
    _ ≤ ‖x‖ * (p * ‖y‖) := by
      exact mul_le_mul_of_nonneg_left ((P.le_opNorm y).trans
        (mul_le_mul_of_nonneg_right hp (norm_nonneg _))) (norm_nonneg _)
    _ = _ := by ring

omit [CompleteSpace H] in
/-- The complementary scalar floor and the prime coupling act in physical mass.
The compression keeps endpoint coordinates when the finite space contains them. -/
theorem operator_floor_of_corrected_matrix
    (U : Submodule ℂ H) [U.HasOrthogonalProjection] (P V : H →L[ℂ] H)
    {k : ℕ} (synth : (Fin k → ℂ) → H) (G J : Matrix (Fin k) (Fin k) ℂ)
    (αM α p η μ ε : ℝ)
    (hα : α ≤ αM) (hp : ‖P‖ ≤ p) (hd : 0 < α - p - η - μ)
    (hproject : ‖V - U.starProjection.comp (V.comp U.starProjection)‖ ≤ η)
    (hspan : ∀ z, ∃ c, U.starProjection z = synth c)
    (hmass : ∀ c, matrixValue G c = ‖synth c‖ ^ 2)
    (hobs : ∀ c, |matrixValue J c - value αM P V (synth c)| ≤ ε * matrixValue G c)
    (hgate : (J - (ε + η + μ + p ^ 2 / (α - p - η - μ)) • G).PosSemidef) :
    ∀ z, μ * ‖z‖ ^ 2 ≤ value αM P V z := by
  intro z
  let v := U.starProjection z
  let w := Uᗮ.starProjection z
  let d := α - p - η - μ
  have hd' : 0 < d := hd
  have hnorm : ‖z‖^2 = ‖v‖^2 + ‖w‖^2 := U.norm_sq_eq_add_norm_sq_starProjection z
  have hsplit : v + w = z := U.starProjection_add_starProjection_orthogonal z
  obtain ⟨c, hc⟩ := hspan z
  change v = synth c at hc
  have hl := hgate.re_dotProduct_nonneg c
  change 0 ≤ (star c ⬝ᵥ (_ *ᵥ c)).re at hl
  simp only [sub_mulVec, smul_mulVec, dotProduct_sub, dotProduct_smul,
    Complex.sub_re, Complex.smul_re, smul_eq_mul] at hl
  change 0 ≤ matrixValue J c - (ε + η + μ + p ^ 2 / d) * matrixValue G c at hl
  have hobs' := (abs_le.mp (hobs c)).2
  rw [hmass, ← hc] at hl hobs'
  have hlow : (η + μ + p ^ 2 / d) * ‖v‖ ^ 2 ≤ value αM P V v := by linarith
  have hcompact := (abs_le.mp (pairing_bound _ z z hproject)).1
  simp only [_root_.sub_apply, ContinuousLinearMap.comp_apply, inner_sub_right,
    Complex.sub_re, ← U.inner_starProjection_left_eq_right] at hcompact
  change -(η * ‖z‖ * ‖z‖) ≤ (inner ℂ z (V z)).re - (inner ℂ v (V v)).re at hcompact
  have hprime : (inner ℂ z (P z)).re ≤ (inner ℂ v (P v)).re +
      2*p*‖v‖*‖w‖ + p*‖w‖^2 := by
    rw [← hsplit]
    simp only [map_add, inner_add_left, inner_add_right, Complex.add_re]
    nlinarith [(abs_le.mp (pairing_bound P v w hp)).2, (abs_le.mp (pairing_bound P w v hp)).2,
      (abs_le.mp (pairing_bound P w w hp)).2]
  have hsquare : 2*p*‖v‖*‖w‖ ≤ p^2/d * ‖v‖^2 + d * ‖w‖^2 := by
    apply (mul_le_mul_iff_of_pos_right hd').mp
    field_simp
    nlinarith [sq_nonneg (p * ‖v‖ - d * ‖w‖)]
  have hrem : 2*p*‖v‖*‖w‖ ≤ p^2/d * ‖v‖^2 + (αM-p-η-μ) * ‖w‖^2 := by
    exact hsquare.trans (add_le_add_right (mul_le_mul_of_nonneg_right
      (by dsimp [d]; linarith) (sq_nonneg ‖w‖)) _)
  unfold value at hlow ⊢
  nlinarith [congrArg (fun t : ℝ => η*t) hnorm,
    congrArg (fun t : ℝ => μ*t) hnorm, congrArg (fun t : ℝ => αM*t) hnorm]

/-- Real-radius whole-window lower bound on the native centered arithmetic form. -/
def WindowFloor (A μ : ℝ) : Prop :=
  ∀ f : ℝ → ℂ, ContDiff ℝ ∞ f → HasCompactSupport f →
    tsupport f ⊆ Icc (-A) A → μ * energy f ≤ form f

omit [CompleteSpace H] in
/-- An exact operator model on the window transfers its finite-filter lower bound
to the entire arithmetic form by the signed, nonnegative truncation remainder. -/
theorem windowFloor_of_operator_floor (A μ α : ℝ) (M : ℕ) (P V : H →L[ℂ] H)
    (hmodel : ∀ (f : ℝ → ℂ), ContDiff ℝ ∞ f → HasCompactSupport f →
      tsupport f ⊆ Icc (-A) A → ∃ x : H, energy f = ‖x‖^2 ∧ truncated f M = value α P V x)
    (hfloor : ∀ x, μ * ‖x‖^2 ≤ value α P V x) : WindowFloor A μ := by
  intro f hf hc hs
  obtain ⟨x, hmass, htrunc⟩ := hmodel f hf hc hs
  have h := form_sub_truncated (hf.of_le (by simp)) hc M
  rw [hmass]
  linarith [hfloor x]

end Hilbert

/-- The analytic allowance in (6.2) at dyadic cell count `2^r`. -/
def meshAllowance (A : ℝ) (M r : ℕ) : ℝ :=
  2 * (2 * A * (1 / 2 : ℝ)^r)^2 / Real.pi^2 *
    (2 * (∑ j ∈ Finset.range M, rate j) + (2*A + 2*Real.sinh A)/4)

/-- An interpolation estimate on the entire output interval and a second-derivative
bound for the filter imply the full projection charge (6.2). -/
theorem projection_error_le_meshAllowance {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] (U : Submodule ℂ H) [U.HasOrthogonalProjection]
    (V : H →L[ℂ] H) (hsymm : V.adjoint = V) (A : ℝ) (hA : 0 ≤ A) (M r : ℕ)
    (derivativeNorm : H → ℝ)
    (hinterpolate : ∀ x, ‖V x - U.starProjection (V x)‖ ≤
      (2*A*(1/2:ℝ)^r)^2/Real.pi^2 * derivativeNorm x)
    (hderiv : ∀ x, derivativeNorm x ≤
      (2 * (∑ j ∈ Finset.range M, rate j) + (2*A + 2*Real.sinh A)/4) * ‖x‖) :
    ‖V - U.starProjection.comp (V.comp U.starProjection)‖ ≤ meshAllowance A M r := by
  let T := (2*A*(1/2:ℝ)^r)^2/Real.pi^2
  let L := 2 * (∑ j ∈ Finset.range M, rate j) + (2*A + 2*Real.sinh A)/4
  have hT : 0 ≤ T := by dsimp [T]; positivity
  have hL : 0 ≤ L := by
    have hsum : 0 ≤ ∑ j ∈ Finset.range M, rate j :=
      Finset.sum_nonneg (fun i _ => by unfold rate; positivity)
    have hs := Real.sinh_nonneg_iff.mpr hA
    dsimp [L]
    positivity
  have hn : ‖V - U.starProjection.comp V‖ ≤ T*L := by
    apply ContinuousLinearMap.opNorm_le_bound _ (mul_nonneg hT hL)
    intro x
    rw [mul_assoc]
    exact (hinterpolate x).trans (mul_le_mul_of_nonneg_left (hderiv x) hT)
  have hfin := (projection_error_le_twice U V hsymm).trans
    (mul_le_mul_of_nonneg_left hn (by norm_num))
  convert hfin using 1
  dsimp [meshAllowance, T, L]
  ring

/-- Refining a fixed filter's uniform mesh makes its full compact charge arbitrarily small. -/
theorem meshAllowance_tendsto (A : ℝ) (M : ℕ) :
    Tendsto (meshAllowance A M) atTop (𝓝 0) := by
  have ht := tendsto_pow_atTop_nhds_zero_of_lt_one
    (by norm_num : (0 : ℝ) ≤ 1/2) (by norm_num : (1/2 : ℝ) < 1)
  unfold meshAllowance
  simpa using (((((ht.const_mul (2*A)).pow 2).const_mul 2).div_const (Real.pi^2)).mul_const
    (2 * (∑ j ∈ Finset.range M, rate j) + (2*A + 2*Real.sinh A)/4))

/-- The affine interpolant's exact integral on the reference cell. After
rescaling by its width, this gives the local endpoint-inclusive mass matrix. -/
theorem affine_cell_mass (a b : ℂ) :
    (∫ t : ℝ in 0..1, ‖(1-t) • a + t • b‖^2) = (‖a‖^2 + ‖b‖^2 + ‖a+b‖^2)/6 := by
  let A := ‖b-a‖^2
  let B := 2*(a.re*(b.re-a.re) + a.im*(b.im-a.im))
  have hid (t : ℝ) : ‖(1-t) • a + t • b‖^2 = A*t^2 + B*t + ‖a‖^2 := by
    simp [A, B, Complex.sq_norm, Complex.normSq_apply]
    ring
  simp_rw [hid]
  rw [intervalIntegral.integral_add, intervalIntegral.integral_add,
    intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
    integral_pow, integral_id, intervalIntegral.integral_const]
  · simp [A, B, Complex.sq_norm, Complex.normSq_apply]
    ring
  all_goals apply Continuous.intervalIntegrable; fun_prop

/-- The exact cell decomposition of the endpoint-inclusive hat mass counts
each nodal square at least once, including the last endpoint. -/
theorem endpoint_hat_mass_lower_bound (N : ℕ) (hN : 0 < N) {h : ℝ} (hh : 0 ≤ h)
    (c : Fin (N+1) → ℂ) :
    h/6 * ∑ i, ‖c i‖^2 ≤ h/6 * ∑ i : Fin N,
      (‖c i.castSucc‖^2 + ‖c i.succ‖^2 + ‖c i.castSucc + c i.succ‖^2) := by
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  obtain ⟨l, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hN.ne'
  have he : ‖c (Fin.last (l+1))‖^2 ≤ ∑ i : Fin (l+1), ‖c i.succ‖^2 :=
    Finset.single_le_sum (fun i _ => sq_nonneg ‖c i.succ‖) (Finset.mem_univ (Fin.last l))
  rw [Fin.sum_univ_castSucc]
  simp only [Finset.sum_add_distrib]
  linarith [Finset.sum_nonneg (fun i (_ : i ∈ (Finset.univ : Finset (Fin (l+1)))) =>
    sq_nonneg ‖c i.castSucc + c i.succ‖)]

/-- Entrywise errors of size `τ` cost `6 * (N+1) * τ / h` in physical mass for
the endpoint-inclusive hat basis with lower mass bound `(h/6) Id`. -/
theorem mass_error_of_entrywise {k : ℕ} (J K G : Matrix (Fin k) (Fin k) ℂ)
    {h τ : ℝ} (hh : 0 < h) (hτ : 0 ≤ τ) (he : ∀ i j, ‖J i j - K i j‖ ≤ τ)
    (hmass : ∀ c : Fin k → ℂ, h/6 * ∑ i, ‖c i‖^2 ≤ matrixValue G c) (c : Fin k → ℂ) :
    |matrixValue J c - matrixValue K c| ≤ 6*(k : ℝ)*τ/h * matrixValue G c := by
  let D := J - K
  have hid : matrixValue J c - matrixValue K c = (star c ⬝ᵥ (D *ᵥ c)).re := by
    simp [D, matrixValue, sub_mulVec, dotProduct_sub]
  rw [hid]
  have hcol (i : Fin k) : ‖(D *ᵥ c) i‖ ≤ τ * ∑ j, ‖c j‖ := by
    calc
      _ ≤ ∑ j, ‖D i j * c j‖ := norm_sum_le _ _
      _ ≤ ∑ j, τ * ‖c j‖ := Finset.sum_le_sum fun j _ => by
        rw [norm_mul]; exact mul_le_mul_of_nonneg_right (he i j) (norm_nonneg _)
      _ = _ := (Finset.mul_sum ..).symm
  have hcoeff : (∑ i, ‖c i‖)^2 ≤ (k : ℝ) * ∑ i, ‖c i‖^2 := by
    simpa using sq_sum_le_card_mul_sum_sq (s := Finset.univ) (f := fun i => ‖c i‖)
  calc
    _ ≤ ‖star c ⬝ᵥ D *ᵥ c‖ := Complex.abs_re_le_norm _
    _ ≤ ∑ i, ‖star (c i) * (D *ᵥ c) i‖ := norm_sum_le _ _
    _ ≤ ∑ i, ‖c i‖ * (τ * ∑ j, ‖c j‖) := Finset.sum_le_sum fun i _ => by
      rw [norm_mul, norm_star]; exact mul_le_mul_of_nonneg_left (hcol i) (norm_nonneg _)
    _ = τ * (∑ i, ‖c i‖)^2 := by rw [← Finset.sum_mul]; ring
    _ ≤ τ * ((k : ℝ) * ∑ i, ‖c i‖^2) := mul_le_mul_of_nonneg_left hcoeff hτ
    _ ≤ _ := by
      have heq : τ * ((k : ℝ) * ∑ i, ‖c i‖^2) =
          (6*(k : ℝ)*τ/h) * (h/6 * ∑ i, ‖c i‖^2) := by field_simp
      rw [heq]
      exact mul_le_mul_of_nonneg_left (hmass c) (by positivity)

/-- On every positive real window with strict filter headroom one can choose
a rational target, a certified lower contact coefficient, a dyadic mesh, a
rational upper mesh allowance and positive rational entry precision. -/
theorem exists_rational_budgets (A : ℝ) (M : ℕ) {κ αM p : ℝ} (hA : 0 < A) (hκ : 0 < κ)
    (hhead : 1 + 8*p^2/κ < αM - p) :
    ∃ μ α : ℚ, (0:ℝ) < μ ∧ (μ:ℝ) < κ/8 ∧ (α:ℝ) < αM ∧
      1 + 8*p^2/κ < (α:ℝ) - p - μ ∧ ∃ (r : ℕ) (η τ : ℚ),
      meshAllowance A M r < (η:ℝ) ∧ (η:ℝ) < min (1/2) (κ/8) ∧ (0:ℝ) < τ ∧
      6*((2:ℝ)^r + 1)*τ / (2*A*(1/2:ℝ)^r) < κ/8 := by
  obtain ⟨μ, hμ, hμ'⟩ := exists_rat_btwn (show (0:ℝ) <
      min (κ/8) (αM - p - (1 + 8*p^2/κ)) from lt_min (by positivity) (by linarith))
  obtain ⟨hμκ, hμhead⟩ := lt_min_iff.1 hμ'
  obtain ⟨α, hα, hα'⟩ := exists_rat_btwn
    (show 1 + 8*p^2/κ + p + (μ:ℝ) < αM by linarith)
  have ht : (0:ℝ) < min (1/2) (κ/8) := lt_min (by norm_num) (by positivity)
  obtain ⟨r, hr⟩ := ((meshAllowance_tendsto A M).eventually_lt_const ht).exists
  obtain ⟨η, hη, hη'⟩ := exists_rat_btwn hr
  let width := 2*A*(1/2:ℝ)^r
  let coeff := 6*((2:ℝ)^r + 1)
  have hw : 0 < width := by dsimp [width]; positivity
  have hc : 0 < coeff := by dsimp [coeff]; positivity
  obtain ⟨τ, hτ, hτ'⟩ := exists_rat_btwn (show 0 < κ/8*width/coeff by positivity)
  refine ⟨μ, α, hμ, hμκ, hα', by linarith, r, η, τ, hη, hη', hτ, ?_⟩
  apply (div_lt_iff₀ hw).2
  change coeff*(τ:ℝ) < κ/8*width
  simpa only [mul_comm (τ:ℝ)] using (lt_div_iff₀ hc).1 hτ'

/-- Once the filter floor and headroom of (6.7) are available, the rational
observation has a corrected positive margin of at least `κ/8` in physical mass. -/
theorem corrected_matrix_of_strict_gap {k : ℕ} (J K G : Matrix (Fin k) (Fin k) ℂ)
    {κ α p η μ ε : ℝ} (hκ : 0 < κ)
    (hhead : 1 + 8*p^2/κ < α - p - μ)
    (hη : η < min (1/2) (κ/8)) (hμ : μ < κ/8) (hε : ε < κ/8)
    (hJ : J.IsHermitian) (hG : G.PosSemidef)
    (hgap : ∀ c, (3*κ/4) * matrixValue G c ≤ matrixValue K c)
    (hobs : ∀ c, |matrixValue J c - matrixValue K c| ≤ ε * matrixValue G c) :
    let d := α - p - η - μ
    let B := J - (ε + η + μ + p^2/d) • G
    0 < d ∧ B.PosSemidef ∧ ∀ c, κ/8 * matrixValue G c ≤ matrixValue B c := by
  intro d B
  have hη' := lt_min_iff.mp hη
  have hd' : 8*p^2/κ < d := by dsimp [d]; linarith [hη'.1]
  have hd : 0 < d := lt_of_le_of_lt (by positivity) hd'
  have hcharge : p^2/d < κ/8 := by
    apply (div_lt_iff₀ hd).2
    nlinarith [(div_lt_iff₀ hκ).1 hd']
  have hB : B.IsHermitian := hJ.sub (hG.1.smul (by simp [IsSelfAdjoint]))
  have hf (c : Fin k → ℂ) : κ/8 * matrixValue G c ≤ matrixValue B c := by
    have hmass : 0 ≤ matrixValue G c := hG.re_dotProduct_nonneg c
    have hl : (ε + η + μ + p^2/d + ε + κ/8) * matrixValue G c ≤
        (3*κ/4) * matrixValue G c :=
      mul_le_mul_of_nonneg_right (by linarith [hη'.2]) hmass
    have heval : matrixValue B c = matrixValue J c - (ε + η + μ + p^2/d) * matrixValue G c := by
      simp only [B, matrixValue, sub_mulVec, smul_mulVec, dotProduct_sub, dotProduct_smul,
        Complex.sub_re, Complex.smul_re, smul_eq_mul]
    rw [heval]
    linarith [(abs_le.mp (hobs c)).1, hgap c]
  refine ⟨hd, Matrix.PosSemidef.of_dotProduct_mulVec_nonneg hB (fun c => ?_), hf⟩
  exact Complex.nonneg_iff.2 ⟨(mul_nonneg (by positivity) (hG.re_dotProduct_nonneg c)).trans (hf c),
    (hB.im_star_dotProduct_mulVec_self c).symm⟩

/-- Positive lower margins on any cofinal collection of quarter-step support
windows suffice for the native all-test Weil positivity criterion. -/
theorem positive_of_cofinal_quarter_windows
    (h : ∀ j : ℕ, ∃ n ≥ 4*j, ∃ μ : ℝ, 0 < μ ∧ WindowFloor ((n : ℝ)/4) μ) : Positive := by
  apply positive_of_exhausting_windows
  intro j
  obtain ⟨n, hn, μ, hμ, hflo⟩ := h j
  refine ⟨j, le_rfl, ?_⟩
  intro f hf hc hs
  have hr : (j : ℝ) ≤ (n : ℝ)/4 := by
    have : 4 * (j : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn
    linarith
  exact (mul_nonneg hμ.le (integral_nonneg (fun t => sq_nonneg ‖f t‖))).trans
    (hflo f hf hc (hs.trans (Icc_subset_Icc (neg_le_neg hr) hr)))

end GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur
