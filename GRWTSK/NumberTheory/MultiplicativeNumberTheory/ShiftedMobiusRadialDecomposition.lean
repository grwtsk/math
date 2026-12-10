/-
Copyright (c) 2026 grwtsk contributors. MIT.
Local attribution: grwtsk contributors.
-/
import Mathlib.NumberTheory.ArithmeticFunction.VonMangoldt
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.Floor.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Signed radial decomposition of a shifted Möbius sum

Every progression indicator, actual Möbius sign, and truncated Mangoldt factor
is retained in a finite fiber mass. Only the radial window is sampled.
The sampling error is bounded by total variation times the window error,
uniformly in the natural-number arguments of the truncated factors.

The construction supplies no cancellation of the retained signed fiber masses.
In particular this module does not assert Equation (38), a determinant bound,
or the twin-prime conjecture. See the adjacent provenance record for the exact
arithmetic interface, primary argument, and unresolved cancellation supplier.
-/

set_option autoImplicit false

noncomputable section

namespace GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftedMobiusRadialDecomposition

open scoped BigOperators

universe u v

variable {ι : Type u} {κ : Type v} [DecidableEq κ]

/-- A finite observation fiber; no sign or arithmetic coefficient is erased. -/
def fiber (s : Finset ι) (port : ι → κ) (j : κ) : Finset ι :=
  s.filter (fun n => port n = j)

/-- The exact signed mass of a fiber. -/
def fiberMass (s : Finset ι) (a : ι → ℝ) (port : ι → κ) (j : κ) : ℝ :=
  ∑ n ∈ fiber s port j, a n

/-- The sampled window paired with the exact signed fiber masses. -/
def sampledSum (s : Finset ι) (a : ι → ℝ) (port : ι → κ)
    (sample : κ → ℝ) : ℝ :=
  ∑ j ∈ s.image port, fiberMass s a port j * sample j

/-- Total variation of the actual finite arithmetic weight. -/
def totalVariation (s : Finset ι) (a : ι → ℝ) : ℝ :=
  ∑ n ∈ s, |a n|

/-- The exact window-sampling error, before any inequality. -/
def radialRemainder (s : Finset ι) (a window : ι → ℝ)
    (port : ι → κ) (sample : κ → ℝ) : ℝ :=
  ∑ n ∈ s, a n * (window n - sample (port n))

/-- Reassemble the finite fibers, retaining the signed summand pointwise. -/
theorem sampledSum_eq_sum (s : Finset ι) (a : ι → ℝ)
    (port : ι → κ) (sample : κ → ℝ) :
    sampledSum s a port sample = ∑ n ∈ s, a n * sample (port n) := by
  classical
  unfold sampledSum fiberMass fiber
  simp_rw [Finset.sum_mul]
  calc
    _ = ∑ j ∈ s.image port, ∑ n ∈ s.filter (fun n => port n = j),
        a n * sample (port n) := by
      apply Finset.sum_congr rfl
      intro j hj
      apply Finset.sum_congr rfl
      intro n hn
      rw [(Finset.mem_filter.mp hn).2]
    _ = _ := Finset.sum_fiberwise_of_maps_to
      (fun n hn => Finset.mem_image_of_mem port hn) _

/-- Exact decomposition: no estimate or cancellation hypothesis occurs here. -/
theorem signed_radial_decomposition (s : Finset ι) (a window : ι → ℝ)
    (port : ι → κ) (sample : κ → ℝ) :
    (∑ n ∈ s, a n * window n) =
      sampledSum s a port sample + radialRemainder s a window port sample := by
  rw [sampledSum_eq_sum]
  unfold radialRemainder
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro n hn
  ring

omit [DecidableEq κ] in
/-- A single bound controls the total error across all fibers; no factor equal
to the number of cells is lost. -/
theorem radialRemainder_abs_le (s : Finset ι) (a window : ι → ℝ)
    (port : ι → κ) (sample : κ → ℝ) (ε : ℝ)
    (hwindow : ∀ n ∈ s, |window n - sample (port n)| ≤ ε) :
    |radialRemainder s a window port sample| ≤ ε * totalVariation s a := by
  unfold radialRemainder totalVariation
  calc
    _ ≤ ∑ n ∈ s, |a n * (window n - sample (port n))| :=
      Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ n ∈ s, |a n| * ε := by
      apply Finset.sum_le_sum
      intro n hn
      rw [abs_mul]
      exact mul_le_mul_of_nonneg_left (hwindow n hn) (abs_nonneg _)
    _ = _ := by rw [← Finset.sum_mul]; ring

/-- Exact finite transfer: cancellation of the retained fiber sum is still
an explicit premise. The error premise controls only window approximation. -/
theorem signed_transfer_bound (s : Finset ι) (a window : ι → ℝ)
    (port : ι → κ) (sample : κ → ℝ) (B ε : ℝ)
    (hmain : |sampledSum s a port sample| ≤ B)
    (herror : |radialRemainder s a window port sample| ≤ ε) :
    |∑ n ∈ s, a n * window n| ≤ B + ε := by
  rw [signed_radial_decomposition s a window port sample]
  exact (abs_add_le _ _).trans (add_le_add hmain herror)

/-- A concrete radial grid; only its finitely many occupied cells are used. -/
def gridPort (δ : ℝ) (radius : ι → ℝ) (n : ι) : ℤ :=
  ⌊radius n / δ⌋

/-- The left endpoint of a real grid cell. -/
def gridCenter (δ : ℝ) (j : ℤ) : ℝ := δ * j

/-- The grid works for arbitrary real radii, including negative coordinates. -/
theorem grid_distance_le (δ r : ℝ) (hδ : 0 < δ) :
    |r - gridCenter δ ⌊r / δ⌋| ≤ δ := by
  have hlo : (⌊r / δ⌋ : ℝ) * δ ≤ r :=
    (le_div_iff₀ hδ).mp (Int.floor_le (r / δ))
  have hhi : r < ((⌊r / δ⌋ : ℝ) + 1) * δ :=
    (div_lt_iff₀ hδ).mp (Int.lt_floor_add_one (r / δ))
  unfold gridCenter
  rw [abs_of_nonneg (by nlinarith : 0 ≤ r - δ * (⌊r / δ⌋ : ℝ))]
  nlinarith

/-- Concrete grid sampling has a uniform total error for every Lipschitz
window. The arithmetic weight is an arbitrary unchanged signed function. -/
theorem grid_radialRemainder_abs_le (s : Finset ι) (a radius : ι → ℝ)
    (W : ℝ → ℝ) (L δ : ℝ) (hL : 0 ≤ L) (hδ : 0 < δ)
    (hW : ∀ x y, |W x - W y| ≤ L * |x - y|) :
    |radialRemainder s a (W ∘ radius) (gridPort δ radius)
      (W ∘ gridCenter δ)| ≤ L * δ * totalVariation s a := by
  apply radialRemainder_abs_le
  intro n hn
  exact (hW _ _).trans (mul_le_mul_of_nonneg_left
    (grid_distance_le δ (radius n) hδ) hL)

/-- The exact divisor cutoff convention used in this module. Natural-valued
argument maps, including growing affine coefficients, remain inside this expression. -/
def truncatedMangoldt (R m : ℕ) : ℝ :=
  ∑ d ∈ Finset.Icc 1 R,
    if d ∣ m then (ArithmeticFunction.moebius d : ℝ) *
      Real.log ((R : ℝ) / d) else 0

/-- An argument-independent finite envelope for the truncation. -/
def truncationEnvelope (R : ℕ) : ℝ :=
  ∑ d ∈ Finset.Icc 1 R, Real.log ((R : ℝ) / d)

private theorem log_ratio_nonneg {R d : ℕ} (hd : d ∈ Finset.Icc 1 R) :
    0 ≤ Real.log ((R : ℝ) / d) := by
  have hd1 : (1 : ℝ) ≤ d := by exact_mod_cast (Finset.mem_Icc.mp hd).1
  have hdR : (d : ℝ) ≤ R := by exact_mod_cast (Finset.mem_Icc.mp hd).2
  apply Real.log_nonneg
  exact (le_div_iff₀ (by linarith : (0 : ℝ) < d)).mpr (by linarith)

/-- Möbius signs are the actual Mathlib Möbius function, not free sign data. -/
theorem moebius_real_abs_le_one (n : ℕ) :
    |(ArithmeticFunction.moebius n : ℝ)| ≤ 1 := by
  exact_mod_cast (ArithmeticFunction.abs_moebius_le_one (n := n))

theorem truncationEnvelope_nonneg (R : ℕ) : 0 ≤ truncationEnvelope R := by
  exact Finset.sum_nonneg (fun d hd => log_ratio_nonneg hd)

/-- Uniform in the complete natural-number argument, not merely fixed coefficients. -/
theorem truncatedMangoldt_abs_le_envelope (R m : ℕ) :
    |truncatedMangoldt R m| ≤ truncationEnvelope R := by
  unfold truncatedMangoldt truncationEnvelope
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  apply Finset.sum_le_sum
  intro d hd
  split_ifs with hdiv
  · rw [abs_mul, abs_of_nonneg (log_ratio_nonneg hd)]
    simpa using mul_le_mul_of_nonneg_right (moebius_real_abs_le_one d)
      (log_ratio_nonneg hd)
  · simpa using log_ratio_nonneg hd

/-- A simple closed envelope, sufficient for any prescribed mesh error.
The sharper classical bound by `R - 1` is not needed or asserted here. -/
theorem truncationEnvelope_le_mul_log (R : ℕ) :
    truncationEnvelope R ≤ (R : ℝ) * Real.log R := by
  unfold truncationEnvelope
  calc
    _ ≤ ∑ _d ∈ Finset.Icc 1 R, Real.log (R : ℝ) := by
      apply Finset.sum_le_sum
      intro d hd
      have hd1 : (1 : ℝ) ≤ d := by exact_mod_cast (Finset.mem_Icc.mp hd).1
      have hdR : (d : ℝ) ≤ R := by exact_mod_cast (Finset.mem_Icc.mp hd).2
      have hd0 : (0 : ℝ) < d := by linarith
      exact Real.log_le_log (div_pos (by linarith) hd0)
        (div_le_self (by positivity) hd1)
    _ = _ := by simp

/-- The exact progression up to `X`, including its residue class condition. -/
def progression (X q b : ℕ) : Finset ℕ :=
  (Finset.Icc 1 X).filter (fun n => n % q = b % q)

/-- A residue class has at most `floor(X/q)+1` points. The endpoint term is
retained, which matters when `q` grows. The statement even handles `q = 0`. -/
theorem progression_card_le (X q b : ℕ) :
    (progression X q b).card ≤ X / q + 1 := by
  classical
  have hcard := Finset.card_le_card_of_injOn (s := progression X q b)
    (t := Finset.range (X / q + 1)) (fun n : ℕ => n / q) ?_ ?_
  · simpa using hcard
  · intro n hn
    have hnX : n ≤ X := (Finset.mem_Icc.mp (Finset.mem_filter.mp hn).1).2
    exact Finset.mem_range.mpr (Nat.lt_succ_of_le (Nat.div_le_div_right hnX))
  · intro n hn m hm hdiv
    change n / q = m / q at hdiv
    have hnmod := (Finset.mem_filter.mp hn).2
    have hmmod := (Finset.mem_filter.mp hm).2
    calc
      n = n % q + q * (n / q) := (Nat.mod_add_div n q).symm
      _ = m % q + q * (m / q) := by rw [hnmod, hmmod, hdiv]
      _ = m := Nat.mod_add_div m q

