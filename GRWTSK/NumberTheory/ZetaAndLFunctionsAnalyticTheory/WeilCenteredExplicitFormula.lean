/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredHermitian
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilZetaExplicitFormula

/-!
# The centered Weil pairing and its physical and odd restrictions

For compact complex C² tests the signed literature formula evaluates the
full off-diagonal pairing. The centered zero product uses the reflection
`1 - conj ρ` and the analytic multiplicity of each nontrivial zero.
The native smooth diagonal and the literal real odd diagonal are obtained
by uniqueness of the same unordered sum. See the adjacent source record.
This module uses the isolated Zeta23 development.
-/

set_option autoImplicit false
noncomputable section
open MeasureTheory Set Complex Zeta23
open scoped ComplexConjugate ContDiff

namespace GRWTSK.NumberTheory.WeilQuadraticForm.CenteredExplicitFormula

open GRWTSK.NumberTheory.WeilCenteredArithmetic
open GRWTSK.NumberTheory.WeilNegativeWitness
open RealWeilSource

/-- Linear-first, conjugate-second convention of the centered explicit formula. -/
def arithmeticPairing (f g : ℝ → ℂ) : ℂ :=
  Zeta23.EF.literatureRHS (Zeta23.EF.weilTest f g)

/-- The real diagonal on the literature formula's compact C² domain. -/
def quadratic (f : ℝ → ℂ) : ℝ := (arithmeticPairing f f).re

private theorem centered_paperFT (f : ℝ → ℂ) (s : ℂ) :
    paperFT f (gammaOf s) = transform f s := by
  have hi : I * gammaOf s = s - 1 / 2 := by
    unfold gammaOf
    field_simp [I_ne_zero]
  simp only [paperFT, transform, hi]

private theorem reflected_ordinate (s : ℂ) :
    gammaOf (1 - conj s) = conj (gammaOf s) := by
  simp only [gammaOf, map_div₀, map_sub, map_one, map_ofNat, Complex.conj_I]
  field_simp
  ring

/-- The reflected product, with its actual multiplicity, sums to the
zero-independent signed arithmetic pairing even for distinct complex tests. -/
theorem centered_hasSum_arithmeticPairing {f g : ℝ → ℂ}
    (hf : ContDiff ℝ 2 f) (hfc : HasCompactSupport f)
    (hg : ContDiff ℝ 2 g) (hgc : HasCompactSupport g) :
    HasSum (fun ρ : zetaZeroConfig.carrier => (zetaZeroConfig.mult ρ : ℂ) *
      (transform f ρ * conj (transform g (1 - conj (ρ : ℂ))))) (arithmeticPairing f g) := by
  obtain ⟨hsum, heq⟩ := WeilEF.EF_lit_zetaZeroConfig (EF.weilTest f g)
    (EF.weilTest_contDiff hf hg.continuous hfc) (EF.weilTest_hasCompactSupport hfc hgc)
  have hterm (ρ : zetaZeroConfig.carrier) :
      paperFT (EF.weilTest f g) (gammaOf ρ) =
        transform f ρ * conj (transform g (1 - conj (ρ : ℂ))) := by
    rw [EF.paperFT_weilTest hf.continuous hg.continuous hfc hgc, ← reflected_ordinate,
      centered_paperFT, centered_paperFT]
  have h := hsum.hasSum
  rw [heq] at h
  simpa only [hterm, arithmeticPairing] using h

private theorem reflect_involutive (s : ℂ) : reflect (reflect s) = s := by
  simp [reflect]

private def reflectZeros : zetaZeroConfig.carrier ≃ zetaZeroConfig.carrier :=
  Function.Involutive.toPerm
    (fun ρ => ⟨reflect ρ, zetaZeroConfig.reflect_mem ρ ρ.property⟩)
    (fun ρ => Subtype.ext (reflect_involutive ρ))

/-- Reflection permutes the divisor with multiplicities, giving Hermitian
symmetry without a critical-line assumption. -/
theorem arithmeticPairing_conj_swap {f g : ℝ → ℂ}
    (hf : ContDiff ℝ 2 f) (hfc : HasCompactSupport f)
    (hg : ContDiff ℝ 2 g) (hgc : HasCompactSupport g) :
    conj (arithmeticPairing g f) = arithmeticPairing f g := by
  let term (u v : ℝ → ℂ) (ρ : zetaZeroConfig.carrier) :=
    (zetaZeroConfig.mult ρ : ℂ) * (transform u ρ * conj (transform v (reflect ρ)))
  have hterm (ρ : zetaZeroConfig.carrier) :
      conj (term g f (reflectZeros ρ)) = term f g ρ := by
    change conj ((zetaZeroConfig.mult (reflect ρ) : ℂ) *
      (transform g (reflect ρ) * conj (transform f (reflect (reflect ρ))))) = _
    simp only [term, reflect_involutive, zetaZeroConfig.mult_reflect ρ ρ.property,
      map_mul, map_natCast, Complex.conj_conj]
    ring
  have hfg : ∑' ρ, term f g ρ = arithmeticPairing f g :=
    (centered_hasSum_arithmeticPairing hf hfc hg hgc).tsum_eq
  have hgf : ∑' ρ, term g f ρ = arithmeticPairing g f :=
    (centered_hasSum_arithmeticPairing hg hgc hf hfc).tsum_eq
  rw [← hgf, Complex.conj_tsum, ← hfg]
  exact (reflectZeros.tsum_eq (fun ρ => conj (term g f ρ))).symm.trans
    (tsum_congr hterm)

private theorem transform_integrable {f : ℝ → ℂ} (hf : Continuous f)
    (hc : HasCompactSupport f) (s : ℂ) :
    Integrable (fun x : ℝ => f x * Complex.exp ((s - 1 / 2) * (x : ℂ))) :=
  (hf.mul (by fun_prop)).integrable_of_hasCompactSupport hc.mul_right

/-- Linearity in the first argument on coherent complex combinations.
Hermitian symmetry then gives conjugate linearity in the second argument. -/
theorem arithmeticPairing_smul_add_left {f g h : ℝ → ℂ} (a : ℂ)
    (hf : ContDiff ℝ 2 f) (hfc : HasCompactSupport f)
    (hg : ContDiff ℝ 2 g) (hgc : HasCompactSupport g)
    (hh : ContDiff ℝ 2 h) (hhc : HasCompactSupport h) :
    arithmeticPairing (fun x => a * f x + g x) h =
      a * arithmeticPairing f h + arithmeticPairing g h := by
  have hcomb : ContDiff ℝ 2 (fun x => a * f x + g x) :=
    (contDiff_const.mul hf).add hg
  have hcomp : HasCompactSupport (fun x => a * f x + g x) := hfc.mul_left.add hgc
  have hlin (s : ℂ) : transform (fun x => a * f x + g x) s =
      a * transform f s + transform g s := by
    simp only [transform, add_mul, mul_assoc]
    rw [integral_add ((transform_integrable hf.continuous hfc s).const_mul a)
      (transform_integrable hg.continuous hgc s), integral_const_mul]
  have hsum := ((centered_hasSum_arithmeticPairing hf hfc hh hhc).mul_left a).add
    (centered_hasSum_arithmeticPairing hg hgc hh hhc)
  apply (centered_hasSum_arithmeticPairing hcomb hcomp hh hhc).unique
  convert hsum using 1
  funext ρ
  simp only [hlin]
  ring

/-- The old odd-window energy agrees with the same diagonal at every
containing window on its stated real C² odd domain. -/
theorem quadratic_realTest_eq_literalOdd {T : ℝ} {f : ℝ → ℝ}
    (hf : ContDiff ℝ 2 f) (hfc : HasCompactSupport f) (ho : Function.Odd f)
    (hs : ∀ᵐ t : ℝ, t ∉ Icc (-T) T → f t = 0) :
    quadratic (realTest f) = OddLiteralWindow.shiftedOddWeilEnergy T 0 f := by
  have hF : ContDiff ℝ 2 (realTest f) := Complex.ofRealCLM.contDiff.comp hf
  have hC : HasCompactSupport (realTest f) := hfc.comp_left (g := Complex.ofReal) Complex.ofReal_zero
  have hEF := (WeilEF.EF_lit_zetaZeroConfig (testKernel f)
    (EF.weilTest_contDiff hF hF.continuous hC) (EF.weilTest_hasCompactSupport hC hC)).2
  exact congrArg Complex.re (hEF.symm.trans (literalOdd_zeta_zeroSum hf hfc ho hs).2)

/-- Identical complex points index both conductor-one divisors. -/
private def modOneZeros :
    GRWTSK.NumberTheory.WeilCenteredArithmetic.ZetaZero ≃ zetaZeroConfig.carrier where
  toFun ρ := ⟨ρ.val, by
    simpa only [zetaZeroConfig_carrier, Set.mem_ofPred_eq, IsNontrivialZero,
      DirichletCharacter.LFunction_modOne_eq] using ρ.property⟩
  invFun ρ := ⟨ρ.val, by
    simpa only [zetaZeroConfig_carrier, Set.mem_ofPred_eq, IsNontrivialZero,
      DirichletCharacter.LFunction_modOne_eq] using ρ.property⟩
  left_inv _ := Subtype.ext rfl
  right_inv _ := Subtype.ext rfl

private theorem modOneZeros_val (ρ : zetaZeroConfig.carrier) :
    (modOneZeros.symm ρ).val = ρ.val := rfl

private theorem modOneZeros_mult (ρ : zetaZeroConfig.carrier) :
    zeroMultiplicity (1 : DirichletCharacter ℂ 1) (modOneZeros.symm ρ) =
      zetaZeroConfig.mult ρ := by
  simp only [zetaZeroConfig_mult, zeroMult, zeroMultiplicity, analyticOrderNatAt,
    DirichletCharacter.LFunction_modOne_eq]
  rfl

/-- Agreement of the Fourier arithmetic prescription with the real log-lag form
on every smooth compact complex test, before taking real parts. -/
theorem arithmeticPairing_self_eq_form {f : ℝ → ℂ} (hf : Admissible f) :
    arithmeticPairing f f = (form f : ℂ) := by
  have hc : ContDiff ℝ 2 f := hf.1.of_le (by simp)
  have hphys := modOneZeros.symm.hasSum_iff.mpr (form_hasSum f hf)
  have hterm (ρ : zetaZeroConfig.carrier) :
      (zeroMultiplicity (1 : DirichletCharacter ℂ 1) (modOneZeros.symm ρ) : ℂ) *
          reflectTerm f (modOneZeros.symm ρ).val =
        (zetaZeroConfig.mult ρ : ℂ) * (transform f ρ * conj (transform f (1 - conj (ρ : ℂ)))) := by
    rw [modOneZeros_mult]
    rfl
  exact (centered_hasSum_arithmeticPairing hc hf.2 hc hf.2).unique
    (by simpa only [Function.comp_def, hterm] using hphys)

private theorem native_pair_hasSum (f g : testSpace.Vector) :
    HasSum (fun ρ : GRWTSK.NumberTheory.WeilCenteredArithmetic.ZetaZero =>
      (zeroMultiplicity (1 : DirichletCharacter ℂ 1) ρ : ℂ) *
        (transform f.val ρ.val * conj (transform g.val (1 - conj ρ.val))))
      (arithmeticPairing f.val g.val) := by
  have hf : Admissible f.val := f.property
  have hg : Admissible g.val := g.property
  apply modOneZeros.symm.hasSum_iff.mp
  simpa only [Function.comp_def, modOneZeros_mult, modOneZeros_val] using
    centered_hasSum_arithmeticPairing (hf.1.of_le (by simp)) hf.2 (hg.1.of_le (by simp)) hg.2

/-- The atlas uses the conjugate-first convention. Its full mixed pairing
equals the literature pairing with reversed arguments on the common domain. -/
theorem atlas_pairing_eq (f g : testSpace.Vector) :
    hermitianForm.toFun f g = arithmeticPairing g.val f.val := by
  have hf : Admissible f.val := f.property
  have hg : Admissible g.val := g.property
  have h := ((native_pair_hasSum g f).add
    (Complex.hasSum_conj'.mpr (native_pair_hasSum f g))).mul_left (1 / 2 : ℂ)
  rw [arithmeticPairing_conj_swap (hg.1.of_le (by simp)) hg.2 (hf.1.of_le (by simp)) hf.2,
    show ∀ x : ℂ, 1 / 2 * (x + x) = x by intro x; ring] at h
  change (∑' ρ : GRWTSK.NumberTheory.WeilCenteredArithmetic.ZetaZero,
    (zeroMultiplicity (1 : DirichletCharacter ℂ 1) ρ : ℂ) / 2 *
      (conj (transform f.val (1 - conj ρ.val)) * transform g.val ρ.val +
       conj (transform f.val ρ.val) * transform g.val (1 - conj ρ.val))) = _
  apply HasSum.tsum_eq
  convert h using 1
  funext ρ
  simp only [map_mul, map_natCast, Complex.conj_conj]
  ring

/-- Nonnegativity of the signed arithmetic pairing on every compact C²
complex test is equivalent to Mathlib RH. Its smooth native restriction
already detects each hypothetical off-line zero. -/
theorem full_positive_iff_riemannHypothesis :
    (∀ f : ℝ → ℂ, ContDiff ℝ 2 f → HasCompactSupport f → 0 ≤ quadratic f) ↔
      _root_.RiemannHypothesis := by
  constructor
  · intro h
    apply positive_iff_riemannHypothesis.mp
    intro f hf hc
    have hp := h f (hf.of_le (by simp)) hc
    simpa only [quadratic, arithmeticPairing_self_eq_form ⟨hf, hc⟩, Complex.ofReal_re] using hp
  · intro hRH f hf hc
    have hsum := centered_hasSum_arithmeticPairing hf hc hf hc
    rw [quadratic, ← hsum.tsum_eq, Complex.re_tsum hsum.summable]
    apply tsum_nonneg
    intro ρ
    have hline := RH_implies_on_line hRH (show IsNontrivialZero (ρ : ℂ) from ρ.property)
    have hfix : 1 - conj (ρ : ℂ) = ρ := by
      apply Complex.ext <;> simp [hline]
      ring
    rw [hfix, Complex.mul_conj, ← Complex.ofReal_natCast, ← Complex.ofReal_mul, Complex.ofReal_re]
    exact mul_nonneg (Nat.cast_nonneg _) (Complex.normSq_nonneg _)

end GRWTSK.NumberTheory.WeilQuadraticForm.CenteredExplicitFormula
