/-
Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Algebra.Module.LinearMap.Defs

/-!
# Typed transport of a split acyclic contraction

The source and target modules are distinct types. A forward map from `C` to `E`
and a backward map from `E` to `C` satisfy `forward ∘ backward = id_E`, so the
target is a retract of the source. A supplied contraction of the entire source
then transports to the target. Square-zero differentials are also transported.

This is an algebraic theorem about supplied maps. It does not contract the
ordinary chain complex of a sphere, which has nonzero homology. A perturbation
onto a nonzero smaller complex requires additional transferred data. Grading,
finite bases and bounds, geometric seed construction, and smooth-sensitive
coverage are separate obligations. A finite nilpotent perturbation formula may
be used to supply the source contraction, without changing the comparison proof.
-/

namespace GRWTSK.SplitContraction

variable {R C E : Type*} [Semiring R]
  [AddCommMonoid C] [Module R C] [AddCommMonoid E] [Module R E]

/-- The homotopy obtained by mapping to the source, applying its homotopy,
and mapping back to the target. -/
def transportedHomotopy (forward : C →ₗ[R] E) (homotopy : C →ₗ[R] C)
    (backward : E →ₗ[R] C) : E →ₗ[R] E :=
  forward.comp (homotopy.comp backward)

@[simp] theorem transportedHomotopy_apply
    (forward : C →ₗ[R] E) (homotopy : C →ₗ[R] C) (backward : E →ₗ[R] C) (x : E) :
    transportedHomotopy forward homotopy backward x = forward (homotopy (backward x)) :=
  rfl

/-- A square-zero source differential induces a square-zero target differential
when the forward chain map has the supplied right inverse. -/
theorem transported_square_zero
    (source : C →ₗ[R] C) (target : E →ₗ[R] E)
    (forward : C →ₗ[R] E) (backward : E →ₗ[R] C)
    (hsource : source.comp source = 0)
    (hforward : target.comp forward = forward.comp source)
    (hsplit : forward.comp backward = LinearMap.id) :
    target.comp target = 0 := by
  apply LinearMap.ext
  intro x
  have hsplitAt : forward (backward x) = x :=
    congrArg (fun f : E →ₗ[R] E => f x) hsplit
  have hfirst : target (forward (backward x)) = forward (source (backward x)) :=
    congrArg (fun f : C →ₗ[R] E => f (backward x)) hforward
  have hsecond : target (forward (source (backward x))) =
      forward (source (source (backward x))) :=
    congrArg (fun f : C →ₗ[R] E => f (source (backward x))) hforward
  have hsourceAt : source (source (backward x)) = 0 :=
    congrArg (fun f : C →ₗ[R] C => f (backward x)) hsource
  change target (target x) = 0
  calc
    target (target x) = target (target (forward (backward x))) := by rw [hsplitAt]
    _ = target (forward (source (backward x))) := congrArg target hfirst
    _ = forward (source (source (backward x))) := hsecond
    _ = 0 := by rw [hsourceAt, map_zero]

/-- The typed split comparison transports the contraction identity. The split
identity is on the target: `forward ∘ backward = id_E`. -/
theorem transportedHomotopy_identity
    (source homotopy : C →ₗ[R] C) (target : E →ₗ[R] E)
    (forward : C →ₗ[R] E) (backward : E →ₗ[R] C)
    (hcontract : source.comp homotopy + homotopy.comp source = LinearMap.id)
    (hforward : target.comp forward = forward.comp source)
    (hbackward : source.comp backward = backward.comp target)
    (hsplit : forward.comp backward = LinearMap.id) :
    target.comp (transportedHomotopy forward homotopy backward) +
      (transportedHomotopy forward homotopy backward).comp target = LinearMap.id := by
  apply LinearMap.ext
  intro x
  have hforwardAt : target (forward (homotopy (backward x))) =
      forward (source (homotopy (backward x))) :=
    congrArg (fun f : C →ₗ[R] E => f (homotopy (backward x))) hforward
  have hbackwardAt : source (backward x) = backward (target x) :=
    congrArg (fun f : E →ₗ[R] C => f x) hbackward
  have hcontractAt : source (homotopy (backward x)) +
      homotopy (source (backward x)) = backward x :=
    congrArg (fun f : C →ₗ[R] C => f (backward x)) hcontract
  have hsplitAt : forward (backward x) = x :=
    congrArg (fun f : E →ₗ[R] E => f x) hsplit
  change target (forward (homotopy (backward x))) +
    forward (homotopy (backward (target x))) = x
  calc
    target (forward (homotopy (backward x))) +
        forward (homotopy (backward (target x))) =
        forward (source (homotopy (backward x))) +
          forward (homotopy (source (backward x))) := by
            rw [hforwardAt, ← hbackwardAt]
    _ = forward (source (homotopy (backward x)) + homotopy (source (backward x))) :=
      (forward.map_add _ _).symm
    _ = forward (backward x) := by rw [hcontractAt]
    _ = x := hsplitAt

/-- A square-zero differential and a contraction of the entire source give
both corresponding identities on its split target. -/
theorem transported_acyclic_data
    (source homotopy : C →ₗ[R] C) (target : E →ₗ[R] E)
    (forward : C →ₗ[R] E) (backward : E →ₗ[R] C)
    (hsource : source.comp source = 0)
    (hcontract : source.comp homotopy + homotopy.comp source = LinearMap.id)
    (hforward : target.comp forward = forward.comp source)
    (hbackward : source.comp backward = backward.comp target)
    (hsplit : forward.comp backward = LinearMap.id) :
    target.comp target = 0 ∧
      target.comp (transportedHomotopy forward homotopy backward) +
        (transportedHomotopy forward homotopy backward).comp target = LinearMap.id := by
  exact ⟨transported_square_zero source target forward backward hsource hforward hsplit,
    transportedHomotopy_identity source homotopy target forward backward
      hcontract hforward hbackward hsplit⟩

/-- The transported homotopy explicitly fills every target cycle. -/
theorem transported_cycle_filling
    (source homotopy : C →ₗ[R] C) (target : E →ₗ[R] E)
    (forward : C →ₗ[R] E) (backward : E →ₗ[R] C)
    (hcontract : source.comp homotopy + homotopy.comp source = LinearMap.id)
    (hforward : target.comp forward = forward.comp source)
    (hbackward : source.comp backward = backward.comp target)
    (hsplit : forward.comp backward = LinearMap.id)
    (x : E) (hcycle : target x = 0) :
    target (transportedHomotopy forward homotopy backward x) = x := by
  have hidentity := transportedHomotopy_identity source homotopy target forward backward
    hcontract hforward hbackward hsplit
  have hpoint := congrArg (fun f : E →ₗ[R] E => f x) hidentity
  simpa [LinearMap.add_apply, LinearMap.comp_apply, hcycle] using hpoint

end GRWTSK.SplitContraction
