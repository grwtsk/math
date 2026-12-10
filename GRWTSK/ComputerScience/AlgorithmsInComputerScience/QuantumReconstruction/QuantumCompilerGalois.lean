/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.QuantumGaloisBridge
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.QuantumPathCompiler

/-!
# The existing circuit representation and the Galois probability bridge

This adapter consumes the actual `QuantumPathCompiler.Circuit` and its
wire-validity predicate. It preserves the gate order, every wire, the input,
the readout and the Hadamard count. It does not assert a correspondence
between emitted CNF solutions and quantum amplitudes.
-/

open scoped BigOperators

namespace GRWTSK.QuantumReconstruction.GaloisBridge.Compiler

/-- Read a valid source gate as a gate on the finite register. -/
def typedGate (q : ℕ) (g : QuantumPathCompiler.Gate)
    (hg : QuantumPathCompiler.validGate q g) : GaloisBridge.Gate q :=
  match g with
  | .h wire => .h ⟨wire, hg⟩
  | .t wire => .t ⟨wire, hg⟩
  | .cx control target =>
      .cx ⟨control, hg.1⟩ ⟨target, hg.2.1⟩ (fun h => hg.2.2 (Fin.mk.inj h))

/-- This structurally recursive translation does not introduce extra gates. -/
def typedGates (q : ℕ) (gs : List QuantumPathCompiler.Gate)
    (hgs : ∀ g ∈ gs, QuantumPathCompiler.validGate q g) : List (GaloisBridge.Gate q) :=
  match gs with
  | [] => []
  | g :: rest => typedGate q g (hgs g (by simp)) ::
      typedGates q rest (fun k hk => hgs k (by simp [hk]))

theorem typedGates_length (q : ℕ) (gs : List QuantumPathCompiler.Gate) :
    ∀ hgs, (typedGates q gs hgs).length = gs.length := by
  induction gs with
  | nil => intro hgs; rfl
  | cons g rest ih => intro hgs; simp [typedGates, ih]

/-- The bridge denominator is exactly the emitter's existing Hadamard count. -/
theorem typedGates_hCount (q : ℕ) (gs : List QuantumPathCompiler.Gate) :
    ∀ hgs, GaloisBridge.hCount (typedGates q gs hgs) = QuantumPathCompiler.hCount gs := by
  induction gs with
  | nil => intro hgs; rfl
  | cons g rest ih =>
      intro hgs
      cases g <;> simp [typedGates, GaloisBridge.hCount, QuantumPathCompiler.hCount,
        typedGate, hCost, ih]

def gates (C : QuantumPathCompiler.Circuit) (hC : QuantumPathCompiler.Valid C) :
    List (GaloisBridge.Gate C.q) := typedGates C.q C.gates hC.2

def input (C : QuantumPathCompiler.Circuit) : Basis C.q := fun i => C.initial i.val

/-- The source circuit's readout event consists of outcomes with the readout bit true. -/
def accepting (C : QuantumPathCompiler.Circuit) (hC : QuantumPathCompiler.Valid C) :
    Finset (Basis C.q) := Finset.univ.filter (fun x => x ⟨C.readout, hC.1⟩ = true)

@[simp] theorem mem_accepting (C : QuantumPathCompiler.Circuit)
    (hC : QuantumPathCompiler.Valid C) (x : Basis C.q) :
    x ∈ accepting C hC ↔ x ⟨C.readout, hC.1⟩ = true := by
  simp [accepting]

@[simp] theorem gates_hCount (C : QuantumPathCompiler.Circuit)
    (hC : QuantumPathCompiler.Valid C) :
    GaloisBridge.hCount (gates C hC) = QuantumPathCompiler.hCount C.gates :=
  typedGates_hCount C.q C.gates hC.2

/-- Construct the rational numerator coefficient of the source circuit. -/
def coefficientA (C : QuantumPathCompiler.Circuit) (hC : QuantumPathCompiler.Valid C) : ℤ :=
  circuitA (gates C hC) (input C) (accepting C hC)

/-- Construct the radical numerator coefficient of the source circuit. -/
def coefficientB (C : QuantumPathCompiler.Circuit) (hC : QuantumPathCompiler.Valid C) : ℤ :=
  circuitB (gates C hC) (input C) (accepting C hC)

