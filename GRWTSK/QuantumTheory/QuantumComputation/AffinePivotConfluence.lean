/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import GRWTSK.QuantumTheory.QuantumComputation.EchoCharacterElimination

/-! # The signed terminal gap of the connected echo

Each `b i` pairs the `i`th bits of the two independent B registers. Products
of binary signs represent XOR of polynomial terms. The function on either A
register can be arbitrary. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.AffinePivotConfluence

open EchoCharacterElimination

abbrev Register (m : ℕ) := Fin m → Bool

/-- One coordinate of `s (A·B + A'·B') + (A+A')·(B+B')` over the binary field. -/
def coordinatePhase (s a a' : Bool) (b : Bool × Bool) : Bool :=
  (s && ((a && b.1) ^^ (a' && b.2))) ^^ ((a ^^ a') && (b.1 ^^ b.2))

/-- Sum over both B registers for the displayed terminal polynomial. -/
def pairedSum {m : ℕ} (s : Bool) (a a' : Register m) : ℤ :=
  ∑ b : Fin m → Bool × Bool, ∏ i, character (coordinatePhase s (a i) (a' i) (b i))

private theorem coordinate_sum (s a a' : Bool) :
    (∑ b : Bool × Bool, character (coordinatePhase s a a' b)) =
      if (if s then a = false ∧ a' = false else a = a') then (4 : ℤ) else 0 := by
  cases s <;> cases a <;> cases a' <;> decide

private theorem prod_indicator {m : ℕ} (P : Fin m → Prop) [DecidablePred P] :
    (∏ i, if P i then (4 : ℤ) else 0) = if ∀ i, P i then 4 ^ m else 0 := by
  classical
  by_cases h : ∀ i, P i
  · simp [h]
  · obtain ⟨i, hi⟩ := not_forall.mp h
    simp only [h, ↓reduceIte]
    exact Finset.prod_eq_zero (Finset.mem_univ i) (by simp [hi])

private theorem pairedSum_formula {m : ℕ} (s : Bool) (a a' : Register m) :
    pairedSum s a a' = if (if s then a = (fun _ => false) ∧ a' = (fun _ => false)
      else a = a') then (4 : ℤ) ^ m else 0 := by
  classical
  rw [pairedSum, ← Fintype.prod_sum (fun (i : Fin m) (b : Bool × Bool) =>
    character (coordinatePhase s (a i) (a' i) b))]
  simp_rw [coordinate_sum]
  rw [prod_indicator]
  cases s <;> simp [funext_iff, forall_and]

/-- The sum of `(-1)^g` over the selector and all four binary registers. -/
def terminalGap {m : ℕ} (ε : Bool) (f : Register m → Bool) : ℤ :=
  character ε * ∑ s : Bool, character s * ∑ a : Register m, ∑ a' : Register m,
    character (f a) * character (f a') * pairedSum s a a'

private theorem character_sq (b : Bool) : character b * character b = 1 := by
  cases b <;> decide

/-- At selector zero the B sums impose `a = a'`, and at selector one they
impose that both A registers vanish. The arbitrary phases cancel in both cases. -/
theorem terminalGap_eq {m : ℕ} (ε : Bool) (f : Register m → Bool) :
    terminalGap ε f = character ε * (2 : ℤ) ^ (2 * m) * (2 ^ m - 1) := by
  classical
  have hs₀ (a : Register m) : (∑ a' : Register m, character (f a) * character (f a') *
      pairedSum false a a') = 4 ^ m := by
    simp only [pairedSum_formula, Bool.false_eq_true, ↓reduceIte, mul_ite, mul_zero]
    simp [character_sq]
  have hs₁ (a : Register m) : (∑ a' : Register m, character (f a) * character (f a') *
      pairedSum true a a') = if a = (fun _ => false) then 4 ^ m else 0 := by
    by_cases ha : a = (fun _ => false)
    · subst a
      simp [pairedSum_formula, mul_ite, character_sq]
    · simp [pairedSum_formula, ha]
  have h4 : (4 : ℤ) ^ m = 2 ^ (2 * m) := by rw [pow_mul]; norm_num
  simp only [terminalGap, Fintype.sum_bool, hs₀, hs₁]
  have htrue : character true = -1 := rfl
  have hfalse : character false = 1 := rfl
  simp [htrue, hfalse, Register, h4]
  ring

end GRWTSK.QuantumComputation.AffinePivotConfluence
