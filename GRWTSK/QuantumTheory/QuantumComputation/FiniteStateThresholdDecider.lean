/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import GRWTSK.QuantumTheory.QuantumComputation.UniformDecisionGap

/-!
# A finite-state sufficient condition for deciding a quantum threshold

A finite transition table reads the input from left to right. This file implements
that table on the same finite stack-machine model used to define P. Each input
bit takes one transition, and the empty-stack transition writes the decision
bit, restores the initial control state and halts.

For a family with the total gap, subtracting a strict error below 1/6 from
2/3 leaves the estimate above 1/2. Adding that error to 1/3 leaves it below
1/2. A rational estimate for each reachable state therefore fixes one Boolean
output per state. Inputs reaching the same state must give the same threshold
answer. The universal problem still asks for machines for families without a
known finite summary of this kind.
-/
set_option autoImplicit false

namespace GRWTSK.QuantumComputation.FiniteStateThresholdDecider

open MachineIntervalContract (BitMachine Bits RunsInTime)
open UniformDecisionClasses (Program ThresholdLanguage P acceptance)
open Turing StateTransition

variable {Q : Type} [Fintype Q]

/-- The second state component records whether the pop encountered the end. -/
def scanMachine (start : Q) (next : Q → Bool → Q) (output : Q → Bool) : BitMachine where
  tm := {
    K := Unit, k₀ := (), k₁ := (), Γ := fun _ => Bool, Λ := Unit, main := (),
    σ := Q × Bool, initialState := (start, false),
    m := fun _ => .pop () (fun s bit => match bit with
      | none => (s.1, true)
      | some b => (next s.1 b, false))
      (.branch Prod.snd
        (.push () (fun s => output s.1) (.load (fun _ => (start, false)) .halt))
        (.goto (fun _ => ()))) }
  inputAlphabet := Equiv.refl _
  outputAlphabet := Equiv.refl _
  stackFinite := fun _ => inferInstanceAs (Finite Bool)

private def reading (q : Q) (bits : Bits) : TM2.Cfg (fun _ : Unit => Bool) Unit (Q × Bool) :=
  ⟨some (), (q, false), fun _ => bits⟩

private theorem scan_cons (start : Q) (next : Q → Bool → Q) (output : Q → Bool)
    (q : Q) (b : Bool) (xs : Bits) :
    (scanMachine start next output).tm.step (reading q (b :: xs)) =
      some (reading (next q b) xs) := by
  rfl

private theorem scan_end (start : Q) (next : Q → Bool → Q) (output : Q → Bool) (q : Q) :
    (scanMachine start next output).tm.step (reading q []) =
      some (haltList (scanMachine start next output).tm [output q]) := by
  rfl

private theorem scan_iter (start : Q) (next : Q → Bool → Q) (output : Q → Bool)
    (bits : Bits) (q : Q) :
    (flip Option.bind (scanMachine start next output).tm.step)^[bits.length + 1]
      (some (reading q bits)) =
      some (haltList (scanMachine start next output).tm [output (bits.foldl next q)]) := by
  induction bits generalizing q with
  | nil => exact scan_end start next output q
  | cons b xs ih =>
    rw [List.length_cons, Function.iterate_succ_apply]
    change (flip Option.bind (scanMachine start next output).tm.step)^[xs.length + 1]
      ((scanMachine start next output).tm.step (reading q (b :: xs))) = _
    rw [scan_cons]
    exact ih (next q b)

/-- A fixed transition table has an actual bounded stack-machine run on every input. -/
theorem scan_runs (start : Q) (next : Q → Bool → Q) (output : Q → Bool) (bits : Bits) :
    RunsInTime (scanMachine start next output) bits [output (bits.foldl next start)]
      (bits.length + 1) := by
  refine ⟨{ steps := bits.length + 1, steps_le_m := le_rfl, evals_in_steps := ?_ }⟩
  change (flip Option.bind (scanMachine start next output).tm.step)^[bits.length + 1]
    (some (initList (scanMachine start next output).tm (bits.map id))) =
      some (haltList (scanMachine start next output).tm [output (bits.foldl next start)])
  erw [List.map_id]
  exact scan_iter start next output bits start

/-- A fixed finite table separating the two probability ranges yields a deterministic
polynomial-time decider for the corresponding threshold language. The machine
executes only table transitions; its input contains no acceptance probabilities. -/
theorem threshold_mem_P_of_finite_scan (F : Nat → Program)
    (start : Q) (next : Q → Bool → Q) (output : Q → Bool)
    (high : ∀ x : Bits, output (x.foldl next start) = true →
      (2 / 3 : ℝ) ≤ acceptance (F x.length) x)
    (low : ∀ x : Bits, output (x.foldl next start) = false →
      acceptance (F x.length) x ≤ (1 / 3 : ℝ)) :
    ThresholdLanguage F ∈ P := by
  refine ⟨scanMachine start next output, 1, 1, fun x => ?_⟩
  refine ⟨output (x.foldl next start), ?_, ?_⟩
  · obtain ⟨run⟩ := scan_runs start next output x
    exact ⟨{ run with steps_le_m := by simpa using run.steps_le_m.trans (Nat.le_succ _) }⟩
  · change _ ↔ (1 / 2 : ℝ) < _
    constructor
    · intro h
      linarith [high x h]
    · intro above
      cases h : output (x.foldl next start)
      · exfalso
        linarith [low x h]
      · rfl

/-- A rational readout within one sixth of the true probability suffices if its
state is obtained by a fixed finite scan. Each state can store its comparison
bit in advance. A family whose required memory grows with input length need
not admit such a table. At error exactly one sixth both endpoints could give
the estimate one half. -/
theorem threshold_mem_P_of_finite_estimate (F : Nat → Program)
    (gap : UniformDecisionClasses.TotalGap F)
    (start : Q) (next : Q → Bool → Q) (estimate : Q → ℚ)
    (accurate : ∀ x : Bits,
      |(estimate (x.foldl next start) : ℝ) - acceptance (F x.length) x| < 1 / 6) :
    ThresholdLanguage F ∈ P := by
  apply threshold_mem_P_of_finite_scan F start next (fun q => decide ((1 / 2 : ℚ) < estimate q))
  · intro x h
    have hq : (1 / 2 : ℚ) < estimate (x.foldl next start) := of_decide_eq_true h
    have hr : (1 / 2 : ℝ) < (estimate (x.foldl next start) : ℝ) := by
      simpa only [Rat.cast_div, Rat.cast_one, Rat.cast_ofNat] using ((Rat.cast_lt (K := ℝ)).2 hq)
    rcases gap x with high | low
    · exact high
    · linarith [(abs_lt.mp (accurate x)).2]
  · intro x h
    have hq : estimate (x.foldl next start) ≤ (1 / 2 : ℚ) := le_of_not_gt (of_decide_eq_false h)
    have hr : (estimate (x.foldl next start) : ℝ) ≤ (1 / 2 : ℝ) := by
      simpa only [Rat.cast_div, Rat.cast_one, Rat.cast_ofNat] using ((Rat.cast_le (K := ℝ)).2 hq)
    rcases gap x with high | low
    · linarith [(abs_lt.mp (accurate x)).1]
    · exact low

end GRWTSK.QuantumComputation.FiniteStateThresholdDecider
