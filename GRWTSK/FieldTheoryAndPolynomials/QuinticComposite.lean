/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticKernelCost
import GRWTSK.FieldTheoryAndPolynomials.QuinticDirectionKernel

/-! # Integer execution of root refinement, displacement decoding and calibration -/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticComposite
open QuinticFractionProgram QuinticKernelOrbit QuinticKernelCost QuinticDirectionKernel
open QuinticFiniteDecoder QuinticRationalDisk QuinticNamedCenter

def scaleAt (p : ℕ) := 2^(p+4)
theorem scaleAt_pos (p : ℕ) : 0<scaleAt p := by unfold scaleAt; positivity
def output (d : Data) (e p : ℕ) := loop d (scaleAt p) (scaleAt_pos p) (p+e+1)
def coord (z : ℤ) (p : ℕ) := grid z (scaleAt p) (scaleAt_pos p)
theorem output_eq (d : Data) (e p : ℕ) :
    gridPoint (output d e p) (scaleAt p)=decode d.coeff d.center d.reading d.R e p :=
  loop_eq .. 

def rootData (d : Data) (S : Fraction) : Data := { d with radius := S, yx := lit 0, yy := lit 0 }
def refinedData (d : Data) (S : Fraction) (e p : ℕ) : Data :=
  let v := p+2*e+2
  let z := output (rootData d S) e v
  { d with cx := plus d.cx (coord z.1 v), cy := plus d.cy (coord z.2 v) }

theorem center_eq (d : Data) (S : Fraction) (e p : ℕ) :
    (refinedData d S e p).center = refine d.coeff d.center (read S) e (p+2*e+2) := by
  let v := p+2*e+2
  have h := output_eq (rootData d S) e v
  have ho : (rootData d S).reading = origin := by simp [rootData,Data.reading,origin]
  rw [ho] at h
  change _ = decode d.coeff d.center origin (read S) e v at h
  change _ = add d.center (decode _ _ _ _ e v)
  rw [← h]
  simp only [Data.center,refinedData,gridPoint,add]
  rw [read_plus,read_plus]
  rfl

def finishEnv (z : ℤ × ℤ) (t : Fraction) (p : ℕ) : ℕ → Fraction
  | 0 => coord z.1 (p+1)
  | 1 => coord z.2 (p+1)
  | 2 => t
  | 3 => lit (2^(p+1):ℕ)
  | _ => lit 0

def run (d : Data) (S t : Fraction) (e p : ℕ) : Fraction × Fraction :=
  let z := output (refinedData d S e p) e (p+1)
  let ρ := finishEnv z t p
  (finish.x.run ρ,finish.y.run ρ)

