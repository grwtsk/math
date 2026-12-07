/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Std

/-!
# Timing bounds for an exact workload with sequential phases

A resource has a compulsory number of units and a positive upper bound on units
served per tick. The first theorem rounds its time up. Take the maximum across
resources allowed to overlap in one phase, then add across required sequential
phase occurrences. The resulting number solves the relaxed capacity constraints.
Concrete schedules can also have stalls or dependencies within a phase.

The consumer is the scaffold runtime's comparison of implementations with the
same required return, numeric semantics, and phase order. Supply lower bounds
on compulsory work for *every* candidate in scope, upper bounds on service rates,
and an upper timing endpoint for the observed execution. A sampled throughput
or an operation count for just one implementation does not establish those inputs.
The fixed-observable requirement follows the framing in this repository's
`GRWTSK/Combinatorics/ObservableResourceFrontier.lean`.

The desktop physical-computing collection, edition 1.0, §4.4, and the source
report *Physical efficiency of a finite signed Weil synchronization network*,
§§6.2 and 7.4, motivate resource charging and matched timing. This is an
integer-tick consequence for a supplied workload. Calibration, physical causes
of a timing residual, and independent review remain open.
-/

set_option autoImplicit false

namespace GRWTSK.ComputerScience.ResourceRateTiming

structure Demand where
  units : Nat
  capacity : Nat
  positive : 0 < capacity

/-- Least integral service time. Writing the positive case this way avoids
rounding down when the last tick is only partially occupied. -/
def Demand.ticks (d : Demand) : Nat :=
  match d.units with
  | 0 => 0
  | n + 1 => n / d.capacity + 1

theorem Demand.ticks_le_iff (d : Demand) (t : Nat) :
    d.ticks ≤ t ↔ d.units ≤ t * d.capacity := by
  cases d with
  | mk units capacity positive =>
    cases units with
    | zero => simp [Demand.ticks]
    | succ n =>
      change n / capacity + 1 ≤ t ↔ n + 1 ≤ t * capacity
      exact Nat.div_lt_iff_lt_mul positive

/-- The strongest of the individual resource bounds within a phase. -/
def phaseFloor : List Demand → Nat
  | [] => 0
  | d :: rest => max d.ticks (phaseFloor rest)

theorem phaseFloor_le_iff (resources : List Demand) (t : Nat) :
    phaseFloor resources ≤ t ↔ ∀ d ∈ resources, d.units ≤ t * d.capacity := by
  induction resources with
  | nil => simp [phaseFloor]
  | cons d rest ih =>
    simp [phaseFloor, Nat.max_le, Demand.ticks_le_iff, ih]

variable {Phase : Type} (resources : Phase → List Demand)

/-- Each list entry denotes one compulsory phase occurrence in serial order. -/
def serialFloor (phases : List Phase) : Nat := (phases.map (phaseFloor ∘ resources)).sum

theorem serialFloor_le (phases : List Phase) (duration : Phase → Nat) (elapsed : Nat)
    (served : ∀ p ∈ phases, ∀ d ∈ resources p, d.units ≤ duration p * d.capacity)
    (serial : (phases.map duration).sum ≤ elapsed) :
    serialFloor resources phases ≤ elapsed := by
  apply Nat.le_trans _ serial
  clear serial
  induction phases with
  | nil => simp [serialFloor]
  | cons p tail ih =>
    apply Nat.add_le_add ((phaseFloor_le_iff _ _).2 (served p (by simp)))
    apply ih
    intro q hq
    exact served q (by simp [hq])

/-- The relaxed bound is attained by choosing each phase floor as its duration.
Realizing those durations simultaneously on hardware requires a schedule. -/
theorem serialFloor_attained_in_relaxation (phases : List Phase) :
    ∃ duration : Phase → Nat,
      (∀ p ∈ phases, ∀ d ∈ resources p, d.units ≤ duration p * d.capacity) ∧
      (phases.map duration).sum = serialFloor resources phases := by
  refine ⟨phaseFloor ∘ resources, ?_, rfl⟩
  intro p _
  exact (phaseFloor_le_iff _ _).1 (Nat.le_refl _)

/-- An upper timing endpoint inside the stated allowance bounds the gap to
each admissible competitor, including a faster execution yet to be observed. -/
theorem within_allowance_of_endpoint (phases : List Phase)
    (observed endpoint allowance : Nat) (covers : observed ≤ endpoint)
    (nearFloor : endpoint ≤ serialFloor resources phases + allowance)
    (rivalDuration : Phase → Nat) (rivalElapsed : Nat)
    (served : ∀ p ∈ phases, ∀ d ∈ resources p, d.units ≤ rivalDuration p * d.capacity)
    (serial : (phases.map rivalDuration).sum ≤ rivalElapsed) :
    observed ≤ rivalElapsed + allowance := by
  exact Nat.le_trans covers (Nat.le_trans nearFloor
    (Nat.add_le_add_right (serialFloor_le resources phases rivalDuration rivalElapsed served serial) _))

/-- With only an additive timing observation, a positive residual admits
distinct attributions to implementation overhead and physical noise. -/
theorem residual_nonidentifiability (floor residual : Nat) (positive : 0 < residual) :
    ∃ a b : Nat × Nat, a ≠ b ∧ floor + a.1 + a.2 = floor + residual ∧
      floor + b.1 + b.2 = floor + residual := by
  refine ⟨(residual, 0), (0, residual), ?_, by simp, by simp⟩
  intro h
  have hzero := congrArg Prod.fst h
  exact (Nat.ne_of_gt positive) hzero

end GRWTSK.ComputerScience.ResourceRateTiming