/-- The actual shifted Möbius arithmetic weight, with both truncated factors.
No factor is sampled at a radial cell's center. -/
def shiftedMobiusWeight (R₁ R₂ : ℕ) (ℓ₁ ℓ₂ : ℕ → ℕ) (n : ℕ) : ℝ :=
  ArithmeticFunction.vonMangoldt n * (ArithmeticFunction.moebius (n + 2) : ℝ) *
    truncatedMangoldt R₁ (ℓ₁ n) * truncatedMangoldt R₂ (ℓ₂ n)

/-- Pointwise control is uniform in both natural-valued argument maps. -/
theorem shiftedMobiusWeight_abs_le (X n R₁ R₂ : ℕ) (ℓ₁ ℓ₂ : ℕ → ℕ)
    (hn : n ∈ Finset.Icc 1 X) :
    |shiftedMobiusWeight R₁ R₂ ℓ₁ ℓ₂ n| ≤
      Real.log X * truncationEnvelope R₁ * truncationEnvelope R₂ := by
  have hn1 : (1 : ℝ) ≤ n := by exact_mod_cast (Finset.mem_Icc.mp hn).1
  have hnX : (n : ℝ) ≤ X := by exact_mod_cast (Finset.mem_Icc.mp hn).2
  have hlog : ArithmeticFunction.vonMangoldt n ≤ Real.log (X : ℝ) :=
    ArithmeticFunction.vonMangoldt_le_log.trans
      (Real.log_le_log (by linarith) hnX)
  have hlog0 : 0 ≤ Real.log (X : ℝ) :=
    ArithmeticFunction.vonMangoldt_nonneg.trans hlog
  have hbase : ArithmeticFunction.vonMangoldt n *
      |(ArithmeticFunction.moebius (n + 2) : ℝ)| ≤ Real.log (X : ℝ) := by
    calc
      _ ≤ ArithmeticFunction.vonMangoldt n * 1 :=
        mul_le_mul_of_nonneg_left (moebius_real_abs_le_one (n + 2))
          ArithmeticFunction.vonMangoldt_nonneg
      _ ≤ _ := by simpa using hlog
  have hfirst := mul_le_mul hbase (truncatedMangoldt_abs_le_envelope R₁ (ℓ₁ n))
    (abs_nonneg _) hlog0
  have hboth := mul_le_mul hfirst (truncatedMangoldt_abs_le_envelope R₂ (ℓ₂ n))
    (abs_nonneg _) (mul_nonneg hlog0 (truncationEnvelope_nonneg R₁))
  simpa [shiftedMobiusWeight, abs_mul,
    abs_of_nonneg ArithmeticFunction.vonMangoldt_nonneg] using hboth

/-- Total variation on the required progression, uniformly in the truncated
arguments; this is an unsigned estimate, not arithmetic cancellation. -/
theorem shiftedMobius_totalVariation_le (X q b R₁ R₂ : ℕ)
    (ℓ₁ ℓ₂ : ℕ → ℕ) (hX : 1 ≤ X) :
    totalVariation (progression X q b) (shiftedMobiusWeight R₁ R₂ ℓ₁ ℓ₂) ≤
      (X / q + 1 : ℕ) * (Real.log X * truncationEnvelope R₁ * truncationEnvelope R₂) := by
  have hlog : 0 ≤ Real.log (X : ℝ) := Real.log_nonneg (by exact_mod_cast hX)
  have hnonneg : 0 ≤ Real.log (X : ℝ) * truncationEnvelope R₁ * truncationEnvelope R₂ :=
    mul_nonneg (mul_nonneg hlog (truncationEnvelope_nonneg R₁))
      (truncationEnvelope_nonneg R₂)
  unfold totalVariation
  calc
    _ ≤ ∑ _n ∈ progression X q b,
        Real.log X * truncationEnvelope R₁ * truncationEnvelope R₂ := by
      apply Finset.sum_le_sum
      intro n hn
      exact shiftedMobiusWeight_abs_le X n R₁ R₂ ℓ₁ ℓ₂ (Finset.mem_filter.mp hn).1
    _ = (progression X q b).card *
        (Real.log X * truncationEnvelope R₁ * truncationEnvelope R₂) := by simp
    _ ≤ _ := mul_le_mul_of_nonneg_right (by exact_mod_cast progression_card_le X q b) hnonneg