theorem run_eq (d : Data) (S t : Fraction) (e p : ℕ) :
    Point.mk (read (run d S t e p).1) (read (run d S t e p).2) =
      direction d.coeff d.center d.reading (read S) d.R (read t) e p := by
  let d' := refinedData d S e p
  let z := output d' e (p+1)
  have h := finish_correct (finishEnv z t p) (2^(p+1)) (by simp [finishEnv])
  change _ = unitRepresentative _ (calibrated (namedDecode ..) _)
  calc
    _ = unitRepresentative (2^(p+1)) (calibrated (gridPoint z (scaleAt (p+1))) (read t)) := h
    _ = _ := by
      dsimp only [z]
      rw [output_eq,show d'.center=_ from center_eq d S e p]
      rfl

theorem size_of_fields (d : Data) (B : ℕ) (h : ∀ x ∈ fields d, Fits B x) :
    height d ≤ 10*(2*B+1)+1 := by
  have hd (x : Fraction) (hx : x∈fields d) : digits x≤2*B+1 := by
    obtain ⟨hn,hh⟩ := h x hx
    have := Nat.size_le.mpr hn
    have := Nat.size_le.mpr hh
    dsimp [digits]; omega
  have aux (l : List Fraction) (hl : ∀ x ∈ l, digits x≤2*B+1) :
      (l.map digits).sum ≤ l.length*(2*B+1) := by
    induction l with
    | nil => simp
    | cons a l ih =>
      have ha := hl a (by simp)
      have hb := ih (fun x hx => hl x (by simp [hx]))
      simpa [Nat.succ_mul,Nat.add_comm] using add_le_add ha hb
  exact Nat.add_le_add_right (aux (fields d) hd) 1

/-- Global precision exponent is included by value. The dense-height corollary
    below requires it to be bounded by the dense input certificate. -/
def Hdata (d : Data) (S t : Fraction) :=
  height d+digits S+digits t+2

theorem bits_of_digits (x : Fraction) : Fits (digits x) x := by
  constructor <;> apply Nat.size_le.mp <;> dsimp [digits] <;> omega

def width (d : Data) (e p : ℕ) := height d+e+(p+4)+2
def costAt (d : Data) (e p : ℕ) := (p+e+1)*stepCost (width d e p)
def finishC :=
  (program finish.x).length*1000*(finish.x.factor+1)^2+
  (program finish.y).length*1000*(finish.y.factor+1)^2

theorem costAt_bound (d : Data) (e p : ℕ) : costAt d e p ≤
    49*kernelConstant*(height d+e+p+1)^3 := by
  have hw : width d e p+1 ≤ 7*(height d+e+p+1) := by dsimp [width]; omega
  have hk : p+e+1 ≤ height d+e+p+1 := by omega
  calc
    _ ≤ (height d+e+p+1)*(kernelConstant*(width d e p+1)^2) :=
      Nat.mul_le_mul hk (step_bound _)
    _ ≤ (height d+e+p+1)*(kernelConstant*(7*(height d+e+p+1))^2) := by gcongr
    _ = _ := by ring

theorem root_height (d : Data) (S t : Fraction) :
    height (rootData d S) ≤ 10*(2*Hdata d S t+1)+1 := by
  apply size_of_fields
  intro x hx
  have hfield (y : Fraction) (hh : y∈fields d) : Fits (Hdata d S t) y :=
    (fields_fit d hh).mono (by unfold Hdata; omega)
  have h0 : Fits (Hdata d S t) (lit 0) := (fits_lit _).mono (by simp [Hdata])
  have hS := (bits_of_digits S).mono (show digits S≤Hdata d S t by dsimp [Hdata]; omega)
  simp only [rootData,fields,List.mem_cons,List.not_mem_nil,or_false] at hx
  rcases hx with h|h|h|h|h|h|h|h|h|h <;> subst x <;> first
    | exact h0
    | exact hS
    | apply hfield; simp [fields]

theorem second_height (d : Data) (S t : Fraction) (e p : ℕ) (he : e≤(Hdata d S t+e))
    (hS : 0≤read S) (hsz : (read S:ℝ)≤2^e) :
    height (refinedData d S e p) ≤ 700*((Hdata d S t+e)+p+1) := by
  let H := (Hdata d S t+e)
  let v := p+2*e+2
  let r := rootData d S
  let B := width r e v
  have hfit := env_fit r e (v+4) (v+e+1) hS hsz
  have hx : Fits B (coord (output r e v).1 v) := hfit 11
  have hy : Fits B (coord (output r e v).2 v) := hfit 12
  have hfield (y : Fraction) (hh : y∈fields d) : Fits H y :=
    (fields_fit d hh).mono (by unfold H Hdata; omega)
  have hcx := fits_plus (hfield d.cx (by simp [fields])) hx
  have hcy := fits_plus (hfield d.cy (by simp [fields])) hy
  have hm : height (refinedData d S e p) ≤ 10*(2*(H+B+1)+1)+1 := by
    apply size_of_fields
    intro x hh
    simp only [refinedData,fields,List.mem_cons,List.not_mem_nil,or_false] at hh
    rcases hh with h|h|h|h|h|h|h|h|h|h <;> subst x <;> first
      | exact hcx
      | exact hcy
      | exact (hfield _ (by simp [fields])).mono (by omega)
  have hr : height r ≤ 10*(2*H+1)+1  := by
    have h := root_height d S t
    unfold H r; omega
  unfold B width v at hm
  change e≤H at he
  change _ ≤ 700*(H+p+1)
  omega

/-- Static cost of both loops and the two fixed normalization expressions. -/
def compositeCost (d : Data) (S t : Fraction) (e p : ℕ) :=
  let r := rootData d S
  let d' := refinedData d S e p
  let B := width d' e (p+1)+digits t+2
  costAt r e (p+2*e+2)+costAt d' e (p+1)+schedule finish.x B+schedule finish.y B

theorem composite_bound (d : Data) (S t : Fraction) (e p : ℕ) (he : e≤(Hdata d S t+e))
    (hS : 0≤read S) (hsz : (read S:ℝ)≤2^e) :
    compositeCost d S t e p ≤
      (49*kernelConstant*(40^3+704^3)+finishC*720^2)*((Hdata d S t+e)+p+1)^3 := by
  let H := (Hdata d S t+e)
  let N := H+p+1
  let r := rootData d S
  let d' := refinedData d S e p
  let B := width d' e (p+1)+digits t+2
  have hh : height r ≤ 10*(2*H+1)+1  := by
    have h := root_height d S t
    unfold H r; omega
  have hs : height d' ≤ 700*N := second_height d S t e p he hS hsz
  change e≤H at he
  have ht : digits t≤H := by unfold H Hdata; omega
  have h1 : height r+e+(p+2*e+2)+1≤40*N := by unfold N; omega
  have h2 : height d'+e+(p+1)+1≤704*N := by unfold N at *; omega
  have h3 : B+1≤720*N := by unfold B width; unfold N at *; omega
  have f : schedule finish.x B+schedule finish.y B≤finishC*(B+1)^2 := by
    unfold finishC
    rw [Nat.add_mul (_*_*_) (_*_*_) ((B+1)^2)]
    exact add_le_add (schedule_bound finish.x B) (schedule_bound finish.y B)
  have hN : N^2≤N^3 := by
    have hn : 1≤N := by dsimp [N]; omega
    rw [pow_succ N 2]
    exact Nat.le_mul_of_pos_right _ hn
  change costAt r e (p+2*e+2)+costAt d' e (p+1)+schedule finish.x B+schedule finish.y B≤_
  rw [Nat.add_assoc (costAt r _ _ + _)]
  apply (add_le_add (add_le_add (costAt_bound ..) (costAt_bound ..)) f).trans
  calc
    _ ≤ 49*kernelConstant*(40*N)^3+49*kernelConstant*(704*N)^3+finishC*(720*N)^2 := by gcongr
    _ = 49*kernelConstant*(40^3+704^3)*N^3+finishC*720^2*N^2 := by ring
    _ ≤ 49*kernelConstant*(40^3+704^3)*N^3+finishC*720^2*N^3 := by gcongr
    _ = _ := by ring

end GRWTSK.FieldTheoryAndPolynomials.QuinticComposite
