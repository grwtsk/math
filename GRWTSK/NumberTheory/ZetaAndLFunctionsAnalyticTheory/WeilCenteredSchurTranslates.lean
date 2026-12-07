/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredHermitian
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredGalerkinSchur

/-! # Signed Schur bounds and mixed translates of the full arithmetic Weil form

A common lower allowance on cofinal windows passes to every compact test.
Testing it on two translates with an opposing phase bounds the mixed pairing,
even when the allowance is negative. The Laplace-transform consequence for the
actual divisor is derived in `WeilCenteredSchurSemibounded.md`.
-/
noncomputable section
open MeasureTheory Complex Set
open scoped ComplexConjugate ContDiff
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.SchurTranslates
open WeilNegativeWitness WeilQuadraticForm.SourcePrimeCorrelation

/-- Translation in the centered coordinate, acting on the whole atlas test space. -/
def shift (a : ℝ) (f : testSpace.Vector) : testSpace.Vector :=
  ⟨fun x => f.val (x - a), f.property.1.comp (contDiff_id.sub contDiff_const), by
    simp_rw [sub_eq_add_neg]
    exact f.property.2.comp_homeomorph (Homeomorph.addRight (-a))⟩

theorem transform_shift (a : ℝ) (f : testSpace.Vector) (s : ℂ) :
    transform (shift a f).val s = exp ((s - 1/2) * (a : ℂ)) * transform f.val s := by
  unfold transform
  rw [← integral_const_mul]
  calc
    _ = ∫ x : ℝ, exp ((s-1/2)*(a : ℂ)) *
        (f.val (x-a) * exp ((s-1/2)*((x-a : ℝ) : ℂ))) := by
      apply integral_congr_ae
      filter_upwards with x
      change f.val (x-a) * _ = _
      rw [mul_left_comm, ← exp_add, Complex.ofReal_sub]
      congr 2
      ring
    _ = _ := integral_sub_right_eq_self
      (fun x : ℝ => exp ((s-1/2)*(a : ℂ)) * (f.val x * exp ((s-1/2)*(x : ℂ)))) a

theorem form_shift (a : ℝ) (f : testSpace.Vector) : form (shift a f).val = form f.val := by
  apply Complex.ofReal_injective
  apply (form_hasSum _ (shift a f).property).unique
  apply (form_hasSum _ f.property).congr_fun
  intro ρ
  congr 1
  unfold reflectTerm
  rw [transform_shift, transform_shift, map_mul, ← Complex.exp_conj]
  simp only [map_mul, map_sub, map_one, map_div₀, map_ofNat, Complex.conj_conj,
    Complex.conj_ofReal]
  rw [mul_mul_mul_comm, ← exp_add]
  rw [show (ρ.val-1/2)*(a : ℂ) + (1-ρ.val-1/2)*(a : ℂ) = 0 by ring, exp_zero, one_mul]

private theorem energy_shift (a : ℝ) (f : testSpace.Vector) :
    energy (shift a f).val = energy f.val :=
  integral_sub_right_eq_self (fun x : ℝ => ‖f.val x‖^2) a

/-- At the one-filter comparison budget the scalar residual correction leaves a
full unit of normalized mass in the gate. Here `v` bounds the compact operator,
`p` the prime translations, and `η` the projection loss. -/
theorem scalar_comparison_margin {α p v η D : ℝ} (hp : 0 ≤ p) (hv : 0 ≤ v)
    (hD : 1 + |α| + 2*p + v + η ≤ D) :
    let d := α - p - η + D
    0 < d ∧ 1 ≤ (α - p - v) - (η - D + p^2/d) := by
  intro d
  have hmajor : 1 + p + v ≤ d := by
    dsimp [d]
    linarith [neg_abs_le α]
  have hd : 0 < d := by linarith
  have hcost : p^2/d ≤ p := (div_le_iff₀ hd).mpr (by
    nlinarith [mul_le_mul_of_nonneg_left (show p ≤ d by linarith) hp])
  exact ⟨hd, by dsimp [d] at hmajor; linarith⟩

/-- A fixed deficit on arbitrarily large centered windows bounds each compact test. -/
theorem global_of_cofinal {C : ℝ}
    (h : ∀ R : ℝ, ∃ A ≥ R, GalerkinSchur.WindowFloor A (-C)) (f : testSpace.Vector) :
    -C * energy f.val ≤ form f.val := by
  obtain ⟨R, hs⟩ := f.property.2.isCompact.isBounded.subset_closedBall (0 : ℝ)
  obtain ⟨A, hA, hfloor⟩ := h R
  apply hfloor _ f.property.1 f.property.2
  exact hs.trans (by simpa only [Real.closedBall_eq_Icc, zero_sub, zero_add] using
    (Icc_subset_Icc (neg_le_neg hA) hA : Icc (-R) R ⊆ Icc (-A) A))

