import Mathlib.Basic.Complex.Basic
import Mathlib.Analysis.Complex.Norm
import Mathlib.Tactic

/-!
# Four integer quadratic parameters and finite escape certificates

Authors: grwtsk contributors.

The integer operations below take place in `ℤ`, including subtraction. The
`candidate` predicate is a list of twelve parameters, not a boundedness axiom.
The finite certificate proves that every other admissible parameter in the
radius-two disk has a rationally certified escape by the sixth iterate. A
separate dynamical argument is required to prove boundedness of the twelve
candidates and to turn escape beyond radius two into unboundedness.
-/

namespace GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadraticArithmetic

/-- Four times the real part of the centered parameter. -/
def realNumerator (a b c : ℤ) : ℤ := 4 * c + 2 * a - a ^ 2 + b ^ 2

/-- Twice the imaginary part of the centered parameter. -/
def imagNumerator (a b d : ℤ) : ℤ := 2 * d + b - a * b

/-- The original four-coefficient monic complex quadratic. -/
def quadratic (a b c d : ℤ) (z : ℂ) : ℂ :=
  z ^ 2 + ((a : ℂ) + (b : ℂ) * Complex.I) * z +
    ((c : ℂ) + (d : ℂ) * Complex.I)

/-- The parameter after translating the critical point to zero. -/
noncomputable def parameter (a b c d : ℤ) : ℂ :=
  ((c : ℂ) + (d : ℂ) * Complex.I) +
    ((a : ℂ) + (b : ℂ) * Complex.I) / 2 -
    ((a : ℂ) + (b : ℂ) * Complex.I) ^ 2 / 4

theorem parameter_coordinates (a b c d : ℤ) :
    parameter a b c d = (realNumerator a b c : ℂ) / 4 +
      ((imagNumerator a b d : ℂ) / 2) * Complex.I := by
  apply Complex.ext <;>
    norm_num [parameter, realNumerator, imagNumerator, pow_two,
      Complex.mul_re, Complex.mul_im] <;> ring

/-- Exact affine conjugacy, retaining all four coefficients. -/
theorem translation_conjugacy (a b c d : ℤ) (z : ℂ) :
    quadratic a b c d z + ((a : ℂ) + (b : ℂ) * Complex.I) / 2 =
      (z + ((a : ℂ) + (b : ℂ) * Complex.I) / 2) ^ 2 +
        parameter a b c d := by
  simp only [quadratic, parameter]
  ring

theorem imaginary_component (a b c d : ℤ) (x y : ℝ) :
    (quadratic a b c d (x + y * Complex.I)).im =
      2 * x * y + (b : ℝ) * x + (a : ℝ) * y + (d : ℝ) := by
  norm_num [quadratic, pow_two, Complex.mul_re, Complex.mul_im]
  ring

/-- The residue classes that four integral coefficients can produce. -/
def admissible (A E : ℤ) : Prop :=
  (A % 4 = 0 ∧ E % 2 = 0) ∨ A % 4 = 1 ∨ (A % 4 = 2 ∧ E % 2 = 0)

instance (A E : ℤ) : Decidable (admissible A E) := inferInstanceAs
  (Decidable ((A % 4 = 0 ∧ E % 2 = 0) ∨ A % 4 = 1 ∨
    (A % 4 = 2 ∧ E % 2 = 0)))

theorem coefficients_admissible (a b c d : ℤ) :
    admissible (realNumerator a b c) (imagNumerator a b d) := by
  have ha0 := Int.emod_nonneg a (by norm_num : (4 : ℤ) ≠ 0)
  have ha4 := Int.emod_lt_of_pos a (by norm_num : (0 : ℤ) < 4)
  have hb0 := Int.emod_nonneg b (by norm_num : (4 : ℤ) ≠ 0)
  have hb4 := Int.emod_lt_of_pos b (by norm_num : (0 : ℤ) < 4)
  have ha2 : a % 2 = (a % 4) % 2 := by omega
  have hb2 : b % 2 = (b % 4) % 2 := by omega
  interval_cases ha : a % 4 <;> interval_cases hb : b % 4 <;>
    norm_num only at ha2 hb2 <;>
    norm_num [admissible, realNumerator, imagNumerator, pow_two,
      Int.add_emod, Int.sub_emod, Int.mul_emod, ha, hb, ha2, hb2]

