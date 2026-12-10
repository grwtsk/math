/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.CyclotomicCoordinates
import Mathlib.Data.Fintype.Pi
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic

/-!
# Integral propagation for finite H/T/CNOT circuits

The state stores four integer coordinates per computational basis vector.
Only a Hadamard gate changes the common amplitude denominator. All gate
actions and both normalization identities are constructed explicitly.
-/

open scoped BigOperators

namespace GRWTSK.QuantumReconstruction.GaloisBridge

abbrev Basis (n : ℕ) := Fin n → Bool
abbrev State (n : ℕ) := Basis n → CyclotomicInt

/-- Flip one specified bit; this is its own inverse. -/
def flipBit {n : ℕ} (wire : Fin n) (x : Basis n) : Basis n :=
  Function.update x wire (!x wire)

@[simp] theorem flipBit_same {n : ℕ} (wire : Fin n) (x : Basis n) :
    flipBit wire x wire = !x wire := by simp [flipBit]

@[simp] theorem flipBit_other {n : ℕ} (wire j : Fin n) (x : Basis n)
    (h : j ≠ wire) : flipBit wire x j = x j := by simp [flipBit, h]

@[simp] theorem flipBit_flipBit {n : ℕ} (wire : Fin n) (x : Basis n) :
    flipBit wire (flipBit wire x) = x := by
  funext j
  by_cases h : j = wire
  · subst j; simp
  · simp [flipBit_other, h]

def flipEquiv {n : ℕ} (wire : Fin n) : Basis n ≃ Basis n where
  toFun := flipBit wire
  invFun := flipBit wire
  left_inv := flipBit_flipBit wire
  right_inv := flipBit_flipBit wire

/-- Classical CNOT action on computational-basis strings. -/
def cnotBits {n : ℕ} (control target : Fin n) (x : Basis n) : Basis n :=
  if x control then flipBit target x else x

@[simp] theorem cnotBits_control {n : ℕ} (control target : Fin n)
    (h : control ≠ target) (x : Basis n) :
    cnotBits control target x control = x control := by
  cases hx : x control <;> simp [cnotBits, hx, h]

@[simp] theorem cnotBits_cnotBits {n : ℕ} (control target : Fin n)
    (h : control ≠ target) (x : Basis n) :
    cnotBits control target (cnotBits control target x) = x := by
  simp only [cnotBits, ite_apply]
  cases hx : x control <;> simp [hx, flipBit_other, h]

def cnotEquiv {n : ℕ} (control target : Fin n) (h : control ≠ target) :
    Basis n ≃ Basis n where
  toFun := cnotBits control target
  invFun := cnotBits control target
  left_inv := cnotBits_cnotBits control target h
  right_inv := cnotBits_cnotBits control target h

/-- Every gate is valid on its register by construction. -/
inductive Gate (n : ℕ) where
  | h (wire : Fin n)
  | t (wire : Fin n)
  | cx (control target : Fin n) (distinct : control ≠ target)

def hadamardNumerator {n : ℕ} (wire : Fin n) (s : State n) (x : Basis n) :
    CyclotomicInt :=
  if x wire then CyclotomicInt.sub (s (flipBit wire x)) (s x)
  else CyclotomicInt.add (s x) (s (flipBit wire x))

def step {n : ℕ} (g : Gate n) (s : State n) : State n :=
  match g with
  | .h wire => hadamardNumerator wire s
  | .t wire => fun x => if x wire then CyclotomicInt.phase (s x) else s x
  | .cx control target _ => fun x => s (cnotBits control target x)

def hCost {n : ℕ} : Gate n → ℕ
  | .h _ => 1
  | _ => 0

def hCount {n : ℕ} : List (Gate n) → ℕ
  | [] => 0
  | g :: gs => hCost g + hCount gs

/-- Gate lists are evaluated from left to right. -/
def run {n : ℕ} : List (Gate n) → State n → State n
  | [], s => s
  | g :: gs, s => run gs (step g s)

def initial {n : ℕ} (input : Basis n) : State n :=
  fun x => if x = input then CyclotomicInt.one else CyclotomicInt.zero

def total {n : ℕ} (F : CyclotomicInt → ℤ) (s : State n) : ℤ :=
  ∑ x, F (s x)

theorem total_hadamard {n : ℕ} (wire : Fin n) (s : State n)
    (F : CyclotomicInt → ℤ)
    (hpair : ∀ a b, F (CyclotomicInt.add a b) + F (CyclotomicInt.sub a b) =
      2 * (F a + F b)) :
    total F (hadamardNumerator wire s) = 2 * total F s := by
  have hp (x : Basis n) :
      F (hadamardNumerator wire s x) +
        F (hadamardNumerator wire s (flipBit wire x)) =
      2 * (F (s x) + F (s (flipBit wire x))) := by
    cases hx : x wire
    · simpa [hadamardNumerator, hx] using hpair (s x) (s (flipBit wire x))
    · simpa [hadamardNumerator, hx, add_comm] using
        hpair (s (flipBit wire x)) (s x)
  have hs := Finset.sum_congr (s₁ := (Finset.univ : Finset (Basis n)))
    (s₂ := Finset.univ) rfl (fun x _ => hp x)
  have hflip (f : Basis n → ℤ) : (∑ x, f (flipBit wire x)) = ∑ x, f x :=
    Equiv.sum_comp (flipEquiv wire) f
  simp only [Finset.sum_add_distrib, ← Finset.mul_sum] at hs
  rw [hflip (fun x => F (hadamardNumerator wire s x)),
    hflip (fun x => F (s x))] at hs
  unfold total
  linarith

theorem total_step {n : ℕ} (g : Gate n) (s : State n)
    (F : CyclotomicInt → ℤ)
    (hpair : ∀ a b, F (CyclotomicInt.add a b) + F (CyclotomicInt.sub a b) =
      2 * (F a + F b))
    (hphase : ∀ a, F (CyclotomicInt.phase a) = F a) :
    total F (step g s) = (2 : ℤ) ^ hCost g * total F s := by
  cases g with
  | h wire => simpa [step, hCost] using total_hadamard wire s F hpair
  | t wire =>
      simp only [hCost, pow_zero, one_mul, total, step]
      apply Finset.sum_congr rfl
      intro x _
      cases x wire <;> simp [hphase]
  | cx control target h =>
      simp only [hCost, pow_zero, one_mul, total, step]
      exact Equiv.sum_comp (cnotEquiv control target h) (fun x => F (s x))

theorem total_run {n : ℕ} (gs : List (Gate n)) (s : State n)
    (F : CyclotomicInt → ℤ)
    (hpair : ∀ a b, F (CyclotomicInt.add a b) + F (CyclotomicInt.sub a b) =
      2 * (F a + F b))
    (hphase : ∀ a, F (CyclotomicInt.phase a) = F a) :
    total F (run gs s) = (2 : ℤ) ^ hCount gs * total F s := by
  induction gs generalizing s with
  | nil => simp [run, hCount]
  | cons g gs ih =>
      simp only [run, hCount]
      rw [ih, total_step g s F hpair hphase, pow_add]
      ring

theorem total_initial {n : ℕ} (input : Basis n)
    (F : CyclotomicInt → ℤ) (hzero : F CyclotomicInt.zero = 0) :
    total F (initial input) = F CyclotomicInt.one := by
  simp [total, initial, apply_ite, hzero]

/-- Both exact integer normalization identities hold for the constructed state. -/
theorem totals_run {n : ℕ} (gs : List (Gate n)) (input : Basis n) :
    (∑ x, CyclotomicInt.rationalPart (run gs (initial input) x)) =
        (2 : ℤ) ^ hCount gs ∧
      (∑ x, CyclotomicInt.radicalPart (run gs (initial input) x)) = 0 := by
  constructor
  · change total CyclotomicInt.rationalPart _ = _
    rw [total_run gs _ _ CyclotomicInt.rationalPart_parallelogram
      CyclotomicInt.rationalPart_phase,
      total_initial input _ CyclotomicInt.rationalPart_zero]
    simp [CyclotomicInt.rationalPart_one]
  · change total CyclotomicInt.radicalPart _ = _
    rw [total_run gs _ _ CyclotomicInt.radicalPart_parallelogram
      CyclotomicInt.radicalPart_phase,
      total_initial input _ CyclotomicInt.radicalPart_zero]
    simp [CyclotomicInt.radicalPart_one]

/-- Interpret the common numerator using denominator `r^h`. -/
noncomputable def decoded {n : ℕ} (s : State n) (r : ℝ) (h : ℕ) : Basis n → ℂ :=
  fun x => CyclotomicInt.eval (s x) r / (r : ℂ) ^ h

/-- Ordinary complex H/T/CNOT action, evaluated at the selected real root.
For `r = sqrt 2` these are the standard quantum gates. -/
noncomputable def complexStep {n : ℕ} (r : ℝ) (g : Gate n)
    (s : Basis n → ℂ) : Basis n → ℂ :=
  match g with
  | .h wire => fun x =>
      if x wire then (s (flipBit wire x) - s x) / (r : ℂ)
      else (s x + s (flipBit wire x)) / (r : ℂ)
  | .t wire => fun x => if x wire then CyclotomicInt.omega r * s x else s x
  | .cx control target _ => fun x => s (cnotBits control target x)

noncomputable def complexRun {n : ℕ} (r : ℝ) :
    List (Gate n) → (Basis n → ℂ) → (Basis n → ℂ)
  | [], s => s
  | g :: gs, s => complexRun r gs (complexStep r g s)

/-- The integer update reproduces the corresponding complex gate exactly. -/
theorem decoded_step {n : ℕ} (g : Gate n) (s : State n) (r : ℝ) (h : ℕ)
    (hr : r ^ 2 = 2) :
    decoded (step g s) r (h + hCost g) = complexStep r g (decoded s r h) := by
  funext x
  cases g with
  | h wire =>
      cases hx : x wire <;>
        simp [decoded, step, hadamardNumerator, complexStep, hCost, hx,
          pow_succ, add_div, sub_div, div_div]
  | t wire =>
      cases hx : x wire <;>
        simp [decoded, step, complexStep, hCost, hx, CyclotomicInt.eval_phase _ _ hr,
          mul_div_assoc]
  | cx control target hne => rfl

/-- Source-preserving circuit comparison, including the exact denominator. -/
theorem run_decoded {n : ℕ} (gs : List (Gate n)) (s : State n) (r : ℝ) (h : ℕ)
    (hr : r ^ 2 = 2) :
    decoded (run gs s) r (h + hCount gs) = complexRun r gs (decoded s r h) := by
  induction gs generalizing s h with
  | nil => simp [run, hCount, complexRun]
  | cons g gs ih =>
      simp only [run, hCount, complexRun]
      rw [← Nat.add_assoc, ih, decoded_step g s r h hr]

noncomputable def basisAmplitude {n : ℕ} (input : Basis n) : Basis n → ℂ :=
  fun x => if x = input then 1 else 0

theorem decoded_initial {n : ℕ} (input : Basis n) (r : ℝ) :
    decoded (initial input) r 0 = basisAmplitude input := by
  funext x
  by_cases hx : x = input <;> simp [decoded, initial, basisAmplitude, hx]

/-- No externally supplied coefficient or amplitude correspondence is needed. -/
theorem run_decoded_from_basis {n : ℕ} (gs : List (Gate n)) (input : Basis n)
    (r : ℝ) (hr : r ^ 2 = 2) :
    decoded (run gs (initial input)) r (hCount gs) =
      complexRun r gs (basisAmplitude input) := by
  simpa only [Nat.zero_add, decoded_initial] using run_decoded gs (initial input) r 0 hr

end GRWTSK.QuantumReconstruction.GaloisBridge
