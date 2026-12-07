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

/-! ## Headroom with a measured component

Time the component in disjoint intervals within the same whole run. Subtract
their combined duration from the whole to obtain the remaining time.
Let `L` bound the original whole time from below and `P` bound the original
component from above. Every rival in the chosen class has component time at
least `F`. Its remaining work can shrink by at most `D` ticks. The possible
saving is at most `S = P + D - F` (natural subtraction). If `S < L` the
whole-run speedup is bounded above by `L / (L - S)` as a *rational* ratio.

This uses the dependence between numerator and denominator: a larger original
time with the same absolute saving gives a smaller speedup. With `D = F = 0`
the result specializes the fixed-work argument of Gene M. Amdahl, AFIPS 1967,
pp. 483–485 (https://doi.org/10.1145/1465482.1465560), to component elimination.
The endpoint formula permits deterministic measurement enclosures for `L` and
`P` or a declared sensitivity analysis. Timer overhead estimates and trial
scatter leave the deterministic enclosure and `D` to be established separately.

For example, 90 ticks outside a 10-tick component yields a fixed-remainder cap
of 100/90. A rival with 1 tick of other work and the same 10-tick component
takes 11 ticks. It violates the fixed-remainder premise and exceeds that cap.
-/

/-- The component and the allowed reduction in other work contribute to the
largest possible saving. A rival component floor can come from `serialFloor_le`. -/
theorem component_saving (remaining part upperPart drift floor rivalRemaining rival : Nat)
    (partUpper : part ≤ upperPart) (otherWork : remaining ≤ rivalRemaining + drift)
    (rivalLower : rivalRemaining + floor ≤ rival) :
    remaining + part ≤ rival + (upperPart + drift - floor) := by omega

/-- Write a ratio bound as a cross-product so integer division loses no
information. `saving < lower` makes the advertised denominator positive. -/
theorem speedup_bound_of_saving (whole rival lower saving : Nat)
    (wholeLower : lower ≤ whole) (improvement : whole ≤ rival + saving)
    (positiveDenominator : saving < lower) :
    whole * (lower - saving) ≤ rival * lower := by
  have split : whole = lower + (whole - lower) := by omega
  have rivalLower : (lower - saving) + (whole - lower) ≤ rival := by omega
  calc
    whole * (lower - saving) =
        lower * (lower - saving) + (whole - lower) * (lower - saving) := by
          conv => lhs; rw [split, Nat.add_mul]
    _ ≤ (lower - saving) * lower + (whole - lower) * lower := by
          rw [Nat.mul_comm lower (lower - saving)]
          exact Nat.add_le_add_left (Nat.mul_le_mul_left _ (Nat.sub_le ..)) _
    _ = ((lower - saving) + (whole - lower)) * lower := (Nat.add_mul ..).symm
    _ ≤ rival * lower := Nat.mul_le_mul_right _ rivalLower

/-- Apply the finite-endpoint speedup cap to any rival satisfying both the
component floor and the restriction on changes to its remaining work. -/
theorem component_speedup_bound (remaining part lower upperPart drift floor rivalRemaining rival : Nat)
    (wholeLower : lower ≤ remaining + part) (partUpper : part ≤ upperPart)
    (otherWork : remaining ≤ rivalRemaining + drift) (rivalLower : rivalRemaining + floor ≤ rival)
    (positiveDenominator : upperPart + drift - floor < lower) :
    (remaining + part) * (lower - (upperPart + drift - floor)) ≤ rival * lower :=
  speedup_bound_of_saving _ _ _ _ wholeLower
    (component_saving _ _ _ _ _ _ _ partUpper otherWork rivalLower) positiveDenominator

/-- Endpoint sharpness in the relaxation. Choose the original whole time at
its lower endpoint, the part at its upper endpoint, and realize the full drift
and rival floor. This only asserts existence of a compatible timing split. -/
theorem component_endpoint_sharp (lower upperPart drift floor : Nat)
    (partFits : upperPart ≤ lower) (driftFits : drift ≤ lower - upperPart)
    (floorFits : floor ≤ upperPart + drift) :
    (lower - upperPart) + upperPart = lower ∧
    ((lower - upperPart) - drift) + floor = lower - (upperPart + drift - floor) := by omega

/-- A completed same-output rival gives a lower bound on attainable speedup
from a lower endpoint for the original and an upper endpoint for the rival.
When interpreted as speedup, denominator and rival time must be positive. -/
theorem speedup_witness_of_endpoints (whole rival lower upper numerator denominator : Nat)
    (wholeLower : lower ≤ whole) (rivalUpper : rival ≤ upper)
    (witness : numerator * upper ≤ denominator * lower) :
    numerator * rival ≤ denominator * whole :=
  Nat.le_trans (Nat.mul_le_mul_left _ rivalUpper)
    (Nat.le_trans witness (Nat.mul_le_mul_left _ wholeLower))

end GRWTSK.ComputerScience.ResourceRateTiming