/-- Critical iteration in exact rational real and imaginary coordinates. -/
def rationalOrbit (A E : ℤ) : ℕ → ℚ × ℚ
  | 0 => (0, 0)
  | n + 1 =>
    let z := rationalOrbit A E n
    (z.1 ^ 2 - z.2 ^ 2 + (A : ℚ) / 4,
      2 * z.1 * z.2 + (E : ℚ) / 2)

def squareNorm (z : ℚ × ℚ) : ℚ := z.1 ^ 2 + z.2 ^ 2

/-- The twelve parameters not excluded by the finite escape certificate. -/
def candidate (A E : ℤ) : Prop :=
  (E = 0 ∧ (A = -8 ∨ A = -7 ∨ A = -6 ∨ A = -4 ∨
    A = -3 ∨ A = -2 ∨ A = 0 ∨ A = 1)) ∨
  (A = 0 ∧ (E = -2 ∨ E = 2)) ∨ (A = 1 ∧ (E = -1 ∨ E = 1))

instance (A E : ℤ) : Decidable (candidate A E) := inferInstanceAs
  (Decidable ((E = 0 ∧ (A = -8 ∨ A = -7 ∨ A = -6 ∨ A = -4 ∨
    A = -3 ∨ A = -2 ∨ A = 0 ∨ A = 1)) ∨
    (A = 0 ∧ (E = -2 ∨ E = 2)) ∨ (A = 1 ∧ (E = -1 ∨ E = 1))))

theorem disk_coordinate_bounds (A E : ℤ) (h : A ^ 2 + 4 * E ^ 2 ≤ 64) :
    -8 ≤ A ∧ A ≤ 8 ∧ -4 ≤ E ∧ E ≤ 4 := by
  constructor
  · nlinarith [sq_nonneg E]
  constructor
  · nlinarith [sq_nonneg E]
  constructor <;> nlinarith [sq_nonneg A]

/-- Every admissible non-candidate in the radius-two parameter disk escapes
the radius-two disk by the sixth exact rational iterate. This statement is a
finite arithmetic certificate; no numerical approximation occurs. -/
theorem finite_escape_certificate (A E : ℤ)
    (hadm : admissible A E) (hdisk : A ^ 2 + 4 * E ^ 2 ≤ 64)
    (hbad : ¬candidate A E) :
    ∃ n : ℕ, n ≤ 6 ∧ 4 < squareNorm (rationalOrbit A E n) := by
  obtain ⟨hA0, hA1, hE0, hE1⟩ := disk_coordinate_bounds A E hdisk
  interval_cases A <;> interval_cases E <;>
    norm_num [admissible, candidate] at *
  all_goals solve
    | refine ⟨2, ?_, ?_⟩ <;> norm_num [squareNorm, rationalOrbit]
    | refine ⟨3, ?_, ?_⟩ <;> norm_num [squareNorm, rationalOrbit]
    | refine ⟨4, ?_, ?_⟩ <;> norm_num [squareNorm, rationalOrbit]
    | refine ⟨5, ?_, ?_⟩ <;> norm_num [squareNorm, rationalOrbit]
    | refine ⟨6, ?_, ?_⟩ <;> norm_num [squareNorm, rationalOrbit]

/-- A bounded six-step test forces membership in the twelve-element list.
This direction alone makes no claim that all twelve parameters are bounded. -/
theorem six_step_test_implies_candidate (A E : ℤ)
    (hadm : admissible A E) (hdisk : A ^ 2 + 4 * E ^ 2 ≤ 64)
    (htest : ∀ n ≤ 6, squareNorm (rationalOrbit A E n) ≤ 4) :
    candidate A E := by
  by_contra hbad
  obtain ⟨n, hn, hescape⟩ := finite_escape_certificate A E hadm hdisk hbad
  exact (not_lt_of_ge (htest n hn)) hescape

theorem candidate_passes_six_steps (A E : ℤ) (h : candidate A E) :
    ∀ n ≤ 6, squareNorm (rationalOrbit A E n) ≤ 4 := by
  rcases h with ⟨rfl, hA⟩ | ⟨rfl, hE⟩ | ⟨rfl, hE⟩
  · rcases hA with (rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl) <;>
      intro n hn <;> interval_cases n <;> norm_num [squareNorm, rationalOrbit]
  · rcases hE with (rfl | rfl) <;>
      intro n hn <;> interval_cases n <;> norm_num [squareNorm, rationalOrbit]
  · rcases hE with (rfl | rfl) <;>
      intro n hn <;> interval_cases n <;> norm_num [squareNorm, rationalOrbit]

/-- The first iterate already supplies the integer parameter-disk constraint. -/
theorem first_step_disk (A E : ℤ)
    (h : squareNorm (rationalOrbit A E 1) ≤ 4) :
    A ^ 2 + 4 * E ^ 2 ≤ 64 := by
  norm_num [squareNorm, rationalOrbit] at h
  have hrat : (A : ℚ) ^ 2 + 4 * (E : ℚ) ^ 2 ≤ 64 := by nlinarith
  exact_mod_cast hrat

/-- An exact finite characterization of the twelve candidates. Infinite-time
boundedness of the candidates is deliberately a separate theorem. -/
theorem six_step_test_iff_candidate (A E : ℤ) (hadm : admissible A E) :
    (∀ n ≤ 6, squareNorm (rationalOrbit A E n) ≤ 4) ↔ candidate A E := by
  constructor
  · intro htest
    exact six_step_test_implies_candidate A E hadm
      (first_step_disk A E (htest 1 (by norm_num))) htest
  · exact candidate_passes_six_steps A E

/-- The complete finite grid relevant after the first iterate. -/
def admissibleGrid : Finset (ℤ × ℤ) :=
  ((Finset.Icc (-8 : ℤ) 8).product (Finset.Icc (-4 : ℤ) 4)).filter
    (fun p => admissible p.1 p.2 ∧ p.1 ^ 2 + 4 * p.2 ^ 2 ≤ 64)

theorem admissibleGrid_card : admissibleGrid.card = 49 := by decide

theorem candidateGrid_card : (admissibleGrid.filter (fun p => candidate p.1 p.2)).card = 12 := by
  decide

theorem excludedGrid_card : (admissibleGrid.filter (fun p => ¬candidate p.1 p.2)).card = 37 := by
  decide

/-- Direct complex coordinates of a rational state. -/
def toComplex (z : ℚ × ℚ) : ℂ := (z.1 : ℂ) + (z.2 : ℂ) * Complex.I

def complexOrbit (κ : ℂ) : ℕ → ℂ
  | 0 => 0
  | n + 1 => (complexOrbit κ n) ^ 2 + κ

theorem rationalOrbit_toComplex (A E : ℤ) (n : ℕ) :
    toComplex (rationalOrbit A E n) =
      complexOrbit ((A : ℂ) / 4 + ((E : ℂ) / 2) * Complex.I) n := by
  induction n with
  | zero => simp [rationalOrbit, complexOrbit, toComplex]
  | succ n ih =>
    rw [complexOrbit, ← ih]
    apply Complex.ext <;>
      simp [rationalOrbit, toComplex, pow_two, Complex.mul_re, Complex.mul_im]
    all_goals ring

