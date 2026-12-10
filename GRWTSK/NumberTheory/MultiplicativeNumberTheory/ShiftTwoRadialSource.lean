/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FunctionalAnalysis.QuinticRadialKernel
import GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorCollisions
import GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoUniformAsymptotics
import Mathlib.NumberTheory.ArithmeticFunction.VonMangoldt
import Mathlib.RingTheory.Binomial

/-!
# The original weighted radial arithmetic source

The truncated Mangoldt factor, real-scale binomial window, rounded radial
cutoff, odd centering inventory, and actual Möbius cofactor phase are all
defined here. The source remainder uses the literal ordered port pairs.
Finite source identifications and error transfer do not assert its positive
upper cancellation bound.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoRadialSource

open scoped BigOperators
open Filter
open GRWTSK.Analysis.QuinticRadialKernel
open GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorPorts
open GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorCollisions
open GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoUniformAsymptotics

/-- The original truncated Mangoldt divisor factor. -/
def beta (V n : ℕ) : ℝ :=
  ∑ d ∈ n.divisors.filter (fun d => V < d), ArithmeticFunction.vonMangoldt d

theorem beta_nonneg (V n : ℕ) : 0 ≤ beta V n :=
  Finset.sum_nonneg (fun _ _ => ArithmeticFunction.vonMangoldt_nonneg)

theorem beta_le_log (V n : ℕ) : beta V n ≤ Real.log (n : ℝ) := by
  rw [← ArithmeticFunction.vonMangoldt_sum]
  exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _)
    (fun _ _ _ => ArithmeticFunction.vonMangoldt_nonneg)

def windowDegree (X : ℝ) : ℕ := ⌊Real.log X⌋₊ + 1

def windowWidth (X : ℝ) : ℝ := 8 * X * Real.log (Real.log X) / Real.log X

/-- The numerator is an integer binomial. The denominator is the actual
real binomial at X; X is not silently rounded to a natural number. -/
def radialWindow (X : ℝ) (t : ℕ) : ℝ :=
  if X - windowWidth X < (t : ℝ) ∧ (t : ℝ) ≤ X then
    Real.exp (-(t : ℝ) / X) *
      ((Nat.choose t (windowDegree X) : ℝ) / Ring.choose X (windowDegree X))
  else 0

theorem radialWindow_eq_real_binomial (X : ℝ) (t : ℕ) :
    radialWindow X t =
      if X - windowWidth X < (t : ℝ) ∧ (t : ℝ) ≤ X then
        Real.exp (-(t : ℝ) / X) *
          (Ring.choose (t : ℝ) (windowDegree X) / Ring.choose X (windowDegree X))
      else 0 := by
  simp only [radialWindow, Ring.choose_natCast]

theorem radialWindow_support {X : ℝ} {t : ℕ} (ht : radialWindow X t ≠ 0) :
    X - windowWidth X < (t : ℝ) ∧ (t : ℝ) ≤ X := by
  by_contra h
  simp [radialWindow, h] at ht

def sourceWeight (X : ℝ) (V : ℕ) (j : ℕ × ℕ) : ℝ :=
  beta V j.2 * radialWindow X (j.1 * j.2)

def sourceMask (X : ℝ) (V : ℕ) (I : Finset (ℕ × ℕ)) : Finset (ℕ × ℕ) :=
  activePairMask I (sourceWeight X V)

/-- Pruning only zero original coefficients proves the actual radial support. -/
theorem sourceMask_support (X : ℝ) (V : ℕ) (I : Finset (ℕ × ℕ))
    {j : ℕ × ℕ} (hj : j ∈ sourceMask X V I) :
    j ∈ I ∧ X - windowWidth X < (j.1 * j.2 : ℕ) ∧ (j.1 * j.2 : ℝ) ≤ X := by
  obtain ⟨hi, hnonzero⟩ := Finset.mem_filter.mp hj
  have hw : radialWindow X (j.1 * j.2) ≠ 0 := by
    intro hz
    exact hnonzero (by simp [sourceWeight, hz])
  have hs := radialWindow_support hw
  exact ⟨hi, hs.1, by simpa only [Nat.cast_mul] using hs.2⟩

def divisorCutoff (X : ℝ) : ℕ := ⌊sourceCutoff X⌋₊

def kernelCoefficient (X : ℝ) (d : ℕ) : ℝ :=
  response (radialMesh X) (Real.log (sourceRadius X : ℝ) - Real.log (d : ℝ))

def centering (X : ℝ) : ℝ :=
  ∑ d ∈ (Finset.Icc 1 (divisorCutoff X)).filter Odd,
    (ArithmeticFunction.moebius d : ℝ) / (Nat.totient d : ℝ) * kernelCoefficient X d

def divisorCoefficient (X : ℝ) (d : ℕ) : ℝ :=
  kernelCoefficient X d - if d = 1 then centering X else 0

theorem divisorCoefficient_one (X : ℝ) :
    divisorCoefficient X 1 = kernelCoefficient X 1 - centering X := by
  simp [divisorCoefficient]

theorem divisorCoefficient_of_ne_one (X : ℝ) {d : ℕ} (hd : d ≠ 1) :
    divisorCoefficient X d = kernelCoefficient X d := by
  simp [divisorCoefficient, hd]

/-- The exceptional divisor-one coefficient reconstructs exactly one copy
of the original center for each shifted argument. -/
theorem divisor_centering_identity (X : ℝ) (v : ℕ) (hD : 1 ≤ divisorCutoff X) :
    (∑ d ∈ (Finset.Icc 1 (divisorCutoff X)).filter (fun d => d ∣ v),
      (ArithmeticFunction.moebius d : ℝ) * divisorCoefficient X d) =
    (∑ d ∈ (Finset.Icc 1 (divisorCutoff X)).filter (fun d => d ∣ v),
      (ArithmeticFunction.moebius d : ℝ) * kernelCoefficient X d) - centering X := by
  have hone : 1 ∈ (Finset.Icc 1 (divisorCutoff X)).filter (fun d => d ∣ v) := by
    simp [hD]
  simp_rw [divisorCoefficient, mul_sub, Finset.sum_sub_distrib]
  simp [mul_ite, hone]

theorem kernelCoefficient_error (X : ℝ) (hX : 1 < X) (d : ℕ) :
    0 ≤ kernelCoefficient X d -
      max (Real.log (sourceRadius X : ℝ) - Real.log (d : ℝ)) 0 ∧
    kernelCoefficient X d -
      max (Real.log (sourceRadius X : ℝ) - Real.log (d : ℝ)) 0 ≤ 7 * radialMesh X / 30 :=
  response_error_bound _ _ (radialMesh_pos hX)

def sourceEnergy (X M : ℝ) (V : ℕ) (I : Finset (ℕ × ℕ)) : ℝ :=
  rowEnergy M (sourceMask X V I) (divisorCutoff X)
    (sourceWeight X V) (divisorCoefficient X)

/-- The required source remainder has the original weights and a literal
ordered-pair predicate, through the existing finite definition. -/
def sourceRemainder (X M : ℝ) (V : ℕ) (I : Finset (ℕ × ℕ)) : ℝ :=
  signedRemainder M (sourceMask X V I) (divisorCutoff X)
    (sourceWeight X V) (divisorCoefficient X)

theorem sourceEnergy_nonneg (X M : ℝ) (V : ℕ) (I : Finset (ℕ × ℕ)) (hM : 0 ≤ M) :
    0 ≤ sourceEnergy X M V I := rowEnergy_nonneg _ _ _ _ _ hM

/-- Exact return to the original shifted Möbius divisor source in each row.
All three source-specific weight functions are instantiated, not supplied. -/
theorem source_row_divisor_identity (X : ℝ) (V m : ℕ) (I : Finset (ℕ × ℕ)) :
    rowSum (sourceMask X V I) (divisorCutoff X) m
      (sourceWeight X V) (divisorCoefficient X) =
    ∑ x ∈ (divisorLabels (sourceMask X V I) (divisorCutoff X)).filter
        (fun x => x.1.1 = m),
      sourceWeight X V x.1 * divisorCoefficient X x.2 *
        ((ArithmeticFunction.moebius (x.1.1 * x.1.2 + 2) *
          ArithmeticFunction.moebius x.2 : ℤ) : ℝ) :=
  rowSum_eq_divisor_source _ _ _ _ _

theorem source_exact_decomposition (X M : ℝ) (V : ℕ) (I : Finset (ℕ × ℕ)) :
    sourceEnergy X M V I =
      cofactorCollision M (sourceMask X V I) (divisorCutoff X)
        (sourceWeight X V) (divisorCoefficient X) +
      sameNCollision M (sourceMask X V I) (divisorCutoff X)
        (sourceWeight X V) (divisorCoefficient X) + sourceRemainder X M V I :=
  exact_energy_decomposition _ _ _ _ _

