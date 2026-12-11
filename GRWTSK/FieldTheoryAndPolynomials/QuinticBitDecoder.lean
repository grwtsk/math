/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticBitInterpreter
import GRWTSK.FieldTheoryAndPolynomials.QuinticComposite

/-! # Executing and charging both rounded orbits and the returned direction -/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticBitDecoder
open QuinticFractionProgram QuinticDecoderKernel QuinticKernelOrbit QuinticKernelCost
open QuinticComposite QuinticDirectionKernel QuinticRationalDisk QuinticFiniteDecoder QuinticNamedCenter

attribute [local irreducible] kernel finish stepCost schedule kernelConstant finishC

private theorem bit_gates (a : Expr) (ρ : ℕ → Fraction) (B : ℕ) (hB : 0<B) (hin : ∀ i, Fits B (ρ i)) :
    (QuinticBitInterpreter.run a ρ B hB hin).gates = schedule a B := (QuinticBitInterpreter.run_spec a ρ B hB hin).2

structure State (d : Data) (p k : ℕ) where
  z : ℤ × ℤ
  correct : z = loop d (scaleAt p) (scaleAt_pos p) k
  gates : ℕ

def executeLoop (d : Data) (e p : ℕ) (hr : 0≤d.R) (hs : (d.R:ℝ)≤2^e) :
    (k : ℕ) → State d p k
  | 0 => ⟨(0,0),rfl,0⟩
  | k+1 =>
    let prev := executeLoop d e p hr hs k
    let ρ := d.env prev.z (scaleAt p) (scaleAt_pos p)
    let B := width d e p
    have hB : 0<B := by unfold B width; omega
    have hin : ∀i,Fits B (ρ i) := by
      dsimp only [ρ]
      rw [prev.correct]
      exact env_fit d e (p+4) k hr hs
    let u := QuinticBitInterpreter.run kernel.x ρ B hB hin
    let v := QuinticBitInterpreter.run kernel.y ρ B hB hin
    ⟨(u.val.num,v.val.num),by
      change _= next d _ _ _
      rw [u.correct,v.correct]
      change next d _ _ prev.z=_
      rw [prev.correct],
     prev.gates+u.gates+v.gates⟩

theorem loop_gates (d : Data) (e p : ℕ) (hr : 0≤d.R) (hs : (d.R:ℝ)≤2^e) (k : ℕ) :
    (executeLoop d e p hr hs k).gates=k*stepCost (width d e p) := by
  induction k with
  | zero => rw [Nat.zero_mul]; rfl
  | succ k ih =>
    rw [Nat.succ_mul]
    change (executeLoop d e p hr hs k).gates + _ + _ = _
    rw [ih,bit_gates,bit_gates,Nat.add_assoc]
    simp only [stepCost]

def orbit (d : Data) (e p : ℕ) (hr : 0≤d.R) (hs : (d.R:ℝ)≤2^e) :=
  executeLoop d e p hr hs (p+e+1)

theorem finishFit (d : Data) (e p : ℕ) (t : Fraction) (hr : 0≤d.R) (hs : (d.R:ℝ)≤2^e)
    (z : ℤ × ℤ) (hz : z=output d e (p+1)) :
    ∀i,Fits (width d e (p+1)+digits t+2) (finishEnv z t p i) := by
  subst z
  have h := env_fit d e ((p+1)+4) ((p+1)+e+1) hr hs
  have hx : Fits (width d e (p+1)) (coord (output d e (p+1)).1 (p+1)) := h 11
  have hy : Fits (width d e (p+1)) (coord (output d e (p+1)).2 (p+1)) := h 12
  intro i
  rcases i with _|i
  · exact hx.mono (by omega)
  rcases i with _|i
  · exact hy.mono (by omega)
  rcases i with _|i
  · exact (bits_of_digits t).mono (by omega)
  rcases i with _|i
  · apply (fits_lit _).mono
    simp [Nat.size_pow,width]
    omega
  · apply (fits_lit _).mono
    simp

