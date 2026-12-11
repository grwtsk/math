/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticDecoderKernel

/-! # Unreduced integer execution and the dyadic register invariant -/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticKernelOrbit
open QuinticFractionProgram QuinticDecoderKernel QuinticRationalDisk QuinticFiniteDecoder CenteredQuintic

structure Data where
  a : Coefficients Fraction
  cx : Fraction
  cy : Fraction
  yx : Fraction
  yy : Fraction
  radius : Fraction

def Data.coeff (d : Data) : Coefficients ℚ :=
  ⟨read d.a.a4,read d.a.a3,read d.a.a2,read d.a.a1,read d.a.a0⟩
def Data.center (d : Data) : Point := ⟨read d.cx,read d.cy⟩
def Data.reading (d : Data) : Point := ⟨read d.yx,read d.yy⟩
def Data.R (d : Data) := read d.radius

def grid (x : ℤ) (s : ℕ) (hs : 0<s) : Fraction := ⟨x,s,hs⟩
def gridPoint (z : ℤ × ℤ) (s : ℕ) : Point := ⟨(z.1:ℚ)/s,(z.2:ℚ)/s⟩

def Data.env (d : Data) (z : ℤ × ℤ) (s : ℕ) (hs : 0<s) : ℕ → Fraction
  | 0 => d.a.a4
  | 1 => d.a.a3
  | 2 => d.a.a2
  | 3 => d.a.a1
  | 4 => d.a.a0
  | 5 => d.cx
  | 6 => d.cy
  | 7 => d.yx
  | 8 => d.yy
  | 9 => d.radius
  | 10 => lit s
  | 11 => grid z.1 s hs
  | 12 => grid z.2 s hs
  | _ => lit 0

def next (d : Data) (s : ℕ) (hs : 0<s) (z : ℤ × ℤ) : ℤ × ℤ :=
  let env := d.env z s hs
  ⟨(kernel.x.run env).num,(kernel.y.run env).num⟩

theorem next_eq (d : Data) (s : ℕ) (hs : 0<s) (z : ℤ × ℤ) :
    gridPoint (next d s hs z) s =
      advance d.coeff d.center d.reading (gain d.coeff d.center) d.R s (gridPoint z s) := by
  let ρ := d.env z s hs
  have h10 : read (ρ 10)=(s:ℚ) := by simp [ρ,Data.env]
  have h := kernel_refines ρ s h10 hs
  obtain ⟨hx,hy⟩ := kernel_integer ρ
  have hn (a : Fraction) (h1 : a.den=1) : QuinticFractionProgram.read a=(a.num:ℚ) := by
    simp [QuinticFractionProgram.read,h1]
  simp only [unpack,hn _ hx,hn _ hy] at h
  exact h

def loop (d : Data) (s : ℕ) (hs : 0<s) : ℕ → ℤ × ℤ
  | 0 => (0,0)
  | k+1 => next d s hs (loop d s hs k)

theorem loop_eq (d : Data) (s : ℕ) (hs : 0<s) (k : ℕ) :
    gridPoint (loop d s hs k) s = orbit d.coeff d.center d.reading (gain d.coeff d.center) d.R s k := by
  induction k with
  | zero => simp [loop,gridPoint,orbit,origin]
  | succ k ih => rw [loop,next_eq,ih,orbit]

def fields (d : Data) : List Fraction :=
  [d.a.a4,d.a.a3,d.a.a2,d.a.a1,d.a.a0,d.cx,d.cy,d.yx,d.yy,d.radius]
def digits (x : Fraction) := x.num.natAbs.size+x.den.size+1
def height (d : Data) := ((fields d).map digits).sum+1

theorem fields_fit (d : Data) {x : Fraction} (hx : x ∈ fields d) : Fits (height d) x := by
  have h : digits x ≤ ((fields d).map digits).sum :=
    List.le_sum_of_mem (List.mem_map_of_mem hx)
  constructor <;> apply Nat.size_le.mp <;> unfold height digits at * <;> omega

theorem coordinate_fit (i : ℤ) (s e f : ℕ) (hs : s=2^f) (R : ℚ) (hR : (R:ℝ)≤2^e)
    (h : |(i:ℝ)/s| ≤ R) : i.natAbs < 2^(e+f+1) := by
  subst s
  have hp : (0:ℝ)<((2^f:ℕ):ℝ) := by positivity
  rw [abs_div,abs_of_pos hp] at h
  have hn := (div_le_iff₀ hp).mp (h.trans hR)
  have hn' : (i.natAbs:ℝ) ≤ (2:ℝ)^(e+f) := by
    simpa only [Nat.cast_natAbs,Int.cast_abs,Nat.cast_pow,Nat.cast_ofNat,pow_add] using hn
  have hnn : i.natAbs ≤ 2^(e+f) := by exact_mod_cast hn'
  have hh : 0 < (2:ℕ)^(e+f) := by positivity
  rw [pow_succ]
  omega

theorem env_fit (d : Data) (e f k : ℕ) (hR : 0≤d.R) (hsize : (d.R:ℝ)≤2^e) :
    let s := 2^f
    let hs : 0<s := by positivity
    let ρ := d.env (loop d s hs k) s hs
    ∀ i, Fits (height d+e+f+2) (ρ i) := by
  intro s hs ρ i
  let z := loop d s hs k
  have hm := orbit_mem d.coeff d.center d.reading (gain d.coeff d.center) d.R hR s hs k
  rw [← loop_eq d s hs] at hm
  have hcoord (v : ℤ) (hh : |(v:ℝ)/s| ≤ d.R) : Fits (height d+e+f+2) (grid v s hs) := by
    have h := coordinate_fit v s e f rfl d.R hsize hh
    constructor
    · exact h.trans_le (Nat.pow_le_pow_right (by decide) (by omega))
    · change 2^f < _
      exact Nat.pow_lt_pow_right (by decide) (by omega)
  have hx := (Complex.abs_re_le_norm _).trans hm
  have hy := (Complex.abs_im_le_norm _).trans hm
  have hx' : Fits (height d+e+f+2) (grid z.1 s hs) :=
    hcoord _ (by simpa [gridPoint,denote,z] using hx)
  have hy' : Fits (height d+e+f+2) (grid z.2 s hs) :=
    hcoord _ (by simpa [gridPoint,denote,z] using hy)
  have hfield (x : Fraction) (h : x∈fields d) :
      Fits (height d+e+f+2) x := (fields_fit d h).mono (by omega)
  have hscale : Fits (height d+e+f+2) (lit (s:ℤ)) := by
    apply (fits_lit _).mono
    simp [s,Nat.size_pow]
  by_cases hi : i < 13
  · interval_cases i <;> first
      | exact hx'
      | exact hy'
      | exact hscale
      | apply hfield; simp [ρ,Data.env,fields]
  · have hh : 13 ≤ i := by omega
    obtain ⟨n,rfl⟩ := Nat.exists_eq_add_of_le hh
    rw [Nat.add_comm 13 n]
    change Fits _ (lit 0)
    exact (fits_lit _).mono (by change 1 ≤ _; omega)

end GRWTSK.FieldTheoryAndPolynomials.QuinticKernelOrbit