/-- Source-specific finite collision theorem. Only the displayed elementary
coefficient and fiber bounds remain hypotheses; the actual source is fixed. -/
theorem source_collision_bound (X M K B A A₀ : ℝ) (V : ℕ) (I : Finset (ℕ × ℕ))
    (hM : 0 ≤ M) (hK : 0 ≤ K) (hB : 0 ≤ B) (hA : 0 ≤ A) (hA₀ : 0 ≤ A₀)
    (hcard : ∀ j ∈ (ports (sourceMask X V I) (divisorCutoff X)).image cofactorKey,
      (((ports (sourceMask X V I) (divisorCutoff X)).filter
        (fun p => cofactorKey p = j)).card : ℝ) ≤ K)
    (hb : ∀ j ∈ sourceMask X V I, |sourceWeight X V j| ≤ B)
    (ha₁ : |divisorCoefficient X 1| ≤ A₀)
    (ha : ∀ d, 1 < d → d ≤ divisorCutoff X → |divisorCoefficient X d| ≤ A) :
    |sourceEnergy X M V I - sourceRemainder X M V I| ≤
      finiteCollisionBudget M K B A A₀ (sourceMask X V I) :=
  energy_sub_remainder_le_finite_budget _ _ _ _ _ _ _ _ _
    hM hK hB hA hA₀ hcard hb ha₁ ha

/-- Independent elementary size suppliers for the actual source. There is
no signed remainder or small row-energy premise in this structure. -/
structure SourceBounds (C X M : ℝ) (V : ℕ) (I : Finset (ℕ × ℕ)) : Prop where
  row_pos : 0 < M
  odd_rows : ∀ j ∈ sourceMask X V I, Odd j.1
  row_lower : ∀ j ∈ sourceMask X V I, M ≤ (j.1 : ℝ)
  weight_bound : ∀ j ∈ sourceMask X V I, |sourceWeight X V j| ≤ C * Real.log X
  center_bound : |divisorCoefficient X 1| ≤ C * (Real.log X) ^ 2
  coefficient_bound : ∀ d, 1 < d → d ≤ divisorCutoff X →
    |divisorCoefficient X d| ≤ C * Real.log X
  moment_one : shiftedDivisorMoment1 (sourceMask X V I) ≤ C * X * (Real.log X) ^ 3
  moment_two : shiftedDivisorMoment2 (sourceMask X V I) ≤ C * X * (Real.log X) ^ 7
  pair_count : ((sourceMask X V I).card : ℝ) ≤ C * X

/-- The actual source obtains its logarithmic collision estimate from the
displayed elementary suppliers, with no abstract collision premise. -/
theorem source_collision_from_bounds (C X M : ℝ) (V : ℕ) (I : Finset (ℕ × ℕ))
    (hC : 0 ≤ C) (hX : 0 ≤ X) (hL : 1 ≤ Real.log X)
    (hs : SourceBounds C X M V I) :
    |sourceEnergy X M V I - sourceRemainder X M V I| ≤
      4 * C ^ 5 * collision X M (divisorCutoff X) :=
  energy_sub_remainder_le_logarithmic_budget X (Real.log X) C M
    (sourceMask X V I) (divisorCutoff X) (sourceWeight X V) (divisorCoefficient X)
    hX hL hC hs.row_pos hs.odd_rows hs.row_lower hs.weight_bound hs.center_bound
    hs.coefficient_bound hs.moment_one hs.moment_two hs.pair_count

theorem source_collision_le_real_cutoff (C X M : ℝ) (V : ℕ)
    (I : Finset (ℕ × ℕ)) (hC : 0 ≤ C) (hX : 0 ≤ X) (hL : 1 ≤ Real.log X)
    (hs : SourceBounds C X M V I) :
    |sourceEnergy X M V I - sourceRemainder X M V I| ≤
      4 * C ^ 5 * collision X M (sourceCutoff X) := by
  apply (source_collision_from_bounds C X M V I hC hX hL hs).trans
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  have hD : (divisorCutoff X : ℝ) ≤ sourceCutoff X :=
    Nat.floor_le (sourceCutoff_nonneg X)
  have hlog : 0 ≤ Real.log X := le_trans zero_le_one hL
  unfold collision
  gcongr

/-- The true rounded cutoff supplies a uniform error scale independently
of the third bookkeeping parameter of each block. -/
theorem source_cutoff_collision_uniformSmall {C : ℝ} (hC : 0 ≤ C) (a : ℕ) :
    UniformSmall C (fun X p => collision X p.M (sourceCutoff X)) (logScale a) := by
  intro ε hε
  filter_upwards [source_collision_eventually_small hC hε a, eventually_large_log]
    with X hsmall hlarge
  intro p hp
  rw [abs_of_nonneg (collision_nonneg hlarge.1 hp.m_nonneg (sourceCutoff_nonneg X))]
  exact hsmall p.M hp.m_upper

/-- Common-threshold little-o for the literal weighted arithmetic source.
The coefficient and moment suppliers are exposed in `SourceBounds`; neither
the error estimate nor cancellation of the retained remainder is assumed. -/
theorem source_difference_uniformSmall {C A : ℝ} (hC : 0 ≤ C) (hA : 0 ≤ A)
    (V : ℝ → Block → ℕ) (I : ℝ → Block → Finset (ℕ × ℕ)) (a : ℕ)
    (hs : ∀ᶠ X in atTop, ∀ p, Admissible C X p → SourceBounds A X p.M (V X p) (I X p)) :
    UniformSmall C
      (fun X p => sourceEnergy X p.M (V X p) (I X p) -
        sourceRemainder X p.M (V X p) (I X p)) (logScale a) := by
  have hw : ∀ᶠ X : ℝ in atTop, 0 ≤ logScale a X := by
    filter_upwards [eventually_gt_atTop (1 : ℝ)] with X hX
    exact (logScale_pos hX a).le
  apply uniformSmall_of_domination (K := 4 * A ^ 5) (by positivity) hw
    (source_cutoff_collision_uniformSmall hC a)
  filter_upwards [hs, eventually_large_log] with X hbounds hlarge
  intro p hp
  rw [abs_of_nonneg (collision_nonneg hlarge.1 hp.m_nonneg (sourceCutoff_nonneg X))]
  exact source_collision_le_real_cutoff A X p.M (V X p) (I X p) hA
    (le_trans zero_le_one hlarge.1) hlarge.2 (hbounds p hp)

theorem source_uniform_equivalence_from_bounds {C A : ℝ} (hC : 0 ≤ C) (hA : 0 ≤ A)
    (V : ℝ → Block → ℕ) (I : ℝ → Block → Finset (ℕ × ℕ))
    (hs : ∀ᶠ X in atTop, ∀ p, Admissible C X p → SourceBounds A X p.M (V X p) (I X p)) :
    UniformBound C (fun X p => sourceRemainder X p.M (V X p) (I X p)) (logScale 10) ↔
    UniformBound C (fun X p => sourceEnergy X p.M (V X p) (I X p)) (logScale 10) :=
  (uniformBound_iff_of_uniformSmall_sub (source_difference_uniformSmall hC hA V I 10 hs)).symm

theorem source_lower_from_bounds {C A : ℝ} (hC : 0 ≤ C) (hA : 0 ≤ A)
    (V : ℝ → Block → ℕ) (I : ℝ → Block → Finset (ℕ × ℕ)) (a : ℕ)
    (hs : ∀ᶠ X in atTop, ∀ p, Admissible C X p → SourceBounds A X p.M (V X p) (I X p)) :
    ∀ ε : ℝ, 0 < ε → ∀ᶠ X in atTop, ∀ p, Admissible C X p →
      -(ε * logScale a X) ≤ sourceRemainder X p.M (V X p) (I X p) := by
  intro ε hε
  filter_upwards [source_difference_uniformSmall hC hA V I a hs ε hε] with X herr
  intro p hp
  have he := sourceEnergy_nonneg X p.M (V X p) (I X p) hp.m_nonneg
  have hb := (abs_le.mp (herr p hp)).2
  linarith

/-- The actual source family enters the uniform theorem without replacing
its remainder by an unrelated symbolic function. The finite arithmetic error
estimate is explicit and independently required. -/
theorem source_uniform_equivalence {C K : ℝ} (hC : 0 ≤ C) (hK : 0 ≤ K)
    (V : ℝ → Block → ℕ) (I : ℝ → Block → Finset (ℕ × ℕ))
    (hcollision : ∀ᶠ X in atTop, ∀ p, Admissible C X p →
      |sourceEnergy X p.M (V X p) (I X p) - sourceRemainder X p.M (V X p) (I X p)| ≤
        K * collision X p.M p.D) :
    UniformBound C (fun X p => sourceRemainder X p.M (V X p) (I X p)) (logScale 10) ↔
    UniformBound C (fun X p => sourceEnergy X p.M (V X p) (I X p)) (logScale 10) :=
  (uniformBound_iff_of_uniformSmall_sub
    (collision_difference_uniformSmall hC hK 10 hcollision)).symm

/-- Only the lower direction follows from positivity and the error budget. -/
theorem source_uniform_lower {C K : ℝ} (hC : 0 ≤ C) (hK : 0 ≤ K)
    (V : ℝ → Block → ℕ) (I : ℝ → Block → Finset (ℕ × ℕ)) (a : ℕ)
    (hcollision : ∀ᶠ X in atTop, ∀ p, Admissible C X p →
      |sourceEnergy X p.M (V X p) (I X p) - sourceRemainder X p.M (V X p) (I X p)| ≤
        K * collision X p.M p.D) :
    ∀ ε : ℝ, 0 < ε → ∀ᶠ X in atTop, ∀ p, Admissible C X p →
      -(ε * logScale a X) ≤ sourceRemainder X p.M (V X p) (I X p) := by
  apply remainder_eventually_lower hC hK a _ hcollision
  exact Filter.Eventually.of_forall (fun X p hp => sourceEnergy_nonneg _ _ _ _ hp.m_nonneg)

end GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoRadialSource
