import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilQuantumSchurCompression
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.LinearCombination

/-!
# Simultaneous two-prime alignment

Local mathematical attribution: grwtsk contributors. Two-prime continuation of #1880.
A denotes support width. The accompanying analysis gives the Hilbert-space
instantiation and the fixed-window numerical certificate.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.NumberTheory.TwoPrimeSchurAlignment

def Cut (u v A x : ℝ) : Prop :=
  x = 0 ∨ x = A-v ∨ x = v-u ∨ x = A-u ∨ x = u ∨ x = A-v+u ∨ x = v ∨ x = A

def endpointList (u v A : ℝ) : List ℝ :=
  [0, A-v, v-u, A-u, u, A-v+u, v, A]

theorem cut_iff_mem (u v A x : ℝ) : Cut u v A x ↔ x ∈ endpointList u v A := by
  simp [Cut, endpointList]

theorem endpointList_length (u v A : ℝ) : (endpointList u v A).length = 8 := rfl

def Move (u v x y : ℝ) : Prop :=
  y = x+u ∨ y = x-u ∨ y = x+v ∨ y = x-v

theorem log_spacing : 3 * Real.log 2 < 2 * Real.log 3 := by
  have h := Real.log_lt_log (show (0 : ℝ) < 2^3 by norm_num)
    (show (2 : ℝ)^3 < 3^2 by norm_num)
  simpa only [Real.log_pow, Nat.cast_ofNat] using h

theorem cuts_ordered {u v A : ℝ} (_huv : u < v) (hvA : v < A)
    (hA : A < 2*u) (hgap : 3*u < 2*v) :
    0 < A-v ∧ A-v < v-u ∧ v-u < A-u ∧ A-u < u ∧
      u < A-v+u ∧ A-v+u < v ∧ v < A := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> linarith

/-- Each admissible generator and each inverse preserves the eight cuts. -/
theorem cut_closed {u v A x y : ℝ} (_hu : 0 < u) (_huv : u < v)
    (hvA : v < A) (hA : A < 2*u) (hgap : 3*u < 2*v)
    (hx : Cut u v A x) (hs : Move u v x y) (hy0 : 0 ≤ y) (hyA : y ≤ A) :
    Cut u v A y := by
  unfold Cut at hx ⊢
  unfold Move at hs
  rcases hx with h|h|h|h|h|h|h|h <;>
    rcases hs with t|t|t|t <;>
    first
    | exact Or.inl (by linarith)
    | exact Or.inr (Or.inl (by linarith))
    | exact Or.inr (Or.inr (Or.inl (by linarith)))
    | exact Or.inr (Or.inr (Or.inr (Or.inl (by linarith))))
    | exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl (by linarith)))))
    | exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl (by linarith))))))
    | exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl (by linarith)))))))
    | exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (by linarith)))))))

/-- No smaller forward-and-backward invariant set contains both endpoints. -/
theorem cuts_minimal {u v A : ℝ} (hu : 0 < u) (huv : u < v) (hvA : v < A)
    (S : ℝ → Prop) (hl : S 0) (hr : S A)
    (hc : ∀ x y, S x → Move u v x y → 0 ≤ y → y ≤ A → S y)
    {x : ℝ} (hx : Cut u v A x) : S x := by
  have su : S u := hc 0 u hl (Or.inl (by ring)) (by linarith) (by linarith)
  have sv : S v := hc 0 v hl (Or.inr (Or.inr (Or.inl (by ring)))) (by linarith) (by linarith)
  have lav : S (A-v) := hc A (A-v) hr (Or.inr (Or.inr (Or.inr rfl))) (by linarith) (by linarith)
  have lau : S (A-u) := hc A (A-u) hr (Or.inr (Or.inl rfl)) (by linarith) (by linarith)
  have lvu : S (v-u) := hc v (v-u) sv (Or.inr (Or.inl rfl)) (by linarith) (by linarith)
  have top : S (A-v+u) := hc (A-v) (A-v+u) lav (Or.inl rfl) (by linarith) (by linarith)
  rcases hx with h|h|h|h|h|h|h|h <;> subst x <;> assumption

def translatePair (d : ℝ) (p : ℝ × ℝ) : ℝ × ℝ := (p.1+d,p.2+d)

