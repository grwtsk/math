/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Tactic.Ring

/-! Arithmetic of signed-gap evaluation trees from `EchoConditioningDepth.md`.
The quadratic leaf contract states the divisibility furnished by character orthogonality. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.EchoConditioningDepth

/-- Indices are affine dimension, signed gap, and maximum binary restriction depth. -/
inductive GapTree : ℕ → ℤ → ℕ → Prop where
  | leaf {n : ℕ} {g : ℤ} (h : ∀ j : ℕ, 2 * j ≤ n + 1 → (2 : ℤ)^j ∣ g) :
      GapTree n g 0
  | deleteFree {n d : ℕ} {g : ℤ} : GapTree n g d → GapTree (n + 1) (2 * g) d
  | eliminatePair {n d : ℕ} {g : ℤ} : GapTree n g d → GapTree (n + 2) (2 * g) d
  | block {n d b a : ℕ} {g c : ℤ} (cost : b ≤ 2 * a) (factor : (2 : ℤ)^a ∣ c) :
      GapTree n g d → GapTree (n + b) (c * g) d
  | changeSign {n d : ℕ} {g : ℤ} : GapTree n g d → GapTree n (-g) d
  | split {n a b : ℕ} {x y : ℤ} :
      GapTree n x a → GapTree n y b → GapTree (n + 1) (x + y) (max a b + 1)

private theorem double_dvd {j : ℕ} {g : ℤ} (h : (2 : ℤ)^j ∣ g) :
    (2 : ℤ)^(j + 1) ∣ 2 * g := by
  obtain ⟨c, rfl⟩ := h
  refine ⟨c, ?_⟩
  rw [pow_succ]
  ring

/-- Free deletion, two-bit evaluation and affine branching preserve a common
power-of-two divisor controlled by the difference between dimension and depth. -/
theorem tree_divisibility {n d : ℕ} {g : ℤ} (tree : GapTree n g d) :
    ∀ j : ℕ, 2 * j + d ≤ n + 1 → (2 : ℤ)^j ∣ g := by
  induction tree with
  | leaf leaf_dvd =>
    intro j hj
    exact leaf_dvd j (by omega)
  | deleteFree _ ih =>
    intro j hj
    cases j with
    | zero => simp
    | succ j => exact double_dvd (ih j (by omega))
  | eliminatePair _ ih =>
    intro j hj
    cases j with
    | zero => simp
    | succ j => exact double_dvd (ih j (by omega))
  | @block n d b a g c cost factor _ ih =>
    intro j hj
    obtain ⟨w, hw⟩ := factor
    by_cases hja : j ≤ a
    · refine ⟨(2 : ℤ)^(a - j) * w * g, ?_⟩
      have eqpow : (2 : ℤ)^a = 2^j * 2^(a-j) := by
        rw [← pow_add]
        congr 1
        omega
      rw [hw, eqpow]
      ring
    · obtain ⟨v, hv⟩ := ih (j - a) (by omega)
      have eqpow : (2 : ℤ)^j = 2^a * 2^(j-a) := by
        rw [← pow_add]
        congr 1
        omega
      refine ⟨w * v, ?_⟩
      rw [hw, hv, eqpow]
      ring
  | changeSign _ ih =>
    intro j hj
    obtain ⟨c, hc⟩ := ih j hj
    refine ⟨-c, ?_⟩
    rw [hc]
    ring
  | split _ _ left right =>
    intro j hj
    obtain ⟨a, ha⟩ := left j (by omega)
    obtain ⟨b, hb⟩ := right j (by omega)
    refine ⟨a + b, ?_⟩
    rw [ha, hb]
    ring

/-- A missing factor of two gives a worst-path lower bound on the restriction depth. -/
theorem depth_bound {n d v : ℕ} {g : ℤ} (tree : GapTree n g d)
    (h : ¬ (2 : ℤ)^(v + 1) ∣ g) : n ≤ 2 * v + d := by
  by_contra! hn
  exact h (tree_divisibility tree (v + 1) (by omega))

end GRWTSK.QuantumComputation.EchoConditioningDepth
