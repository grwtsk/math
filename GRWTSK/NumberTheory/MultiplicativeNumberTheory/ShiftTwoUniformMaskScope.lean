/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorPorts
import GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.FourthDifferenceGram
import GRWTSK.FunctionalAnalysis.RadialWeightedTrace
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Tactic

/-!
# Uniform collision budgets and the scope of the signed mask

Source candidate: NOT_RUN (elaboration, axiom audit and kernel replay).
See the adjacent provenance note for the complete analytical argument.
No signed cancellation estimate is asserted. In particular, exact
reassembly for arbitrary masks must not be confused with uniform
cancellation for arbitrary masks.
-/

set_option autoImplicit false

noncomputable section

namespace GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoUniformMaskScope

open GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorPorts
open Filter Set Topology
open scoped BigOperators Asymptotics

/-- The actual ports of one row; no original label is discarded. -/
def rowPorts (I : Finset (ℕ × ℕ)) (D m : ℕ) : Finset PortLabel :=
  (ports I D).filter (fun p => p.1.1.1 = m)

/-- Literal real amplitude of the cofactor source, including the Möbius sign.
For the quintic consumer, b = beta_V * w_X and a = a_h. -/
def amplitude (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (p : PortLabel) : ℝ :=
  b p.1.1 * a p.1.2 * (ArithmeticFunction.moebius p.2 : ℝ)

def equalCofactor (w : PortLabel → ℝ) (p q : PortLabel) : ℝ :=
  if p.2 = q.2 then w p * w q else 0

def equalColumnOnly (w : PortLabel → ℝ) (p q : PortLabel) : ℝ :=
  if p.2 ≠ q.2 ∧ p.1.1.2 = q.1.1.2 then w p * w q else 0

/-- The ordered distinct-fiber term, with both exclusions imposed. -/
def distinctTerm (w : PortLabel → ℝ) (p q : PortLabel) : ℝ :=
  if p.2 ≠ q.2 ∧ p.1.1.2 ≠ q.1.1.2 then w p * w q else 0

theorem pair_partition (w : PortLabel → ℝ) (p q : PortLabel) :
    w p * w q =
      equalCofactor w p q + equalColumnOnly w p q + distinctTerm w p q := by
  by_cases hu : p.2 = q.2 <;> by_cases hn : p.1.1.2 = q.1.1.2 <;>
    simp [equalCofactor, equalColumnOnly, distinctTerm, hu, hn]

theorem row_partition (s : Finset PortLabel) (w : PortLabel → ℝ) :
    (∑ p ∈ s, w p) ^ 2 =
      (∑ p ∈ s, ∑ q ∈ s, equalCofactor w p q) +
      (∑ p ∈ s, ∑ q ∈ s, equalColumnOnly w p q) +
      (∑ p ∈ s, ∑ q ∈ s, distinctTerm w p q) := by
  calc
    _ = ∑ p ∈ s, ∑ q ∈ s, w p * w q := by
      rw [pow_two, Finset.sum_mul]
      apply Finset.sum_congr rfl
      intro p hp
      rw [Finset.mul_sum]
    _ = _ := by
      simp only [← Finset.sum_add_distrib]
      apply Finset.sum_congr rfl
      intro p hp
      apply Finset.sum_congr rfl
      intro q hq
      exact pair_partition w p q

/-- Actual ordered pair sum, retaining the original row multiplier. -/
def aggregate (M : ℝ) (rows : Finset ℕ) (I : Finset (ℕ × ℕ))
    (D : ℕ) (F : PortLabel → PortLabel → ℝ) : ℝ :=
  M * ∑ m ∈ rows, ∑ p ∈ rowPorts I D m, ∑ q ∈ rowPorts I D m, F p q

def rowEnergy (M : ℝ) (rows : Finset ℕ) (I : Finset (ℕ × ℕ))
    (D : ℕ) (w : PortLabel → ℝ) : ℝ :=
  M * ∑ m ∈ rows, (∑ p ∈ rowPorts I D m, w p) ^ 2

/-- Literal signed remainder of the port construction. -/
def remainder (M : ℝ) (rows : Finset ℕ) (I : Finset (ℕ × ℕ))
    (D : ℕ) (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) : ℝ :=
  aggregate M rows I D (distinctTerm (amplitude b a))

theorem aggregate_partition (M : ℝ) (rows : Finset ℕ)
    (I : Finset (ℕ × ℕ)) (D : ℕ) (w : PortLabel → ℝ) :
    rowEnergy M rows I D w =
      aggregate M rows I D (equalCofactor w) +
      aggregate M rows I D (equalColumnOnly w) +
      aggregate M rows I D (distinctTerm w) := by
  unfold rowEnergy aggregate
  rw [← mul_add, ← mul_add]
  apply congrArg (fun x : ℝ => M * x)
  simp only [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro m hm
  exact row_partition (rowPorts I D m) w

theorem rowEnergy_nonneg (M : ℝ) (hM : 0 ≤ M) (rows : Finset ℕ)
    (I : Finset (ℕ × ℕ)) (D : ℕ) (w : PortLabel → ℝ) :
    0 ≤ rowEnergy M rows I D w := by
  unfold rowEnergy
  exact mul_nonneg hM (Finset.sum_nonneg (fun m hm => sq_nonneg _))

/-- The negative part is controlled by the two independent collision budgets. -/
theorem remainder_lower_of_collision_bounds (M : ℝ) (hM : 0 ≤ M)
    (rows : Finset ℕ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (E₁ E₂ : ℝ)
    (h₁ : aggregate M rows I D (equalCofactor (amplitude b a)) ≤ E₁)
    (h₂ : aggregate M rows I D (equalColumnOnly (amplitude b a)) ≤ E₂) :
    -(E₁ + E₂) ≤ remainder M rows I D b a := by
  have h := aggregate_partition M rows I D (amplitude b a)
  have hnonneg := rowEnergy_nonneg M hM rows I D (amplitude b a)
  unfold remainder
  linarith

/-- On a prime-valued source above the cutoff, the actual divisor label is 1. -/
theorem prime_port_divisor_one {I : Finset (ℕ × ℕ)} {D : ℕ} {p : PortLabel}
    (hp : p ∈ ports I D)
    (hprime : Nat.Prime (p.1.1.1 * p.1.1.2 + 2))
    (hgt : D < p.1.1.1 * p.1.1.2 + 2) : p.1.2 = 1 := by
  obtain ⟨_, _, hdD, hrel, _, _⟩ := mem_ports_properties hp
  have hdvd : p.1.2 ∣ p.1.1.1 * p.1.1.2 + 2 := ⟨p.2, hrel.symm⟩
  rcases hprime.eq_one_or_self_of_dvd _ hdvd with h | h
  · exact h
  · omega

/-- All surviving prime ports have the same scalar sign, even with the
centering term folded into a(1). -/
theorem prime_port_amplitude {I : Finset (ℕ × ℕ)} {D : ℕ} {p : PortLabel}
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ)
    (hp : p ∈ ports I D)
    (hprime : Nat.Prime (p.1.1.1 * p.1.1.2 + 2))
    (hgt : D < p.1.1.1 * p.1.1.2 + 2) :
    amplitude b a p = -(b p.1.1 * a 1) := by
  have hd := prime_port_divisor_one hp hprime hgt
  obtain ⟨_, _, _, hrel, _, _⟩ := mem_ports_properties hp
  have hu : p.2 = p.1.1.1 * p.1.1.2 + 2 := by
    simpa [hd] using hrel
  simp [amplitude, hd, hu, ArithmeticFunction.moebius_apply_prime hprime]

/-- A prime-selecting mask cannot produce negative cross terms when b is
nonnegative. This theorem concerns actual ports, not an invented sign sequence. -/
theorem prime_mask_remainder_nonneg (M : ℝ) (hM : 0 ≤ M)
    (rows : Finset ℕ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ)
    (hb : ∀ x ∈ I, 0 ≤ b x)
    (hprime : ∀ x ∈ I, Nat.Prime (x.1 * x.2 + 2))
    (hgt : ∀ x ∈ I, D < x.1 * x.2 + 2) :
    0 ≤ remainder M rows I D b a := by
  unfold remainder aggregate
  apply mul_nonneg hM
  apply Finset.sum_nonneg
  intro m hm
  apply Finset.sum_nonneg
  intro p hp
  apply Finset.sum_nonneg
  intro q hq
  have hp' : p ∈ ports I D := (Finset.mem_filter.mp hp).1
  have hq' : q ∈ ports I D := (Finset.mem_filter.mp hq).1
  have hpI := (mem_ports_properties hp').1
  have hqI := (mem_ports_properties hq').1
  unfold distinctTerm
  split_ifs
  · rw [prime_port_amplitude b a hp' (hprime _ hpI) (hgt _ hpI),
        prime_port_amplitude b a hq' (hprime _ hqI) (hgt _ hqI)]
    calc
      _ = (b p.1.1 * b q.1.1) * (a 1)^2 := by ring
      _ ≥ 0 := mul_nonneg (mul_nonneg (hb _ hpI) (hb _ hqI)) (sq_nonneg _)
  · exact le_refl _

/-- In logarithmic scale L = log X, the normalized collision budget
(after division by X^2/L^A). The independent counting estimates are not
assumed to be cancellation estimates. -/
def normalizedCollision (L M D : ℝ) (A : ℕ) : ℝ :=
  ((M + D) * L^(A+7) + M * L^(A+11)) * Real.exp (-L)

def collisionBudget (L M D : ℝ) : ℝ :=
  Real.exp L * ((M + D) * L^7 + M * L^11)

def targetScale (L : ℝ) (A : ℕ) : ℝ := (Real.exp L)^2 / L^A

theorem collision_scale_identity (L M D : ℝ) (A : ℕ) (hL : 0 < L) :
    collisionBudget L M D = targetScale L A * normalizedCollision L M D A := by
  unfold collisionBudget targetScale normalizedCollision
  rw [pow_add, pow_add, Real.exp_neg]
  field_simp [hL.ne', Real.exp_ne_zero]
  <;> ring

/-- The comparison is independent of the block parameters M and D. -/
theorem normalizedCollision_le (L M D C : ℝ) (A : ℕ)
    (hL : 1 ≤ L) (hM0 : 0 ≤ M) (hD0 : 0 ≤ D) (hC : 0 ≤ C)
    (hM : M ≤ C * Real.exp (9*L/10)) (hD : D ≤ C * Real.exp (9*L/10)) :
    normalizedCollision L M D A ≤
      3*C * (L^(A+11) * Real.exp (-(1/10:ℝ)*L)) := by
  have hL0 : 0 ≤ L := by linarith
  have hp : L^(A+7) ≤ L^(A+11) := by
    exact pow_le_pow_right₀ hL (by omega)
  have hsum : M+D ≤ 2*(C*Real.exp (9*L/10)) := by linarith
  have he : Real.exp (9*L/10) * Real.exp (-L) =
      Real.exp (-(1/10:ℝ)*L) := by
    rw [← Real.exp_add]
    congr 1
    ring
  unfold normalizedCollision
  calc
    _ ≤ (2*(C*Real.exp (9*L/10))*L^(A+11) +
        C*Real.exp (9*L/10)*L^(A+11))*Real.exp (-L) := by
      apply mul_le_mul_of_nonneg_right _ (Real.exp_pos _).le
      apply add_le_add
      · exact mul_le_mul hsum hp (pow_nonneg hL0 _) (by positivity)
      · exact mul_le_mul_of_nonneg_right hM (pow_nonneg hL0 _)
    _ = _ := by rw [← he]; ring

/-- The threshold is outside the quantifiers over the varying block sizes. -/
theorem eventually_uniform_normalizedCollision (C : ℝ) (hC : 0 ≤ C)
    (A : ℕ) (ε : ℝ) (hε : 0 < ε) :
    ∀ᶠ L : ℝ in atTop,
      ∀ M D : ℝ, 0 ≤ M → 0 ≤ D →
        M ≤ C*Real.exp (9*L/10) → D ≤ C*Real.exp (9*L/10) →
        normalizedCollision L M D A ≤ ε := by
  have ht : Tendsto (fun L : ℝ => L^(A+11)*Real.exp (-(1/10:ℝ)*L))
      atTop (𝓝 0) := by
    simpa only [Real.rpow_natCast] using
      Real.tendsto_rpow_mul_exp_neg_mul_atTop_nhds_zero
        (↑(A+11) : ℝ) (1/10) (by norm_num)
  have ht' : Tendsto (fun L : ℝ => 3*C*(L^(A+11)*Real.exp (-(1/10:ℝ)*L)))
      atTop (𝓝 0) := by simpa using ht.const_mul (3*C)
  have hs : ∀ᶠ L : ℝ in atTop,
      3*C*(L^(A+11)*Real.exp (-(1/10:ℝ)*L)) < ε :=
    ht'.eventually (Iio_mem_nhds hε)
  filter_upwards [eventually_ge_atTop (1:ℝ), hs] with L hL hsmall
  intro M D hM0 hD0 hM hD
  exact (normalizedCollision_le L M D C A hL hM0 hD0 hC hM hD).trans hsmall.le

/-- The actual cutoff in the logarithmic coordinate. -/
def divisorCutoff (L : ℝ) : ℝ :=
  (Nat.ceil (Real.exp (L/2 + (Real.log L)^2)) : ℝ) *
    Real.exp (2 / L^32)

theorem cutoff_le_of_log_square (L : ℝ) (hL : 100 ≤ L)
    (hlog : (Real.log L)^2 ≤ L/20) :
    divisorCutoff L ≤ Real.exp (3*L/5) := by
  let z := L/2 + (Real.log L)^2
  have hLpos : 0 < L := by linarith
  have hE : 1 ≤ Real.exp z := by
    rw [← Real.exp_zero]
    apply Real.exp_le_exp.mpr
    dsimp [z]
    nlinarith [sq_nonneg (Real.log L)]
  have htwo : (2:ℝ) ≤ Real.exp 1 := by
    linarith [Real.add_one_le_exp (1:ℝ)]
  have hceil : (Nat.ceil (Real.exp z) : ℝ) ≤ 2*Real.exp z := by
    have hc := Nat.ceil_lt_add_one (Real.exp_pos z).le
    linarith
  have hpow : (1:ℝ) ≤ L^32 := by
    calc
      1 = (1:ℝ)^32 := by norm_num
      _ ≤ L^32 := by gcongr <;> linarith
  have hfrac : 2/L^32 ≤ (2:ℝ) :=
    (div_le_iff₀ (pow_pos hLpos _)).mpr (by linarith)
  unfold divisorCutoff
  change (Nat.ceil (Real.exp z) : ℝ) * Real.exp (2/L^32) ≤ _
  calc
    _ ≤ 2*Real.exp z*Real.exp (2/L^32) :=
      mul_le_mul_of_nonneg_right hceil (Real.exp_pos _).le
    _ ≤ Real.exp 1*Real.exp z*Real.exp (2/L^32) := by gcongr
    _ = Real.exp (1+z+2/L^32) := by rw [← Real.exp_add, ← Real.exp_add]
    _ ≤ _ := by
      apply Real.exp_le_exp.mpr
      dsimp [z]
      linarith

/-- A fixed power bound for the actual growing cutoff. -/
theorem eventually_cutoff_le :
    ∀ᶠ L : ℝ in atTop, divisorCutoff L ≤ Real.exp (3*L/5) := by
  have ht : (fun L : ℝ => Real.log L ^ (2:ℝ)) =o[atTop]
      (fun L : ℝ => L ^ (1:ℝ)) :=
    Real.isLittleO_log_rpow_rpow_atTop (2:ℝ) (by norm_num)
  have hB := ht.bound (show (0:ℝ) < 1/20 by norm_num)
  filter_upwards [eventually_ge_atTop (100:ℝ), hB] with L hL h
  have hL0 : 0 ≤ L := by linarith
  have hs : (Real.log L)^2 ≤ L/20 := by
    simpa [Real.rpow_two, Real.rpow_one, Real.norm_eq_abs,
      abs_of_nonneg (sq_nonneg (Real.log L)), abs_of_nonneg hL0,
      div_eq_mul_inv, mul_comm] using h
  exact cutoff_le_of_log_square L hL hs

/-- Uniform actual collision budget at every fixed logarithmic precision,
conditional only on the previously proved finite arithmetic envelope. -/
theorem eventually_uniform_actual_collision (C : ℝ) (hC : 1 ≤ C)
    (A : ℕ) (ε : ℝ) (hε : 0 < ε) :
    ∀ᶠ L : ℝ in atTop,
      ∀ M : ℝ, 0 ≤ M → M ≤ C*Real.exp (9*L/10) →
        collisionBudget L M (divisorCutoff L) ≤ ε * targetScale L A := by
  have hC0 : 0 ≤ C := by linarith
  filter_upwards [eventually_ge_atTop (1:ℝ),
    eventually_uniform_normalizedCollision C hC0 A ε hε,
    eventually_cutoff_le] with L hL hU hD
  intro M hM0 hM
  have hD0 : 0 ≤ divisorCutoff L := by unfold divisorCutoff; positivity
  have hDC : divisorCutoff L ≤ C*Real.exp (9*L/10) := by
    calc
      _ ≤ Real.exp (3*L/5) := hD
      _ ≤ Real.exp (9*L/10) := Real.exp_le_exp.mpr (by linarith)
      _ ≤ C*Real.exp (9*L/10) := by nlinarith [Real.exp_pos (9*L/10)]
  rw [collision_scale_identity L M (divisorCutoff L) A (by linarith)]
  have hn := hU M (divisorCutoff L) hM0 hD0 hM hDC
  have hscale : 0 ≤ targetScale L A := by unfold targetScale; positivity
  calc
    _ ≤ targetScale L A * ε := mul_le_mul_of_nonneg_left hn hscale
    _ = _ := mul_comm _ _

section RadialTrace

open GRWTSK.Analysis.RadialLimits
open GRWTSK.Analysis.RadialWeightedTrace
open GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.FourthDifferenceGram
open scoped Matrix

/-- Pullback of the actual Gram quadratic form to the retained fourth line. -/
def retainedLineForm (H : Matrix (Fin 5) (Fin 5) ℝ) :
    BilinearForm (H := ℝ) :=
  (ContinuousLinearMap.id ℝ ℝ).smulRight (H 4 4 • ContinuousLinearMap.id ℝ ℝ)

theorem retainedLineForm_apply (H : Matrix (Fin 5) (Fin 5) ℝ) (x y : ℝ) :
    retainedLineForm H x y = H 4 4 * x * y := by
  simp [retainedLineForm, mul_assoc, mul_comm, mul_left_comm]

/-- The historical summable dyadic weights preserve the selected energy;
they do not make that energy small. -/
theorem retainedLineTrace (H : Matrix (Fin 5) (Fin 5) ℝ) :
    weightedTrace (fun _ : ℕ => (1:ℝ)) dyadicWeight (retainedLineForm H) =
      H 4 4 := by
  unfold weightedTrace
  simp only [retainedLineForm_apply, mul_one]
  rw [tsum_mul_right, hasSum_dyadicWeight.tsum_eq, one_mul]

/-- Exact historical trace representation of the entire signed fourth
difference Gram expression. Every one of the twenty-five terms is retained
by the pre-existing Gram identity. -/
theorem normalized_fourth_trace {ι : Type*} [Fintype ι]
    (M h : ℝ) (Y : Matrix ι (Fin 5) ℝ) :
    weightedTrace (fun _ : ℕ => (1:ℝ)) dyadicWeight
      (retainedLineForm (gram M (normalizedSamples h Y))) =
        (h⁻¹)^8 * (coefficients ⬝ᵥ (gram M Y *ᵥ coefficients)) := by
  rw [retainedLineTrace]
  exact fourth_energy_identity M h Y

end RadialTrace
end GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoUniformMaskScope
