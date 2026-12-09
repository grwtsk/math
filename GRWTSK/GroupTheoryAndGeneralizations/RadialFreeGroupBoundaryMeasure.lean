import GRWTSK.GroupTheoryAndGeneralizations.RadialFreeGroupBoundary
import Mathlib.Probability.Distributions.Uniform
import Mathlib.Probability.ProductMeasure

/-!
# Uniform non-backtracking measure on reduced infinite words

Authors: grwtsk contributors

An independent uniform initial letter and uniform successive indices are
decoded into allowed letters. The resulting pushforward is an actual
probability measure on the concrete reduced-word boundary from Section 8
of `radial_differentiation_across_dimensions.pdf` (7 December 2026).
Finite enumeration selects a decoder; the cylinder law is independent of
that enumeration. No abstract Gromov-boundary identification is asserted.
-/

namespace GRWTSK.Radial.FreeGroupBoundaryMeasure

noncomputable section

open GRWTSK.Radial.FreeGroupBoundary
open Set MeasureTheory ProbabilityTheory
open scoped ENNReal Topology

abbrev Input (q : ℕ) := Letter q × (ℕ → Fin (2 * q - 1))

def allowedEquiv {q : ℕ} (a : Letter q) :
    {b : Letter q // b ≠ inverseLetter a} ≃ Fin (2 * q - 1) :=
  Fintype.equivFinOfCardEq (card_allowed_successors a)

def decode {q : ℕ} (u : Input q) : ℕ → Letter q
  | 0 => u.1
  | n + 1 => ((allowedEquiv (decode u n)).symm (u.2 n)).1

def encodeSteps {q : ℕ} (x : ℕ → Letter q) (hx : x ∈ boundary q) (n : ℕ) :
    Fin (2 * q - 1) := allowedEquiv (x n) ⟨x (n + 1), hx n⟩

theorem decode_mem_boundary {q : ℕ} (u : Input q) : decode u ∈ boundary q := by
  intro n
  exact ((allowedEquiv (decode u n)).symm (u.2 n)).2

theorem decode_encoded {q : ℕ} (x : ℕ → Letter q) (hx : x ∈ boundary q) :
    decode (x 0, encodeSteps x hx) = x := by
  funext n
  induction n with
  | zero => rfl
  | succ n ih =>
    change ((allowedEquiv (decode (x 0, encodeSteps x hx) n)).symm
      (encodeSteps x hx n)).1 = x (n + 1)
    rw [ih]
    simp [encodeSteps]

theorem measurable_decode_coordinate {q : ℕ} (n : ℕ) :
    Measurable (fun u : Input q => decode u n) := by
  induction n with
  | zero => exact measurable_fst
  | succ n ih =>
    have hm : Measurable (fun p : Letter q × Fin (2 * q - 1) =>
        ((allowedEquiv p.1).symm p.2).1) := measurable_of_countable _
    have hp : Measurable (fun u : Input q => (decode u n, u.2 n)) :=
      ih.prodMk ((measurable_pi_apply n).comp measurable_snd)
    change Measurable (fun u : Input q =>
      ((allowedEquiv (decode u n)).symm (u.2 n)).1)
    simpa only [Function.comp_def] using! hm.comp hp

theorem measurable_decode {q : ℕ} : Measurable (decode : Input q → ℕ → Letter q) :=
  Measurable.of_eval measurable_decode_coordinate

theorem decode_prefix_iff {q : ℕ} (u : Input q) (x : ℕ → Letter q)
    (hx : x ∈ boundary q) (n : ℕ) :
    decode u ∈ PiNat.cylinder x (n + 1) ↔
      u.1 = x 0 ∧ u.2 ∈ PiNat.cylinder (encodeSteps x hx) n := by
  constructor
  · intro h
    refine ⟨h 0 (by omega), ?_⟩
    intro i hi
    have hcur := h i (by omega)
    have hnext := h (i + 1) (by omega)
    rw [decode, hcur] at hnext
    have hs : (allowedEquiv (x i)).symm (u.2 i) =
        ⟨x (i + 1), hx i⟩ := Subtype.ext hnext
    have he := congrArg (allowedEquiv (x i)) hs
    simpa [encodeSteps] using he
  · rintro ⟨hfirst, hsteps⟩ i hi
    induction i with
    | zero => exact hfirst
    | succ i ih =>
      have hprev : decode u i = x i := ih (by omega)
      rw [decode, hprev, hsteps i (by omega)]
      simp [encodeSteps]

theorem decode_preimage_cylinder {q : ℕ} (x : ℕ → Letter q)
    (hx : x ∈ boundary q) (n : ℕ) :
    decode ⁻¹' PiNat.cylinder x (n + 1) =
      ({x 0} : Set (Letter q)) ×ˢ PiNat.cylinder (encodeSteps x hx) n := by
  ext u
  exact decode_prefix_iff u x hx n

variable (q : ℕ) [NeZero q] [NeZero (2 * q - 1)]

def inputMeasure : Measure (Input q) :=
  (PMF.uniformOfFintype (Letter q)).toMeasure.prod
    (Measure.infinitePi (fun _ : ℕ => (PMF.uniformOfFintype (Fin (2 * q - 1))).toMeasure))

@[instance]
theorem inputMeasure_isProbabilityMeasure : IsProbabilityMeasure (inputMeasure q) := by
  unfold inputMeasure
  infer_instance

def boundaryMeasure : Measure (ℕ → Letter q) := (inputMeasure q).map decode

@[instance]
theorem boundaryMeasure_isProbabilityMeasure : IsProbabilityMeasure (boundaryMeasure q) := by
  unfold boundaryMeasure
  infer_instance

theorem boundaryMeasure_boundary : boundaryMeasure q (boundary q) = 1 := by
  rw [boundaryMeasure, Measure.map_apply measurable_decode (isClosed_boundary q).measurableSet]
  have heq : (decode : Input q → ℕ → Letter q) ⁻¹' boundary q = univ := by
    ext u
    simp [decode_mem_boundary]
  rw [heq, measure_univ]

omit [NeZero q] in
theorem independent_steps_cylinder (y : ℕ → Fin (2 * q - 1)) (n : ℕ) :
    Measure.infinitePi (fun _ : ℕ =>
      (PMF.uniformOfFintype (Fin (2 * q - 1))).toMeasure) (PiNat.cylinder y n) =
        ((2 * q - 1 : ℕ) : ℝ≥0∞)⁻¹ ^ n := by
  rw [PiNat.cylinder_eq_pi, Measure.infinitePi_pi _ (fun _ _ => measurableSet_singleton _)]
  simp [PMF.uniformOfFintype_apply]

/-- Every nonempty reduced cylinder has the report's exact non-backtracking mass. -/
theorem boundaryMeasure_cylinder_succ (x : ℕ → Letter q)
    (hx : x ∈ boundary q) (n : ℕ) :
    boundaryMeasure q (PiNat.cylinder x (n + 1)) =
      (((2 * q : ℕ) : ℝ≥0∞) * ((2 * q - 1 : ℕ) : ℝ≥0∞) ^ n)⁻¹ := by
  rw [boundaryMeasure, Measure.map_apply measurable_decode
    (PiNat.isOpen_cylinder (fun _ : ℕ => Letter q) x (n + 1)).measurableSet,
    decode_preimage_cylinder x hx n, inputMeasure, Measure.prod_prod,
    independent_steps_cylinder]
  rw [PMF.toMeasure_apply_singleton _ _ (measurableSet_singleton _),
    PMF.uniformOfFintype_apply, card_letter]
  rw [ENNReal.mul_inv (Or.inr (by finiteness)) (Or.inl (by finiteness)),
    ← ENNReal.inv_pow]

theorem boundaryMeasure_cylinder_zero (x : ℕ → Letter q) :
    boundaryMeasure q (PiNat.cylinder x 0) = 1 := by
  rw [PiNat.cylinder_zero, measure_univ]

end

end GRWTSK.Radial.FreeGroupBoundaryMeasure
