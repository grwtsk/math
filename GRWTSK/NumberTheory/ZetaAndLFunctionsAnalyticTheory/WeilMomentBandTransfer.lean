/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesWindowDefect
import Mathlib.NumberTheory.Harmonic.EulerMascheroni
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Topology.Algebra.InfiniteSum.Real

/-!
# Transfer of the support-1.6 finite-band certificate to a moment lower operator

At total support length 8/5 the active prime powers are 2, 3 and 4. We keep
their signed cosine symbol and the signed even/odd pole in the same form on
both sides. The physical identification of an actual compactly supported test
with its parity sectors, Fourier transform, pole moments and Plancherel norm
is external to this module. The hypotheses on the two archimedean symbols specify the input
comparison and the one-point digamma estimate. The computational input in
`ReducedFloor` is the lower bound for the *band-reduced* form, including its
high-frequency constant and the full pole. A lower bound on the unreduced
form alone does not supply this input. See Zhu, arXiv:2608.24827v2,
Lemma 3.1 and Sections 5.3, 5.4 and 6.1–6.2.
-/

noncomputable section

namespace GRWTSK.WeilMomentBandTransfer

open MeasureTheory

private theorem exp_width_bounds : 4 < Real.exp (8 / 5) ∧ Real.exp (8 / 5) < 5 := by
  have he : Real.exp (8 / 5) ^ 5 = Real.exp 1 ^ 8 := by
    rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]
    norm_num
  have hl : (2.7 : ℝ) ≤ Real.exp 1 := by linarith [Real.exp_one_gt_d9]
  have hh : Real.exp 1 ≤ (2.72 : ℝ) := by linarith [Real.exp_one_lt_d9]
  constructor
  · by_contra! hn
    have h := pow_le_pow_left₀ (Real.exp_pos _).le hn 5
    rw [he] at h
    have hf := (pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 2.7) hl 8).trans h
    norm_num at hf
  · by_contra! hn
    have h := pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 5) hn 5
    rw [he] at h
    have hf := h.trans (pow_le_pow_left₀ (Real.exp_pos _).le hh 8)
    norm_num at hf

/-- The active integer range at support width 8/5; each retained integer is a prime power. -/
theorem active_at_width {n : ℕ} (hn : 2 ≤ n) :
    Real.log (n : ℝ) < 8 / 5 ↔ n = 2 ∨ n = 3 ∨ n = 4 := by
  rw [Real.log_lt_iff_lt_exp (by exact_mod_cast (show 0 < n by omega))]
  constructor
  · intro h
    have hh : n < 5 := by exact_mod_cast h.trans exp_width_bounds.2
    omega
  · intro h
    have hh : n ≤ 4 := by omega
    exact (show (n : ℝ) ≤ 4 by exact_mod_cast hh).trans_lt exp_width_bounds.1

/-- The positive coefficient of the pair of shifts for the prime power n. -/
def shiftWeight (p n : ℕ) : ℝ := 2 * Real.log p / Real.sqrt n

def comb (t : ℝ) : ℝ :=
  shiftWeight 2 2 * Real.cos (t * Real.log 2) +
  shiftWeight 3 3 * Real.cos (t * Real.log 3) +
  shiftWeight 2 4 * Real.cos (t * Real.log 4)

def combMass : ℝ := shiftWeight 2 2 + shiftWeight 3 3 + shiftWeight 2 4

theorem comb_le_mass (t : ℝ) : comb t ≤ combMass := by
  have h (p n : ℕ) (hp : 1 ≤ p) :
      shiftWeight p n * Real.cos (t * Real.log n) ≤ shiftWeight p n := by
    have hl : 0 ≤ Real.log (p : ℝ) := Real.log_nonneg (by exact_mod_cast hp)
    have hw : 0 ≤ shiftWeight p n := by unfold shiftWeight; positivity
    exact mul_le_of_le_one_right hw (Real.cos_le_one _)
  exact add_le_add (add_le_add (h 2 2 (by decide)) (h 3 3 (by decide)))
    (h 2 4 (by decide))

/-- Integral-test upper bound for the error arising from the seventh moment.
The numerical cutoff in the gamma sum (2) is J = 100000. -/
def gammaError (T : ℝ) : ℝ :=
  2 * (1 / (2 * 100000) + 1 / 12) * (T / (2 * 100000)) ^ 6

/-- A decreasing reciprocal-power sequence is majorized by consecutive
differences of its discrete antiderivative. -/
private theorem seventh_step {v : ℝ} (hv : 0 < v) :
    1 / (v + 2) ^ 7 ≤ 1 / (12 * v ^ 6) - 1 / (12 * (v + 2) ^ 6) := by
  apply sub_nonneg.mp
  field_simp
  ring_nf
  positivity

theorem seventh_moment_bound {b : ℝ} (hb : 0 < b) :
    (∑' i : ℕ, 1 / (b + 2 * i) ^ 7) ≤ 1 / b ^ 7 + 1 / (12 * b ^ 6) := by
  have h (k : ℕ) :
      (∑ i ∈ Finset.range (k + 1), 1 / (b + 2 * i) ^ 7) ≤
        1 / b ^ 7 + 1 / (12 * b ^ 6) - 1 / (12 * (b + 2 * k) ^ 6) := by
    induction k with
    | zero => simp
    | succ k ih =>
      rw [Finset.sum_range_succ]
      have hs := seventh_step (v := b + 2 * k) (by positivity)
      push_cast
      have he : b + 2 * ((k : ℝ) + 1) = (b + 2 * k) + 2 := by ring
      rw [he]
      linarith
  apply Real.tsum_le_of_sum_range_le (fun n => by positivity)
  intro n
  cases n with
  | zero => simp; positivity
  | succ k => exact (h k).trans (sub_le_self _ (by positivity))

/-- Explicit tail estimate for every squared-frequency error dominated by
twice the seventh-moment sum, with all gamma atoms starting at 200000+1/2. -/
theorem twice_seventh_le_error (t : ℝ) :
    2 * t ^ 6 * (∑' i : ℕ, 1 / ((2 * 100000 + 1 / 2 : ℝ) + 2 * i) ^ 7) ≤
      gammaError t := by
  have h := seventh_moment_bound (b := (2 * 100000 + 1 / 2 : ℝ)) (by norm_num)
  have h' := mul_le_mul_of_nonneg_left h (show 0 ≤ 2 * t ^ 6 by positivity)
  calc
    _ ≤ _ := h'
    _ ≤ 2 * t ^ 6 * ((1 / (2 * 100000) + 1 / 12) / (2 * 100000) ^ 6) := by
      exact mul_le_mul_of_nonneg_left (by norm_num) (by positivity)
    _ = gammaError t := by unfold gammaError; ring

theorem gammaError_mono {u v : ℝ} (hu : 0 ≤ u) (huv : u ≤ v) :
    gammaError u ≤ gammaError v := by
  unfold gammaError
  gcongr

def archFloor (T : ℝ) : ℝ := Real.log (T / (2 * Real.pi)) - 1 / T

/-- An archimedean symbol is used on nonnegative frequencies. It includes the
constant -C in (1). The cosine sum is subtracted separately. -/
def fullSymbol (arch : ℝ → ℝ) (t : ℝ) : ℝ := arch |t| - comb t

def bandSymbol (T : ℝ) (arch : ℝ → ℝ) (t : ℝ) : ℝ :=
  if |t| ≤ T then fullSymbol arch t else archFloor T - combMass

/-- Analytic source estimates, independent of any finite-matrix floor.
For the symbols in (1) and (2), the error hypothesis follows from the
Stieltjes tail variance and the seventh moment bound. -/
structure ArchComparison (arch lower : ℝ → ℝ) : Prop where
  mono : MonotoneOn lower (Set.Ici 0)
  gap : ∀ x : ℝ, 0 ≤ x → arch x - lower x ≤ gammaError x

theorem bandSymbol_sub_error_le {arch lower : ℝ → ℝ}
    (h : ArchComparison arch lower) {T : ℝ} (hT : 0 ≤ T)
    (harch : archFloor T ≤ arch T) (t : ℝ) :
    bandSymbol T arch t - gammaError T ≤ fullSymbol lower t := by
  by_cases hlow : |t| ≤ T
  · rw [bandSymbol, ite_eq_left hlow, fullSymbol, fullSymbol]
    linarith [h.gap |t| (abs_nonneg t), gammaError_mono (abs_nonneg t) hlow]
  · rw [bandSymbol, ite_eq_right hlow, fullSymbol]
    have hmono := h.mono hT (abs_nonneg t) (le_of_lt (lt_of_not_ge hlow))
    linarith [h.gap T hT, comb_le_mass t]

/-- The Fourier density in the convention F(t) = ∫ f(x) exp(itx) dx. -/
def density (F : ℝ → ℂ) (t : ℝ) : ℝ := ‖F t‖ ^ 2 / (2 * Real.pi)

theorem density_nonneg (F : ℝ → ℂ) (t : ℝ) : 0 ≤ density F t := by
  unfold density
  positivity

def mass (F : ℝ → ℂ) : ℝ := ∫ t, density F t

/-- Both compared forms include the very same signed pole. -/
def signedForm (pole : ℝ) (F : ℝ → ℂ) (symbol : ℝ → ℝ) : ℝ :=
  pole + ∫ t, symbol t * density F t

/-- Transfer an arbitrary pointwise bound through the actual Lebesgue integral. -/
theorem signedForm_sub_error_le {F : ℝ → ℂ} {s r : ℝ → ℝ} {e pole : ℝ}
    (hs : Integrable (fun t => s t * density F t))
    (hr : Integrable (fun t => r t * density F t))
    (hd : Integrable (density F)) (hle : ∀ t, s t - e ≤ r t) :
    signedForm pole F s - e * mass F ≤ signedForm pole F r := by
  have h := integral_mono (hs.sub (hd.const_mul e)) hr (fun t => by
    change s t * density F t - e * density F t ≤ r t * density F t
    simpa only [sub_mul] using mul_le_mul_of_nonneg_right (hle t) (density_nonneg F t))
  change (∫ t, s t * density F t - e * density F t) ≤ ∫ t, r t * density F t at h
  rw [integral_sub hs (hd.const_mul e), integral_const_mul] at h
  unfold signedForm mass
  linarith

inductive Parity | even | odd

def Parity.cut : Parity → ℝ | .even => 200 | .odd => 150

/-- Conservative reduced-form floors strictly inside the reported enclosures. -/
def Parity.sourceFloor : Parity → ℝ
  | .even => 89 / 10 ^ 19
  | .odd => 8 / 10 ^ 15

/-- The moment is the cosh moment on even tests and sinh moment on odd tests. -/
def Parity.signedPole (s : Parity) (moment : ℂ) : ℝ :=
  match s with
  | .even => 2 * ‖moment‖ ^ 2
  | .odd => -(2 * ‖moment‖ ^ 2)

theorem even_error : gammaError 200 < 17 / 10 ^ 20 := by norm_num [gammaError]
theorem odd_error : gammaError 150 < 3 / 10 ^ 20 := by norm_num [gammaError]

theorem uniform_margin (s : Parity) :
    (8 : ℝ) / 10 ^ 18 ≤ s.sourceFloor - gammaError s.cut := by
  cases s <;> norm_num [Parity.sourceFloor, Parity.cut, gammaError]

/-- This is the numerical source assertion required in each parity, on a packet.
The nonnumerical integrability conditions occur separately in the transfer. -/
def ReducedFloor (s : Parity) (arch : ℝ → ℝ) (moment : ℂ) (F : ℝ → ℂ) : Prop :=
  s.sourceFloor * mass F ≤ signedForm (s.signedPole moment) F (bandSymbol s.cut arch)

theorem sector_floor {arch lower : ℝ → ℝ} (h : ArchComparison arch lower)
    (s : Parity) (moment : ℂ) (F : ℝ → ℂ)
    (harch : archFloor s.cut ≤ arch s.cut)
    (hc : ReducedFloor s arch moment F)
    (hd : Integrable (density F))
    (hb : Integrable (fun t => bandSymbol s.cut arch t * density F t))
    (hl : Integrable (fun t => fullSymbol lower t * density F t)) :
    (8 : ℝ) / 10 ^ 18 * mass F ≤ signedForm (s.signedPole moment) F (fullSymbol lower) := by
  have hT : 0 ≤ s.cut := by cases s <;> norm_num [Parity.cut]
  have hbnd := signedForm_sub_error_le (pole := s.signedPole moment) hb hl hd
    (bandSymbol_sub_error_le h hT harch)
  have hm : 0 ≤ mass F := integral_nonneg (density_nonneg F)
  have hu := mul_le_mul_of_nonneg_right (uniform_margin s) hm
  unfold ReducedFloor at hc
  linarith

/-- Parity recombination uses the two exact signed sector forms. Fourier
Plancherel identifies the sum of the two density masses with the squared
norm of the input on [-4/5,4/5]. -/
theorem recombine {q qe qo n ne no : ℝ}
    (hq : q = qe + qo) (hn : n = ne + no)
    (he : (8 : ℝ) / 10 ^ 18 * ne ≤ qe)
    (ho : (8 : ℝ) / 10 ^ 18 * no ≤ qo) : (8 : ℝ) / 10 ^ 18 * n ≤ q := by
  rw [hq, hn, mul_add]
  exact add_le_add he ho

/-- The exact finite gamma head in the same normalization as the tail. -/
def gammaHead (J : ℕ) (x : ℝ) : ℝ := ∑ i ∈ Finset.range J,
  2 * WeilStieltjesWindowDefect.weight 0 i *
    WeilStieltjesWindowDefect.kernel x (WeilStieltjesWindowDefect.node 0 i)

/-- The subtracted gamma constant is shared with (1). -/
def normalization : ℝ := Real.eulerMascheroniConstant + Real.log (8 * Real.pi) + Real.pi / 2

/-- The centered exact and lower gamma symbols with their common head. -/
def exactArch (t : ℝ) : ℝ :=
  gammaHead 100000 (t ^ 2) + WeilStieltjesWindowDefect.gammaTail 100000 (t ^ 2) - normalization

def lowerArch (t : ℝ) : ℝ :=
  gammaHead 100000 (t ^ 2) + WeilStieltjesWindowDefect.compressedTail 100000 (t ^ 2) - normalization

section
open WeilStieltjesWindowDefect

private theorem second_summable {J : ℕ} (hJ : 1 ≤ J) :
    Summable (fun i => weight J i * (node J i) ^ 2) := by
  apply Summable.of_nonneg_of_le
  · intro i
    exact mul_nonneg (weight_pos _ _).le (sq_nonneg _)
  · intro i
    exact mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ (node_pos J i).le (node_le hJ i) 2) (weight_pos _ _).le
  · exact (summable_weight hJ).mul_right ((4/25:ℝ) ^ 2)

private theorem kernel_sandwich {x u : ℝ} (hx : 0 ≤ x) (hu : 0 ≤ u) :
    x - x ^ 2 * u ≤ kernel x u ∧ kernel x u ≤ x - x ^ 2 * u + x ^ 3 * u ^ 2 := by
  unfold kernel
  constructor
  · apply (le_div_iff₀ (by positivity)).2
    nlinarith [mul_nonneg (pow_nonneg hx 3) (sq_nonneg u)]
  · apply (div_le_iff₀ (by positivity)).2
    nlinarith [mul_nonneg (pow_nonneg hx 4) (pow_nonneg hu 3)]

theorem tail_gap_le_seventh {J : ℕ} (hJ : 1 ≤ J) {x : ℝ} (hx : 0 ≤ x) :
    gammaTail J x - compressedTail J x ≤
      2 * x ^ 3 * ∑' i, weight J i * (node J i) ^ 2 := by
  let w := weight J
  let u := node J
  let v := meanNode J
  have hw := summable_weight hJ
  have hu := summable_first hJ
  have hv := (mean_bounds hJ).1
  have hE : Summable (fun i => 2 * w i * kernel x (u i)) := by
    apply Summable.of_nonneg_of_le
    · intro i
      exact mul_nonneg (mul_nonneg (by norm_num) (weight_pos J i).le)
        (kernel_nonneg hx (node_pos J i).le)
    · intro i
      exact mul_le_mul_of_nonneg_left (kernel_le_frequency hx (node_pos J i).le)
        (mul_nonneg (by norm_num) (weight_pos J i).le)
    · exact (hw.mul_left 2).mul_right x
  have hs := (((hw.hasSum.mul_left (2 * x)).sub
    (hu.hasSum.mul_left (2 * x ^ 2))).add
    ((second_summable hJ).hasSum.mul_left (2 * x ^ 3)))
  have pointwise (i : ℕ) : 2 * w i * kernel x (u i) ≤
      2*x * w i - 2*x^2 * (w i * u i) + 2*x^3 * (w i * (u i)^2) := by
    calc
      _ ≤ 2*w i * (x - x^2 * u i + x^3 * (u i)^2) :=
        mul_le_mul_of_nonneg_left (kernel_sandwich hx (node_pos J i).le).2
          (mul_nonneg (by norm_num) (weight_pos J i).le)
      _ = _ := by ring
  have h := hE.tsum_le_tsum pointwise hs.summable
  rw [hs.tsum_eq] at h
  have hc := mul_le_mul_of_nonneg_left (kernel_sandwich hx hv).1
    (mul_nonneg (show (0:ℝ) ≤ 2 by norm_num) (mass_pos hJ).le)
  have hvu : WeilStieltjesWindowDefect.mass J * v = firstMoment J := by
    dsimp [v, meanNode]
    field_simp [(mass_pos hJ).ne']
  change gammaTail J x ≤ 2*x*WeilStieltjesWindowDefect.mass J - 2*x^2*firstMoment J +
    2*x^3 * (∑' i, weight J i * (node J i)^2) at h
  change gammaTail J x - 2 * WeilStieltjesWindowDefect.mass J * kernel x v ≤ _
  rw [← hvu] at h
  linarith only [h, hc]

private theorem weight_node_sq (i : ℕ) :
    weight 100000 i * (node 100000 i)^2 =
    1 / ((2 * 100000 + 1 / 2 : ℝ) + 2 * i)^7 := by
  unfold weight node alpha
  simp only [Nat.cast_ofNat]
  rw [show 2 * ((100000 : ℝ) + i) + 1/2 = 2 * 100000 + 1/2 + 2*i by ring]
  field_simp [show 2 * 100000 + 1/2 + 2*(i:ℝ) ≠ 0 by positivity]

theorem exact_arch_comparison : ArchComparison exactArch lowerArch := by
  have hJ : 1 ≤ (100000 : ℕ) := by decide
  constructor
  · intro x hx y _ hxy
    have hx' : 0 ≤ x := hx
    have hsq : x^2 ≤ y^2 := pow_le_pow_left₀ hx' hxy 2
    unfold lowerArch gammaHead compressedTail
    apply sub_le_sub_right
    apply add_le_add
    · apply Finset.sum_le_sum
      intro i _
      exact mul_le_mul_of_nonneg_left (kernel_mono (sq_nonneg x) hsq (node_pos 0 i).le)
        (mul_nonneg (by norm_num) (weight_pos 0 i).le)
    · exact mul_le_mul_of_nonneg_left (kernel_mono (sq_nonneg x) hsq (mean_bounds hJ).1)
        (mul_nonneg (by norm_num) (mass_pos hJ).le)
  · intro t _
    have h := tail_gap_le_seventh hJ (sq_nonneg t)
    simp_rw [weight_node_sq] at h
    have hp : (t^2)^3 = t^6 := by ring
    rw [hp] at h
    have he := h.trans (twice_seventh_le_error t)
    unfold exactArch lowerArch
    linarith

end

theorem support_eight_fifths_sector_floor
    (s : Parity) (moment : ℂ) (F : ℝ → ℂ)
    (harch : archFloor s.cut ≤ exactArch s.cut)
    (hc : ReducedFloor s exactArch moment F)
    (hd : Integrable (density F))
    (hb : Integrable (fun t => bandSymbol s.cut exactArch t * density F t))
    (hl : Integrable (fun t => fullSymbol lowerArch t * density F t)) :
    (8 : ℝ) / 10 ^ 18 * mass F ≤ signedForm (s.signedPole moment) F (fullSymbol lowerArch) :=
  sector_floor exact_arch_comparison s moment F harch hc hd hb hl

end GRWTSK.WeilMomentBandTransfer
