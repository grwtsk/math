import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Arithmetic of the zero-frequency order-finding outcome

Dividing the window length `Q` by the order `r` gives `s` fibers of
length `k+1` and `r-s` of length `k`.  These identities isolate the
rounding error in their collision probability, including when `Q < r`.
-/

namespace GRWTSK.QuantumTheory.QuantumComputation.OrderCollisionCounting

/-- Ordered collisions include the diagonal. -/
def collisions (r k s : ℕ) : ℕ := (r-s)*k^2 + s*(k+1)^2

theorem collision_identity (r k s : ℕ) (hs : s ≤ r) :
    r * collisions r k s = (r*k+s)^2 + s*(r-s) := by
  obtain ⟨u, rfl⟩ := Nat.exists_eq_add_of_le hs
  simp only [collisions, Nat.add_sub_cancel_left]
  ring

/-- A first nondiagonal collision appears precisely when the window exceeds the order. -/
theorem collision_exceeds_diagonal {r k s : ℕ} (hs : s < r) :
    r*k+s < collisions r k s ↔ r < r*k+s := by
  obtain ⟨u, hu⟩ := Nat.exists_eq_add_of_le (Nat.succ_le_of_lt hs)
  subst r
  have hru : s+1+u-s = 1+u := by omega
  rw [collisions, hru]
  rcases k with _ | k
  · simp
    omega
  · rcases k with _ | k
    · simp
      omega
    · constructor <;> intro _
      · nlinarith
      · nlinarith

/-- The collision probability differs from `1/r` by at most `r/(4 Q²)`. -/
theorem dc_error {r k s : ℕ} (hr : 0 < r) (hs : s ≤ r) (hQ : 0 < r*k+s) :
    let Q : ℝ := (r*k+s : ℕ)
    let P : ℝ := (collisions r k s : ℝ)/Q^2
    0 ≤ P - 1/r ∧ P - 1/r ≤ r/(4*Q^2) := by
  dsimp only
  have rid : (r:ℝ)*(collisions r k s:ℝ) =
      ((r*k+s : ℕ):ℝ)^2 + (s:ℝ)*((r:ℝ)-s) := by
    exact_mod_cast (show r*collisions r k s=(r*k+s)^2+s*(r-s) from collision_identity r k s hs)
  have rpos : (0:ℝ) < r := by exact_mod_cast hr
  have qpos : (0:ℝ) < (r*k+s:ℕ) := by exact_mod_cast hQ
  have hsr : (s:ℝ) ≤ r := by exact_mod_cast hs
  constructor
  · field_simp
    nlinarith [mul_nonneg (Nat.cast_nonneg (α := ℝ) s) (sub_nonneg.mpr hsr)]
  · field_simp
    nlinarith [sq_nonneg ((r:ℝ)-2*s)]

/-- Thirty-two independent pairs give a margin sufficient to approximate
the acceptance probability by the known comparison bit to error `1/8`. -/
theorem amplified_pair_margin (p : ℝ) (hp : 2/25 ≤ p) (hp' : p ≤ 1) :
    7/8 < 1-(1-p)^32 := by
  have h : (1-p)^32 ≤ (23/25:ℝ)^32 := by
    gcongr
    linarith
  linarith [show (23/25:ℝ)^32 < 1/8 by norm_num]

end GRWTSK.QuantumTheory.QuantumComputation.OrderCollisionCounting
