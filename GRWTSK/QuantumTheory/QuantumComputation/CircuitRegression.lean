/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import GRWTSK.QuantumTheory.QuantumComputation.CircuitSource

/-!
# Exact-source Clifford+T regression theorems

Each fixture contains the actual basis input, ordered addressed gate list, and
selected output. Its coefficient theorem reduces the source-derived doubled-path
counts in `CircuitSource`; expected integers were also obtained from the preserved
exact reference identified in the adjacent provenance record. No external result
or native evaluator is trusted by these proofs.

The mathematical consumer is the source grammar and scalar-normalization bridge.
These finite examples are not a proof of a general Python/Lean refinement theorem
or of a polynomial simulation bound. OpenAI ChatGPT assisted the derivation,
implementation, and audit; project provenance is recorded beside this file.
-/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.CircuitRegression

open CircuitSource

/-- Explicit source fixture `emptyZero`; gate spellings are recorded in the provenance. -/
def emptyZero : Circuit where
  qubits := 1
  input := ![false]
  gates := []
  output := 0
  bit := false

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem emptyZero_coefficients :
    hadamards emptyZero.gates = 0 ∧
    sourceU emptyZero = 1 ∧ sourceV emptyZero = 0 := by
  decide

/-- Explicit source fixture `basisOneRejectZero`; gate spellings are recorded in the provenance. -/
def basisOneRejectZero : Circuit where
  qubits := 1
  input := ![true]
  gates := []
  output := 0
  bit := false

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem basisOneRejectZero_coefficients :
    hadamards basisOneRejectZero.gates = 0 ∧
    sourceU basisOneRejectZero = 0 ∧ sourceV basisOneRejectZero = 0 := by
  decide

/-- Explicit source fixture `xBasisOne`; gate spellings are recorded in the provenance. -/
def xBasisOne : Circuit where
  qubits := 1
  input := ![true]
  gates := [.one .x 0]
  output := 0
  bit := false

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem xBasisOne_coefficients :
    hadamards xBasisOne.gates = 0 ∧
    sourceU xBasisOne = 1 ∧ sourceV xBasisOne = 0 := by
  decide

/-- Explicit source fixture `yInterference`; gate spellings are recorded in the provenance. -/
def yInterference : Circuit where
  qubits := 1
  input := ![false]
  gates := [.one .h 0, .one .y 0, .one .h 0]
  output := 0
  bit := true

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem yInterference_coefficients :
    hadamards yInterference.gates = 2 ∧
    sourceU yInterference = 4 ∧ sourceV yInterference = 0 := by
  decide

/-- Explicit source fixture `zInterference`; gate spellings are recorded in the provenance. -/
def zInterference : Circuit where
  qubits := 1
  input := ![false]
  gates := [.one .h 0, .one .z 0, .one .h 0]
  output := 0
  bit := true

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem zInterference_coefficients :
    hadamards zInterference.gates = 2 ∧
    sourceU zInterference = 4 ∧ sourceV zInterference = 0 := by
  decide

/-- Explicit source fixture `sInterference`; gate spellings are recorded in the provenance. -/
def sInterference : Circuit where
  qubits := 1
  input := ![false]
  gates := [.one .h 0, .one .s 0, .one .h 0]
  output := 0
  bit := false

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem sInterference_coefficients :
    hadamards sInterference.gates = 2 ∧
    sourceU sInterference = 2 ∧ sourceV sInterference = 0 := by
  decide

/-- Explicit source fixture `sdgInterference`; gate spellings are recorded in the provenance. -/
def sdgInterference : Circuit where
  qubits := 1
  input := ![false]
  gates := [.one .h 0, .one .sdg 0, .one .h 0]
  output := 0
  bit := true

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem sdgInterference_coefficients :
    hadamards sdgInterference.gates = 2 ∧
    sourceU sdgInterference = 2 ∧ sourceV sdgInterference = 0 := by
  decide

/-- Explicit source fixture `tInterferenceZero`; gate spellings are recorded in the provenance. -/
def tInterferenceZero : Circuit where
  qubits := 1
  input := ![false]
  gates := [.one .h 0, .one .t 0, .one .h 0]
  output := 0
  bit := false

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem tInterferenceZero_coefficients :
    hadamards tInterferenceZero.gates = 2 ∧
    sourceU tInterferenceZero = 2 ∧ sourceV tInterferenceZero = 1 := by
  decide