private theorem phase_energy (f g : testSpace.Vector) (c : ℂ) (hc : ‖c‖ = 1) :
    energy (f + c • g).val ≤ 2 * (energy f.val + energy g.val) := by
  have hi (v : testSpace.Vector) : Integrable (fun x : ℝ => ‖v.val x‖^2) := by
    have hm : MemLp v.val 2 volume := v.property.1.continuous.memLp_of_hasCompactSupport v.property.2
    exact hm.integrable_norm_pow (p := 2) (by norm_num)
  unfold energy
  rw [← integral_add (hi f) (hi g), ← integral_const_mul]
  apply integral_mono (hi (f + c • g)) (((hi f).add (hi g)).const_mul 2)
  intro x
  change ‖f.val x + c * g.val x‖^2 ≤ 2 * (‖f.val x‖^2 + ‖g.val x‖^2)
  have h := norm_add_le (f.val x) (c * g.val x)
  rw [norm_mul, hc, one_mul] at h
  have hsq := pow_le_pow_left₀ (norm_nonneg _) h 2
  nlinarith [sq_nonneg (‖f.val x‖-‖g.val x‖)]

private theorem phase_form (f g : testSpace.Vector) (c : ℂ) (hc : ‖c‖ = 1) :
    form (f + c • g).val = form f.val + form g.val +
      2 * (c * hermitianForm.toFun f g).re := by
  have hn : c * conj c = 1 := by
    rw [Complex.mul_conj, Complex.normSq_eq_norm_sq, hc]
    norm_num
  simp only [← hermitianForm_diagonal, GRWTSK.RiemannHypothesis.WeilHermitianForm.diagonal,
    hermitianForm.map_add_left, hermitianForm.map_add_right, hermitianForm.map_smul_right,
    hermitianForm.map_smul_left, ← mul_assoc, Complex.star_def, hn, one_mul]
  rw [hermitianForm.hermitian f g, Complex.star_def, ← map_mul]
  simp only [Complex.add_re, Complex.conj_re]
  ring

/-- A fixed cofinal deficit forces a uniform-in-displacement bound on the actual
complex Hermitian pairing of any compact smooth test with its translate. -/
theorem norm_pairing_shift_le_of_cofinal {C : ℝ} (hC : 0 ≤ C)
    (h : ∀ R : ℝ, ∃ A ≥ R, GalerkinSchur.WindowFloor A (-C))
    (a : ℝ) (f : testSpace.Vector) :
    ‖hermitianForm.toFun f (shift a f)‖ ≤ form f.val + 2*C * energy f.val := by
  let z := hermitianForm.toFun f (shift a f)
  have hb (c : ℂ) (hc : ‖c‖ = 1) :
      0 ≤ 2 * form f.val + 2 * (c*z).re + 4*C * energy f.val := by
    have he := phase_energy f (shift a f) c hc
    rw [energy_shift] at he
    have hf := global_of_cofinal h (f + c • shift a f)
    rw [phase_form f (shift a f) c hc, form_shift] at hf
    dsimp [z]
    linarith [mul_le_mul_of_nonneg_left he hC]
  by_cases hz : z = 0
  · have hh := hb 1 (by simp)
    change ‖z‖ ≤ _
    simp only [hz, mul_zero, zero_re, norm_zero] at hh ⊢
    linarith
  · have hn := norm_pos_iff.mpr hz
    let c : ℂ := -(conj z) / (‖z‖ : ℂ)
    have hc : ‖c‖ = 1 := by simp [c, hn.ne']
    have he : (c*z).re = -‖z‖ := by
      have hh : c*z = -(‖z‖ : ℂ) := by
        dsimp [c]
        rw [div_mul_eq_mul_div, neg_mul, mul_comm (conj z), Complex.mul_conj,
          Complex.normSq_eq_norm_sq, Complex.ofReal_pow]
        field_simp
      simp [hh]
    have hh := hb c hc
    rw [he] at hh
    change ‖z‖ ≤ _
    linarith

end GRWTSK.NumberTheory.WeilCenteredArithmetic.SchurTranslates