/-- The three positive u-edges and the one positive v-edge in left-to-right order. -/
theorem forward_cells (u v A : ℝ) :
    translatePair u (0,A-v) = (u,A-v+u) ∧
    translatePair u (A-v,v-u) = (A-v+u,v) ∧
    translatePair u (v-u,A-u) = (v,A) ∧
    translatePair v (0,A-v) = (v,A) := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> apply Prod.ext <;> simp [translatePair]

theorem both_mixed_zero {R : Type*} [Ring R] (E T : R)
    (he : E*E=E) (hc : T*E=E*T) :
    (1-E)*T*E=0 ∧ E*T*(1-E)=0 := by
  refine ⟨WeilQuantumSchurCompression.aligned_no_mixed T E he hc, ?_⟩
  calc
    _ = (T*E)*(1-E) := congrArg (fun z : R => z*(1-E)) hc.symm
    _ = T*(E*(1-E)) := mul_assoc _ _ _
    _ = 0 := by rw [mul_sub, mul_one, he, sub_self, mul_zero]

/-- Instantiate the four entries with the two truncated shifts and their adjoints. -/
theorem four_orientations {R : Type*} [Ring R] (E : R) (T : Fin 4 → R)
    (he : E*E=E) (hc : ∀ i, T i*E=E*T i) :
    ∀ i, (1-E)*T i*E=0 ∧ E*T i*(1-E)=0 :=
  fun i => both_mixed_zero E (T i) he (hc i)

theorem path_root (a b : ℝ) :
    let p := (b + Real.sqrt (b^2+4*a^2))/2
    p^2 = b*p+a^2 := by
  dsimp
  have h := Real.sq_sqrt (show 0 ≤ b^2+4*a^2 by positivity)
  nlinarith


/-- The seven half-open cells in physical log coordinates. -/
def cell (u v A : ℝ) : Fin 7 → ℝ × ℝ :=
  ![(0,A-v),(A-v,v-u),(v-u,A-u),(A-u,u),(u,A-v+u),(A-v+u,v),(v,A)]

inductive Direction | upTwo | downTwo | upThree | downThree
  deriving DecidableEq

def Direction.distance (u v : ℝ) : Direction → ℝ
  | .upTwo => u | .downTwo => -u | .upThree => v | .downThree => -v

def Direction.reverse : Direction → Direction
  | .upTwo => .downTwo | .downTwo => .upTwo | .upThree => .downThree | .downThree => .upThree

@[simp] theorem distance_reverse (u v : ℝ) (q : Direction) :
    q.reverse.distance u v = -(q.distance u v) := by cases q <;> simp [Direction.reverse, Direction.distance]

/-- Source cell to destination cell, for each shift orientation. -/
def target : Direction → Fin 7 → Option (Fin 7)
  | .upTwo => ![some 4,some 5,some 6,none,none,none,none]
  | .downTwo => ![none,none,none,none,some 0,some 1,some 2]
  | .upThree => ![some 6,none,none,none,none,none,none]
  | .downThree => ![none,none,none,none,none,none,some 0]

theorem cell_inside {u v A : ℝ} (_hu : 0 < u) (_huv : u < v) (hv : v < A)
    (hA : A < 2*u) (hg : 3*u < 2*v) (i : Fin 7) :
    0 ≤ (cell u v A i).1 ∧ (cell u v A i).1 < (cell u v A i).2 ∧ (cell u v A i).2 ≤ A := by
  fin_cases i <;> refine ⟨?_, ?_, ?_⟩ <;> norm_num [cell] <;> linarith

/-- Matched translated intervals coincide exactly. Every unmatched interval lies outside the window. -/
theorem cell_action {u v A : ℝ} (_hu : 0 < u) (_huv : u < v) (hv : v < A)
    (hA : A < 2*u) (hg : 3*u < 2*v) (q : Direction) (i : Fin 7) :
    match target q i with
    | some j => translatePair (q.distance u v) (cell u v A i) = cell u v A j
    | none => (cell u v A i).2 + q.distance u v ≤ 0 ∨ A ≤ (cell u v A i).1 + q.distance u v := by
  cases q <;> fin_cases i <;> norm_num [target, cell, translatePair, Direction.distance] <;>
    first | (apply And.intro <;> linarith) | (left; linarith) | (right; linarith) | linarith

theorem log_band {A : ℝ} (h3 : Real.log 3 < A) (h4 : A < Real.log 4) :
    0 < Real.log 2 ∧ Real.log 2 < Real.log 3 ∧ Real.log 3 < A ∧
      A < 2 * Real.log 2 ∧ 3 * Real.log 2 < 2 * Real.log 3 := by
  refine ⟨Real.log_pos (by norm_num), Real.log_lt_log (by norm_num) (by norm_num), h3, ?_, log_spacing⟩
  rwa [show (4 : ℝ) = 2^2 by norm_num, Real.log_pow, Nat.cast_ofNat] at h4


/-- Exact sum of squares for the four-cell path with edge weights a,b,a. -/
theorem path_square {a b p : ℝ} (hp : 0 < p) (hr : p^2 = b*p+a^2) (x y z w : ℝ) :
    p*(x^2+y^2+z^2+w^2)-2*(a*x*y+b*y*z+a*z*w) =
      p*((x-a/p*y)^2+(w-a/p*z)^2)+b*(y-z)^2 := by
  apply sub_eq_zero.mp
  calc
    _ = (y^2+z^2)/p*(p^2-(b*p+a^2)) := by field_simp; ring
    _ = 0 := by rw [hr]; ring

/-- Sharp Rayleigh upper edge with an explicit equality vector (a,p,p,a). -/
theorem path_rayleigh {a b p : ℝ} (hb : 0 ≤ b) (hp : 0 < p) (hr : p^2=b*p+a^2) :
    (∀ x y z w : ℝ, 2*(a*x*y+b*y*z+a*z*w) ≤ p*(x^2+y^2+z^2+w^2)) ∧
    2*(a*a*p+b*p*p+a*p*a) = p*(a^2+p^2+p^2+a^2) := by
  refine ⟨fun x y z w => ?_, ?_⟩
  · apply sub_nonneg.mp
    rw [path_square hp hr]
    positivity
  · linear_combination (-2*p)*hr

/-- Pairing of the arithmetic adjacency matrix in the seven-cell order. -/
def graphPairing (a b : ℝ) (x : Fin 7 → ℝ) : ℝ :=
  2*(a*x 4*x 0+b*x 0*x 6+a*x 6*x 2+a*x 1*x 5)

/-- The four-vertex path, two-vertex edge and isolated cell together have
sharp absolute Rayleigh bound p. The witness occupies the path. -/
theorem graph_rayleigh {a b p : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hp : 0 < p)
    (hr : p^2=b*p+a^2) :
    (∀ x : Fin 7 → ℝ, |graphPairing a b x| ≤ p*(∑ i, x i^2)) ∧
      ∃ x : Fin 7 → ℝ, x ≠ 0 ∧ graphPairing a b x = p*(∑ i, x i^2) := by
  obtain ⟨hpath,heq⟩ := path_rayleigh hb hp hr
  have hap : a ≤ p := (sq_le_sq₀ ha hp.le).mp (by nlinarith [mul_nonneg hb hp.le])
  constructor
  · intro x
    have h₁ := hpath (x 4) (x 0) (x 6) (x 2)
    have h₂ := hpath (-(x 4)) (x 0) (-(x 6)) (x 2)
    have h₃ := mul_nonneg ha (sq_nonneg (x 1 - x 5))
    have h₄ := mul_nonneg ha (sq_nonneg (x 1 + x 5))
    have h₅ := mul_nonneg (sub_nonneg.mpr hap) (add_nonneg (sq_nonneg (x 1)) (sq_nonneg (x 5)))
    have h₆ := mul_nonneg hp.le (sq_nonneg (x 3))
    rw [abs_le]
    norm_num [graphPairing,Fin.sum_univ_succ]
    constructor <;> nlinarith
  · let x : Fin 7 → ℝ := ![p,0,a,0,a,0,p]
    refine ⟨x,?_,?_⟩
    · intro hx
      have e := congrFun hx (0 : Fin 7)
      exact hp.ne' (by simpa [x] using e)
    · simpa [graphPairing, x, Fin.sum_univ_succ, add_assoc, add_comm, add_left_comm] using heq

end GRWTSK.NumberTheory.TwoPrimeSchurAlignment
