/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredWindowCriteria
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredTransfer
import GRWTSK.RealFunctions.TentWeight
import Mathlib.Analysis.Calculus.Deriv.Support

/-!
# Dyadic nodal hats for the centered Weil matrix criterion

Martone, *Weil positivity from signed transfer slices*, 5 December 2026,
§4. On each mesh, the matrix entries below are computed from the complete
signed truncation on four specified combinations of tents. The interval
enclosure, finite coherent expansion, and interpolation bound are inputs.
The smooth original test supplies the transfer-tail estimate. Piecewise
linear interpolants need no assertion of smoothness at their vertices.
-/
noncomputable section
open MeasureTheory Set Matrix
open scoped ContDiff ComplexOrder
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic
open GRWTSK.Analysis.RealAnalysis.TentWeight
open WeilQuadraticForm.SourcePrimeCorrelation WeilQuadraticForm.TransferRemainder

def node (A n : ℕ) (i : InteriorNode A n) : ℝ :=
  -(A : ℝ) + ((i.val : ℝ) + 1) * (1 / 2 : ℝ) ^ n

/-- Zero-extended triangular hat of height one at its interior node. -/
def hat (A n : ℕ) (i : InteriorNode A n) (t : ℝ) : ℂ :=
  (tent (node A n i) ((1 / 2 : ℝ) ^ n) t : ℝ)

def hatSynthesis (A n : ℕ) (c : InteriorNode A n → ℂ) (t : ℝ) : ℂ :=
  ∑ i, c i * hat A n i t

private theorem hat_at_node (A n : ℕ) (i j : InteriorNode A n) :
    hat A n i (node A n j) = if i = j then 1 else 0 := by
  have hh : 0 < (1 / 2 : ℝ) ^ n := by positivity
  by_cases he : i = j
  · subst j
    simp [hat, tent]
  simp only [he, ↓reduceIte]
  rw [hat, tent_eq_zero_of_outside _ _ _ hh]
  · simp
  · rcases lt_or_gt_of_ne he with hij | hji
    · have hn : (i.val : ℝ) + 1 ≤ j.val := by exact_mod_cast hij
      unfold node
      intro h
      nlinarith [mul_le_mul_of_nonneg_right hn hh.le, h.2]
    · have hn : (j.val : ℝ) + 1 ≤ i.val := by exact_mod_cast hji
      unfold node
      intro h
      nlinarith [mul_le_mul_of_nonneg_right hn hh.le, h.1]

/-- Taking samples after synthesis recovers every coefficient. -/
theorem nodalSamples_hatSynthesis (A n : ℕ) (c : InteriorNode A n → ℂ) :
    nodalSamples A n (hatSynthesis A n c) = c := by
  funext j
  change (∑ i, c i * hat A n i (node A n j)) = c j
  simp [hat_at_node]

/-- Every synthesized test lies in the original physical window. -/
theorem hatSynthesis_supported (A n : ℕ) (c : InteriorNode A n → ℂ) :
    tsupport (hatSynthesis A n c) ⊆ Icc (-(A : ℝ)) A := by
  apply closure_minimal _ isClosed_Icc
  intro t ht
  by_contra hout
  apply ht
  apply Finset.sum_eq_zero
  intro i _
  have hh : 0 < (1 / 2 : ℝ) ^ n := by positivity
  have hi := i.isLt
  have hsize : i.val + 2 ≤ 2 * A * 2^n := by omega
  have hx : (i.val : ℝ) + 2 ≤ 2 * A * (2 : ℝ)^n := by exact_mod_cast hsize
  have hw : (2 : ℝ)^n * (1/2 : ℝ)^n = 1 := by rw [← mul_pow]; norm_num
  have hbound := mul_le_mul_of_nonneg_right hx hh.le
  have hright : node A n i + (1 / 2 : ℝ)^n ≤ A := by
    unfold node
    calc
      _ = -(A : ℝ) + (i.val + 2 : ℝ) * (1/2 : ℝ)^n := by ring
      _ ≤ -(A : ℝ) + (2 * A * (2 : ℝ)^n) * (1/2 : ℝ)^n := by linarith
      _ = _ := by rw [mul_assoc (2 * (A : ℝ)), hw]; ring
  have hleft : -(A : ℝ) ≤ node A n i - (1 / 2 : ℝ)^n := by
    unfold node
    nlinarith [mul_nonneg (Nat.cast_nonneg (α := ℝ) i.val) hh.le]
  rw [hat, tent_eq_zero_of_outside _ _ _ hh (fun hz =>
    hout ⟨hleft.trans hz.1.le, hz.2.le.trans hright⟩)]
  simp

/-- The complex polarization with conjugate-linear first argument. Every
entry uses the full signed truncation on the declared source functions. -/
def hatTransferMatrix (A n : ℕ) : Matrix (InteriorNode A n) (InteriorNode A n) ℂ :=
  fun i j =>
    let q := fun f => truncated f (2 ^ n)
    let u := hat A n i
    let v := hat A n j
    ((q (u + v) - q (u - v) : ℝ) : ℂ) / 4 -
      Complex.I * ((q (u + Complex.I • v) - q (u - Complex.I • v) : ℝ) : ℂ) / 4

private theorem derivative_energy_le_mass (f : ℝ → ℂ) (hf : ContDiff ℝ ∞ f)
    (hc : HasCompactSupport f) : energy (deriv f) ≤ sobolevMass f := by
  have hd := (contDiff_infty_iff_deriv.mp hf).2
  have hdd := (contDiff_infty_iff_deriv.mp hd).2
  have hi (g : ℝ → ℂ) (hg : Continuous g) (hgc : HasCompactSupport g) :
      Integrable (fun t => ‖g t‖ ^ 2) := by
    have h₂ : MemLp g 2 volume := hg.memLp_of_hasCompactSupport hgc
    exact h₂.integrable_norm_pow (p := 2) (by decide)
  have ha := hi f hf.continuous hc
  have hb := hi (deriv f) hd.continuous hc.deriv
  have hd2 := hi (deriv (deriv f)) hdd.continuous hc.deriv.deriv
  unfold energy sobolevMass
  apply integral_mono hb ((ha.add hb).add hd2)
  intro t
  change ‖deriv f t‖ ^ 2 ≤ ‖f t‖ ^ 2 + ‖deriv f t‖ ^ 2 + ‖deriv (deriv f) t‖ ^ 2
  linarith [sq_nonneg ‖f t‖, sq_nonneg ‖deriv (deriv f) t‖]

/-- In the constructor the supplier bounds only the interpolant error of the
finite truncation. The entire omitted transfer family on the original smooth
test is bounded by the proved inverse-square estimate. -/
def refiningMatricesOfHats (A : ℕ) (C : ℝ)
    (lower : ∀ n, Matrix (InteriorNode A n) (InteriorNode A n) ℂ)
    (hcoordinates : ∀ n c,
      truncated (hatSynthesis A n c) (2 ^ n) = matrixValue (hatTransferMatrix A n) c)
    (hinterpolation : ∀ (f : ℝ → ℂ), ContDiff ℝ ∞ f → HasCompactSupport f →
      tsupport f ⊆ Icc (-(A : ℝ)) A → ∀ n,
      |truncated f (2 ^ n) - truncated (hatSynthesis A n (nodalSamples A n f)) (2 ^ n)| ≤
        8 * C * sobolevMass f * (1 / 2 : ℝ) ^ n)
    (hlower : ∀ n, (hatTransferMatrix A n - lower n).PosSemidef) :
    RefiningMatrices A where
  continuity := C
  transfer := hatTransferMatrix A
  lower := lower
  enclosure n c := by
    have h := (hlower n).re_dotProduct_nonneg c
    change 0 ≤ (star c ⬝ᵥ (_ *ᵥ c)).re at h
    rw [Matrix.sub_mulVec, dotProduct_sub, Complex.sub_re] at h
    exact sub_nonneg.mp h
  approximation f hf hc hs n := by
    have hmass := derivative_energy_le_mass f hf hc
    have ht := form_sub_truncated (hf.of_le (by simp)) hc (2^n)
    have he := epsilon_le_inverse_square (M := 2^n) (one_le_pow₀ (by decide : 1 ≤ (2 : ℕ)))
    have he' : epsilon (2 ^ n) ≤ 3 / 8 * ((1 / 2 : ℝ) ^ n) ^ 2 := by
      convert he using 1
      push_cast
      rw [div_pow, one_pow]
      field_simp
    have hcharge := mul_le_mul he' hmass (integral_nonneg (fun t => sq_nonneg _)) (by positivity)
    rw [← hcoordinates]
    unfold hierarchyError
    calc
      _ ≤ |form f - truncated f (2 ^ n)| +
          |truncated f (2 ^ n) - truncated (hatSynthesis A n (nodalSamples A n f)) (2 ^ n)| :=
        abs_sub_le _ _ _
      _ ≤ _ := by
        rw [abs_of_nonneg ht.1]
        nlinarith [ht.2, hcharge, hinterpolation f hf hc hs n]

end GRWTSK.NumberTheory.WeilCenteredArithmetic