/-- Explicit source fixture `tInterferenceOne`; gate spellings are recorded in the provenance. -/
def tInterferenceOne : Circuit where
  qubits := 1
  input := ![false]
  gates := [.one .h 0, .one .t 0, .one .h 0]
  output := 0
  bit := true

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem tInterferenceOne_coefficients :
    hadamards tInterferenceOne.gates = 2 ∧
    sourceU tInterferenceOne = 2 ∧ sourceV tInterferenceOne = -1 := by
  decide

/-- Explicit source fixture `tdgInterference`; gate spellings are recorded in the provenance. -/
def tdgInterference : Circuit where
  qubits := 1
  input := ![true]
  gates := [.one .h 0, .one .tdg 0, .one .h 0]
  output := 0
  bit := false

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem tdgInterference_coefficients :
    hadamards tdgInterference.gates = 2 ∧
    sourceU tdgInterference = 2 ∧ sourceV tdgInterference = -1 := by
  decide

/-- Explicit source fixture `hhEchoZero`; gate spellings are recorded in the provenance. -/
def hhEchoZero : Circuit where
  qubits := 1
  input := ![false]
  gates := [.one .h 0, .one .h 0]
  output := 0
  bit := false

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem hhEchoZero_coefficients :
    hadamards hhEchoZero.gates = 2 ∧
    sourceU hhEchoZero = 4 ∧ sourceV hhEchoZero = 0 := by
  decide

/-- Explicit source fixture `hhEchoOne`; gate spellings are recorded in the provenance. -/
def hhEchoOne : Circuit where
  qubits := 1
  input := ![true]
  gates := [.one .h 0, .one .h 0]
  output := 0
  bit := true

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem hhEchoOne_coefficients :
    hadamards hhEchoOne.gates = 2 ∧
    sourceU hhEchoOne = 4 ∧ sourceV hhEchoOne = 0 := by
  decide

/-- Explicit source fixture `cnotBasis`; gate spellings are recorded in the provenance. -/
def cnotBasis : Circuit where
  qubits := 2
  input := ![true, false]
  gates := [.two .cnot 0 1 (by decide)]
  output := 1
  bit := true

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem cnotBasis_coefficients :
    hadamards cnotBasis.gates = 0 ∧
    sourceU cnotBasis = 1 ∧ sourceV cnotBasis = 0 := by
  decide

/-- Explicit source fixture `reverseCnotBasis`; gate spellings are recorded in the provenance. -/
def reverseCnotBasis : Circuit where
  qubits := 2
  input := ![true, false]
  gates := [.two .cnot 1 0 (by decide)]
  output := 1
  bit := true

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem reverseCnotBasis_coefficients :
    hadamards reverseCnotBasis.gates = 0 ∧
    sourceU reverseCnotBasis = 0 ∧ sourceV reverseCnotBasis = 0 := by
  decide

/-- Explicit source fixture `bellOutput`; gate spellings are recorded in the provenance. -/
def bellOutput : Circuit where
  qubits := 2
  input := ![false, false]
  gates := [.one .h 0, .two .cnot 0 1 (by decide)]
  output := 1
  bit := true

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem bellOutput_coefficients :
    hadamards bellOutput.gates = 1 ∧
    sourceU bellOutput = 1 ∧ sourceV bellOutput = 0 := by
  decide

/-- Explicit source fixture `czPhase`; gate spellings are recorded in the provenance. -/
def czPhase : Circuit where
  qubits := 2
  input := ![false, true]
  gates := [.one .h 0, .two .cz 0 1 (by decide), .one .h 0]
  output := 0
  bit := true

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem czPhase_coefficients :
    hadamards czPhase.gates = 2 ∧
    sourceU czPhase = 4 ∧ sourceV czPhase = 0 := by
  decide

/-- Explicit source fixture `swapBasis`; gate spellings are recorded in the provenance. -/
def swapBasis : Circuit where
  qubits := 2
  input := ![true, false]
  gates := [.two .swap 0 1 (by decide)]
  output := 1
  bit := true

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem swapBasis_coefficients :
    hadamards swapBasis.gates = 0 ∧
    sourceU swapBasis = 1 ∧ sourceV swapBasis = 0 := by
  decide

/-- Explicit source fixture `orderedReturn`; gate spellings are recorded in the provenance. -/
def orderedReturn : Circuit where
  qubits := 2
  input := ![false, false]
  gates := [.one .h 0, .two .cnot 0 1 (by decide), .one .t 1, .two .cnot 0 1 (by decide), .one .h 0]
  output := 0
  bit := true

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem orderedReturn_coefficients :
    hadamards orderedReturn.gates = 2 ∧
    sourceU orderedReturn = 2 ∧ sourceV orderedReturn = -1 := by
  decide

/-- Explicit source fixture `inverseWord`; gate spellings are recorded in the provenance. -/
def inverseWord : Circuit where
  qubits := 2
  input := ![true, false]
  gates := [.one .h 0, .two .cnot 0 1 (by decide), .one .t 1, .one .tdg 1, .two .cnot 0 1 (by decide), .one .h 0]
  output := 0
  bit := true

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem inverseWord_coefficients :
    hadamards inverseWord.gates = 2 ∧
    sourceU inverseWord = 4 ∧ sourceV inverseWord = 0 := by
  decide

/-- Explicit source fixture `sInverseEcho`; gate spellings are recorded in the provenance. -/
def sInverseEcho : Circuit where
  qubits := 1
  input := ![false]
  gates := [.one .h 0, .one .s 0, .one .sdg 0, .one .h 0]
  output := 0
  bit := false

/-- The original Hadamard count and exact integer coefficients of the source scalar. -/
theorem sInverseEcho_coefficients :
    hadamards sInverseEcho.gates = 2 ∧
    sourceU sInverseEcho = 4 ∧ sourceV sInverseEcho = 0 := by
  decide

/-- Every accepted source spelling has its declared typed gate, including all aliases. -/
theorem complete_gate_tag_table :
    (["H", "X", "Y", "Z", "S", "Sdg", "SDG", "T", "Tdg", "TDG",
      "CNOT", "CZ", "SWAP"].map decodeGateTag) =
    [some (.one .h), some (.one .x), some (.one .y), some (.one .z),
      some (.one .s), some (.one .sdg), some (.one .sdg), some (.one .t),
      some (.one .tdg), some (.one .tdg), some (.two .cnot), some (.two .cz),
      some (.two .swap)] := by
  decide

/-- A selected-bit change preserves the positive and negative interference terms. -/
theorem tInterferenceZero_probability :
    sourceProbability tInterferenceZero = (2 + Real.sqrt 2) / 4 := by
  rcases tInterferenceZero_coefficients with ⟨hh, hu, hv⟩
  rw [sourceProbability, sourceScalar_normalization, hh, hu, hv]
  norm_num

/-- The complementary selected bit has the opposite irrational coefficient. -/
theorem tInterferenceOne_probability :
    sourceProbability tInterferenceOne = (2 - Real.sqrt 2) / 4 := by
  rcases tInterferenceOne_coefficients with ⟨hh, hu, hv⟩
  rw [sourceProbability, sourceScalar_normalization, hh, hu, hv]
  norm_num
  ring

/-- A body returns through a second CNOT before the final interference readout. -/
theorem orderedReturn_probability :
    sourceProbability orderedReturn = (2 - Real.sqrt 2) / 4 := by
  rcases orderedReturn_coefficients with ⟨hh, hu, hv⟩
  rw [sourceProbability, sourceScalar_normalization, hh, hu, hv]
  norm_num
  ring

/-- An explicit inverse word restores the nonzero basis input exactly. -/
theorem inverseWord_probability : sourceProbability inverseWord = 1 := by
  rcases inverseWord_coefficients with ⟨hh, hu, hv⟩
  rw [sourceProbability, sourceScalar_normalization, hh, hu, hv]
  norm_num

/-- Reversing control and target changes this exact selected-qubit probability. -/
theorem addressed_cnot_distinction :
    sourceProbability cnotBasis = 1 ∧ sourceProbability reverseCnotBasis = 0 := by
  rcases cnotBasis_coefficients with ⟨hh, hu, hv⟩
  rcases reverseCnotBasis_coefficients with ⟨hh', hu', hv'⟩
  constructor
  · rw [sourceProbability, sourceScalar_normalization, hh, hu, hv]
    norm_num
  · rw [sourceProbability, sourceScalar_normalization, hh', hu', hv']
    norm_num

end GRWTSK.QuantumComputation.CircuitRegression
