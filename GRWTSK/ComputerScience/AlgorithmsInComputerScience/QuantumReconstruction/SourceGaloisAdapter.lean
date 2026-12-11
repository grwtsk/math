/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.QuantumGaloisBridge
import GRWTSK.QuantumTheory.QuantumComputation.PathAmplitude
import Mathlib.Data.List.OfFn
import Mathlib.Algebra.BigOperators.Fin

/-!
Lower the complete ordered source grammar to the normalized H/T/CNOT evaluator.
A constant-one wire realizes the monomial gates while preserving the Hadamard count.
-/

set_option autoImplicit false
open scoped BigOperators
namespace GRWTSK.QuantumReconstruction.MarkedT.Adapter
open GRWTSK.QuantumComputation.CircuitSource
open GRWTSK.QuantumComputation.PathAmplitude

variable {q : ℕ}

/-- One constant-one wire implements X and the global i in Y without adding H gates. -/
def emb (x : Basis q) : Basis (q+1) := Fin.cons true x

def liftPath (p : PathEndpoint q) : PathEndpoint (q+1) := (emb p.1,p.2)

def prim : GaloisBridge.Gate q → Gate q
  | .h w => .one .h w
  | .t w => .one .t w
  | .cx a b d => .two .cnot a b d

def ts (w : Fin q) (k : ℕ) : List (GaloisBridge.Gate q) := List.replicate k (.t w)

def lower : Gate q → List (GaloisBridge.Gate (q+1))
  | .one a w =>
    let xg := GaloisBridge.Gate.cx 0 w.succ (Fin.succ_ne_zero w).symm
    match a with
    | .h => [.h w.succ]
    | .x => [xg]
    | .y => ts 0 2 ++ ts w.succ 4 ++ [xg]
    | .z => ts w.succ 4
    | .s => ts w.succ 2
    | .sdg => ts w.succ 6
    | .t => [.t w.succ]
    | .tdg => ts w.succ 7
  | .two a w v d =>
    let c := GaloisBridge.Gate.cx w.succ v.succ (fun h => d (Fin.succ_injective _ h))
    let cr := GaloisBridge.Gate.cx v.succ w.succ (fun h => d (Fin.succ_injective _ h).symm)
    match a with
    | .cnot => [c]
    | .cz => ts w.succ 2 ++ ts v.succ 2 ++ [c] ++ ts v.succ 6 ++ [c]
    | .swap => [c,cr,c]

theorem set_emb (x : Basis q) (w : Fin q) (b : Bool) :
    setBit (emb x) w.succ b = emb (setBit x w b) := by
  funext i
  cases i using Fin.cases with
  | zero => simp [emb, setBit, Ne.symm (Fin.succ_ne_zero w)]
  | succ j => simp [emb, setBit]

theorem flip_emb (x : Basis q) (w : Fin q) :
    flipBit (emb x) w.succ = emb (flipBit x w) := by exact set_emb x w (!(x w))

theorem flip_twice (x : Basis q) (w : Fin q) : flipBit (flipBit x w) w = x := by
  funext i
  by_cases h : i = w <;> simp [flipBit, setBit, h]

theorem lower_h (g : Gate q) : GaloisBridge.hCount (lower g) = hadamardCost g := by
  cases g with
  | one a w => cases a <;> rfl
  | two a w v d => cases a <;> rfl

private theorem swap_cnot (x : Basis q) (w v : Fin q) (d : w ≠ v) :
    (let y := if x w then flipBit x v else x
     let z := if y v then flipBit y w else y
     if z w then flipBit z v else z) = setBit (setBit x w (x v)) v (x w) := by
  funext i
  cases ha : x w <;> cases hb : x v <;>
    by_cases hi : i = w <;> by_cases hj : i = v <;>
    simp_all [flipBit, setBit, Ne.symm d]

theorem lower_column (g : Gate q) (p : PathEndpoint q) :
    runPaths ((lower g).map prim) [liftPath p] = (stepPath g p).map liftPath := by
  obtain ⟨x,j⟩ := p
  have emb0 : emb x 0 = true := rfl
  have embs (y : Basis q) (w : Fin q) : emb y w.succ = y w := rfl
  cases g with
  | one a w =>
    cases a <;> cases h : x w <;>
      simp [lower, ts, List.replicate_succ, prim, runPaths, stepPaths, stepPath, liftPath,
        embs, emb0, flip_emb, set_emb, h, add_assoc] <;> ring
  | two a w v d =>
    cases a with
    | cnot =>
      cases h : x w <;> simp [lower, prim, runPaths, stepPaths, stepPath, liftPath, embs, flip_emb, h]
    | cz =>
      have same (y : Basis q) (k : Fin q) : flipBit y k k = !(y k) := by simp [flipBit,setBit]
      have other (y : Basis q) : flipBit y v w = y w := by simp [flipBit,setBit,d]
      cases ha : x w <;> cases hb : x v <;>
        simp [lower, ts, List.replicate_succ, prim, runPaths, stepPaths, stepPath, liftPath,
          embs, flip_emb, flip_twice, ha, hb, same, other, add_assoc] <;> decide
    | swap =>
      have sw := congrArg emb (swap_cnot x w v d)
      have z (y : Basis q) : (if y w then flipBit (emb y) v.succ else emb y) =
          emb (if y w then flipBit y v else y) := by cases y w <;> simp [flip_emb]
      have z' (y : Basis q) : (if y v then flipBit (emb y) w.succ else emb y) =
          emb (if y v then flipBit y w else y) := by cases y v <;> simp [flip_emb]
      simpa [lower, prim, runPaths, stepPaths, stepPath, liftPath, embs, z, z'] using sw

private theorem append_gates (gs hs : List (Gate q)) (ps : List (PathEndpoint q)) :
    runPaths (gs ++ hs) ps = runPaths hs (runPaths gs ps) := by
  induction gs generalizing ps with
  | nil => rfl
  | cons g gs ih => exact ih _

private theorem append_inputs (gs : List (Gate q)) (ps qs : List (PathEndpoint q)) :
    runPaths gs (ps ++ qs) = runPaths gs ps ++ runPaths gs qs := by
  induction gs generalizing ps qs with
  | nil => rfl
  | cons g gs ih => simp only [runPaths, stepPaths, List.flatMap_append, ih]

private theorem empty_inputs (gs : List (Gate q)) : runPaths gs [] = [] := by
  induction gs with
  | nil => rfl
  | cons g gs ih => exact ih

theorem lower_layer (g : Gate q) (ps : List (PathEndpoint q)) :
    runPaths ((lower g).map prim) (ps.map liftPath) = (stepPaths g ps).map liftPath := by
  induction ps with
  | nil => simp [stepPaths, empty_inputs]
  | cons p ps ih =>
    change runPaths _ ([liftPath p] ++ ps.map liftPath) = _
    rw [append_inputs, lower_column, ih]
    simp [stepPaths]

theorem lower_word (gs : List (Gate q)) (ps : List (PathEndpoint q)) :
    runPaths ((gs.flatMap lower).map prim) (ps.map liftPath) = (runPaths gs ps).map liftPath := by
  induction gs generalizing ps with
  | nil => rfl
  | cons g gs ih => simp only [List.flatMap_cons, List.map_append, append_gates,
      lower_layer, runPaths, ih]

private theorem h_append (a b : List (GaloisBridge.Gate q)) :
    GaloisBridge.hCount (a++b) = GaloisBridge.hCount a + GaloisBridge.hCount b := by
  induction a with
  | nil => simp [GaloisBridge.hCount]
  | cons g gs ih => simp [GaloisBridge.hCount, ih, Nat.add_assoc]

theorem lower_h_word (gs : List (Gate q)) : GaloisBridge.hCount (gs.flatMap lower) = hadamards gs := by
  induction gs with
  | nil => rfl
  | cons g gs ih => simp [hadamards, h_append, lower_h, ih]

noncomputable section
abbrev r : ℝ := Real.sqrt 2

def mass (ps : List (PathEndpoint q)) (x : Basis q) : ℂ :=
  (ps.map fun p => if p.1 = x then root8 p.2 else 0).sum

def ket (u : Basis q) (a : ℂ) (x : Basis q) := if u = x then a else 0

private theorem mass_cons (p : PathEndpoint q) (ps : List (PathEndpoint q)) :
    mass (p::ps) = ket p.1 (root8 p.2) + mass ps := by funext x; simp [mass, ket]

private theorem mass_append (ps qs : List (PathEndpoint q)) :
    mass (ps++qs) = mass ps + mass qs := by funext x; simp [mass]

private theorem step_add (g : GaloisBridge.Gate q) (a b : Basis q → ℂ) :
    GaloisBridge.complexStep r g (a+b) = GaloisBridge.complexStep r g a + GaloisBridge.complexStep r g b := by
  funext x
  cases g with
  | h w => cases h : x w <;> simp [GaloisBridge.complexStep,h] <;> ring
  | t w => cases h : x w <;> simp [GaloisBridge.complexStep,h, mul_add]
  | cx w v d => rfl

private theorem step_scale (g : GaloisBridge.Gate q) (a : Basis q → ℂ) (c : ℂ) :
    GaloisBridge.complexStep r g (fun x => a x / c) = fun x => GaloisBridge.complexStep r g a x / c := by
  funext x
  cases g with
  | h w => cases h : x w <;> simp [GaloisBridge.complexStep,h] <;> ring
  | t w => cases h : x w <;> simp [GaloisBridge.complexStep,h, mul_div_assoc]
  | cx w v d => rfl

private theorem flip_agrees (x : Basis q) (w : Fin q) : flipBit x w = GaloisBridge.flipBit w x := by
  funext i
  by_cases hi : i = w <;> simp [flipBit, GaloisBridge.flipBit, setBit, hi]

private theorem set_self (x : Basis q) (w : Fin q) : setBit x w (x w) = x := by
  funext i; by_cases h : i = w <;> simp [setBit,h]

private theorem move_flip (x y : Basis q) (w : Fin q) :
    x = GaloisBridge.flipBit w y ↔ GaloisBridge.flipBit w x = y := by
  constructor <;> intro h
  · rw [h, GaloisBridge.flipBit_flipBit]
  · rw [← h, GaloisBridge.flipBit_flipBit]

private theorem root4 : root8 4 = -1 := by
  apply Complex.ext <;> norm_num [root8, phaseReal, phaseImag]

private theorem omega_one : GaloisBridge.CyclotomicInt.omega r = root8 1 := by
  apply Complex.ext <;> norm_num [GaloisBridge.CyclotomicInt.omega, r, root8, phaseReal, phaseImag]

theorem primitive_column (g : GaloisBridge.Gate q) (u : Basis q) (j : ZMod 8) :
    GaloisBridge.complexStep r g (ket u (root8 j)) =
      fun x => mass (stepPath (prim g) (u,j)) x / (r : ℂ)^GaloisBridge.hCost g := by
  funext x
  cases g with
  | h w =>
    have ss := set_self u w
    have ff : setBit u w (!(u w)) = GaloisBridge.flipBit w u := flip_agrees u w
    have diff : GaloisBridge.flipBit w u w = !(u w) := GaloisBridge.flipBit_same _ _
    cases hu : u w <;> simp only [hu, Bool.not_false, Bool.not_true] at ss ff diff <;>
      cases hx : x w <;>
      simp only [GaloisBridge.complexStep, ket, mass, prim, stepPath, GaloisBridge.hCost,
        hu, hx, ss, ff, move_flip, List.map_cons, List.map_nil, List.sum_cons,
        List.sum_nil, add_zero, pow_one, Bool.false_eq_true, ite_false, ite_true,
        root8_add, root4, mul_one, mul_neg] <;>
      split_ifs <;> first | (solve | ring) | (exfalso; grind)
  | t w =>
    by_cases he : u = x
    · subst x
      cases hu : u w <;> simp [GaloisBridge.complexStep,ket,mass,prim,stepPath,GaloisBridge.hCost,hu,
        root8_add,omega_one,mul_comm]
    · simp [GaloisBridge.complexStep,ket,mass,prim,stepPath,GaloisBridge.hCost,he]
  | cx w v d =>
    have hi : u = GaloisBridge.cnotBits w v x ↔ GaloisBridge.cnotBits w v u = x := by
      constructor <;> intro h
      · rw [h, GaloisBridge.cnotBits_cnotBits w v d]
      · rw [← h, GaloisBridge.cnotBits_cnotBits w v d]
    simp only [GaloisBridge.complexStep, ket, hi]
    simp [mass,prim,stepPath,GaloisBridge.hCost,GaloisBridge.cnotBits,flip_agrees]
    split_ifs <;> simp_all

theorem primitive_layer (g : GaloisBridge.Gate q) (ps : List (PathEndpoint q)) :
    GaloisBridge.complexStep r g (mass ps) = fun x => mass (stepPaths (prim g) ps) x / (r : ℂ)^GaloisBridge.hCost g := by
  induction ps with
  | nil =>
    funext x
    cases g with
    | h w => cases h : x w <;> simp [GaloisBridge.complexStep,stepPaths,mass,h]
    | t w => cases h : x w <;> simp [GaloisBridge.complexStep,stepPaths,mass,h]
    | cx w v d => simp [GaloisBridge.complexStep,stepPaths,mass]
  | cons p ps ih =>
    rw [mass_cons,step_add,primitive_column,ih]
    funext x
    simp [stepPaths, mass_append, add_div]

theorem primitive_run (gs : List (GaloisBridge.Gate q)) (ps : List (PathEndpoint q)) (c : ℂ) :
    GaloisBridge.complexRun r gs (fun x => mass ps x / c) =
      fun x => mass (runPaths (gs.map prim) ps) x / (c * (r : ℂ)^GaloisBridge.hCount gs) := by
  induction gs generalizing ps c with
  | nil => simp [GaloisBridge.complexRun, runPaths, GaloisBridge.hCount]
  | cons g gs ih =>
    simp only [GaloisBridge.complexRun, step_scale, primitive_layer, List.map_cons, runPaths, GaloisBridge.hCount,
      pow_add]
    simp_rw [div_div]
    rw [mul_comm ((r : ℂ)^GaloisBridge.hCost g) c, ih, mul_assoc]

theorem mass_source (C : Circuit) (x : Basis C.qubits) :
    mass (sourcePaths C) x = sourcePathAmplitude C x := by
  unfold mass sourcePathAmplitude endpointAmplitude
  rw [← Fin.sum_ofFn]
  exact congrArg List.sum (List.ofFn_getElem_eq_map (sourcePaths C)
    (fun p => if p.1 = x then root8 p.2 else 0)).symm

private theorem emb_inj : Function.Injective (@emb q) := by
  intro x y h; funext i; exact congrFun h i.succ

theorem embedded_mass (ps : List (PathEndpoint q)) (x : Basis q) :
    mass (ps.map liftPath) (emb x) = mass ps x := by
  simp [mass, List.map_map, Function.comp_def, liftPath, emb_inj.eq_iff]

theorem source_compare (C : Circuit) :
    GaloisBridge.complexRun r (C.gates.flatMap lower) (GaloisBridge.basisAmplitude (emb C.input)) =
      fun x => mass ((sourcePaths C).map liftPath) x / (r : ℂ)^hadamards C.gates := by
  have h := primitive_run (C.gates.flatMap lower) ([(C.input,0)].map liftPath) 1
  rw [lower_word, lower_h_word] at h
  have init : (fun x => mass ([(C.input,0)].map liftPath) x / 1) =
      GaloisBridge.basisAmplitude (emb C.input) := by
    funext x
    simp [mass,liftPath,GaloisBridge.basisAmplitude,root8_zero,eq_comm]
  rw [init] at h
  simpa only [sourcePaths, one_mul] using h

theorem source_norm (C : Circuit) : (∑ x : Basis C.qubits, Complex.normSq (sourceAmplitude C x)) = 1 := by
  classical
  let gs := C.gates.flatMap lower
  obtain ⟨ha,hb⟩ := GaloisBridge.totals_run gs (emb C.input)
  have hr : r^2 = 2 := Real.sq_sqrt (by norm_num)
  have hone := GaloisBridge.bornProbability_univ _ r _ hr ha hb
  rw [← GaloisBridge.circuit_probability_eq_born gs (emb C.input) Finset.univ r hr] at hone
  unfold GaloisBridge.circuitProbability at hone
  change (∑ y, Complex.normSq (GaloisBridge.complexRun r (C.gates.flatMap lower)
      (GaloisBridge.basisAmplitude (emb C.input)) y)) = 1 at hone
  rw [source_compare] at hone
  let f := fun y : Basis (C.qubits+1) => Complex.normSq (mass ((sourcePaths C).map liftPath) y /
    (r : ℂ)^hadamards C.gates)
  have off (y : Basis (C.qubits+1)) (hy : y ∉ Finset.univ.image (@emb C.qubits)) : f y = 0 := by
    have h (p : PathEndpoint C.qubits) : emb p.1 ≠ y := fun e => hy (Finset.mem_image.mpr ⟨_, Finset.mem_univ _, e⟩)
    simp [f, mass, List.map_map, Function.comp_def, liftPath, h]
  have hsum : (∑ y ∈ Finset.univ.image (@emb C.qubits), f y) = ∑ y, f y :=
    Finset.sum_subset (Finset.subset_univ _) (fun y _ hy => off y hy)
  rw [Finset.sum_image emb_inj.injOn] at hsum
  have := hsum.trans hone
  simpa [f, embedded_mass, mass_source, sourceAmplitude] using this

/-- The original selected bit and input are retained on the constant-one slice. -/
def accepted (C : Circuit) : Finset (Basis (C.qubits+1)) :=
  (Finset.univ.filter (fun x : Basis C.qubits => x C.output = C.bit)).image emb

theorem readout_compare (C : Circuit) :
    sourceProbability C = GaloisBridge.circuitProbability (C.gates.flatMap lower)
      (emb C.input) (accepted C) r := by
  classical
  rw [sourceProbability_eq_born_readout]
  unfold GaloisBridge.circuitProbability accepted
  rw [Finset.sum_image emb_inj.injOn, source_compare, Finset.sum_filter]
  simp only [embedded_mass,mass_source,sourceAmplitude]

end
end GRWTSK.QuantumReconstruction.MarkedT.Adapter