theorem toComplex_normSq (z : ℚ × ℚ) :
    Complex.normSq (toComplex z) = (squareNorm z : ℝ) := by
  simp [toComplex, squareNorm, Complex.normSq_apply, pow_two]

/-- The finite escape certificate transferred to the actual complex orbit. -/
theorem finite_complex_escape (A E : ℤ)
    (hadm : admissible A E) (hdisk : A ^ 2 + 4 * E ^ 2 ≤ 64)
    (hbad : ¬candidate A E) :
    ∃ n : ℕ, n ≤ 6 ∧
      4 < Complex.normSq
        (complexOrbit ((A : ℂ) / 4 + ((E : ℂ) / 2) * Complex.I) n) := by
  obtain ⟨n, hn, hescape⟩ := finite_escape_certificate A E hadm hdisk hbad
  refine ⟨n, hn, ?_⟩
  rw [← rationalOrbit_toComplex, toComplex_normSq]
  exact_mod_cast hescape

/-- The exact six-step test also holds for the complex recurrence itself. -/
theorem complex_six_step_test_iff_candidate (A E : ℤ) (hadm : admissible A E) :
    (∀ n ≤ 6, Complex.normSq
      (complexOrbit ((A : ℂ) / 4 + ((E : ℂ) / 2) * Complex.I) n) ≤ 4) ↔
      candidate A E := by
  rw [← six_step_test_iff_candidate A E hadm]
  constructor <;> intro h n hn
  · have hcomplex := h n hn
    rw [← rationalOrbit_toComplex, toComplex_normSq] at hcomplex
    exact_mod_cast hcomplex
  · rw [← rationalOrbit_toComplex, toComplex_normSq]
    exact_mod_cast h n hn

/-- Specialization back to all four integral coefficients. -/
theorem coefficients_six_step_test_iff (a b c d : ℤ) :
    (∀ n ≤ 6, Complex.normSq (complexOrbit (parameter a b c d) n) ≤ 4) ↔
      candidate (realNumerator a b c) (imagNumerator a b d) := by
  rw [parameter_coordinates]
  exact complex_six_step_test_iff_candidate _ _ (coefficients_admissible a b c d)

theorem lattice_parameter_normSq (A E : ℤ) :
    Complex.normSq ((A : ℂ) / 4 + ((E : ℂ) / 2) * Complex.I) =
      ((A : ℝ) ^ 2 + 4 * (E : ℝ) ^ 2) / 16 := by
  norm_num [Complex.normSq_apply, pow_two, Complex.mul_re, Complex.mul_im]
  ring

/-- The necessary radius-two condition in the integer coordinates. -/
theorem parameter_disk_integer_bound (a b c d : ℤ)
    (h : ‖parameter a b c d‖ ≤ 2) :
    (realNumerator a b c) ^ 2 + 4 * (imagNumerator a b d) ^ 2 ≤ 64 := by
  have hs : Complex.normSq (parameter a b c d) ≤ 4 := by
    rw [Complex.normSq_eq_norm_sq]
    nlinarith [norm_nonneg (parameter a b c d)]
  rw [parameter_coordinates, lattice_parameter_normSq] at hs
  have hr : (realNumerator a b c : ℝ) ^ 2 +
      4 * (imagNumerator a b d : ℝ) ^ 2 ≤ 64 := by nlinarith
  exact_mod_cast hr

/-- A critical orbit confined to the radius-two disk belongs to the candidate
list. The general escape lemma is what supplies this confinement from boundedness. -/
theorem bounded_complexOrbit_implies_candidate (a b c d : ℤ)
    (h : ∀ n, ‖complexOrbit (parameter a b c d) n‖ ≤ 2) :
    candidate (realNumerator a b c) (imagNumerator a b d) := by
  apply (coefficients_six_step_test_iff a b c d).mp
  intro n _
  rw [Complex.normSq_eq_norm_sq]
  have hn := h n
  nlinarith [norm_nonneg (complexOrbit (parameter a b c d) n)]

end GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadraticArithmetic
