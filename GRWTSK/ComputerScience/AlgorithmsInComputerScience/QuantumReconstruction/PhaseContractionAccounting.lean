/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.MixedPhaseElimination
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.SourceSignatureFourier
import Mathlib.Tactic

/-!
# Finite contraction counts, original bias and the spike obstruction

Local attribution: grwtsk contributors. OpenAI ChatGPT formalization assistance.
SOURCE_PROOF_CANDIDATE; native verification NOT_RUN.
The counts below are explicit table-entry and branch counts. They do not
measure the running time of an arbitrary function. Relating the actual
implementation's work and live-variable scopes to the ledger is still needed.
-/

set_option autoImplicit false
open scoped BigOperators
noncomputable section
namespace GRWTSK.QuantumReconstruction.PhaseContractionAccounting

open GRWTSK.QuantumComputation.PathAmplitude
open GRWTSK.QuantumComputation.CircuitSource (phaseReal)
open BinarySignatureFourier SourceSignatureFourier

/-- An eighth-root phase is represented in the four-slot integer basis
1, omega, omega^2, omega^3, using omega^4=-1. -/
def unitCoefficient (r : ZMod 8) (j : Fin 4) : Int :=
  if r.val % 4 = j.val then (if r.val < 4 then 1 else -1) else 0

theorem unitCoefficient_bounds (r : ZMod 8) (j : Fin 4) :
    -1 ≤ unitCoefficient r j ∧ unitCoefficient r j ≤ 1 := by
  unfold unitCoefficient
  split_ifs <;> omega

theorem unitCoefficient_return (r : ZMod 8) :
    (∑ j : Fin 4, (unitCoefficient r j : ℂ)*root8 (j.val : ZMod 8)) = root8 r := by
  fin_cases r <;> apply Complex.ext <;>
    norm_num [unitCoefficient, Fin.sum_univ_succ, root8, phaseReal, phaseImag,
      Complex.mul_re, Complex.mul_im]

def phaseCoefficient {X : Type*} (s : Finset X) (f : X → ZMod 8) (j : Fin 4) : Int :=
  ∑ x ∈ s, unitCoefficient (f x) j

/-- A complete sum over L original terms has every integer coordinate in
[-L,L]. A proof of disjoint marginalization is required before applying
this to a compressed bucket or prefactor. -/
theorem phaseCoefficient_bounds {X : Type*} (s : Finset X) (f : X → ZMod 8) (j : Fin 4) :
    -(s.card : Int) ≤ phaseCoefficient s f j ∧
      phaseCoefficient s f j ≤ (s.card : Int) := by
  constructor
  · calc
      _ = ∑ _x ∈ s, (-1 : Int) := by simp
      _ ≤ _ := Finset.sum_le_sum (fun x _ => (unitCoefficient_bounds (f x) j).1)
  · calc
      _ ≤ ∑ _x ∈ s, (1 : Int) := Finset.sum_le_sum (fun x _ => (unitCoefficient_bounds (f x) j).2)
      _ = _ := by simp

theorem phaseCoefficient_return {X : Type*} (s : Finset X) (f : X → ZMod 8) :
    (∑ j : Fin 4, (phaseCoefficient s f j : ℂ)*root8 (j.val : ZMod 8)) =
      ∑ x ∈ s, root8 (f x) := by
  unfold phaseCoefficient
  push_cast
  simp only [Finset.sum_mul]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro x _
  exact unitCoefficient_return (f x)

/-- Exact Hadamard-pair normalization using the complete Born mass, not an
assumed global output filter. -/
theorem selected_bias_identity {X : Type*} [Fintype X] (p : X → ℝ)
    (bit : X → Bool) :
    2*(∑ x, if bit x then p x else 0) =
      (∑ x, p x) - ∑ x, (if bit x then -1 else 1)*p x := by
  rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro x _
  cases h : bit x <;> simp [h] <;> ring

theorem bias_probability_of_total_one {X : Type*} [Fintype X]
    (p : X → ℝ) (bit : X → Bool) (h : ∑ x, p x = 1) :
    (∑ x, if bit x then p x else 0) =
      (1 - ∑ x, (if bit x then -1 else 1)*p x)/2 := by
  have hb := selected_bias_identity p bit
  rw [h] at hb
  linarith

/-- Exact CCZ parity expansion, used to compile the spike family's conjunction.
This is a local phase identity, not a formal proof of the complete gate word. -/
theorem ccz_phase (a b c : Bool) :
    4*MixedPhaseElimination.bit a*MixedPhaseElimination.bit b*MixedPhaseElimination.bit c =
      MixedPhaseElimination.bit a+MixedPhaseElimination.bit b+MixedPhaseElimination.bit c-
      MixedPhaseElimination.bit (xor a b)-MixedPhaseElimination.bit (xor a c)-
      MixedPhaseElimination.bit (xor b c)+MixedPhaseElimination.bit (xor (xor a b) c) := by
  cases a <;> cases b <;> cases c <;> decide

/-- The analytical comparison for a verified twist delta spectrum; it
does not assume the implementation has constructed this spectrum cheaply. -/
theorem delta_spectrum_uniform {n : Nat} (W : Bits n → ℝ)
    (h : ∀ t, fourier W t = if t=0 then 1 else 0) :
    W = spikeWeights n := by
  funext a
  have hi := inverse_raw W a
  simp_rw [h, mul_ite, mul_zero] at hi
  have hsum : (∑ t : Bits n, if t=0 then chi t a*1 else 0) = 1 := by
    rw [Finset.sum_eq_single 0]
    · simp
    · intro b _ hb; simp [hb]
    · simp
  rw [hsum] at hi
  unfold spikeWeights
  apply (eq_div_iff (ne_of_gt (size_pos n))).mpr
  rw [mul_comm]
  exact hi.symm

/-- A concrete all-coordinate comparison cannot remove the dimension factor
when the source spectrum is concentrated at the untwisted circuit. -/
theorem delta_spectrum_comparison {n : Nat} (W : Bits n → ℝ)
    (h : ∀ t, fourier W t = if t=0 then 1 else 0) (K : ℝ)
    (hread : (∑ e, W e)^2 ≤ K*(∑ e, (W e)^2)) :
    (2:ℝ)^n ≤ K := by
  rw [delta_spectrum_uniform W h] at hread
  exact spike_comparison_floor n K hread

/-- The actual produced table has exactly one entry per assignment to its
remaining neighbors. The list contains a width for each elimination bucket. -/
def bucketEntries (widths : List Nat) : Nat :=
  (widths.map (fun w => 2^w)).sum

theorem bucketEntries_le (widths : List Nat) (w : Nat)
    (h : ∀ j ∈ widths, j ≤ w) :
    bucketEntries widths ≤ widths.length*2^w := by
  induction widths with
  | nil => simp [bucketEntries]
  | cons j widths ih =>
    have hj := h j (by simp)
    have ht : ∀ k ∈ widths, k ≤ w := fun k hk => h k (by simp [hk])
    have hp : 2^j ≤ 2^w := Nat.pow_le_pow_right (by decide) hj
    have hi := ih ht
    simp only [bucketEntries, List.map_cons, List.sum_cons, List.length_cons] at *
    rw [Nat.add_mul]
    omega

/-- The route comparison uses the two exact enumeration scales. -/
def routeScale (w k : Nat) : Nat := min (2^(w+1)) (2^k)

def chooseBucket (w k : Nat) : Bool := decide (2^(w+1) ≤ 2^k)

theorem chosen_scale (w k : Nat) :
    (if chooseBucket w k then 2^(w+1) else 2^k) = routeScale w k := by
  unfold chooseBucket routeScale
  by_cases h : 2^(w+1) ≤ 2^k
  · simp [h,min_eq_left h]
  · simp [h,min_eq_right (le_of_not_ge h)]

theorem routeScale_le_of_either (w k B : Nat)
    (h : 2^(w+1) ≤ B ∨ 2^k ≤ B) : routeScale w k ≤ B := by
  rcases h with h | h
  · exact (min_le_left _ _).trans h
  · exact (min_le_right _ _).trans h

/-- Component costs add, not multiply. This is the exact finite ledger
inequality; a bound on all component widths/cutsets is not inferred. -/
theorem component_scale_budget {I : Type*} [Fintype I] (w k : I → Nat) (B : Nat)
    (h : ∀ i, 2^(w i+1) ≤ B ∨ 2^(k i) ≤ B) :
    (∑ i, routeScale (w i) (k i)) ≤ Fintype.card I * B := by
  calc
    _ ≤ ∑ _i : I, B := Finset.sum_le_sum (fun i _ => routeScale_le_of_either _ _ _ (h i))
    _ = _ := by simp

/-- Conservative polynomial ledger assembly. The premise on totalCost must
be justified by actual implementation operations, and includes failed probes,
conversion, coefficient arithmetic and verification. This theorem cannot
assign a unit cost to an arbitrary mathematical function. -/
theorem structural_cost_bound {I : Type*} [Fintype I] (N a : Nat)
    (w k : I → Nat) (totalCost : Nat)
    (hcount : Fintype.card I ≤ N+2)
    (h : ∀ i, 2^(w i+1) ≤ (N+2)^a ∨ 2^(k i) ≤ (N+2)^a)
    (hcost : totalCost ≤ (N+2)^14*(1+∑ i, routeScale (w i) (k i))) :
    totalCost ≤ (N+2)^14*(1+(N+2)^(a+1)) := by
  have hb := component_scale_budget w k ((N+2)^a) h
  have hc := Nat.mul_le_mul_right ((N+2)^a) hcount
  have hd : (∑ i, routeScale (w i) (k i)) ≤ (N+2)^(a+1) := by
    rw [pow_succ, Nat.mul_comm]
    exact hb.trans hc
  exact hcost.trans (Nat.mul_le_mul_left _ (Nat.add_le_add_left hd 1))

end GRWTSK.QuantumReconstruction.PhaseContractionAccounting
