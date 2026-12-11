import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredArithmetic
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilTwoPrimeSchurProjection
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilTwoPrimeSchurMatrix
import Mathlib.Tactic.NormNum

/-!
# The two-prime window in the centered source normalization

The source radius is half the full width. The prime inventory is exact on
the entire open band. The final Schur implication exposes the signed-entry,
complementary and whole-form comparison needed by the analytic certificate.
-/
noncomputable section
set_option autoImplicit false
namespace GRWTSK.NumberTheory.TwoPrimeSchurWindow
open WeilCenteredArithmetic WeilQuadraticForm.LowSchur WeilQuadraticForm.SourcePrimeCorrelation
open TwoPrimeSchurMatrix Matrix
open scoped ContDiff

theorem active_band {A : ℝ} (h3 : Real.log 3 < A) (h4 : A < Real.log 4) :
    activePrimePowers (A/2) = {2,3} := by
  have hlo : (3:ℝ) < Real.exp A := (Real.log_lt_iff_lt_exp (by norm_num)).mp h3
  have hhi : Real.exp A < 4 := (Real.lt_log_iff_exp_lt (by norm_num)).mp h4
  ext n
  simp only [activePrimePowers, Finset.mem_filter, Finset.mem_range, Nat.lt_ceil,
    show 2 * (A / 2) = A by ring, Finset.mem_insert, Finset.mem_singleton]
  constructor
  · rintro ⟨h,hl,_⟩
    have hn : n < 4 := by exact_mod_cast h.trans hhi
    omega
  · rintro (rfl|rfl) <;> norm_num <;> linarith

theorem primeSum_band {f : ℝ → ℂ} {A : ℝ} (h3 : Real.log 3 < A) (h4 : A < Real.log 4)
    (hs : tsupport f ⊆ Set.Icc (-(A/2)) (A/2)) :
    primeSum f = 2 * ((Real.log 2/Real.sqrt 2)*(correlation f (Real.log 2)).re +
      (Real.log 3/Real.sqrt 3)*(correlation f (Real.log 3)).re) := by
  rw [primeSum_eq_window hs, active_band h3 h4]
  simp [primeWeight, ArithmeticFunction.vonMangoldt_apply_prime Nat.prime_two,
    ArithmeticFunction.vonMangoldt_apply_prime Nat.prime_three]

theorem certified_width_band :
    Real.log 3 < Real.log (7/2) ∧ Real.log (7/2) < Real.log 4 :=
  ⟨Real.log_lt_log (by norm_num) (by norm_num), Real.log_lt_log (by norm_num) (by norm_num)⟩

open MeasureTheory TwoPrimeSchurAlignment

/-- The signed prime sum on a centered test is exactly the diagonal of the
same two physical operators whose mixed blocks vanish. -/
theorem primeSum_eq_operator {A : ℝ} (h3 : Real.log 3 < A) (h4 : A < Real.log 4)
    (f : ℝ → ℂ) (hf : MemLp f 2 volume) (hs : tsupport f ⊆ Set.Icc (-(A/2)) (A/2)) :
    let F := windowVector A f hf
    primeSum f = (inner ℂ F ((primeOperator A 2 + primeOperator A 3) F)).re := by
  let F := windowVector A f hf
  have hv := windowVector_ae A f hf
  have hpair (d : ℝ) : (∫ x : ℝ, star (F x)*F (x+d)) = correlation f d := by
    have ht := hv.comp_tendsto (measurePreserving_add_right volume d).quasiMeasurePreserving.tendsto_ae
    calc
      _ = ∫ x : ℝ, (fun y => star (f y)*f (y+d)) (x + -(A/2)) := by
        apply integral_congr_ae
        filter_upwards [hv,ht] with x h₁ h₂
        change F x = _ at h₁
        change F (x+d) = f ((x+d) + -(A/2)) at h₂
        simp only [h₁,h₂,add_right_comm x d (-(A/2))]
      _ = _ := integral_add_right_eq_self (fun y => star (f y)*f (y+d)) _
  change primeSum f = (inner ℂ F (primeOperator A 2 F + primeOperator A 3 F)).re
  rw [primeSum_band h3 h4 hs,inner_add_right,Complex.add_re,
    prime_correlation _ _ _ (clip_windowVector f hf hs),prime_correlation _ _ _ (clip_windowVector f hf hs),
    hpair,hpair]
  ring

/-- The same integer witness controls the Hermitian real part on arbitrary
complex coordinates. Each signed entry acts on both real coordinates. -/
theorem complex_matrix_floor {n : ℕ} (a : Triangle) (l : Rows) (hc : checked a l n = true)
    (M : Matrix (Fin n) (Fin n) ℝ) (hm : Encloses a M) (z : Fin n → ℂ) :
    (((pad:ℝ)-n*(tol:ℝ))/(scale:ℝ))*(∑ i, Complex.normSq (z i)) ≤
      (∑ i, ∑ j, star (z i) * (M i j : ℂ) * z j).re := by
  have re := floor_of_checked a l hc M hm (fun i => (z i).re)
  have im := floor_of_checked a l hc M hm (fun i => (z i).im)
  have entry (u v : ℂ) (m : ℝ) :
      (star u * (m:ℂ) * v).re = u.re*(m*v.re)+u.im*(m*v.im) := by
    simp [Complex.mul_re, Complex.mul_im]
    ring
  simp only [Complex.re_sum, entry, Finset.sum_add_distrib, Complex.normSq_apply,
    ← sq, mul_add]
  simpa only [Matrix.mulVec, dotProduct, Finset.mul_sum] using add_le_add re im

/-- Schur minimization for a real coordinate sector with a signed mixed bound.
The energy after the target margin is represented by the retained corrected
form and the two remaining scalar terms. -/
theorem charged_sector {n : ℕ} (a : Triangle) (l : Rows) (hc : checked a l n = true)
    (hdim : (n:ℝ)*(tol:ℝ) ≤ (pad:ℝ)) (M : Matrix (Fin n) (Fin n) ℝ)
    (hm : Encloses a M) (x : Fin n → ℝ) {d y c q : ℝ} (hd : 0 < d)
    (hsplit : x ⬝ᵥ M.mulVec x + c^2/d - 2*c*y + d*y^2 ≤ q) : 0 ≤ q := by
  have hf := floor_of_checked a l hc M hm x
  have hmass : 0 ≤ ∑ i, x i^2 := Finset.sum_nonneg fun i _ => sq_nonneg _
  have hscale : (0:ℝ) ≤ (scale:ℝ) := by norm_num [scale]
  have hfloor := mul_nonneg (div_nonneg (sub_nonneg.mpr hdim) hscale) hmass
  have hq := mul_le_mul_of_nonneg_left hsplit hd.le
  have hc' : d*(c^2/d) = c^2 := by field_simp
  apply nonneg_of_mul_nonneg_right (a := d) _ hd
  rw [mul_add, mul_sub, mul_add, hc'] at hq
  nlinarith [sq_nonneg (c-d*y), mul_nonneg hd.le (hfloor.trans hf)]

/-- Coordinates of the retained part and the two scalar quantities in the
complementary square completion for one real parity component. -/
structure Sector (n : ℕ) where
  coefficients : Fin n → ℝ
  mixed : ℝ
  complement : ℝ

def Sector.lower {n : ℕ} (s : Sector n) (M : Matrix (Fin n) (Fin n) ℝ) (d : ℝ) : ℝ :=
  s.coefficients ⬝ᵥ M.mulVec s.coefficients + s.mixed^2/d -
    2*s.mixed*s.complement + d*s.complement^2

/-- The remaining analytic comparison in the repository's normalization.
Each parity matrix serves the real and imaginary coordinates of the same
smooth test. Section 6 of the companion argument constructs the majorant. -/
def PhysicalComparison (E : Matrix (Fin 29) (Fin 29) ℝ) (O : Matrix (Fin 28) (Fin 28) ℝ) : Prop :=
  ∀ f : ℝ → ℂ, ContDiff ℝ ∞ f →
    tsupport f ⊆ Set.Icc (-(Real.log (7/2)/2)) (Real.log (7/2)/2) →
    ∃ (d : ℝ) (e : Fin 2 → Sector 29) (o : Fin 2 → Sector 28), 0 < d ∧
      (1/10^10:ℝ) * energy f + ∑ i, ((e i).lower E d + (o i).lower O d) ≤ form f

/-- Return the three analytic inputs (two physical enclosures and the
low/high comparison) to the original complex-test Weil diagonal. -/
theorem form_floor_of_enclosures {E : Matrix (Fin 29) (Fin 29) ℝ}
    {O : Matrix (Fin 28) (Fin 28) ℝ} (hE : Encloses evenBoxes E)
    (hO : Encloses oddBoxes O) (hcomp : PhysicalComparison E O) (f : ℝ → ℂ)
    (hf : ContDiff ℝ ∞ f)
    (hs : tsupport f ⊆ Set.Icc (-(Real.log (7/2)/2)) (Real.log (7/2)/2)) :
    (1/10^10:ℝ) * energy f ≤ form f := by
  obtain ⟨d,e,o,hd,hsplit⟩ := hcomp f hf hs
  have h₁ (i : Fin 2) : 0 ≤ (e i).lower E d :=
    charged_sector _ _ even_checked (by norm_num [pad,tol]) E hE _ hd (le_refl _)
  have h₂ (i : Fin 2) : 0 ≤ (o i).lower O d :=
    charged_sector _ _ odd_checked (by norm_num [pad,tol]) O hO _ hd (le_refl _)
  exact (le_add_of_nonneg_right (Finset.sum_nonneg fun i _ => add_nonneg (h₁ i) (h₂ i))).trans hsplit

end GRWTSK.NumberTheory.TwoPrimeSchurWindow
