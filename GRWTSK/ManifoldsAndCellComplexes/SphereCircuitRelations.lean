/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Logic.Function.Iterate
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Pi
import Mathlib.Tactic

/-!
# Relations that a proposed sphere realization must preserve

These are algebraic obstructions on supplied types and transition maps, not
proofs that exotic four-spheres exist or that arbitrary quantum gates have a
geometric realization. The regular smooth-family/Ehresmann argument is an
analytic-geometric obligation recorded in the adjacent provenance.

Contribution: OpenAI ChatGPT assisted derivation and formalization.
-/

set_option autoImplicit false

namespace GRWTSK.Topology.SphereCircuitRelations

/-- A profile coordinate is a bit assignment; this is a finite index type. -/
abbrev Profile (n : ℕ) := Fin n → Bool

theorem profile_card (n : ℕ) : Fintype.card (Profile n) = 2 ^ n := by
  simp [Profile]

theorem two_color_profile_card (n : ℕ) :
    Fintype.card (Profile n × Profile n) = 4 ^ n := by
  rw [Fintype.card_prod, profile_card, ← mul_pow]
  norm_num

/-- Equal represented coordinates permit an exact decoder only if the original
observable is constant on the corresponding fibers. -/
theorem decoder_fiber_condition {Source Code Value : Type*}
    (encode : Source → Code) (decode : Code → Value) (observable : Source → Value)
    (faithful : ∀ x, decode (encode x) = observable x)
    {x y : Source} (collision : encode x = encode y) : observable x = observable y := by
  rw [← faithful x, collision, faithful y]

theorem no_decoder_of_distinguished_collision {Source Code Value : Type*}
    (encode : Source → Code) (observable : Source → Value) (x y : Source)
    (collision : encode x = encode y) (distinct : observable x ≠ observable y) :
    ¬ ∃ decode : Code → Value, ∀ z, decode (encode z) = observable z := by
  rintro ⟨decode, faithful⟩
  exact distinct (decoder_fiber_condition encode decode observable faithful collision)

/-- An action that advances connected-sum labels advances them on every iterate. -/
theorem iterate_advances {Sphere : Type*} (T : Sphere → Sphere) (sigma : ℕ → Sphere)
    (advance : ∀ r, T (sigma r) = sigma (r + 1)) (k r : ℕ) :
    T^[k] (sigma r) = sigma (r + k) := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Function.iterate_succ_apply', ih, advance]
    simp only [Nat.add_assoc]

/-- In particular, the T-gate relation cannot be represented by an indefinitely
strict connected-sum increment. Injectivity is an explicit geometric premise. -/
theorem no_order_eight_increment {Sphere : Type*} (T : Sphere → Sphere)
    (sigma : ℕ → Sphere) (distinct : Function.Injective sigma)
    (advance : ∀ r, T (sigma r) = sigma (r + 1)) :
    ¬ (∀ x, T^[8] x = x) := by
  intro orderEight
  have h := orderEight (sigma 0)
  rw [iterate_advances T sigma advance 8 0] at h
  have hn := distinct h
  omega

theorem no_positive_period_increment {Sphere : Type*} (T : Sphere → Sphere)
    (sigma : ℕ → Sphere) (distinct : Function.Injective sigma)
    (advance : ∀ r, T (sigma r) = sigma (r + 1)) (k : ℕ) (positive : 0 < k) :
    ¬ (∀ x, T^[k] x = x) := by
  intro periodic
  have h := periodic (sigma 0)
  rw [iterate_advances T sigma advance k 0, Nat.zero_add] at h
  have hn := distinct h
  omega

/-- A quantity monotone under both a reversible gate and its inverse is constant
along that gate. A useful work potential therefore needs remaining-source or
refinement data, or explicit injections. -/
theorem reversible_monotone_constant {State : Type*} (T R : State → State)
    (potential : State → ℝ) (inverse : ∀ x, R (T x) = x)
    (forward : ∀ x, potential (T x) ≤ potential x)
    (backward : ∀ x, potential (R x) ≤ potential x) (x : State) :
    potential (T x) = potential x := by
  apply le_antisymm (forward x)
  simpa [inverse x] using backward (T x)

/-- The obstruction disappears once endpoint types are not required to be
distinct: the universal quantifier on that requirement is substantive. -/
theorem constant_family_respects_cycle :
    ∃ T : Unit → Unit, ∃ sigma : ℕ → Unit,
      (∀ r, T (sigma r) = sigma (r + 1)) ∧ (∀ x, T^[8] x = x) := by
  refine ⟨id, fun _ => (), ?_, ?_⟩ <;> simp

end GRWTSK.Topology.SphereCircuitRelations
