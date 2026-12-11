import Mathlib.Algebra.Polynomial.Expand
import Mathlib.Algebra.CharP.Two
import Mathlib.Tactic.Ring

/-!
# A coefficient selector for binary polynomial translations

For a spacing `L`, replacing `T` by `X^L+X` preserves the selected
coefficient at degrees `t` and `L*t` when the input exponents fit below
`L-1`. These coefficient statements hold over any commutative semiring.
-/

namespace GRWTSK.FieldTheoryAndPolynomials.ShiftNormalForm

open Polynomial

variable {R : Type*} [CommSemiring R]

/-- Write the spacing as `M+1` so that all exponents in the `j`th power
have residue `j` modulo `M`. -/
private theorem factor_power (M j : ℕ) :
    ((X : R[X]) ^ (M + 1) + X) ^ j =
      expand R M ((X + 1) ^ j) * X ^ j := by
  simp only [map_pow, map_add, expand_X, map_one]
  rw [← mul_pow, pow_succ, add_mul, one_mul]

private theorem residue_of_coeff [Nontrivial R] {M d j : ℕ} (hM : 0 < M)
    (Q : R[X]) (h : (expand R M Q * X ^ j).coeff d ≠ 0) : d % M = j % M := by
  by_cases hle : j ≤ d
  · rw [coeff_mul_X_pow', ite_eq_left hle, coeff_expand hM] at h
    by_cases hd : M ∣ d - j
    · obtain ⟨c, hc⟩ := hd
      have heq : d = j + M * c := by omega
      simp [heq, Nat.add_mod]
    · simp [hd] at h
  · simp [coeff_mul_X_pow', hle] at h

private theorem index_mod (M t : ℕ) : ((M + 1) * t) % M = t % M := by
  simp [Nat.add_mul, Nat.add_mod]

/-- The exponent `(M+1)*t` sees exactly the top term of the `t`th power. -/
theorem coeff_power_self {M : ℕ} (hM : 0 < M) (t : ℕ) :
    (((X : R[X]) ^ (M + 1) + X) ^ t).coeff ((M + 1) * t) = 1 := by
  rw [factor_power, Nat.add_mul, one_mul, coeff_mul_X_pow, coeff_expand_mul' hM]
  simp [coeff_X_add_one_pow]

/-- Composing with `X^(M+1)+X` recovers the selected coefficient over the
base semiring, including when the index is absent from the input support. -/
theorem coeff_comp_select [Nontrivial R] (P : R[X]) {M t : ℕ}
    (hP : P.natDegree < M) (ht : t < M) :
    (P.comp (X ^ (M + 1) + X)).coeff ((M + 1) * t) = P.coeff t := by
  rw [comp, eval₂_def, coeff_sum]
  refine (Finset.sum_eq_single t ?_ ?_).trans ?_
  · intro j hj hjt
    simp only [coeff_C_mul]
    suffices hz : (((X : R[X]) ^ (M + 1) + X) ^ j).coeff ((M + 1) * t) = 0 by
      rw [hz, mul_zero]
    by_contra h
    rw [factor_power] at h
    have heq := residue_of_coeff (Nat.zero_lt_of_lt ht) _ h
    rw [index_mod, Nat.mod_eq_of_lt ht, Nat.mod_eq_of_lt ((le_natDegree_of_mem_supp _ hj).trans_lt hP)] at heq
    exact hjt heq.symm
  · intro h
    simp [notMem_support_iff.mp h]
  · simp only [coeff_C_mul, coeff_power_self (Nat.zero_lt_of_lt ht), mul_one]

/-- A prefixed `X` puts the marker in the next residue class. -/
theorem coeff_marker_zero [Nontrivial R] {M t : ℕ} (ht : t + 1 < M) :
    ((X : R[X]) * (X ^ (M + 1) + X) ^ t).coeff ((M + 1) * t) = 0 := by
  by_contra h
  rw [factor_power] at h
  have heq : (X : R[X]) * (expand R M ((X + 1) ^ t) * X ^ t) =
      expand R M ((X + 1) ^ t) * X ^ (t + 1) := by rw [pow_succ]; ring
  rw [heq] at h
  have hmod := residue_of_coeff (by omega : 0 < M) _ h
  rw [index_mod, Nat.mod_eq_of_lt (by omega : t < M), Nat.mod_eq_of_lt ht] at hmod
  omega

/-- Exact coefficient of the marked selector polynomial. -/
theorem coeff_marked_select [Nontrivial R] (P : R[X]) {M t : ℕ}
    (hP : P.natDegree < M) (ht : t + 1 < M) :
    (X * (X ^ (M + 1) + X) ^ t + P.comp (X ^ (M + 1) + X)).coeff ((M + 1) * t)
      = P.coeff t := by
  rw [coeff_add, coeff_marker_zero ht, zero_add, coeff_comp_select P hP (by omega)]

/-- A Frobenius spacing makes the selector invariant under translation by one. -/
theorem frobenius_selector_comp [CharP R 2] (r : ℕ) :
    (((X : R[X]) ^ 2 ^ r + X).comp (X + 1)) = X ^ 2 ^ r + X := by
  rw [add_comp, pow_comp, X_comp, add_pow_char_pow, one_pow]
  have h : (1 : R[X]) + 1 = 0 := CharTwo.add_self_eq_zero _
  calc
    _ = ((X : R[X]) ^ 2 ^ r + X) + (1 + 1) := by ac_rfl
    _ = _ := by rw [h, add_zero]

/-- The other translate adds exactly the marker's direction polynomial. -/
theorem marked_comp_one [CharP R 2] (P : R[X]) (r t : ℕ) :
    let Y : R[X] := X ^ 2 ^ r + X
    (X * Y ^ t + P.comp Y).comp (X + 1) = (X * Y ^ t + P.comp Y) + Y ^ t := by
  dsimp only
  rw [add_comp, mul_comp, pow_comp, X_comp, comp_assoc, frobenius_selector_comp,
    add_mul, one_mul]
  ac_rfl

/-- The two orbit representatives over the binary field have opposite bits
at the selected position. The equality holds in every nontrivial
commutative semiring of characteristic two. -/
theorem marked_coefficient_pair [Nontrivial R] [CharP R 2] (P : R[X]) {M r t : ℕ}
    (hL : M + 1 = 2 ^ r) (hP : P.natDegree < M) (ht : t + 1 < M) :
    let Y : R[X] := X ^ (M + 1) + X
    let F := X * Y ^ t + P.comp Y
    F.coeff ((M + 1) * t) = P.coeff t ∧
      (F.comp (X + 1)).coeff ((M + 1) * t) = P.coeff t + 1 := by
  dsimp only
  constructor
  · exact coeff_marked_select P hP ht
  · have hshift := marked_comp_one P r t
    dsimp only at hshift
    rw [← hL] at hshift
    rw [hshift, coeff_add, coeff_marked_select P hP ht, coeff_power_self (by omega)]

/-- Above the selected index the two translated coefficient words agree. -/
theorem higher_coefficients_agree [Nontrivial R] [CharP R 2] (P : R[X]) {r t d : ℕ}
    (hd : 2 ^ r * t < d) :
    let Y : R[X] := X ^ 2 ^ r + X
    let F := X * Y ^ t + P.comp Y
    (F.comp (X + 1)).coeff d = F.coeff d := by
  dsimp only
  rw [marked_comp_one, coeff_add]
  suffices h : (((X : R[X]) ^ 2 ^ r + X) ^ t).natDegree ≤ 2 ^ r * t by
    rw [coeff_eq_zero_of_natDegree_lt (h.trans_lt hd), add_zero]
  calc
    _ ≤ t * ((X : R[X]) ^ 2 ^ r + X).natDegree := natDegree_pow_le
    _ ≤ t * 2 ^ r := by
      apply Nat.mul_le_mul_left
      apply (natDegree_add_le _ _).trans
      simp
      exact Nat.one_le_pow _ _ (by decide)
    _ = _ := Nat.mul_comm _ _

end GRWTSK.FieldTheoryAndPolynomials.ShiftNormalForm
