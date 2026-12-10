/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoRadialSource
import Mathlib

/-!
# The reduced shift-two arithmetic dispersion problem

Local research statement, 2026-12-10, issue #1884; consumers #1874 and #1876.
The inherited radial source fixes R, h, D, the binomial window, beta and the
actual Möbius weights. Here the complete dyadic mask is fixed, the exceptional
sectors and CRT fibers are defined, and the finite return to the twin-prime
witness problem is made explicit.

SOURCE_CANDIDATE. Elaboration, transitive axiom audit, fresh kernel replay:
NOT_RUN. Analytic estimates are separate propositions, not declarations of
axioms or admitted proofs. No signed dispersion or twin-prime theorem is
claimed unconditionally.
-/

set_option autoImplicit false

noncomputable section

namespace GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoArithmeticCore

open scoped BigOperators
open Classical
open GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorPorts
open GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorCollisions
open GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoRadialSource
open GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoUniformAsymptotics

abbrev BlockLabel := ℕ × ℕ
abbrev PairLabel := PortLabel × PortLabel
abbrev CRTKey := (ℕ × ℕ) × (ℕ × ℕ)

def L (X : ℕ) : ℝ := Real.log (X : ℝ)

def vaughanCut (X : ℕ) : ℕ := ⌊(X : ℝ) ^ (1 / 10 : ℝ)⌋₊

/-- Complete interval mask, not a sign-selected subset. -/
def blockMask (X : ℕ) (b : BlockLabel) : Finset (ℕ × ℕ) := by
  classical
  exact ((Finset.Ico b.1 (2 * b.1)) ×ˢ (Finset.Ico b.2 (2 * b.2))).filter
    (fun j => vaughanCut X < j.1 ∧ vaughanCut X < j.2 ∧
      Odd j.1 ∧ Odd j.2 ∧
      (X : ℝ) - windowWidth X < ((j.1 * j.2 : ℕ) : ℝ) ∧ j.1 * j.2 ≤ X)

def dyadicValues (X : ℕ) : Finset ℕ :=
  (Finset.range (Nat.log2 X + 1)).image (fun k => 2 ^ k)

def blocks (X : ℕ) : Finset BlockLabel := by
  classical
  exact ((dyadicValues X) ×ˢ (dyadicValues X)).filter
    (fun b => (blockMask X b).Nonempty)

theorem block_mem_odd {X : ℕ} {b : BlockLabel} {j : ℕ × ℕ}
    (hj : j ∈ blockMask X b) : Odd j.1 ∧ Odd j.2 := by
  have h := (Finset.mem_filter.mp hj).2
  exact ⟨h.2.2.1, h.2.2.2.1⟩

theorem block_row_pos {X : ℕ} {b : BlockLabel} (hb : b ∈ blocks X) :
    0 < b.1 := by
  have h := (Finset.mem_product.mp (Finset.mem_filter.mp hb).1).1
  obtain ⟨k, _, hk⟩ := Finset.mem_image.mp h
  rw [← hk]
  positivity

def blockPorts (X : ℕ) (b : BlockLabel) : Finset PortLabel :=
  ports (blockMask X b) (ShiftTwoRadialSource.divisorCutoff X)

def weight (X : ℕ) : PortLabel → ℝ :=
  signedPortWeight (sourceWeight X (vaughanCut X)) (divisorCoefficient X)

def genuinePairs (I : Finset (ℕ × ℕ)) (D : ℕ) : Finset PairLabel := by
  classical
  exact ((ports I D) ×ˢ (ports I D)).filter
    (fun pq => row pq.1 = row pq.2 ∧ nLabel pq.1 ≠ nLabel pq.2 ∧ pq.1.2 ≠ pq.2.2)

def pairSpace (X : ℕ) (b : BlockLabel) : Finset PairLabel :=
  genuinePairs (blockMask X b) (ShiftTwoRadialSource.divisorCutoff X)

def pairWeight (X : ℕ) (pq : PairLabel) : ℝ := weight X pq.1 * weight X pq.2

def pairSum (X : ℕ) (b : BlockLabel) (s : Finset PairLabel) : ℝ :=
  (b.1 : ℝ) * ∑ pq ∈ s, pairWeight X pq

def remainder (X : ℕ) (b : BlockLabel) : ℝ := pairSum X b (pairSpace X b)

theorem remainder_eq_signedRemainder (X : ℕ) (b : BlockLabel) :
    remainder X b =
      signedRemainder b.1 (blockMask X b) (ShiftTwoRadialSource.divisorCutoff X)
        (sourceWeight X (vaughanCut X)) (divisorCoefficient X) := rfl

/-- Zero weights are pruned only for the value of a sum, never for defining
the original CRT fiber cardinalities. -/
theorem port_mem_iff {I : Finset (ℕ × ℕ)} {D : ℕ} {p : PortLabel} :
    p ∈ ports I D ↔ p.1 ∈ admissibleLabels I D ∧ p.2 = cofactor p.1 := by
  constructor
  · intro hp
    obtain ⟨x, hx, rfl⟩ := Finset.mem_image.mp hp
    exact ⟨hx, rfl⟩
  · rintro ⟨hx, hu⟩
    exact Finset.mem_image.mpr ⟨p.1, hx, Prod.ext rfl hu.symm⟩

theorem active_port_mem_iff (X : ℕ) (b : BlockLabel) (D : ℕ) (p : PortLabel) :
    p ∈ ports (sourceMask X (vaughanCut X) (blockMask X b)) D ↔
      p ∈ ports (blockMask X b) D ∧ sourceWeight X (vaughanCut X) p.1.1 ≠ 0 := by
  simp only [port_mem_iff, admissibleLabels, divisorLabels, Finset.mem_filter,
    Finset.mem_product, sourceMask, activePairMask]
  tauto

theorem active_pair_mem_iff (X : ℕ) (b : BlockLabel) (D : ℕ) (pq : PairLabel) :
    pq ∈ genuinePairs (sourceMask X (vaughanCut X) (blockMask X b)) D ↔
      pq ∈ genuinePairs (blockMask X b) D ∧
      sourceWeight X (vaughanCut X) pq.1.1.1 ≠ 0 ∧
      sourceWeight X (vaughanCut X) pq.2.1.1 ≠ 0 := by
  simp only [genuinePairs, Finset.mem_filter, Finset.mem_product, active_port_mem_iff]
  tauto

theorem active_sum_eq_full (X : ℕ) (b : BlockLabel) :
    sourceRemainder X b.1 (vaughanCut X) (blockMask X b) = remainder X b := by
  change (b.1 : ℝ) * (∑ pq ∈ genuinePairs
      (sourceMask X (vaughanCut X) (blockMask X b))
      (ShiftTwoRadialSource.divisorCutoff X), pairWeight X pq) =
    (b.1 : ℝ) * (∑ pq ∈ pairSpace X b, pairWeight X pq)
  congr 1
  apply Finset.sum_subset
  · intro pq hpq
    exact ((active_pair_mem_iff X b _ pq).mp hpq).1
  · intro pq hpq hnot
    by_cases h₁ : sourceWeight X (vaughanCut X) pq.1.1.1 = 0
    · simp [pairWeight, weight, signedPortWeight, portCoefficient, pairKey, h₁]
    · have h₂ : sourceWeight X (vaughanCut X) pq.2.1.1 = 0 := by
        by_contra hn
        exact hnot ((active_pair_mem_iff X b _ pq).mpr ⟨hpq, h₁, hn⟩)
      simp [pairWeight, weight, signedPortWeight, portCoefficient, pairKey, h₂]

def commonDivisor (pq : PairLabel) : ℕ := Nat.gcd pq.1.1.2 pq.2.1.2

def commonPeriod (pq : PairLabel) : ℕ := Nat.lcm pq.1.1.2 pq.2.1.2

def pairDet (pq : PairLabel) : ℤ :=
  affineDet (cofactorSlope (nLabel pq.1) (commonPeriod pq) pq.1.1.2) pq.1.2
    (cofactorSlope (nLabel pq.2) (commonPeriod pq) pq.2.1.2) pq.2.2

/-- The determinant is the actual arithmetic determinant, not a new
independent coordinate. -/
theorem pairDet_identity {I : Finset (ℕ × ℕ)} {D : ℕ} {pq : PairLabel}
    (hpq : pq ∈ genuinePairs I D) :
    (commonDivisor pq : ℤ) * pairDet pq =
      2 * ((nLabel pq.1 : ℤ) - nLabel pq.2) := by
  obtain ⟨hmem, hrow, _, _⟩ := Finset.mem_filter.mp hpq
  obtain ⟨hp, hq⟩ := Finset.mem_product.mp hmem
  have h₁ : pq.1.1.2 * pq.1.2 = row pq.1 * nLabel pq.1 + 2 :=
    (mem_ports_properties hp).2.2.2.1
  have h₂ : pq.2.1.2 * pq.2.2 = row pq.2 * nLabel pq.2 + 2 :=
    (mem_ports_properties hq).2.2.2.1
  rw [← hrow] at h₂
  exact cofactor_pair_affine_det (row pq.1) (nLabel pq.1) (nLabel pq.2)
    pq.1.1.2 pq.2.1.2 pq.1.2 pq.2.2 h₁ h₂

theorem pairDet_nonzero {I : Finset (ℕ × ℕ)} {D : ℕ} {pq : PairLabel}
    (hpq : pq ∈ genuinePairs I D) : pairDet pq ≠ 0 := by
  have h := pairDet_identity hpq
  have hn := (Finset.mem_filter.mp hpq).2.2.1
  exact affine_det_ne_zero h (by exact_mod_cast hn)

def smallGcd (X : ℕ) (pq : PairLabel) : Prop :=
  (commonDivisor pq : ℝ) ≤ L X ^ 32

/-- Use the cleared-denominator form of the absolute determinant threshold.
The gcd is positive on genuine pairs. -/
def largeDet (X : ℕ) (pq : PairLabel) : Prop :=
  (X : ℝ) ^ (1 / 20 : ℝ) * (commonDivisor pq : ℝ) <
    2 * |(nLabel pq.1 : ℝ) - nLabel pq.2|

theorem largeDet_iff_actual {X : ℕ} {I : Finset (ℕ × ℕ)} {D : ℕ} {pq : PairLabel}
    (hpq : pq ∈ genuinePairs I D) :
    largeDet X pq ↔ (X : ℝ) ^ (1 / 20 : ℝ) < |(pairDet pq : ℝ)| := by
  have hd := (mem_ports_properties (Finset.mem_product.mp
    (Finset.mem_filter.mp hpq).1).1).2.1
  have hgN : 0 < commonDivisor pq := by
    unfold commonDivisor
    exact Nat.pos_of_ne_zero (Nat.gcd_ne_zero_left (by omega))
  have hg : (0 : ℝ) < commonDivisor pq := by exact_mod_cast hgN
  have hdet : (commonDivisor pq : ℝ) * (pairDet pq : ℝ) =
      2 * ((nLabel pq.1 : ℝ) - nLabel pq.2) := by
    exact_mod_cast pairDet_identity hpq
  have habs := congrArg abs hdet
  rw [abs_mul, abs_of_pos hg, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)] at habs
  unfold largeDet
  rw [← habs, mul_comm (commonDivisor pq : ℝ)]
  exact mul_lt_mul_right hg

def smallGcdPairs (X : ℕ) (b : BlockLabel) : Finset PairLabel := by
  classical
  exact (pairSpace X b).filter (smallGcd X)

def largeGcdPairs (X : ℕ) (b : BlockLabel) : Finset PairLabel := by
  classical
  exact (pairSpace X b).filter (fun pq => ¬ smallGcd X pq)

def corePairs (X : ℕ) (b : BlockLabel) : Finset PairLabel := by
  classical
  exact (smallGcdPairs X b).filter (largeDet X)

def smallDetPairs (X : ℕ) (b : BlockLabel) : Finset PairLabel := by
  classical
  exact (smallGcdPairs X b).filter (fun pq => ¬ largeDet X pq)

def coreRemainder (X : ℕ) (b : BlockLabel) : ℝ := pairSum X b (corePairs X b)

def largeGcdRemainder (X : ℕ) (b : BlockLabel) : ℝ := pairSum X b (largeGcdPairs X b)

def smallDetRemainder (X : ℕ) (b : BlockLabel) : ℝ := pairSum X b (smallDetPairs X b)

private theorem sum_partition {α : Type*} (s : Finset α) (P : α → Prop)
    [DecidablePred P] (f : α → ℝ) :
    (∑ x ∈ s, f x) = (∑ x ∈ s.filter P, f x) + (∑ x ∈ s.filter (fun x => ¬ P x), f x) := by
  rw [Finset.sum_filter, Finset.sum_filter, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro x _
  by_cases hx : P x <;> simp [hx]

theorem remainder_partition (X : ℕ) (b : BlockLabel) :
    remainder X b = coreRemainder X b + smallDetRemainder X b + largeGcdRemainder X b := by
  classical
  have h₁ := sum_partition (pairSpace X b) (smallGcd X) (pairWeight X)
  have h₂ := sum_partition (smallGcdPairs X b) (largeDet X) (pairWeight X)
  change (∑ pq ∈ pairSpace X b, pairWeight X pq) =
    (∑ pq ∈ smallGcdPairs X b, pairWeight X pq) +
    (∑ pq ∈ largeGcdPairs X b, pairWeight X pq) at h₁
  change (∑ pq ∈ smallGcdPairs X b, pairWeight X pq) =
    (∑ pq ∈ corePairs X b, pairWeight X pq) +
    (∑ pq ∈ smallDetPairs X b, pairWeight X pq) at h₂
  unfold remainder coreRemainder smallDetRemainder largeGcdRemainder pairSum
  rw [h₁, h₂]
  ring

theorem discarded_abs_bound (X : ℕ) (b : BlockLabel) :
    |remainder X b - coreRemainder X b| ≤
      |smallDetRemainder X b| + |largeGcdRemainder X b| := by
  have h : remainder X b - coreRemainder X b =
      smallDetRemainder X b + largeGcdRemainder X b := by
    linarith [remainder_partition X b]
  rw [h]
  exact abs_add_le _ _

def crtKey (pq : PairLabel) : CRTKey :=
  ((nLabel pq.1, nLabel pq.2), (pq.1.1.2, pq.2.1.2))

def crtKeys (X : ℕ) (b : BlockLabel) : Finset CRTKey :=
  (corePairs X b).image crtKey

def crtFiber (X : ℕ) (b : BlockLabel) (θ : CRTKey) : Finset PairLabel :=
  (corePairs X b).filter (fun pq => crtKey pq = θ)

def crtFiberValue (X : ℕ) (b : BlockLabel) (θ : CRTKey) : ℝ :=
  fiberSum (corePairs X b) crtKey (pairWeight X) θ

theorem core_crt_reassembly (X : ℕ) (b : BlockLabel) :
    coreRemainder X b = (b.1 : ℝ) * ∑ θ ∈ crtKeys X b, crtFiberValue X b θ := by
  unfold coreRemainder pairSum crtFiberValue
  rw [sum_fiberSum_eq (corePairs X b) (crtKeys X b) crtKey (pairWeight X)]
  intro p hp
  exact Finset.mem_image_of_mem crtKey hp

/-- All genuine pairs in a fiber have unique cofactors once their row is
fixed. This is independent of their Möbius signs and weights. -/
theorem port_eq_of_row_column_divisor {I : Finset (ℕ × ℕ)} {D : ℕ}
    {p q : PortLabel} (hp : p ∈ ports I D) (hq : q ∈ ports I D)
    (hm : row p = row q) (hn : nLabel p = nLabel q) (hd : p.1.2 = q.1.2) :
    p = q := by
  have hl : p.1 = q.1 := Prod.ext (Prod.ext hm hn) hd
  exact Prod.ext hl (by rw [(port_mem_iff.mp hp).2, (port_mem_iff.mp hq).2, hl])

def shortKeys (X : ℕ) (b : BlockLabel) (T : ℕ) : Finset CRTKey :=
  (crtKeys X b).filter (fun θ => (crtFiber X b θ).card ≤ T)

def longKeys (X : ℕ) (b : BlockLabel) (T : ℕ) : Finset CRTKey :=
  (crtKeys X b).filter (fun θ => ¬ (crtFiber X b θ).card ≤ T)

def shortRemainder (X : ℕ) (b : BlockLabel) (T : ℕ) : ℝ :=
  (b.1 : ℝ) * ∑ θ ∈ shortKeys X b T, crtFiberValue X b θ

def longRemainder (X : ℕ) (b : BlockLabel) (T : ℕ) : ℝ :=
  (b.1 : ℝ) * ∑ θ ∈ longKeys X b T, crtFiberValue X b θ

theorem short_long_partition (X : ℕ) (b : BlockLabel) (T : ℕ) :
    coreRemainder X b = shortRemainder X b T + longRemainder X b T := by
  rw [core_crt_reassembly]
  unfold shortRemainder longRemainder shortKeys longKeys
  rw [sum_partition (crtKeys X b) (fun θ => (crtFiber X b θ).card ≤ T)
    (crtFiberValue X b)]
  ring

/-! ## Explicit open arithmetic estimates, with uniform quantifier order -/

def Equation38 : Prop :=
  ∃ C : ℝ, 0 < C ∧ ∃ X₀ : ℕ, ∀ X ≥ X₀, ∀ b ∈ blocks X,
    |remainder X b| ≤ C * (X : ℝ)^2 / L X ^ 10

def UniformCoreDispersion : Prop :=
  ∃ ε : ℝ, 0 < ε ∧ ∃ C : ℝ, 0 < C ∧ ∃ X₀ : ℕ, ∀ X ≥ X₀, ∀ b ∈ blocks X,
    |coreRemainder X b| ≤ C * (X : ℝ)^2 / (L X) ^ (4 + ε)

def SmallDetEstimate : Prop :=
  ∃ C : ℝ, 0 < C ∧ ∃ X₀ : ℕ, ∀ X ≥ X₀, ∀ b ∈ blocks X,
    |smallDetRemainder X b| ≤ C * (X : ℝ) ^ (39 / 20 : ℝ) * L X ^ 19

def LargeGcdEstimate : Prop :=
  ∃ C : ℝ, 0 < C ∧ ∃ X₀ : ℕ, ∀ X ≥ X₀, ∀ b ∈ blocks X,
    |largeGcdRemainder X b| ≤ C * (X : ℝ)^2 / L X ^ 13

def coreRootSum (X : ℕ) : ℝ :=
  ∑ b ∈ blocks X, Real.sqrt (max (coreRemainder X b) 0)

def normalization (X : ℕ) : ℝ := L X / X

def gamma (X : ℕ) : ℝ := normalization X * coreRootSum X

theorem coreRootSum_le_uniform (X : ℕ) (q : ℝ) (hq : 0 ≤ q)
    (h : ∀ b ∈ blocks X, coreRemainder X b ≤ q ^ 2) :
    coreRootSum X ≤ ((blocks X).card : ℝ) * q := by
  unfold coreRootSum
  calc
    _ ≤ ∑ b ∈ blocks X, q := by
      apply Finset.sum_le_sum
      intro b hb
      have hb' : max (coreRemainder X b) 0 ≤ q ^ 2 :=
        max_le (h b hb) (sq_nonneg q)
      calc
        _ ≤ Real.sqrt (q ^ 2) := Real.sqrt_le_sqrt hb'
        _ = q := by rw [Real.sqrt_sq hq]
    _ = _ := by simp

/-! ## Literal weighted prime observables and finite return -/

def muR (n : ℕ) : ℝ := (ArithmeticFunction.moebius n : ℝ)

def sharpLambda (A : ℝ) (v : ℕ) : ℝ := by
  classical
  exact ∑ d ∈ v.divisors.filter (fun d => (d : ℝ) ≤ A),
    muR d * Real.log (A / d)

def sharpCenter (X : ℕ) : ℝ :=
  ∑ d ∈ (Finset.Icc 1 (sourceRadius X)).filter Odd,
    muR d / (Nat.totient d : ℝ) * Real.log ((sourceRadius X : ℝ) / d)

def windowMass (X : ℕ) : ℝ :=
  ∑ t ∈ Finset.Icc 1 X, radialWindow X t

def signedU (X : ℕ) : ℝ :=
  ∑ t ∈ Finset.Icc 1 X,
    ArithmeticFunction.vonMangoldt t * radialWindow X t * muR (t + 2)

def shiftedSquarefreeMass (X : ℕ) : ℝ :=
  ∑ t ∈ Finset.Icc 1 X,
    ArithmeticFunction.vonMangoldt t * radialWindow X t * muR (t + 2)^2

def signedSource (X : ℕ) : ℝ :=
  ∑ t ∈ Finset.Icc 1 X,
    ArithmeticFunction.vonMangoldt t * radialWindow X t * muR (t + 2) *
      (sharpLambda (sourceRadius X) (t + 2) - sharpCenter X)

def complementaryMain (X : ℕ) : ℝ :=
  ∑ t ∈ Finset.Icc 1 X,
    ArithmeticFunction.vonMangoldt t * radialWindow X t * muR (t + 2)^2 *
      sharpLambda (((t + 2 : ℕ) : ℝ) / sourceRadius X) (t + 2)

def weightedTwinCount (X : ℕ) : ℝ :=
  ∑ p ∈ (Finset.Icc 1 X).filter (fun p => Nat.Prime p ∧ Nat.Prime (p + 2)),
    Real.log p * Real.log ((p + 2 : ℕ) : ℝ) * radialWindow X p

def primePowerError (X : ℕ) : ℝ :=
  ∑ t ∈ (Finset.Icc 1 X).filter (fun t => ¬ Nat.Prime t),
    ArithmeticFunction.vonMangoldt t * radialWindow X t *
      muR (t + 2)^2 * ArithmeticFunction.vonMangoldt (t + 2)

/-- Exact arithmetic identity, to be supplied by the complementary divisor
and proper-prime-power bridge. No positivity or cancellation premise here. -/
def ReturnIdentity (X : ℕ) : Prop :=
  weightedTwinCount X = complementaryMain X - signedSource X -
    sharpCenter X * signedU X - primePowerError X

def singularConstant : ℝ :=
  2 * ∏' p : ℕ, if Nat.Prime p ∧ p ≠ 2 then
    1 - 1 / ((p : ℝ) - 1)^2 else 1

def squarefreeDensity : ℝ :=
  ∏' p : ℕ, if Nat.Prime p ∧ p ≠ 2 then
    1 - 1 / ((p : ℝ) * ((p : ℝ) - 1)) else 1

def twinMargin : ℝ := singularConstant * (1 - squarefreeDensity)

def outerDensityLimit : ℝ := 2 / Real.pi

def aggregateThreshold : ℝ :=
  twinMargin * (1 / Real.exp 1) / outerDensityLimit

/-- Strict liminf inequality expressed by a fixed positive margin on an
unbounded sequence of integer scales. -/
def AggregateCoreDispersion : Prop :=
  ∃ η : ℝ, 0 < η ∧ ∀ B : ℕ, ∃ X ≥ B,
    gamma X ≤ aggregateThreshold - η

def AggregateMeanSquareDispersion : Prop :=
  ∀ η : ℝ, 0 < η → ∃ X₀ : ℕ, ∀ X ≥ X₀,
    (∑ b ∈ blocks X, max (coreRemainder X b) 0) ≤ η * (X : ℝ)^2 / L X ^ 3

def scalarBudget (X : ℕ) : ℝ :=
  |complementaryMain X - singularConstant * windowMass X| +
  |sharpCenter X - singularConstant| * |signedU X| + |primePowerError X| +
  singularConstant * max (signedU X - squarefreeDensity * windowMass X) 0

theorem twin_lower_bound (X : ℕ) (hK : 0 ≤ singularConstant)
    (hret : ReturnIdentity X) :
    twinMargin * windowMass X - signedSource X - scalarBudget X ≤ weightedTwinCount X := by
  have ha := neg_le_abs (complementaryMain X - singularConstant * windowMass X)
  have hc := le_abs_self ((sharpCenter X - singularConstant) * signedU X)
  rw [abs_mul] at hc
  have hu := mul_le_mul_of_nonneg_left
    (le_max_left (signedU X - squarefreeDensity * windowMass X) 0) hK
  have he := le_abs_self (primePowerError X)
  unfold ReturnIdentity at hret
  unfold twinMargin scalarBudget
  nlinarith

def sharpRow (X : ℕ) (b : BlockLabel) (m : ℕ) : ℝ :=
  ∑ j ∈ (blockMask X b).filter (fun j => j.1 = m),
    sourceWeight X (vaughanCut X) j * muR (j.1 * j.2 + 2) *
      (sharpLambda (sourceRadius X) (j.1 * j.2 + 2) - sharpCenter X)

def smoothRow (X : ℕ) (b : BlockLabel) (m : ℕ) : ℝ :=
  rowSum (blockMask X b) (ShiftTwoRadialSource.divisorCutoff X) m
    (sourceWeight X (vaughanCut X)) (divisorCoefficient X)

def blockRows (X : ℕ) (b : BlockLabel) : Finset ℕ := (blockMask X b).image Prod.fst

def mobiusRows (X : ℕ) (b : BlockLabel) : Finset ℕ :=
  (blockRows X b).filter (fun m => muR m ≠ 0)

def sharpBlock (X : ℕ) (b : BlockLabel) : ℝ :=
  ∑ m ∈ blockRows X b, muR m * sharpRow X b m

def smoothBlock (X : ℕ) (b : BlockLabel) : ℝ :=
  ∑ m ∈ blockRows X b, muR m * smoothRow X b m

def typeII (X : ℕ) : ℝ := ∑ b ∈ blocks X, sharpBlock X b

def blockEnergy (X : ℕ) (b : BlockLabel) : ℝ :=
  rowEnergy b.1 (blockMask X b) (ShiftTwoRadialSource.divisorCutoff X)
    (sourceWeight X (vaughanCut X)) (divisorCoefficient X)

def outerFactor (X : ℕ) (b : BlockLabel) : ℝ :=
  Real.sqrt ((mobiusRows X b).card / (b.1 : ℝ))

theorem smoothBlock_eq_mobiusRows (X : ℕ) (b : BlockLabel) :
    smoothBlock X b = ∑ m ∈ mobiusRows X b, muR m * smoothRow X b m := by
  unfold smoothBlock mobiusRows
  rw [Finset.sum_filter]
  apply Finset.sum_congr rfl
  intro m _
  by_cases hm : muR m = 0 <;> simp [hm]

theorem blockEnergy_nonneg (X : ℕ) (b : BlockLabel) : 0 ≤ blockEnergy X b :=
  rowEnergy_nonneg _ _ _ _ _ (Nat.cast_nonneg _)

theorem blockEnergy_eq (X : ℕ) (b : BlockLabel) :
    blockEnergy X b = (b.1 : ℝ) * ∑ m ∈ blockRows X b, (smoothRow X b m)^2 := rfl

theorem smoothBlock_sq_bound (X : ℕ) (b : BlockLabel) :
    (smoothBlock X b)^2 ≤ ((mobiusRows X b).card : ℝ) *
      ∑ m ∈ blockRows X b, (smoothRow X b m)^2 := by
  rw [smoothBlock_eq_mobiusRows]
  calc
    _ ≤ ((mobiusRows X b).card : ℝ) *
        ∑ m ∈ mobiusRows X b, (muR m * smoothRow X b m)^2 :=
      sq_sum_le_card_mul_sum_sq
    _ ≤ _ := by
      apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
      calc
        _ ≤ ∑ m ∈ mobiusRows X b, (smoothRow X b m)^2 := by
          apply Finset.sum_le_sum
          intro m _
          have hm : |muR m| ≤ 1 := by
            unfold muR
            exact_mod_cast (ArithmeticFunction.abs_moebius_le_one (n := m))
          have hs := mul_le_mul_of_nonneg_right hm (abs_nonneg (smoothRow X b m))
          have habs : |muR m * smoothRow X b m| ≤ |smoothRow X b m| := by
            simpa only [abs_mul, one_mul] using hs
          have hsq := (sq_le_sq₀ (abs_nonneg (muR m * smoothRow X b m))
            (abs_nonneg (smoothRow X b m))).mpr habs
          simpa only [sq_abs] using hsq
        _ ≤ _ := Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _)
          (fun m _ _ => sq_nonneg (smoothRow X b m))

theorem smoothBlock_abs_bound (X : ℕ) (b : BlockLabel) (hb : 0 < b.1) :
    |smoothBlock X b| ≤ outerFactor X b * Real.sqrt (blockEnergy X b) := by
  have hm : (0 : ℝ) < b.1 := by exact_mod_cast hb
  have hc : 0 ≤ ((mobiusRows X b).card : ℝ) / b.1 :=
    div_nonneg (Nat.cast_nonneg _) hm.le
  apply (sq_le_sq₀ (abs_nonneg _) (mul_nonneg (Real.sqrt_nonneg _)
    (Real.sqrt_nonneg _))).mp
  rw [sq_abs, mul_pow, outerFactor, Real.sq_sqrt hc,
    Real.sq_sqrt (blockEnergy_nonneg X b), blockEnergy_eq]
  calc
    _ ≤ ((mobiusRows X b).card : ℝ) * ∑ m ∈ blockRows X b, (smoothRow X b m)^2 :=
      smoothBlock_sq_bound X b
    _ = _ := by field_simp [hm.ne'] <;> ring

def energyError (X : ℕ) (b : BlockLabel) : ℝ :=
  |blockEnergy X b - coreRemainder X b|

def blockBudget (X : ℕ) (b : BlockLabel) : ℝ :=
  |sharpBlock X b - smoothBlock X b| + outerFactor X b * Real.sqrt (energyError X b)

theorem sharpBlock_abs_bound (X : ℕ) (b : BlockLabel) (hb : 0 < b.1) :
    |sharpBlock X b| ≤
      outerFactor X b * Real.sqrt (max (coreRemainder X b) 0) + blockBudget X b := by
  have he : blockEnergy X b ≤ max (coreRemainder X b) 0 + energyError X b := by
    unfold energyError
    linarith [le_abs_self (blockEnergy X b - coreRemainder X b),
      le_max_left (coreRemainder X b) (0 : ℝ)]
  have hEroot : (Real.sqrt (energyError X b))^2 = energyError X b :=
    Real.sq_sqrt (abs_nonneg _)
  have hroot : Real.sqrt (blockEnergy X b) ≤
      Real.sqrt (max (coreRemainder X b) 0) + Real.sqrt (energyError X b) := by
    apply (sq_le_sq₀ (Real.sqrt_nonneg _) (add_nonneg (Real.sqrt_nonneg _)
      (Real.sqrt_nonneg _))).mp
    nlinarith [Real.sq_sqrt (blockEnergy_nonneg X b),
      Real.sq_sqrt (le_max_right (coreRemainder X b) (0 : ℝ)),
      hEroot,
      mul_nonneg (Real.sqrt_nonneg (max (coreRemainder X b) 0))
        (Real.sqrt_nonneg (energyError X b))]
  have hmul := mul_le_mul_of_nonneg_left hroot (Real.sqrt_nonneg
    (((mobiusRows X b).card : ℝ) / b.1))
  have htri := abs_add_le (sharpBlock X b - smoothBlock X b) (smoothBlock X b)
  rw [sub_add_cancel] at htri
  unfold blockBudget
  have hs := smoothBlock_abs_bound X b hb
  change outerFactor X b * Real.sqrt (blockEnergy X b) ≤
    outerFactor X b * (Real.sqrt (max (coreRemainder X b) 0) +
      Real.sqrt (energyError X b)) at hmul
  linarith [mul_add (outerFactor X b) (Real.sqrt (max (coreRemainder X b) 0))
    (Real.sqrt (energyError X b))]

def totalBudget (X : ℕ) : ℝ :=
  scalarBudget X + |signedSource X - typeII X| + ∑ b ∈ blocks X, blockBudget X b

theorem signedSource_upper (X : ℕ) (s : ℝ)
    (hs : ∀ b ∈ blocks X, outerFactor X b ≤ s) :
    signedSource X ≤ s * coreRootSum X + |signedSource X - typeII X| +
      ∑ b ∈ blocks X, blockBudget X b := by
  have ht : typeII X ≤ s * coreRootSum X + ∑ b ∈ blocks X, blockBudget X b := by
    unfold typeII coreRootSum
    rw [Finset.mul_sum, ← Finset.sum_add_distrib]
    apply Finset.sum_le_sum
    intro b hb
    have h₁ := sharpBlock_abs_bound X b (block_row_pos hb)
    have h₂ := mul_le_mul_of_nonneg_right (hs b hb) (Real.sqrt_nonneg (max (coreRemainder X b) 0))
    linarith [le_abs_self (sharpBlock X b)]
  linarith [le_abs_self (signedSource X - typeII X)]

theorem weightedTwinCount_positive_of_budget (X : ℕ) (s : ℝ)
    (hK : 0 ≤ singularConstant) (hret : ReturnIdentity X)
    (hs : ∀ b ∈ blocks X, outerFactor X b ≤ s)
    (hmargin : s * coreRootSum X + totalBudget X < twinMargin * windowMass X) :
    0 < weightedTwinCount X := by
  have h₁ := twin_lower_bound X hK hret
  have h₂ := signedSource_upper X s hs
  unfold totalBudget at hmargin
  linarith

/-- The strict lower endpoint is necessary to obtain a new prime pair. -/
theorem witness_of_positive {X B : ℕ}
    (hB : (B : ℝ) ≤ (X : ℝ) - windowWidth X)
    (hpos : 0 < weightedTwinCount X) :
    ∃ p : ℕ, B < p ∧ Nat.Prime p ∧ Nat.Prime (p + 2) := by
  by_contra hn
  have hz : weightedTwinCount X = 0 := by
    unfold weightedTwinCount
    apply Finset.sum_eq_zero
    intro p hp
    obtain ⟨_, hp₁, hp₂⟩ := Finset.mem_filter.mp hp
    have hw : radialWindow X p = 0 := by
      by_contra hne
      have hs := radialWindow_support hne
      have hBp : B < p := by exact_mod_cast (lt_of_le_of_lt hB hs.1)
      exact hn ⟨p, hBp, hp₁, hp₂⟩
    simp [hw]
  linarith

def TwinInfinitude : Prop :=
  ∀ B : ℕ, ∃ p : ℕ, B < p ∧ Nat.Prime p ∧ Nat.Prime (p + 2)

/-- This exact sufficient condition is on the original finite observable.
It does not require an asymptotic or a numerical approximation to either
Euler product. -/
theorem infinitude_of_finite_budgets
    (hK : 0 ≤ singularConstant)
    (h : ∀ B : ℕ, ∃ (X : ℕ) (s : ℝ),
      (B : ℝ) ≤ (X : ℝ) - windowWidth X ∧ ReturnIdentity X ∧
      (∀ b ∈ blocks X, outerFactor X b ≤ s) ∧
      s * coreRootSum X + totalBudget X < twinMargin * windowMass X) :
    TwinInfinitude := by
  intro B
  obtain ⟨X, s, hB, hret, hs, hmargin⟩ := h B
  exact witness_of_positive hB (weightedTwinCount_positive_of_budget X s hK hret hs hmargin)

/-- Analytic suppliers separated from the conjectural signed cancellation.
The error budget consists of actual finite expressions, including the
Type I error, sharp/smooth transfer, discarded sectors and collisions.
This structure is a proposition, not an assumed instance or proof. -/
structure AnalyticSuppliers : Prop where
  singular_positive : 0 < singularConstant
  density_lt_one : squarefreeDensity < 1
  return_eventually : ∃ X₀ : ℕ, ∀ X ≥ X₀, ReturnIdentity X
  window_escapes : ∀ B : ℕ, ∃ X₀ : ℕ, ∀ X ≥ X₀,
    (B : ℝ) ≤ (X : ℝ) - windowWidth X
  window_lower : ∀ ρ : ℝ, 0 < ρ → ∃ X₀ : ℕ, ∀ X ≥ X₀,
    1 / Real.exp 1 - ρ ≤ normalization X * windowMass X
  outer_density : ∀ ρ : ℝ, 0 < ρ → ∃ X₀ : ℕ, ∀ X ≥ X₀, ∀ b ∈ blocks X,
    outerFactor X b ≤ outerDensityLimit + ρ
  error_small : ∀ ρ : ℝ, 0 < ρ → ∃ X₀ : ℕ, ∀ X ≥ X₀,
    normalization X * totalBudget X ≤ ρ

/-- Strict asymptotic slack remains strict after sufficiently small errors. -/
theorem strict_slack {a δ u η : ℝ} (ha : 0 < a) (hδ : 0 < δ)
    (hu : 0 < u) (hη : 0 < η) :
    ∃ ρ : ℝ, 0 < ρ ∧ ∀ Γ W E : ℝ,
      Γ ≤ δ * u / a - η → u - ρ ≤ W → E ≤ ρ →
      (a + ρ) * Γ + E < δ * W := by
  let H := δ * u / a
  have hH : 0 < H := div_pos (mul_pos hδ hu) ha
  have hd : 0 < 2 * (H + 1 + δ) := by positivity
  let ρ := a * η / (2 * (H + 1 + δ))
  have hρ : 0 < ρ := div_pos (mul_pos ha hη) hd
  have hH' : a * H = δ * u := by
    dsimp [H]
    field_simp [ha.ne'] <;> ring
  have hρ' : ρ * (2 * (H + 1 + δ)) = a * η := by
    dsimp only [ρ]
    exact div_mul_cancel₀ _ hd.ne'
  refine ⟨ρ, hρ, ?_⟩
  intro Γ W E hΓ hW hE
  change Γ ≤ H - η at hΓ
  have h₁ := mul_le_mul_of_nonneg_left hΓ (add_nonneg ha.le hρ.le)
  have h₂ := mul_le_mul_of_nonneg_left hW hδ.le
  nlinarith [mul_pos ha hη, mul_nonneg hρ.le hη.le]

theorem normalization_pos {X : ℕ} (hX : 1 < X) : 0 < normalization X := by
  unfold normalization L
  have hX' : (1 : ℝ) < X := by exact_mod_cast hX
  exact div_pos (Real.log_pos hX') (by positivity)

/-- Conditional return from the revised aggregate threshold to genuine
twin-prime infinitude. Neither the analytic suppliers nor the aggregate
dispersion conjecture is asserted to hold by this module. -/
theorem infinitude_of_aggregate (hA : AnalyticSuppliers)
    (hDisp : AggregateCoreDispersion) : TwinInfinitude := by
  have ha : 0 < outerDensityLimit := by unfold outerDensityLimit; positivity
  have hδ : 0 < twinMargin := mul_pos hA.singular_positive (sub_pos.mpr hA.density_lt_one)
  have hu : 0 < (1 : ℝ) / Real.exp 1 := by positivity
  obtain ⟨η, hη, hseq⟩ := hDisp
  obtain ⟨ρ, hρ, hslack⟩ := strict_slack ha hδ hu hη
  obtain ⟨Xr, hr⟩ := hA.return_eventually
  obtain ⟨Xw, hw⟩ := hA.window_lower ρ hρ
  obtain ⟨Xd, hd⟩ := hA.outer_density ρ hρ
  obtain ⟨Xe, he⟩ := hA.error_small ρ hρ
  apply infinitude_of_finite_budgets hA.singular_positive.le
  intro B
  obtain ⟨Xb, hb⟩ := hA.window_escapes B
  obtain ⟨X, hX, hg⟩ := hseq (2 + Xr + Xw + Xd + Xe + Xb)
  have hn := normalization_pos (show 1 < X by omega)
  have hγ := hslack (gamma X) (normalization X * windowMass X)
    (normalization X * totalBudget X) hg (hw X (by omega)) (he X (by omega))
  unfold gamma at hγ
  have hnorm : normalization X *
      ((outerDensityLimit + ρ) * coreRootSum X + totalBudget X) <
      normalization X * (twinMargin * windowMass X) := by
    convert hγ using 1 <;> ring
  exact ⟨X, outerDensityLimit + ρ, hb X (by omega), hr X (by omega),
    hd X (by omega), (mul_lt_mul_left hn).mp hnorm⟩


/-! ## Exact clipped CRT fibers

December 10 continuation of #1884. The key is the existing ordered
((n₁,n₂),(d₁,d₂)) label, not a new arithmetic mask. The following candidates
establish necessity of the common residue class, uniqueness of the row
parameter, and finite capacities without imposing any Möbius cancellation.
-/

theorem crtFiber_mem_genuine {X : ℕ} {b : BlockLabel} {θ : CRTKey} {pq : PairLabel}
    (hp : pq ∈ crtFiber X b θ) :
    pq ∈ genuinePairs (blockMask X b) (ShiftTwoRadialSource.divisorCutoff X) := by
  unfold crtFiber corePairs smallGcdPairs at hp
  exact (Finset.mem_filter.mp (Finset.mem_filter.mp (Finset.mem_filter.mp hp).1).1).1

theorem crtFiber_key_eq {X : ℕ} {b : BlockLabel} {θ : CRTKey} {pq : PairLabel}
    (hp : pq ∈ crtFiber X b θ) : crtKey pq = θ :=
  (Finset.mem_filter.mp hp).2

/-- A fixed ordered (n₁,n₂,d₁,d₂) fiber contains at most one pair over a
particular original row m. Cofactors are not free labels. -/
theorem crtFiber_row_injective (X : ℕ) (b : BlockLabel) (θ : CRTKey) :
    Set.InjOn (fun pq : PairLabel => row pq.1) {pq | pq ∈ crtFiber X b θ} := by
  intro p hp q hq hm
  have hp' := Finset.mem_filter.mp (crtFiber_mem_genuine hp)
  have hq' := Finset.mem_filter.mp (crtFiber_mem_genuine hq)
  have hpP := Finset.mem_product.mp hp'.1
  have hqP := Finset.mem_product.mp hq'.1
  have hk : crtKey p = crtKey q := (crtFiber_key_eq hp).trans (crtFiber_key_eq hq).symm
  have hn₁ : nLabel p.1 = nLabel q.1 := congrArg (fun x : CRTKey => x.1.1) hk
  have hn₂ : nLabel p.2 = nLabel q.2 := congrArg (fun x : CRTKey => x.1.2) hk
  have hd₁ : p.1.1.2 = q.1.1.2 := congrArg (fun x : CRTKey => x.2.1) hk
  have hd₂ : p.2.1.2 = q.2.1.2 := congrArg (fun x : CRTKey => x.2.2) hk
  have hm₂ : row p.2 = row q.2 := hp'.2.1.symm.trans (hm.trans hq'.2.1)
  exact Prod.ext (port_eq_of_row_column_divisor hpP.1 hqP.1 hm hn₁ hd₁)
    (port_eq_of_row_column_divisor hpP.2 hqP.2 hm₂ hn₂ hd₂)

/-- The fixed column is odd, so d*u=m*n+2 makes n invertible modulo d.
Subtract the literal shift two before cancelling n. -/
theorem row_modEq_of_fixed_labels {I : Finset (ℕ × ℕ)} {D : ℕ} {p q : PortLabel}
    (hp : p ∈ ports I D) (hq : q ∈ ports I D)
    (hn : nLabel p = nLabel q) (hd : p.1.2 = q.1.2) (ho : Odd (nLabel p)) :
    row p ≡ row q [MOD p.1.2] := by
  have hpRel : p.1.2 * p.2 = row p * nLabel p + 2 :=
    (mem_ports_properties hp).2.2.2.1
  have hqRel : q.1.2 * q.2 = row q * nLabel q + 2 :=
    (mem_ports_properties hq).2.2.2.1
  rw [← hd, ← hn] at hqRel
  have hc := (port_coprime_n_d ho hpRel).symm
  have hprod : row p * nLabel p + 2 ≡ row q * nLabel p + 2 [MOD p.1.2] := by
    rw [← hpRel, ← hqRel]
    simp [Nat.ModEq]
  exact Nat.ModEq.cancel_right_of_coprime hc (Nat.ModEq.add_right_cancel' 2 hprod)

def crtPeriod (θ : CRTKey) : ℕ := Nat.lcm θ.2.1 θ.2.2

theorem crtFiber_period_eq {X : ℕ} {b : BlockLabel} {θ : CRTKey} {p : PairLabel}
    (hp : p ∈ crtFiber X b θ) : commonPeriod p = crtPeriod θ :=
  congrArg (fun x : CRTKey => Nat.lcm x.2.1 x.2.2) (crtFiber_key_eq hp)

/-- All surviving rows of an actual CRT fiber lie in a single residue class
modulo the genuine lcm; this remains true for clipped and singleton fibers. -/
theorem crtFiber_common_period {X : ℕ} {b : BlockLabel} {θ : CRTKey}
    {p q : PairLabel} (hp : p ∈ crtFiber X b θ) (hq : q ∈ crtFiber X b θ) :
    row p.1 ≡ row q.1 [MOD crtPeriod θ] := by
  have hp' := Finset.mem_filter.mp (crtFiber_mem_genuine hp)
  have hq' := Finset.mem_filter.mp (crtFiber_mem_genuine hq)
  have hpP := Finset.mem_product.mp hp'.1
  have hqP := Finset.mem_product.mp hq'.1
  have hk : crtKey p = crtKey q := (crtFiber_key_eq hp).trans (crtFiber_key_eq hq).symm
  have hn₁ : nLabel p.1 = nLabel q.1 := congrArg (fun x : CRTKey => x.1.1) hk
  have hn₂ : nLabel p.2 = nLabel q.2 := congrArg (fun x : CRTKey => x.1.2) hk
  have hd₁ : p.1.1.2 = q.1.1.2 := congrArg (fun x : CRTKey => x.2.1) hk
  have hd₂ : p.2.1.2 = q.2.1.2 := congrArg (fun x : CRTKey => x.2.2) hk
  have ho₁ : Odd (nLabel p.1) := (block_mem_odd (mem_ports_properties hpP.1).1).2
  have ho₂ : Odd (nLabel p.2) := (block_mem_odd (mem_ports_properties hpP.2).1).2
  have h₁ := row_modEq_of_fixed_labels hpP.1 hqP.1 hn₁ hd₁ ho₁
  have h₂ := row_modEq_of_fixed_labels hpP.2 hqP.2 hn₂ hd₂ ho₂
  rw [← hp'.2.1, ← hq'.2.1] at h₂
  have h : row p.1 ≡ row q.1 [MOD commonPeriod p] := Nat.mod_lcm h₁ h₂
  rw [crtFiber_period_eq hp] at h
  exact h

/-- On a nonempty fiber the common modulus is positive. -/
theorem crtPeriod_pos_of_mem {X : ℕ} {b : BlockLabel} {θ : CRTKey} {p : PairLabel}
    (hp : p ∈ crtFiber X b θ) : 0 < crtPeriod θ := by
  have hpP := Finset.mem_product.mp (Finset.mem_filter.mp (crtFiber_mem_genuine hp)).1
  have hd₁ : 1 ≤ p.1.1.2 := (mem_ports_properties hpP.1).2.1
  have hd₂ : 1 ≤ p.2.1.2 := (mem_ports_properties hpP.2).2.1
  rw [← crtFiber_period_eq hp]
  unfold commonPeriod
  exact Nat.pos_of_ne_zero (Nat.lcm_ne_zero (by omega) (by omega))

/-- The quotient by the genuine lcm is an injective integer index. The
remainder (canonical residue) is constant on the actual fiber. -/
theorem crtFiber_quotient_injective (X : ℕ) (b : BlockLabel) (θ : CRTKey) :
    Set.InjOn (fun pq : PairLabel => row pq.1 / crtPeriod θ)
      {pq | pq ∈ crtFiber X b θ} := by
  intro p hp q hq heq
  have hmod := crtFiber_common_period hp hq
  exact crtFiber_row_injective X b θ hp hq
    ((Nat.modEq_iff_eq_of_div_eq heq).mp hmod)

/-- Any proved natural interval enclosing all rows provides this exact
capacity. It counts only original pairs, not padded CRT lattice points. -/
theorem crtFiber_card_le_quotient_interval (X : ℕ) (b : BlockLabel) (θ : CRTKey)
    (a z : ℕ) (hclip : ∀ p ∈ crtFiber X b θ, a ≤ row p.1 ∧ row p.1 ≤ z) :
    (crtFiber X b θ).card ≤ z / crtPeriod θ + 1 - a / crtPeriod θ := by
  have hc := Finset.card_le_card_of_injOn (s := crtFiber X b θ)
    (t := Finset.Icc (a / crtPeriod θ) (z / crtPeriod θ))
    (fun pq => row pq.1 / crtPeriod θ) (by
      intro p hp
      exact Finset.mem_Icc.mpr ⟨Nat.div_le_div_right (hclip p hp).1,
        Nat.div_le_div_right (hclip p hp).2⟩)
    (crtFiber_quotient_injective X b θ)
  simpa using hc

/-- If the enclosing interval is shorter than one lcm step, the actual
fiber is empty or a singleton. No sign cancellation is inferred. -/
theorem crtFiber_card_le_one_of_width (X : ℕ) (b : BlockLabel) (θ : CRTKey)
    (a z : ℕ) (hclip : ∀ p ∈ crtFiber X b θ, a ≤ row p.1 ∧ row p.1 ≤ z)
    (hwidth : z - a < crtPeriod θ) :
    (crtFiber X b θ).card ≤ 1 := by
  apply Finset.card_le_one.mpr
  intro p hp q hq
  apply crtFiber_row_injective X b θ hp hq
  have hp' := hclip p hp
  have hq' := hclip q hq
  have hm := crtFiber_common_period hp hq
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hlt
  · have hd := (Nat.modEq_iff_dvd' hlt.le).mp hm
    have hgap := Nat.le_of_dvd (show 0 < row q.1 - row p.1 by omega) hd
    omega
  · have hd := (Nat.modEq_iff_dvd' hlt.le).mp hm.symm
    have hgap := Nat.le_of_dvd (show 0 < row p.1 - row q.1 by omega) hd
    omega

/-- Actual row clipping, with the original odd mask and radial endpoints
unchanged. This supplies a concrete interval for the preceding capacity. -/
theorem crtFiber_row_dyadic_bounds {X : ℕ} {b : BlockLabel} {θ : CRTKey}
    {p : PairLabel} (hp : p ∈ crtFiber X b θ) :
    b.1 ≤ row p.1 ∧ row p.1 < 2 * b.1 := by
  have hpP := Finset.mem_product.mp (Finset.mem_filter.mp (crtFiber_mem_genuine hp)).1
  have hI := (mem_ports_properties hpP.1).1
  exact Finset.mem_Ico.mp (Finset.mem_product.mp (Finset.mem_filter.mp hI).1).1

theorem crtFiber_card_le_dyadic_capacity (X : ℕ) (b : BlockLabel) (θ : CRTKey) :
    (crtFiber X b θ).card ≤
      (2 * b.1 - 1) / crtPeriod θ + 1 - b.1 / crtPeriod θ := by
  apply crtFiber_card_le_quotient_interval
  intro p hp
  have h := crtFiber_row_dyadic_bounds hp
  exact ⟨h.1, by omega⟩

/-- The actual window gives a stronger singleton criterion than the full
dyadic interval. Either fixed column can supply the clipping width. -/
theorem crtFiber_row_radial_bounds {X : ℕ} {b : BlockLabel} {θ : CRTKey}
    {p : PairLabel} (hp : p ∈ crtFiber X b θ) :
    ((X : ℝ) - windowWidth X < (row p.1 : ℝ) * θ.1.1 ∧
      (row p.1 : ℝ) * θ.1.1 ≤ X) ∧
    ((X : ℝ) - windowWidth X < (row p.1 : ℝ) * θ.1.2 ∧
      (row p.1 : ℝ) * θ.1.2 ≤ X) := by
  have hp' := Finset.mem_filter.mp (crtFiber_mem_genuine hp)
  have hpP := Finset.mem_product.mp hp'.1
  have hI₁ := (mem_ports_properties hpP.1).1
  have hI₂ := (mem_ports_properties hpP.2).1
  have hn₁ : nLabel p.1 = θ.1.1 := congrArg (fun x : CRTKey => x.1.1) (crtFiber_key_eq hp)
  have hn₂ : nLabel p.2 = θ.1.2 := congrArg (fun x : CRTKey => x.1.2) (crtFiber_key_eq hp)
  have h₁ := (Finset.mem_filter.mp hI₁).2.2.2.2.2
  have h₂ := (Finset.mem_filter.mp hI₂).2.2.2.2.2
  have h₁' : (X : ℝ) - windowWidth X < (row p.1 : ℝ) * nLabel p.1 ∧
      (row p.1 : ℝ) * nLabel p.1 ≤ X := by
    constructor
    · exact_mod_cast h₁.1
    · exact_mod_cast h₁.2
  have h₂' : (X : ℝ) - windowWidth X < (row p.2 : ℝ) * nLabel p.2 ∧
      (row p.2 : ℝ) * nLabel p.2 ≤ X := by
    constructor
    · exact_mod_cast h₂.1
    · exact_mod_cast h₂.2
  rw [hn₁] at h₁'
  rw [hn₂, ← hp'.2.1] at h₂'
  exact ⟨h₁', h₂'⟩

/-- A useful form of the singleton obstruction: no two distinct actual
rows can lie in a clipped window of width at most lcm(d₁,d₂)*n. -/
theorem crtFiber_card_le_one_of_radial_width (X : ℕ) (b : BlockLabel) (θ : CRTKey)
    (n : ℕ) (hn : n = θ.1.1 ∨ n = θ.1.2)
    (hwidth : windowWidth X ≤ (crtPeriod θ : ℝ) * n) :
    (crtFiber X b θ).card ≤ 1 := by
  apply Finset.card_le_one.mpr
  intro p hp q hq
  apply crtFiber_row_injective X b θ hp hq
  have hp' := crtFiber_row_radial_bounds hp
  have hq' := crtFiber_row_radial_bounds hq
  have hP : (X : ℝ) - windowWidth X < (row p.1 : ℝ) * n ∧
      (row p.1 : ℝ) * n ≤ X := by
    rcases hn with h | h
    · simpa only [h] using hp'.1
    · simpa only [h] using hp'.2
  have hQ : (X : ℝ) - windowWidth X < (row q.1 : ℝ) * n ∧
      (row q.1 : ℝ) * n ≤ X := by
    rcases hn with h | h
    · simpa only [h] using hq'.1
    · simpa only [h] using hq'.2
  have hm := crtFiber_common_period hp hq
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hlt
  · have hd := (Nat.modEq_iff_dvd' hlt.le).mp hm
    have hgap := Nat.le_of_dvd (show 0 < row q.1 - row p.1 by omega) hd
    have hg : crtPeriod θ + row p.1 ≤ row q.1 := by omega
    have hg' : (crtPeriod θ : ℝ) + row p.1 ≤ row q.1 := by exact_mod_cast hg
    have hmul := mul_le_mul_of_nonneg_right hg' (Nat.cast_nonneg n : (0 : ℝ) ≤ n)
    nlinarith [hP.1, hQ.2]
  · have hd := (Nat.modEq_iff_dvd' hlt.le).mp hm.symm
    have hgap := Nat.le_of_dvd (show 0 < row p.1 - row q.1 by omega) hd
    have hg : crtPeriod θ + row q.1 ≤ row p.1 := by omega
    have hg' : (crtPeriod θ : ℝ) + row q.1 ≤ row p.1 := by exact_mod_cast hg
    have hmul := mul_le_mul_of_nonneg_right hg' (Nat.cast_nonneg n : (0 : ℝ) ≤ n)
    nlinarith [hQ.1, hP.2]

theorem crtFiber_card_le_one_of_max_column_width (X : ℕ) (b : BlockLabel) (θ : CRTKey)
    (hwidth : windowWidth X ≤ (crtPeriod θ : ℝ) * max θ.1.1 θ.1.2) :
    (crtFiber X b θ).card ≤ 1 := by
  apply crtFiber_card_le_one_of_radial_width X b θ (max θ.1.1 θ.1.2) _ hwidth
  rcases le_total θ.1.1 θ.1.2 with h | h
  · exact Or.inr (max_eq_right h)
  · exact Or.inl (max_eq_left h)

/-- A singleton's exact signed value is the original pair weight, not zero
merely because its determinant is nonzero. -/
theorem singleton_crt_value (X : ℕ) (b : BlockLabel) (θ : CRTKey) (p : PairLabel)
    (h : crtFiber X b θ = {p}) : crtFiberValue X b θ = pairWeight X p := by
  change (∑ q ∈ crtFiber X b θ, pairWeight X q) = pairWeight X p
  rw [h]
  simp

end GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoArithmeticCore
