/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Data.Int.Basic

namespace GRWTSK.QuantumComputation.GHZHadamardSweep

/-- The integer numerator of a Hadamard matrix entry, indexed by output and input. -/
def entry (out inp : Bool) : ℤ := if out && inp then -1 else 1

/-- Consecutive Hadamards cancel after division by their common denominator two. -/
theorem hadamard_pair (a b : Bool) :
    entry a false * entry false b + entry a true * entry true b =
      (if a = b then 2 else 0) := by
  cases a <;> cases b <;> decide

/-- The entries of (H ⊗ H) CX₀₁ and CX₁₀ (H ⊗ H), scaled by two. -/
theorem reverse_cnot (a b j k : Bool) :
    entry j a * entry k (a ^^ b) = entry (j ^^ k) a * entry k b := by
  cases a <;> cases b <;> cases j <;> cases k <;> decide

/-- Swapping wires exchanges the tensor factors carrying a pending Hadamard. -/
theorem swap_single (a b j k : Bool) :
    (if k = a then entry j b else 0) =
      entry j b * (if k = a then 1 else 0) := by
  cases a <;> cases b <;> cases j <;> cases k <;> decide

end GRWTSK.QuantumComputation.GHZHadamardSweep