/-- Born readout with the original source circuit's gate order and readout bit. -/
noncomputable def probability (C : QuantumPathCompiler.Circuit)
    (hC : QuantumPathCompiler.Valid C) (r : ℝ) : ℝ :=
  circuitProbability (gates C hC) (input C) (accepting C hC) r

theorem probability_eq (C : QuantumPathCompiler.Circuit)
    (hC : QuantumPathCompiler.Valid C) (r : ℝ) (hr : r ^ 2 = 2) :
    probability C hC r =
      ((coefficientA C hC : ℝ) + (coefficientB C hC : ℝ) * r) /
        (2 : ℝ) ^ QuantumPathCompiler.hCount C.gates := by
  simpa only [probability, coefficientA, coefficientB, gates_hCount] using
    circuit_probability_eq (gates C hC) (input C) (accepting C hC) r hr

/-- The exact missing hypothesis from issue 1867, for the existing circuit type. -/
theorem probabilityPairBounds (C : QuantumPathCompiler.Circuit)
    (hC : QuantumPathCompiler.Valid C) :
    ProbabilityPairBounds (coefficientA C hC : ℝ) (coefficientB C hC : ℝ)
      ((2 : ℝ) ^ QuantumPathCompiler.hCount C.gates) := by
  simpa only [coefficientA, coefficientB, gates_hCount] using
    circuit_probabilityPairBounds (gates C hC) (input C) (accepting C hC)

theorem probability_bounds (C : QuantumPathCompiler.Circuit)
    (hC : QuantumPathCompiler.Valid C) (r : ℝ) (hr : r ^ 2 = 2) :
    0 ≤ probability C hC r ∧ probability C hC r ≤ 1 :=
  circuit_probability_bounds (gates C hC) (input C) (accepting C hC) r hr

/-- Both source-circuit observations and all four bounds are tied together. -/
theorem bridge (C : QuantumPathCompiler.Circuit) (hC : QuantumPathCompiler.Valid C) :
    probability C hC (Real.sqrt 2) =
        quadraticValue (coefficientA C hC) (coefficientB C hC)
          ((2 : ℝ) ^ QuantumPathCompiler.hCount C.gates) ∧
      probability C hC (-Real.sqrt 2) =
        quadraticValue (coefficientA C hC) (-(coefficientB C hC : ℝ))
          ((2 : ℝ) ^ QuantumPathCompiler.hCount C.gates) ∧
      ProbabilityPairBounds (coefficientA C hC) (coefficientB C hC)
        ((2 : ℝ) ^ QuantumPathCompiler.hCount C.gates) := by
  simpa only [probability, coefficientA, coefficientB, gates_hCount] using
    quantum_galois_bridge (gates C hC) (input C) (accepting C hC)

/-- The fully finite evaluator followed by the already proved rational decision. -/
def decision (C : QuantumPathCompiler.Circuit) (hC : QuantumPathCompiler.Valid C) : Bool :=
  circuitDecision (gates C hC) (input C) (accepting C hC)

theorem decision_eq (C : QuantumPathCompiler.Circuit) (hC : QuantumPathCompiler.Valid C) :
    decision C hC = dyadicDecision (coefficientA C hC) (coefficientB C hC)
      (QuantumPathCompiler.hCount C.gates) := by
  simp only [decision, circuitDecision, coefficientA, coefficientB, gates_hCount]

theorem decision_of_low (C : QuantumPathCompiler.Circuit) (hC : QuantumPathCompiler.Valid C)
    (hlow : probability C hC (Real.sqrt 2) ≤ 1 / 3) : decision C hC = false :=
  circuitDecision_of_low (gates C hC) (input C) (accepting C hC) hlow

theorem decision_of_high (C : QuantumPathCompiler.Circuit) (hC : QuantumPathCompiler.Valid C)
    (hhigh : 2 / 3 ≤ probability C hC (Real.sqrt 2)) : decision C hC = true :=
  circuitDecision_of_high (gates C hC) (input C) (accepting C hC) hhigh

end GRWTSK.QuantumReconstruction.GaloisBridge.Compiler