def installWidth (d : Data) (S : Fraction) (e p : ℕ) :=
  width (rootData d S) e (p+2*e+2)+height d

structure Complete (d : Data) (S t : Fraction) (e p : ℕ) where
  result : (Fraction × Fraction) × ℕ
  spec : result.1=QuinticComposite.run d S t e p ∧
    result.2=compositeCost d S t e p+2*instructionCost .sum (installWidth d S e p)

/-- The two signed fraction additions used to install the refined center are
    included in the cost, with sufficient width for the seed and its grid offset. -/
def calculate (d : Data) (S t : Fraction) (e p : ℕ)
    (hS : 0≤read S) (hsz : (read S:ℝ)≤2^e) (hR : 0≤d.R) (hrz : (d.R:ℝ)≤2^e) :
    Complete d S t e p :=
  let v := p+2*e+2
  let r := rootData d S
  let root := orbit r e v hS hsz
  let wr := width r e v
  let Bc := wr+height d
  have hfit := env_fit r e (v+4) (v+e+1) hS hsz
  have hcx : Fits Bc d.cx := (fields_fit d (by simp [fields])).mono (by unfold Bc; omega)
  have hcy : Fits Bc d.cy := (fields_fit d (by simp [fields])).mono (by unfold Bc; omega)
  have hdx : Fits Bc (coord root.z.1 v) := by
    rw [root.correct]; exact (hfit 11).mono (by change wr ≤ Bc; unfold Bc; omega)
  have hdy : Fits Bc (coord root.z.2 v) := by
    rw [root.correct]; exact (hfit 12).mono (by change wr ≤ Bc; unfold Bc; omega)
  let opx := QuinticFractionGates.addSlot Bc d.cx (coord root.z.1 v) hcx hdx
  let cx := opx.word
  let opy := QuinticFractionGates.addSlot Bc d.cy (coord root.z.2 v) hcy hdy
  let cy := opy.word
  let d' := {d with cx:=cx,cy:=cy}
  have hcenter : d' = refinedData d S e p := by
    dsimp only [d',cx,cy]
    rw [opx.agrees,opy.agrees,root.correct]
    rfl
  let z := orbit d' e (p+1) hR hrz
  let B := width d' e (p+1)+digits t+2
  have hB : 0<B := by unfold B; omega
  let ρ := finishEnv z.z t p
  have hf := finishFit d' e p t hR hrz z.z z.correct
  let x := QuinticBitInterpreter.run finish.x ρ B hB hf
  let y := QuinticBitInterpreter.run finish.y ρ B hB hf
  ⟨((x.val,y.val),root.gates+(opx.ticks+opy.ticks)+z.gates+x.gates+y.gates),by
    constructor
    · change (x.val,y.val)=_
      rw [x.correct,y.correct]
      dsimp only [ρ]
      rw [z.correct]
      change ((finish.x.run (finishEnv (output d' e (p+1)) t p)),(finish.y.run (finishEnv (output d' e (p+1)) t p)))=_
      rw [hcenter]; rfl
    · have rc : root.gates = costAt r e v := loop_gates r e v hS hsz _
      have zc : z.gates = costAt d' e (p+1) := loop_gates d' e (p+1) hR hrz _
      have xc : x.gates=schedule finish.x B := bit_gates finish.x ρ B hB hf
      have yc : y.gates=schedule finish.y B := bit_gates finish.y ρ B hB hf
      change root.gates+(opx.ticks+opy.ticks)+z.gates+x.gates+y.gates=_
      rw [rc,zc,xc,yc,opx.ticks_eq,opy.ticks_eq,← Nat.two_mul]; dsimp only [B]; rw [hcenter]
      let a := costAt r e v
      let b := costAt (refinedData d S e p) e (p+1)
      let c := 2*instructionCost .sum Bc
      let u := schedule finish.x (width (refinedData d S e p) e (p+1)+digits t+2)
      let w := schedule finish.y (width (refinedData d S e p) e (p+1)+digits t+2)
      change a+c+b+u+w=a+b+u+w+c
      omega⟩

def execute (d : Data) (S t : Fraction) (e p : ℕ)
    (hS : 0≤read S) (hsz : (read S:ℝ)≤2^e) (hR : 0≤d.R) (hrz : (d.R:ℝ)≤2^e) :=
  (calculate d S t e p hS hsz hR hrz).result

theorem execute_spec (d : Data) (S t : Fraction) (e p : ℕ)
    (hS : 0≤read S) (hsz : (read S:ℝ)≤2^e) (hR : 0≤d.R) (hrz : (d.R:ℝ)≤2^e) :
    let out := execute d S t e p hS hsz hR hrz
    out.1 = QuinticComposite.run d S t e p ∧
    out.2 = compositeCost d S t e p + 2*instructionCost .sum (installWidth d S e p) :=
  (calculate d S t e p hS hsz hR hrz).spec

def constant := 49*kernelConstant*(40^3+704^3)+finishC*720^2+2000*50^2

theorem execute_bound (d : Data) (S t : Fraction) (e p : ℕ) (he : e≤(Hdata d S t+e))
    (hS : 0≤read S) (hsz : (read S:ℝ)≤2^e) (hR : 0≤d.R) (hrz : (d.R:ℝ)≤2^e) :
    (execute d S t e p hS hsz hR hrz).2 ≤ constant*((Hdata d S t+e)+p+1)^3 := by
  let H := (Hdata d S t+e)
  let N := H+p+1
  have hh : height (rootData d S) ≤ 10*(2*H+1)+1  := by
    have h := root_height d S t
    unfold H; omega
  have hd : height d≤H := by unfold H Hdata; omega
  have he' : e≤H := he
  have hw : installWidth d S e p+1≤50*N := by unfold installWidth width N; omega
  have hN : 1≤N := by dsimp [N]; omega
  have hpow : N^2≤N^3 := by rw [pow_succ N 2]; exact Nat.le_mul_of_pos_right _ hN
  have hc : 2*instructionCost .sum (installWidth d S e p) ≤ 2000*50^2*N^3 := by
    calc
      _ ≤ 2*(1000*(installWidth d S e p+1)^2) := Nat.mul_le_mul_left _ (instruction_bound ..)
      _ ≤ 2*(1000*(50*N)^2) := by gcongr
      _ = 2000*50^2*N^2 := by ring
      _ ≤ _ := Nat.mul_le_mul_left _ hpow
  rw [(execute_spec d S t e p hS hsz hR hrz).2]
  unfold constant
  rw [Nat.add_mul]
  exact add_le_add (composite_bound d S t e p he hS hsz) hc

open CenteredQuintic QuinticRadialRecovery QuinticLocalInverse
open GRWTSK.FunctionsOfAComplexVariable.AngularRecovery

/-- Angular accuracy and the bit budget of the same finite computation. The
    height is the dense binary height of all stored rational data. A conditioned
    chart must supply an exponent fitting that height. -/
theorem certifiedAtExponent (d : Data) (S t : Fraction) (e p : ℕ) (M : ℚ) (r u : ℂ) (ε : ℝ)
    (he : e≤(Hdata d S t+e)) (hS : 0≤read S) (hsz : (read S:ℝ)≤2^e)
    (hR : 0≤d.R) (hrz : (d.R:ℝ)≤2^e) (ht : read t ≠ 0) (hu : ‖u‖=1)
    (htR : |(read t:ℝ)|≤d.R) (hM : 0≤M)
    (hr : value (lift d.coeff) r=0) (hin : ‖r-denote d.center‖≤read S)
    (hseed : nonlinearBound (lift d.coeff) (denote d.center) (read S) <
      ‖linearCoefficient (lift d.coeff) (denote d.center)‖)
    (hseedq : (contractionRatio (lift d.coeff) (denote d.center) (read S) (by exact_mod_cast hS):ℝ)≤1/2)
    (hball : ‖denote d.center‖+read S+d.R≤M) (hK : (valueLip d.coeff M:ℝ)≤2^e)
    (hy : ‖denote d.reading-value (lift d.coeff) (r+(read t:ℂ)*u)‖ ≤ ε) :
    let c := refine d.coeff d.center (read S) e (p+2*e+2)
    let m := ‖linearCoefficient (lift d.coeff) (denote c)‖-nonlinearBound (lift d.coeff) (denote c) d.R
    let E := (1/2:ℝ)^p+ε/m
    let out := execute d S t e p hS hsz hR hrz
    (1/2:ℝ)^e ≤ m →
    (contractionRatio (lift d.coeff) (denote c) d.R (by exact_mod_cast hR):ℝ)≤1/2 →
    E < |(read t:ℝ)| →
    angularDist (denote ⟨read out.1.1,read out.1.2⟩) u ≤ Real.arcsin (E/|(read t:ℝ)|) ∧
    out.2 ≤ constant*((Hdata d S t+e)+p+1)^3 := by
  intro c m E out hm hq hsmall
  refine ⟨?_,execute_bound d S t e p he hS hsz hR hrz⟩
  have hv : out.1=QuinticComposite.run d S t e p := (execute_spec ..).1
  rw [hv,run_eq]
  exact direction_correct d.coeff d.center d.reading (read S) d.R M (read t) e p
    r u ε ht hu htR hS hR hM hsz hrz hr hin hseed hseedq hball hK hy hm hq hsmall

/-- A dense binary conditioning certificate. The exponent is the length of the
    supplied integer, so its use in the precision schedule is charged to the
    actual input. H is Hdata d S t + conditioning.size. -/
theorem certified (d : Data) (S t : Fraction) (conditioning p : ℕ) (M : ℚ) (r u : ℂ) (ε : ℝ)
    (hS : 0≤read S) (hsz : (read S:ℝ)≤2^conditioning.size)
    (hR : 0≤d.R) (hrz : (d.R:ℝ)≤2^conditioning.size) (ht : read t ≠ 0) (hu : ‖u‖=1)
    (htR : |(read t:ℝ)|≤d.R) (hM : 0≤M)
    (hr : value (lift d.coeff) r=0) (hin : ‖r-denote d.center‖≤read S)
    (hseed : nonlinearBound (lift d.coeff) (denote d.center) (read S) <
      ‖linearCoefficient (lift d.coeff) (denote d.center)‖)
    (hseedq : (contractionRatio (lift d.coeff) (denote d.center) (read S) (by exact_mod_cast hS):ℝ)≤1/2)
    (hball : ‖denote d.center‖+read S+d.R≤M) (hK : (valueLip d.coeff M:ℝ)≤2^conditioning.size)
    (hy : ‖denote d.reading-value (lift d.coeff) (r+(read t:ℂ)*u)‖ ≤ ε) :
    let c := refine d.coeff d.center (read S) conditioning.size (p+2*conditioning.size+2)
    let m := ‖linearCoefficient (lift d.coeff) (denote c)‖-nonlinearBound (lift d.coeff) (denote c) d.R
    let E := (1/2:ℝ)^p+ε/m
    let out := execute d S t conditioning.size p hS hsz hR hrz
    (1/2:ℝ)^conditioning.size ≤ m →
    (contractionRatio (lift d.coeff) (denote c) d.R (by exact_mod_cast hR):ℝ)≤1/2 →
    E < |(read t:ℝ)| →
    angularDist (denote ⟨read out.1.1,read out.1.2⟩) u ≤ Real.arcsin (E/|(read t:ℝ)|) ∧
    out.2 ≤ constant*((Hdata d S t+conditioning.size)+p+1)^3 := by
  exact certifiedAtExponent d S t conditioning.size p M r u ε (by omega) hS hsz hR hrz ht hu htR hM
    hr hin hseed hseedq hball hK hy

end GRWTSK.FieldTheoryAndPolynomials.QuinticBitDecoder
