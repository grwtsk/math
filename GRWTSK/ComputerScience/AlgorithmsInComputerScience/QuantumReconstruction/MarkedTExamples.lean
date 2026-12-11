/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.MarkedTBounds

/-! Exact one-wire controls for the sign convention and the occurrence restriction. -/

set_option autoImplicit false
open scoped BigOperators
namespace GRWTSK.QuantumReconstruction.MarkedT.Examples

open GRWTSK.QuantumComputation.CircuitSource
open GRWTSK.QuantumComputation.PathAmplitude
open BinarySignatureFourier SourceSignatureFourier

def hth : Circuit :=
  ⟨1, fun _ => false, [.one .h 0, .one .t 0, .one .h 0], 0, false⟩

def ht5h : Circuit := compile hth (allOccurrences hth) 1

/-- Read the endpoint bit and phase from each path, retaining its list position. -/
def orderedReadout (C : Circuit) : List (Bool × ZMod 8) :=
  (sourcePaths C).map fun p => (p.1 C.output, p.2)

theorem hth_ordinals :
    orderedReadout hth = [(false,0),(true,0),(false,1),(true,5)] ∧
    orderedReadout ht5h = [(false,0),(true,0),(false,5),(true,1)] := by decide

theorem hth_probabilities :
    sourceProbability hth = (2 + Real.sqrt 2) / 4 ∧
    sourceProbability ht5h = (2 - Real.sqrt 2) / 4 := by
  have h : sourceU hth = 2 ∧ sourceV hth = 1 ∧ sourceU ht5h = 2 ∧ sourceV ht5h = -1 := by decide
  have hh : hadamards hth.gates = 2 := rfl
  have ht : hadamards ht5h.gates = 2 := rfl
  simp only [sourceProbability, sourceScalar_normalization, h.1, h.2.1, h.2.2.1,
    h.2.2.2, hh, ht]
  push_cast
  constructor <;> ring

abbrev hh : Circuit := ⟨1, fun _ => false, [.one .h 0, .one .h 0], 0, false⟩

/-- Only the final HH path receives the negative sign under mask one. -/
def lastLabel (p : PathIndex hh) : Bits 1 := fun _ => if p.val = 3 then 1 else 0

private theorem hh_weight (p : PathIndex hh) :
    twistedWeight (normalizedWeight hh) lastLabel 1 p = 1 / 2 := by
  have hs : (Real.sqrt 2 : ℂ)^2 = 2 := by
    exact_mod_cast (Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 2))
  have hhCost : hadamards hh.gates = 2 := rfl
  have tab : ∀ i : Fin 4, sourcePhase hh i = (if i.val = 3 then 4 else 0) := by
    intro i; fin_cases i <;> decide
  change Fin 4 at p
  simp only [twistedWeight, normalizedWeight, hhCost, hs, tab, chi, dot, Fin.sum_univ_one,
    lastLabel, Pi.one_apply, one_mul, binarySign]
  by_cases h : p.val = 3 <;> simp [h, root8_zero, root8_four]
  ring

private theorem hh_endpoint (x : Basis 1) :
    endpointAmplitude (sourceEndpoint hh)
      (twistedWeight (normalizedWeight hh) lastLabel 1) x = 1 := by
  have tab : ∀ i : Fin 4, sourceEndpoint hh i 0 = (i.val % 2 == 1) := by
    intro i; fin_cases i <;> decide
  have same (p : PathIndex hh) : sourceEndpoint hh p = x ↔ sourceEndpoint hh p 0 = x 0 := by
    constructor
    · intro h; exact congrFun h 0
    · intro h; funext i; fin_cases i; exact h
  unfold endpointAmplitude
  calc
    _ = ∑ i : Fin 4, if (i.val % 2 == 1) = x 0 then (1 : ℂ) / 2 else 0 := by
      apply Finset.sum_congr rfl
      intro p _
      rw [hh_weight p]
      simp only [same p, tab p]
    _ = 1 := by cases x 0 <;> norm_num [Fin.sum_univ_succ]

theorem arbitrary_label_mass :
    (∑ x : Basis hh.qubits, Complex.normSq (endpointAmplitude (sourceEndpoint hh)
      (twistedWeight (normalizedWeight hh) lastLabel 1) x)) = 2 := by
  calc
    _ = ∑ _ : Basis 1, (1 : ℝ) := by
      apply Finset.sum_congr rfl
      intro x _
      rw [hh_endpoint x, Complex.normSq_one]
    _ = 2 := by simp [Basis]

theorem arbitrary_label_fails : ¬TwistedNormBound hh lastLabel := by
  intro bound
  have h := bound (1 : Bits 1)
  rw [arbitrary_label_mass] at h
  norm_num at h

end GRWTSK.QuantumReconstruction.MarkedT.Examples