/-- The promised uniform arithmetic approximation bound. Every growing
coefficient in `ℓ₁`, `ℓ₂` is allowed: the estimate does not depend on them.
Any growth in the window's Lipschitz constant must still be included in `L`. -/
theorem shiftedMobius_grid_error_le (X q b R₁ R₂ : ℕ) (ℓ₁ ℓ₂ : ℕ → ℕ)
    (radius : ℕ → ℝ) (W : ℝ → ℝ) (L δ : ℝ)
    (hX : 1 ≤ X) (hL : 0 ≤ L) (hδ : 0 < δ)
    (hW : ∀ x y, |W x - W y| ≤ L * |x - y|) :
    |radialRemainder (progression X q b) (shiftedMobiusWeight R₁ R₂ ℓ₁ ℓ₂)
      (W ∘ radius) (gridPort δ radius) (W ∘ gridCenter δ)| ≤
      L * δ * ((X / q + 1 : ℕ) *
        (Real.log X * truncationEnvelope R₁ * truncationEnvelope R₂)) := by
  exact (grid_radialRemainder_abs_le _ _ _ _ L δ hL hδ hW).trans
    (mul_le_mul_of_nonneg_left
      (shiftedMobius_totalVariation_le X q b R₁ R₂ ℓ₁ ℓ₂ hX)
      (mul_nonneg hL hδ.le))

/-- One mesh size works for every natural-valued argument map and every radius map
at the stated Lipschitz constant. Arbitrarily small approximation error does
not estimate the retained signed fiber sum or the number of occupied cells. -/
theorem uniform_grid_accuracy (X q b R₁ R₂ : ℕ) (L ε : ℝ)
    (hX : 1 ≤ X) (hL : 0 ≤ L) (hε : 0 < ε) :
    ∃ δ : ℝ, 0 < δ ∧ ∀ (ℓ₁ ℓ₂ : ℕ → ℕ) (radius : ℕ → ℝ) (W : ℝ → ℝ),
      (∀ x y, |W x - W y| ≤ L * |x - y|) →
      |radialRemainder (progression X q b) (shiftedMobiusWeight R₁ R₂ ℓ₁ ℓ₂)
        (W ∘ radius) (gridPort δ radius) (W ∘ gridCenter δ)| ≤ ε := by
  let B : ℝ := (X / q + 1 : ℕ) *
    (Real.log X * truncationEnvelope R₁ * truncationEnvelope R₂)
  have hlog : 0 ≤ Real.log (X : ℝ) := Real.log_nonneg (by exact_mod_cast hX)
  have hB : 0 ≤ B := mul_nonneg (Nat.cast_nonneg _)
    (mul_nonneg (mul_nonneg hlog (truncationEnvelope_nonneg R₁))
      (truncationEnvelope_nonneg R₂))
  have hden : 0 < 1 + L * B := by nlinarith [mul_nonneg hL hB]
  have hδ : 0 < ε / (1 + L * B) := div_pos hε hden
  refine ⟨ε / (1 + L * B), hδ, ?_⟩
  intro ℓ₁ ℓ₂ radius W hW
  refine (shiftedMobius_grid_error_le X q b R₁ R₂ ℓ₁ ℓ₂ radius W L _
    hX hL hδ hW).trans ?_
  change L * (ε / (1 + L * B)) * B ≤ ε
  calc
    _ = ε * (L * B) / (1 + L * B) := by ring
    _ ≤ ε := (div_le_iff₀ hden).mpr (by nlinarith)

/-- Weighted Cauchy--Schwarz for the actual residuals. It is valid without
assuming the residual covariance is already small. -/
theorem weighted_covariance_sq_le (s : Finset ι) (ν u v : ι → ℝ)
    (hν : ∀ n ∈ s, 0 ≤ ν n) :
    (∑ n ∈ s, ν n * u n * v n) ^ 2 ≤
      (∑ n ∈ s, ν n * (u n) ^ 2) * (∑ n ∈ s, ν n * (v n) ^ 2) := by
  apply Finset.sum_sq_le_sum_mul_sum_of_sq_le_mul
  · intro n hn
    exact mul_nonneg (hν n hn) (sq_nonneg _)
  · intro n hn
    exact mul_nonneg (hν n hn) (sq_nonneg _)
  · intro n hn
    exact le_of_eq (by ring)

/-- A weighted mean; the zero-mass convention is real division by zero. -/
def weightedMean (s : Finset ι) (ν f : ι → ℝ) : ℝ :=
  (∑ n ∈ s, ν n * f n) / (∑ n ∈ s, ν n)

/-- Nonnegative weights make the zero-mass convention harmless. -/
theorem weightedMean_centering (s : Finset ι) (ν f : ι → ℝ)
    (hν : ∀ n ∈ s, 0 ≤ ν n) :
    (∑ n ∈ s, ν n * (f n - weightedMean s ν f)) = 0 := by
  by_cases hmass : (∑ n ∈ s, ν n) = 0
  · have hzero := (Finset.sum_eq_zero_iff_of_nonneg hν).mp hmass
    exact Finset.sum_eq_zero (fun n hn => by rw [hzero n hn, zero_mul])
  · unfold weightedMean
    simp_rw [mul_sub]
    rw [Finset.sum_sub_distrib, ← Finset.sum_mul]
    field_simp
    ring

/-- Exact centered covariance on a finite fiber. This identity retains the
signed data; the covariance bound below is a separate analytic step. -/
theorem weighted_covariance_decomposition (s : Finset ι) (ν σ W : ι → ℝ)
    (hν : ∀ n ∈ s, 0 ≤ ν n) :
    (∑ n ∈ s, ν n * σ n * W n) =
      weightedMean s ν W * (∑ n ∈ s, ν n * σ n) +
      ∑ n ∈ s, ν n * (σ n - weightedMean s ν σ) * (W n - weightedMean s ν W) := by
  have hcenter := weightedMean_centering s ν W hν
  have hid : (∑ n ∈ s, ν n * σ n * W n) =
      weightedMean s ν W * (∑ n ∈ s, ν n * σ n) +
      (∑ n ∈ s, ν n * (σ n - weightedMean s ν σ) * (W n - weightedMean s ν W)) +
      weightedMean s ν σ * (∑ n ∈ s, ν n * (W n - weightedMean s ν W)) := by
    simp_rw [Finset.mul_sum, ← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro n hn
    ring
  simpa [hcenter] using hid

/-- Quantitative covariance control by the two actual centered energies. -/
theorem centered_covariance_sq_le (s : Finset ι) (ν σ W : ι → ℝ)
    (hν : ∀ n ∈ s, 0 ≤ ν n) :
    (∑ n ∈ s, ν n * (σ n - weightedMean s ν σ) * (W n - weightedMean s ν W)) ^ 2 ≤
      (∑ n ∈ s, ν n * (σ n - weightedMean s ν σ) ^ 2) *
      (∑ n ∈ s, ν n * (W n - weightedMean s ν W) ^ 2) :=
  weighted_covariance_sq_le s ν _ _ hν

/-- The exact centered covariance on a finite fiber. -/
def centeredCovariance (s : Finset ι) (ν σ W : ι → ℝ) : ℝ :=
  ∑ n ∈ s, ν n * (σ n - weightedMean s ν σ) * (W n - weightedMean s ν W)

/-- The centered energy uses the actual positive weight and actual values. -/
def centeredEnergy (s : Finset ι) (ν f : ι → ℝ) : ℝ :=
  ∑ n ∈ s, ν n * (f n - weightedMean s ν f) ^ 2

/-- Exact fiber covariance decomposition, with no replacement of the signed
fiber mass by its absolute value. -/
theorem fiber_covariance_decomposition (s : Finset ι) (port : ι → κ)
    (ν σ W : ι → ℝ) (hν : ∀ n ∈ s, 0 ≤ ν n) :
    (∑ n ∈ s, ν n * σ n * W n) =
      (∑ j ∈ s.image port, weightedMean (fiber s port j) ν W *
        fiberMass s (fun n => ν n * σ n) port j) +
      ∑ j ∈ s.image port, centeredCovariance (fiber s port j) ν σ W := by
  classical
  rw [← Finset.sum_add_distrib]
  calc
    _ = ∑ j ∈ s.image port, ∑ n ∈ fiber s port j, ν n * σ n * W n := by
      symm
      exact Finset.sum_fiberwise_of_maps_to
        (fun n hn => Finset.mem_image_of_mem port hn) _
    _ = _ := by
      apply Finset.sum_congr rfl
      intro j hj
      exact weighted_covariance_decomposition (fiber s port j) ν σ W
        (fun n hn => hν n (Finset.mem_filter.mp hn).1)

/-- A bound on the total covariance across all fibers by the two total
centered energies. No factor equal to the number of fibers appears. This is
a finite integrated covariance bound, not a claimed estimate for D17. -/
theorem total_fiber_covariance_sq_le (s : Finset ι) (port : ι → κ)
    (ν σ W : ι → ℝ) (hν : ∀ n ∈ s, 0 ≤ ν n) :
    (∑ j ∈ s.image port, centeredCovariance (fiber s port j) ν σ W) ^ 2 ≤
      (∑ j ∈ s.image port, centeredEnergy (fiber s port j) ν σ) *
      (∑ j ∈ s.image port, centeredEnergy (fiber s port j) ν W) := by
  classical
  apply Finset.sum_sq_le_sum_mul_sum_of_sq_le_mul
  · intro j hj
    exact Finset.sum_nonneg (fun n hn =>
      mul_nonneg (hν n (Finset.mem_filter.mp hn).1) (sq_nonneg _))
  · intro j hj
    exact Finset.sum_nonneg (fun n hn =>
      mul_nonneg (hν n (Finset.mem_filter.mp hn).1) (sq_nonneg _))
  · intro j hj
    exact centered_covariance_sq_le (fiber s port j) ν σ W
      (fun n hn => hν n (Finset.mem_filter.mp hn).1)

/-- Two possible signed masses `M` and `-M` have identical unsigned mass.
Any estimator that sees only this unsigned datum errs by at least `M` in one
world. This is an information-loss benchmark, not a counterexample about μ. -/
theorem erased_sign_error_at_least_mass (M estimate : ℝ) (hM : 0 ≤ M) :
    M ≤ max |estimate - M| |estimate + M| := by
  have htriangle := abs_sub_le (estimate - M) 0 (estimate + M)
  have hgap : |(estimate - M) - (estimate + M)| = 2 * M := by
    rw [show (estimate - M) - (estimate + M) = -(2 * M) by ring,
      abs_neg, abs_of_nonneg (mul_nonneg (by norm_num) hM)]
  rw [hgap] at htriangle
  have hleft := le_max_left |estimate - M| |estimate + M|
  have hright := le_max_right |estimate - M| |estimate + M|
  simp only [sub_zero, zero_sub, abs_neg] at htriangle
  linarith

end GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftedMobiusRadialDecomposition
