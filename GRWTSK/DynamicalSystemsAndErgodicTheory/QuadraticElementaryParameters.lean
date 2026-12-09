import GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadraticArithmetic

/-!
# Elementary bounded critical parameters

Authors: grwtsk contributors.

Invariant real intervals and the explicit two-cycle for `κ = ±I` prove ten
of the twelve integral-quadratic candidates. The two parabolic non-real
parameters `1/4 ± I/2` are proved separately.
-/

namespace GRWTSK.DynamicalSystemsAndErgodicTheory.QuadraticElementaryParameters

open FourIntegerQuadraticArithmetic

def realOrbit (κ : ℝ) : ℕ → ℝ
  | 0 => 0
  | n + 1 => (realOrbit κ n) ^ 2 + κ

theorem complexOrbit_ofReal (κ : ℝ) (n : ℕ) :
    complexOrbit (κ : ℂ) n = (realOrbit κ n : ℂ) := by
  induction n with
  | zero => simp [complexOrbit, realOrbit]
  | succ n ih => simp [complexOrbit, realOrbit, ih]

/-- A symmetric real interval is invariant under the quadratic when its
lower and upper extrema satisfy the two displayed inequalities. -/
theorem realOrbit_interval (κ r : ℝ) (hr : 0 ≤ r)
    (hlower : -r ≤ κ) (hupper : r ^ 2 + κ ≤ r) :
    ∀ n, -r ≤ realOrbit κ n ∧ realOrbit κ n ≤ r := by
  intro n
  induction n with
  | zero => simpa [realOrbit] using (show -r ≤ 0 ∧ (0 : ℝ) ≤ r by constructor <;> linarith)
  | succ n ih =>
    have hprod : 0 ≤ (r - realOrbit κ n) * (r + realOrbit κ n) :=
      mul_nonneg (by linarith [ih.2]) (by linarith [ih.1])
    constructor <;> simp only [realOrbit] <;>
      nlinarith [sq_nonneg (realOrbit κ n)]

theorem complexOrbit_real_interval (κ r : ℝ) (hr : 0 ≤ r)
    (hlower : -r ≤ κ) (hupper : r ^ 2 + κ ≤ r) (n : ℕ) :
    ‖complexOrbit (κ : ℂ) n‖ ≤ r := by
  rw [complexOrbit_ofReal, Complex.norm_real, Real.norm_eq_abs]
  exact abs_le.mpr (realOrbit_interval κ r hr hlower hupper n)

/-- All real parameters in `[-2,0]` have bounded critical orbit. -/
theorem real_nonpositive_bounded (κ : ℝ) (hlo : -2 ≤ κ) (hhi : κ ≤ 0) :
    ∀ n, ‖complexOrbit (κ : ℂ) n‖ ≤ 2 := by
  by_cases hκ : κ ≤ -1
  · intro n
    have hprod : κ * (κ + 2) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg hhi (by linarith)
    exact (complexOrbit_real_interval κ (-κ) (by linarith)
      (by linarith) (by nlinarith) n).trans (by linarith)
  · intro n
    exact (complexOrbit_real_interval κ 1 (by norm_num)
      (by linarith) (by nlinarith) n).trans (by norm_num)

/-- The positive endpoint `κ=1/4` preserves `[0,1/2]`. -/
theorem quarter_bounded : ∀ n, ‖complexOrbit (1 / 4 : ℂ) n‖ ≤ 2 := by
  have hi : ∀ n, 0 ≤ realOrbit (1 / 4) n ∧ realOrbit (1 / 4) n ≤ 1 / 2 := by
    intro n
    induction n with
    | zero => norm_num [realOrbit]
    | succ n ih =>
      have hprod : 0 ≤ realOrbit (1 / 4) n * (1 / 2 - realOrbit (1 / 4) n) :=
        mul_nonneg ih.1 (by linarith [ih.2])
      constructor <;> simp only [realOrbit] <;>
        nlinarith [sq_nonneg (realOrbit (1 / 4) n)]
  intro n
  have heq : (1 / 4 : ℂ) = ((1 / 4 : ℝ) : ℂ) := by norm_num
  rw [heq, complexOrbit_ofReal, Complex.norm_real, Real.norm_eq_abs,
    abs_of_nonneg (hi n).1]
  exact (hi n).2.trans (by norm_num)

/-- At `I`, the critical orbit is `0, I, -1+I, -I, -1+I, ...`. -/
theorem imaginary_unit_orbit (n : ℕ) :
    complexOrbit Complex.I n = 0 ∨ complexOrbit Complex.I n = Complex.I ∨
      complexOrbit Complex.I n = -1 + Complex.I ∨
      complexOrbit Complex.I n = -Complex.I := by
  induction n with
  | zero => simp [complexOrbit]
  | succ n ih =>
    rcases ih with h | h | h | h <;>
      simp only [complexOrbit, h] <;>
      norm_num [Complex.I_sq]
    norm_num [pow_two, mul_add, add_mul, Complex.I_sq]
    right; right; right
    ring

theorem imaginary_unit_bounded : ∀ n, ‖complexOrbit Complex.I n‖ ≤ 2 := by
  intro n
  have hs : Complex.normSq (complexOrbit Complex.I n) ≤ 4 := by
    rcases imaginary_unit_orbit n with h | h | h | h <;>
      rw [h] <;> norm_num [Complex.normSq_apply]
  rw [Complex.normSq_eq_norm_sq] at hs
  nlinarith [norm_nonneg (complexOrbit Complex.I n)]

theorem complexOrbit_conj (κ : ℂ) (n : ℕ) :
    complexOrbit (star κ) n = star (complexOrbit κ n) := by
  induction n with
  | zero => simp [complexOrbit]
  | succ n ih =>
    simp only [complexOrbit, ih, star_add, star_pow]

theorem negative_imaginary_unit_bounded :
    ∀ n, ‖complexOrbit (-Complex.I) n‖ ≤ 2 := by
  intro n
  have heq : -Complex.I = star (Complex.I) := by simp
  rw [heq, complexOrbit_conj, norm_star]
  exact imaginary_unit_bounded n

/-- Every arithmetic candidate except the two non-real parabolic parameters
is bounded by the preceding elementary invariant regions and explicit cycle. -/
theorem elementary_candidate_bounded (A E : ℤ) (h : candidate A E)
    (hparabolic : ¬(A = 1 ∧ (E = -1 ∨ E = 1))) :
    ∀ n, ‖complexOrbit ((A : ℂ) / 4 + ((E : ℂ) / 2) * Complex.I) n‖ ≤ 2 := by
  rcases h with ⟨rfl, hA⟩ | ⟨rfl, hE⟩ | h
  · by_cases h1 : A = 1
    · subst A
      simpa using quarter_bounded
    · have hA0 : -8 ≤ A ∧ A ≤ 0 := by omega
      have hAr0 : (-8 : ℝ) ≤ (A : ℝ) := by exact_mod_cast hA0.1
      have hAr1 : (A : ℝ) ≤ 0 := by exact_mod_cast hA0.2
      have heq : (A : ℂ) / 4 + (((0 : ℤ) : ℂ) / 2) * Complex.I =
          (((A : ℝ) / 4 : ℝ) : ℂ) := by push_cast; ring
      rw [heq]
      exact real_nonpositive_bounded _ (by linarith) (by linarith)
  · rcases hE with (rfl | rfl)
    · simpa using negative_imaginary_unit_bounded
    · simpa using imaginary_unit_bounded
  · exact False.elim (hparabolic h)

end GRWTSK.DynamicalSystemsAndErgodicTheory.QuadraticElementaryParameters
