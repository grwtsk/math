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

/-! ## Paired timing intervals

A single trace supplies a lower bound `lower` on original elapsed time and
an upper bound `saving` on the absolute saving available to a rival.
For a fixed remainder, the saving may be the sum of several disjoint timed
regions the rival can eliminate. Time shared by nested regions must be charged
only once. More generally, `component_saving` admits drift and a replacement
floor. Each pair retains the association of its endpoints.

Within one pair the worst ratio is attained in the interval relaxation at
`(lower, lower - saving)`. Increasing the original time by one tick while
holding the allowed saving fixed also increases the least rival time by one
tick. Hence a proposed ratio at least one bounds all outcomes precisely when
it passes the cross-product comparison at that endpoint. Take the conjunction
over the finite family. The sharp uniform ceiling is the largest paired ratio
for a nonempty family of positive remainders. The hypotheses apply to the
named trace or an execution known independently to lie in one of its intervals.
Repeated observations alone supply no coverage guarantee for future runs.
-/

structure TimingInterval where
  lower : Nat
  saving : Nat

/-- Check a rational ceiling simultaneously on the paired endpoints.
The interpretation as a speedup requires a positive denominator, a proposed
ratio at least one, and a positive remaining duration in each interval. -/
def pairedCeiling (rows : List TimingInterval) (numerator denominator : Nat) : Bool :=
  rows.all fun r => decide (r.lower * denominator ≤ (r.lower - r.saving) * numerator)

/-- Necessary and sufficient for the ceiling to cover every compatible
original/rival pair in every interval. The reverse implication tests each
attainable endpoint in the relaxation. -/
theorem pairedCeiling_iff (rows : List TimingInterval) (n d : Nat)
    (_denominator : 0 < d) (speedup : d ≤ n)
    (valid : ∀ r ∈ rows, r.saving < r.lower) :
    pairedCeiling rows n d = true ↔
      ∀ r ∈ rows, ∀ original rival : Nat,
        r.lower ≤ original → original ≤ rival + r.saving → original * d ≤ rival * n := by
  simp only [pairedCeiling, List.all_eq_true, decide_eq_true_eq]
  constructor
  · intro cert r member original rival lower saving
    have fits := valid r member
    have split : original = r.lower + (original - r.lower) := by omega
    have residual : r.lower - r.saving + (original - r.lower) ≤ rival := by omega
    calc
      original * d = r.lower * d + (original - r.lower) * d := by
        conv => lhs; rw [split, Nat.add_mul]
      _ ≤ (r.lower - r.saving) * n + (original - r.lower) * n :=
        Nat.add_le_add (cert r member) (Nat.mul_le_mul_left _ speedup)
      _ = (r.lower - r.saving + (original - r.lower)) * n := (Nat.add_mul ..).symm
      _ ≤ rival * n := Nat.mul_le_mul_right _ residual
  · intro cover r member
    have fits := valid r member
    exact cover r member r.lower (r.lower - r.saving) (Nat.le_refl _) (by omega)

/-- The pooled rectangle discards the correlation of the two endpoints.
Its ceiling is always accepted on the original pairs. -/
theorem pairedCeiling_of_pooled (rows : List TimingInterval) (lower upperSaving : Nat)
    (fits : upperSaving < lower)
    (covers : ∀ r ∈ rows, lower ≤ r.lower ∧ r.saving ≤ upperSaving) :
    pairedCeiling rows lower (lower - upperSaving) = true := by
  simp only [pairedCeiling, List.all_eq_true, decide_eq_true_eq]
  intro r member
  obtain ⟨whole, saving⟩ := covers r member
  exact speedup_bound_of_saving r.lower (r.lower - r.saving) lower upperSaving
    whole (by omega) fits

/-- Least uniform numerator for a specified reporting denominator. `Demand.ticks`
rounds each positive-remainder fraction upward before taking the maximum.
A zero remainder is outside the domain of the minimality theorem. -/
def leastPairedNumerator (denominator : Nat) : List TimingInterval → Nat
  | [] => 0
  | r :: rows =>
    let top := if h : r.saving < r.lower then
      (Demand.mk (r.lower * denominator) (r.lower - r.saving) (by omega)).ticks
      else 0
    max top (leastPairedNumerator denominator rows)

theorem leastPairedNumerator_le_iff (rows : List TimingInterval) (n d : Nat)
    (valid : ∀ r ∈ rows, r.saving < r.lower) :
    leastPairedNumerator d rows ≤ n ↔ pairedCeiling rows n d = true := by
  induction rows with
  | nil => simp [leastPairedNumerator, pairedCeiling]
  | cons r rows ih =>
    have pos := valid r (by simp)
    have tail := ih (fun s hs => valid s (by simp [hs]))
    simp [leastPairedNumerator, pos, Nat.max_le, Demand.ticks_le_iff, tail,
          pairedCeiling, Nat.mul_comm n (r.lower - r.saving)]

/-- One endpoint exceeding a proposed rational ceiling rules that ceiling out
for the family. All arithmetic uses exact cross-products. -/
theorem pairedCeiling_sharp (rows : List TimingInterval) (r : TimingInterval)
    (member : r ∈ rows) (n d : Nat)
    (tooSmall : (r.lower - r.saving) * n < r.lower * d) :
    pairedCeiling rows n d = false := by
  cases h : pairedCeiling rows n d with
  | false => rfl
  | true =>
    have allRows := List.all_eq_true.mp h
    exact False.elim ((Nat.not_le_of_gt tooSmall) (of_decide_eq_true (allRows r member)))

/-- The old method combines a duration and saving that occur in different
trials. The factor-two ceiling covers both actual trials. Pooling gives 10/(10-8). -/
example : pairedCeiling [⟨10, 5⟩, ⟨20, 8⟩] 2 1 = true ∧
    pairedCeiling [⟨10, 8⟩] 2 1 = false := by decide

/-- The two 8,192-update projection traces in scaffold commit `c3440a2`,
`verification/m5-accelerate/measurements.json`: integer nanoseconds for whole
time and the disjoint projection calls. At six decimal places, keeping the
pairs improves the old pooled 1.088613 ceiling to 1.087795. -/
example :
    leastPairedNumerator 1000000 [⟨11963232041, 965542049⟩, ⟨12385442167, 973802151⟩]
      = 1087795 ∧
    leastPairedNumerator 1000000 [⟨11963232041, 973802151⟩] = 1088613 := by decide

/-- Return the least six-decimal numerators for two disjoint components,
separately and jointly. Each triple gives whole time and the two exclusive
component times from that same trace. -/
private def profileCaps (rows : List (Nat × Nat × Nat)) : Nat × Nat × Nat :=
  let cap (selected : Nat → Nat → Nat) := leastPairedNumerator 1000000
    (rows.map fun (whole, a, p) => ⟨whole, selected a p⟩)
  (cap (fun a _ => a), cap (fun _ p => p), cap Nat.add)

/-- M5 attention tuning, before and after, using attention and projections in
that order. Source: scaffold `verification/m5-training-profile/results.json`,
SHA-256 `fd3039fe16f98e5cda45a395a0b63e5ceda00ed3c9478e58121661ae0595ab16`.
These integer calculations certify the supplied pairs' component-elimination
bounds at six decimal places. The profiler supplies the timing semantics. -/
example :
    profileCaps [(12555567666, 3668208059, 986341056),
                (12241626208, 3667944620, 990781887)]
      = (1427815, 1088063, 1614373) ∧
    profileCaps [(11514068917, 2857450478, 963525909),
                (11541914792, 2879493952, 975152283)]
      = (1332413, 1092285, 1501433) := by decide

end GRWTSK.ComputerScience.ResourceRateTiming
