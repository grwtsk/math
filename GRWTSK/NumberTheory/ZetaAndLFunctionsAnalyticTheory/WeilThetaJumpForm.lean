/-
Copyright (c) 2026 grwtsk contributors.
Released under the MIT license as described in the repository LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilQuadraticFormOffDiagonal
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredArithmetic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Positivity

/-!
# Ground-state transform of the pole-inclusive arithmetic Weil pairing

Both orientations at a positive displacement are combined in `cross`. The
continuous density and the discrete prime-power density are integrated on
separate spaces. The theorem `physicalPair_sub` proves the polarized
transformation by subtracting the ground-state test *before* integration.
Convergence and the radical identity for the specified theta function are
explicit analytic hypotheses. No sign of the transformed kernel is assumed.
-/

noncomputable section
open MeasureTheory
open scoped ComplexConjugate

namespace GRWTSK.NumberTheory.WeilQuadraticForm.ThetaJump

abbrev Packet := ℝ → ℂ

def gammaDensity (u : ℝ) : ℝ := Real.exp (u / 2) / (Real.exp u - Real.exp (-u))

def poleDensity (u : ℝ) : ℝ := Real.exp (u / 2) + Real.exp (-u / 2)

theorem gammaDensity_eq (u : ℝ) :
    gammaDensity u = Real.exp (-u / 2) / (1 - Real.exp (-2 * u)) := by
  unfold gammaDensity
  rw [← div_div_div_cancel_right₀ (Real.exp_ne_zero u) (Real.exp (u / 2))
    (Real.exp u - Real.exp (-u)), sub_div, div_self (Real.exp_ne_zero u),
    ← Real.exp_sub, ← Real.exp_sub]
  rw [show u / 2 - u = -u / 2 by ring, show -u - u = -2 * u by ring]

theorem gammaDensity_eq_source (u : ℝ) : gammaDensity u = OddRootProjection.parityKernel 0 u := by
  rw [gammaDensity_eq]
  unfold OddRootProjection.parityKernel
  simp only [Nat.cast_zero, zero_add]
  rw [show -(1 / 2 : ℝ) * u = -u / 2 by ring]

/-- Cancellation of the first gamma kernel against one pole orientation. -/
theorem continuousJumpDensity_eq {u : ℝ} (hu : 0 < u) :
    -OffDiagonal.logKernel u =
      Real.exp (-5 * u / 2) / (1 - Real.exp (-2 * u)) - Real.exp (u / 2) := by
  have h : Real.exp (-2 * u) < 1 := by
    rw [← Real.exp_zero]; exact Real.exp_lt_exp.mpr (by linarith)
  have hden : (1 - Real.exp (-2 * u)) ≠ 0 := ne_of_gt (by linarith)
  change -(Real.exp (u / 2) + Real.exp (-u / 2) - gammaDensity u) = _
  rw [gammaDensity_eq, show -5 * u / 2 = -u / 2 + (-2 * u) by ring, Real.exp_add]
  have cancel (p b r : ℝ) (hr : 1 - r ≠ 0) :
      -(p + b - b / (1 - r)) = b * r / (1 - r) - p := by
    field_simp [hr]
    ring
  exact cancel _ _ _ hden

/-- Every gamma rate after the first is retained in the signed jump density. -/
theorem continuousJumpDensity_eq_tsum {u : ℝ} (hu : 0 < u) :
    -OffDiagonal.logKernel u =
      (∑' j : ℕ, Real.exp (-(2 * ((j : ℝ) + 1) + 1 / 2) * u)) - Real.exp (u / 2) := by
  rw [continuousJumpDensity_eq hu]
  have h : Real.exp (-2 * u) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
  have he (j : ℕ) : Real.exp (-(2 * ((j : ℝ) + 1) + 1 / 2) * u) =
      Real.exp (-5 * u / 2) * Real.exp (-2 * u) ^ j := by
    rw [← Real.exp_nat_mul, ← Real.exp_add]
    congr 1
    ring
  simp_rw [he]
  rw [tsum_mul_left, tsum_geometric_of_lt_one (Real.exp_nonneg _) h, div_eq_mul_inv]

private def gaussianPower (a : ℝ) (k n : ℕ) : ℝ :=
  ((n : ℝ) * a) ^ k * Real.exp (-Real.pi * ((n : ℝ) * a) ^ 2)

private theorem gaussianPower_summable {a : ℝ} (ha : 0 < a) (k : ℕ) :
    Summable (gaussianPower a k) := by
  let c := Real.pi * a ^ 2
  have hc : 0 < c := by dsimp [c]; positivity
  have hmaj := (Real.summable_pow_mul_exp_neg_nat_mul k hc).mul_left (a ^ k)
  refine hmaj.of_nonneg_of_le (fun n => ?_) (fun n => ?_)
  · unfold gaussianPower
    positivity
  · unfold gaussianPower
    have hn : (n : ℝ) ≤ (n : ℝ) ^ 2 := by
      exact_mod_cast (show n ≤ n ^ 2 by simpa [pow_two] using Nat.le_mul_self n)
    have he : Real.exp (-Real.pi * ((n : ℝ) * a) ^ 2) ≤ Real.exp (-c * n) := by
      apply Real.exp_monotone
      calc
        -Real.pi * ((n : ℝ) * a) ^ 2 = -c * (n : ℝ) ^ 2 := by dsimp [c]; ring
        _ ≤ -c * n := mul_le_mul_of_nonpos_left hn (by linarith)
    calc
      _ ≤ ((n : ℝ) * a) ^ k * Real.exp (-c * n) := mul_le_mul_of_nonneg_left he (by positivity)
      _ = _ := by rw [mul_pow]; ring

def thetaTerm (x : ℝ) (n : ℕ) : ℝ :=
  let y := ((n + 1 : ℕ) : ℝ) * Real.exp x
  (4 * Real.pi ^ 2 * y ^ 4 - 6 * Real.pi * y ^ 2) * Real.exp (-Real.pi * y ^ 2)

def theta (x : ℝ) : ℝ := Real.exp (x / 2) * ∑' n : ℕ, thetaTerm x n

theorem thetaTerm_summable (x : ℝ) : Summable (thetaTerm x) := by
  have h4 := (gaussianPower_summable (Real.exp_pos x) 4).mul_left (4 * Real.pi ^ 2)
  have h2 := (gaussianPower_summable (Real.exp_pos x) 2).mul_left (6 * Real.pi)
  have h := (summable_nat_add_iff 1).mpr (h4.sub h2)
  refine h.congr (fun n => ?_)
  dsimp [thetaTerm, gaussianPower]
  ring

theorem thetaTerm_pos {x : ℝ} (hx : 0 ≤ x) (n : ℕ) : 0 < thetaTerm x n := by
  let y := ((n + 1 : ℕ) : ℝ) * Real.exp x
  have hy : 1 ≤ y := one_le_mul_of_one_le_of_one_le (by exact_mod_cast Nat.succ_le_succ (Nat.zero_le n))
    (Real.one_le_exp hx)
  have hys : 1 ≤ y ^ 2 := by nlinarith [sq_nonneg (y - 1)]
  have hπ := Real.pi_gt_three
  have hπy : Real.pi ≤ Real.pi * y ^ 2 := le_mul_of_one_le_right Real.pi_pos.le hys
  change 0 < (4 * Real.pi ^ 2 * y ^ 4 - 6 * Real.pi * y ^ 2) * _
  rw [show 4 * Real.pi ^ 2 * y ^ 4 - 6 * Real.pi * y ^ 2 =
    2 * Real.pi * y ^ 2 * (2 * Real.pi * y ^ 2 - 3) by ring]
  have hp : 0 < 2 * Real.pi * y ^ 2 :=
    mul_pos (mul_pos (by norm_num) Real.pi_pos) (lt_of_lt_of_le zero_lt_one hys)
  exact mul_pos (mul_pos hp (by linarith)) (Real.exp_pos _)

theorem theta_pos_of_nonneg {x : ℝ} (hx : 0 ≤ x) : 0 < theta x := by
  unfold theta
  exact mul_pos (Real.exp_pos _) ((thetaTerm_summable x).tsum_pos
    (fun n => (thetaTerm_pos hx n).le) 0 (thetaTerm_pos hx 0))

/-- Evenness is the Poisson reflection input. Summability and the sign of the
series on the positive half-line were proved above. -/
theorem theta_pos_of_reflection (hPoisson : ∀ x, theta (-x) = theta x) (x : ℝ) : 0 < theta x := by
  rcases le_total 0 x with h | h
  · exact theta_pos_of_nonneg h
  · rw [← hPoisson x]
    exact theta_pos_of_nonneg (neg_nonneg.mpr h)

def base (φ : ℝ → ℝ) : Packet := fun x => (φ x : ℂ)
def weighted (φ : ℝ → ℝ) (v : Packet) : Packet := fun x => (φ x : ℂ) * v x
def testProduct (v w : Packet) : Packet := fun x => conj (v x) * w x

theorem weighted_div_theta (hPoisson : ∀ x, theta (-x) = theta x) (f : Packet) :
    weighted theta (fun x => f x / (theta x : ℂ)) = f := by
  funext x
  have hn : (theta x : ℂ) ≠ 0 := by exact_mod_cast (theta_pos_of_reflection hPoisson x).ne'
  exact mul_div_cancel₀ (f x) hn

def cross (f g : Packet) (u x : ℝ) : ℂ :=
  conj (f x) * g (x + u) + conj (f (x + u)) * g x

def gradient (f g : Packet) (u x : ℝ) : ℂ :=
  conj (f (x + u) - f x) * (g (x + u) - g x)

def jump (φ : ℝ → ℝ) (v w : Packet) (u x : ℝ) : ℂ :=
  (φ x : ℂ) * (φ (x + u) : ℂ) * gradient v w u x

theorem jump_self (φ : ℝ → ℝ) (v : Packet) (u x : ℝ) :
    jump φ v v u x = ((φ x * φ (x + u) * ‖v (x + u) - v x‖ ^ 2 : ℝ) : ℂ) := by
  unfold jump gradient
  rw [Complex.conj_mul']
  push_cast
  rfl

theorem cross_sub (φ : ℝ → ℝ) (v w : Packet) (u x : ℝ) :
    cross (weighted φ v) (weighted φ w) u x -
      cross (base φ) (weighted φ (testProduct v w)) u x = -jump φ v w u x := by
  simp [cross, base, weighted, testProduct, jump, gradient]
  ring

theorem gradient_sub (φ : ℝ → ℝ) (v w : Packet) (u x : ℝ) :
    gradient (weighted φ v) (weighted φ w) u x -
      gradient (base φ) (weighted φ (testProduct v w)) u x = jump φ v w u x := by
  simp [gradient, base, weighted, testProduct, jump]
  ring

/-- The first variable is a positive separation; the second is the basepoint. -/
def edges : Measure (ℝ × ℝ) := (volume.restrict (Set.Ioi (0 : ℝ))).prod volume

def continuousTerm (f g : Packet) (p : ℝ × ℝ) : ℂ :=
  (gammaDensity p.1 : ℂ) * gradient f g p.1 p.2 +
    (poleDensity p.1 : ℂ) * cross f g p.1 p.2

def primeTerm (f g : Packet) (n : ℕ) (x : ℝ) : ℂ :=
  -(LowSchur.primeWeight n : ℂ) * cross f g (Real.log n) x

def primeJump (φ : ℝ → ℝ) (v w : Packet) (n : ℕ) (x : ℝ) : ℂ :=
  (LowSchur.primeWeight n : ℂ) * jump φ v w (Real.log n) x

def continuousJump (φ : ℝ → ℝ) (v w : Packet) (p : ℝ × ℝ) : ℂ :=
  -(OffDiagonal.logKernel p.1 : ℂ) * jump φ v w p.1 p.2

theorem continuousTerm_sub (φ : ℝ → ℝ) (v w : Packet) (p : ℝ × ℝ) :
    continuousTerm (weighted φ v) (weighted φ w) p -
      continuousTerm (base φ) (weighted φ (testProduct v w)) p = continuousJump φ v w p := by
  have hg := gradient_sub φ v w p.1 p.2
  have hc := cross_sub φ v w p.1 p.2
  unfold continuousTerm continuousJump
  have hk : (OffDiagonal.logKernel p.1 : ℂ) = (poleDensity p.1 : ℂ) - (gammaDensity p.1 : ℂ) := by
    simp [OffDiagonal.logKernel, poleDensity, gammaDensity]
  rw [hk]
  linear_combination (gammaDensity p.1 : ℂ) * hg + (poleDensity p.1 : ℂ) * hc

/-- In stage `J = extra + 1`, this is the continuous jump weight after the first
exact kernel has canceled the decreasing pole. `c` and `r` are the two
coefficients of the one-block moment lower operator. -/
def lowerJumpDensity (extra : ℕ) (c r u : ℝ) : ℝ :=
  (∑ j ∈ Finset.range extra, Real.exp (-(2 * ((j : ℝ) + 1) + 1 / 2) * u)) +
    c * r / 2 * Real.exp (-r * u) - Real.exp (u / 2)

/-- The same polarized changes of variables apply to the bounded gamma head.
The ground-state test must still be subtracted at a finite stage, where the
exact theta need not be radical. -/
theorem boundedTerm_sub (extra : ℕ) (c r : ℝ) (φ : ℝ → ℝ) (v w : Packet) (u x : ℝ) :
    let g : ℂ := ((Real.exp (-u / 2) +
      (∑ j ∈ Finset.range extra, Real.exp (-(2 * ((j : ℝ) + 1) + 1 / 2) * u)) +
      c * r / 2 * Real.exp (-r * u) : ℝ) : ℂ)
    g * (gradient (weighted φ v) (weighted φ w) u x -
      gradient (base φ) (weighted φ (testProduct v w)) u x) +
    (poleDensity u : ℂ) * (cross (weighted φ v) (weighted φ w) u x -
      cross (base φ) (weighted φ (testProduct v w)) u x) =
      (lowerJumpDensity extra c r u : ℂ) * jump φ v w u x := by
  dsimp only
  rw [gradient_sub, cross_sub]
  unfold lowerJumpDensity poleDensity
  push_cast
  ring

theorem primeTerm_sub (φ : ℝ → ℝ) (v w : Packet) (n : ℕ) (x : ℝ) :
    primeTerm (weighted φ v) (weighted φ w) n x -
      primeTerm (base φ) (weighted φ (testProduct v w)) n x = primeJump φ v w n x := by
  unfold primeTerm primeJump
  rw [← mul_sub, cross_sub]
  ring

def normalizedPair (C : ℝ) (f g : Packet) : ℂ :=
  ∫ p, continuousTerm f g p ∂edges
    + (∑' n : ℕ, ∫ x, primeTerm f g n x) - (C : ℂ) * ∫ x, conj (f x) * g x

def jumpPair (φ : ℝ → ℝ) (v w : Packet) : ℂ :=
  (∫ p, continuousJump φ v w p ∂edges) + ∑' n : ℕ, ∫ x, primeJump φ v w n x

def Converges (f g : Packet) : Prop :=
  Integrable (continuousTerm f g) edges ∧ (∀ n, Integrable (primeTerm f g n)) ∧
    Summable (fun n : ℕ => ∫ x, primeTerm f g n x)

/-- The diagonal normalization is arbitrary here because the two diagonal
integrands agree exactly. It can in particular be the complete Weil constant. -/
theorem physicalPair_sub (C : ℝ) (φ : ℝ → ℝ) (v w : Packet)
    (hfg : Converges (weighted φ v) (weighted φ w))
    (hrad : Converges (base φ) (weighted φ (testProduct v w))) :
    normalizedPair C (weighted φ v) (weighted φ w) -
      normalizedPair C (base φ) (weighted φ (testProduct v w)) = jumpPair φ v w := by
  rcases hfg with ⟨hc, hp, hsum⟩
  rcases hrad with ⟨hc', hp', hsum'⟩
  have hdiag : (fun x => conj (weighted φ v x) * weighted φ w x) =
      (fun x => conj (base φ x) * weighted φ (testProduct v w) x) := by
    funext x
    simp [weighted, base, testProduct]
    ring
  have hcont := integral_sub hc hc'
  have heq : (fun x => continuousTerm (weighted φ v) (weighted φ w) x -
      continuousTerm (base φ) (weighted φ (testProduct v w)) x) = continuousJump φ v w :=
    funext (continuousTerm_sub φ v w)
  rw [heq] at hcont
  have hprime (n : ℕ) : (∫ x, primeTerm (weighted φ v) (weighted φ w) n x) -
      (∫ x, primeTerm (base φ) (weighted φ (testProduct v w)) n x) =
        ∫ x, primeJump φ v w n x := by
    rw [← integral_sub (hp n) (hp' n)]
    simp_rw [primeTerm_sub]
  have ht := hsum.tsum_sub hsum'
  simp_rw [hprime] at ht
  unfold normalizedPair jumpPair
  rw [hdiag]
  linear_combination -hcont - ht

open SourcePrimeCorrelation

private theorem complex_norm_square (z : ℂ) : conj z * z = ((‖z‖ ^ 2 : ℝ) : ℂ) := by
  rw [Complex.conj_mul']
  push_cast
  rfl

private theorem diagonal_integral (f : Packet) :
    (∫ x, conj (f x) * f x) = (energy f : ℂ) := by
  simp_rw [complex_norm_square]
  unfold energy
  exact integral_complex_ofReal

theorem prime_integral (f : Packet) (hf : MemLp f 2 volume) (n : ℕ) :
    (∫ x, primeTerm f f n x) =
      ((-2 * (LowSchur.primeWeight n * (correlation f (Real.log n)).re) : ℝ) : ℂ) := by
  let u := Real.log (n : ℝ)
  let k : ℝ → ℂ := fun x => conj (f x) * f (x + u)
  have h : Integrable k := integrable_correlation_integrand hf u
  have h' : Integrable (fun x => conj (k x)) :=
    Complex.conjCLE.toContinuousLinearMap.integrable_comp h
  have hc : cross f f u = fun x => k x + conj (k x) := by
    funext x
    simp [cross, k, mul_comm]
  change (∫ x, -(LowSchur.primeWeight n : ℂ) * cross f f u x) = _
  rw [integral_const_mul, hc, integral_add h h', integral_conj, Complex.add_conj]
  change -(LowSchur.primeWeight n : ℂ) * ((2 * (correlation f u).re : ℝ) : ℂ) = _
  push_cast
  dsimp [u]
  ring

private theorem gamma_integral (f : Packet)
    (hg : Integrable (fun p : ℝ × ℝ => (gammaDensity p.1 : ℂ) * gradient f f p.1 p.2) edges) :
    (∫ p, (gammaDensity p.1 : ℂ) * gradient f f p.1 p.2 ∂edges) =
      ((∫ u in Set.Ioi (0 : ℝ), gammaCorrectionDensity 0 f u : ℝ) : ℂ) := by
  rw [edges, integral_prod _ hg, ← integral_complex_ofReal]
  apply integral_congr_ae
  filter_upwards [] with u
  unfold gammaCorrectionDensity energy gradient
  rw [integral_const_mul, gammaDensity_eq_source]
  simp_rw [complex_norm_square]
  rw [integral_complex_ofReal]
  push_cast
  rfl

/-- Comparison with the repository's exact arithmetic diagonal. The only
identity left as a hypothesis is the change of variables expressing the two
pole moments as positive-separation cross terms. The gamma and prime
normalizations and the full contact constant are derived here. -/
theorem diagonal_eq_centered (f : Packet) (hf : MemLp f 2 volume)
    (hg : Integrable (fun p : ℝ × ℝ => (gammaDensity p.1 : ℂ) * gradient f f p.1 p.2) edges)
    (hp : Integrable (fun p : ℝ × ℝ => (poleDensity p.1 : ℂ) * cross f f p.1 p.2) edges)
    (hpole : (∫ p, (poleDensity p.1 : ℂ) * cross f f p.1 p.2 ∂edges) =
      (WeilCenteredArithmetic.pole f : ℂ)) :
    normalizedPair (-OddRootProjection.gammaConstant 1 0) f f = (WeilCenteredArithmetic.form f : ℂ) := by
  unfold normalizedPair WeilCenteredArithmetic.form WeilCenteredArithmetic.signedPart
    WeilCenteredArithmetic.primeSum continuousTerm
  rw [integral_add hg hp, gamma_integral f hg, hpole, diagonal_integral]
  simp_rw [prime_integral f hf]
  rw [← Complex.ofReal_tsum, tsum_mul_left]
  push_cast
  ring

/-- The analytic inputs for a packet are convergence and the radical pairing
with its single product test. This theorem applies to complex mixed columns. -/
theorem theta_mixed (C : ℝ) (v w : Packet)
    (hvw : Converges (weighted theta v) (weighted theta w))
    (hc : Converges (base theta) (weighted theta (testProduct v w)))
    (hrad : normalizedPair C (base theta) (weighted theta (testProduct v w)) = 0) :
    normalizedPair C (weighted theta v) (weighted theta w) = jumpPair theta v w := by
  simpa [hrad] using physicalPair_sub C theta v w hvw hc

/-- For one column the jump integrand is the physical squared difference.
Its coefficient is one after the two orientations have been combined. -/
theorem theta_scalar (C : ℝ) (v : Packet)
    (hv : Converges (weighted theta v) (weighted theta v))
    (hc : Converges (base theta) (weighted theta (testProduct v v)))
    (hrad : normalizedPair C (base theta) (weighted theta (testProduct v v)) = 0) :
    normalizedPair C (weighted theta v) (weighted theta v) =
      (∫ p : ℝ × ℝ, -(OffDiagonal.logKernel p.1 : ℂ) *
        ((theta p.2 * theta (p.2 + p.1) * ‖v (p.2 + p.1) - v p.2‖ ^ 2 : ℝ) : ℂ) ∂edges) +
      ∑' n : ℕ, ∫ x : ℝ, (LowSchur.primeWeight n : ℂ) *
        ((theta x * theta (x + Real.log n) * ‖v (x + Real.log n) - v x‖ ^ 2 : ℝ) : ℂ) := by
  rw [theta_mixed C v v hv hc hrad]
  simp only [jumpPair, continuousJump, primeJump, jump_self]

/-- Return to the maintained full centered Riemann form on the same packet. -/
theorem centered_theta (v : Packet) (hf : MemLp (weighted theta v) 2 volume)
    (hg : Integrable (fun p : ℝ × ℝ => (gammaDensity p.1 : ℂ) *
      gradient (weighted theta v) (weighted theta v) p.1 p.2) edges)
    (hp : Integrable (fun p : ℝ × ℝ => (poleDensity p.1 : ℂ) *
      cross (weighted theta v) (weighted theta v) p.1 p.2) edges)
    (hpole : (∫ p, (poleDensity p.1 : ℂ) *
      cross (weighted theta v) (weighted theta v) p.1 p.2 ∂edges) =
      (WeilCenteredArithmetic.pole (weighted theta v) : ℂ))
    (hv : Converges (weighted theta v) (weighted theta v))
    (hc : Converges (base theta) (weighted theta (testProduct v v)))
    (hrad : normalizedPair (-OddRootProjection.gammaConstant 1 0)
      (base theta) (weighted theta (testProduct v v)) = 0) :
    (WeilCenteredArithmetic.form (weighted theta v) : ℂ) = jumpPair theta v v :=
  (diagonal_eq_centered _ hf hg hp hpole).symm.trans (theta_mixed _ v v hv hc hrad)

/-- All mixed entries use the same theta and the same coefficient map. -/
theorem theta_matrix {ι : Type*} (C : ℝ) (v : ι → Packet)
    (hvw : ∀ i j, Converges (weighted theta (v i)) (weighted theta (v j)))
    (hc : ∀ i j, Converges (base theta) (weighted theta (testProduct (v i) (v j))))
    (hrad : ∀ i j, normalizedPair C (base theta) (weighted theta (testProduct (v i) (v j))) = 0) :
    (fun i j => normalizedPair C (weighted theta (v i)) (weighted theta (v j))) =
      (fun i j => jumpPair theta (v i) (v j)) := by
  funext i j
  exact theta_mixed C (v i) (v j) (hvw i j) (hc i j) (hrad i j)

end GRWTSK.NumberTheory.WeilQuadraticForm.ThetaJump
