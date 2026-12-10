/- Copyright (c) 2026 grwtsk contributors. Released under the MIT license. -/
import Mathlib.Data.Int.ModEq
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.RingTheory.Coprime.Lemmas
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

/-! # Uniqueness in the endpoint quadratic-field decoder

The decoding lattice has basis `(2D,0), (u,1)`. Two short vectors in this
lattice must be collinear when the coefficient `d` in the squared length
`x² + d y²` exceeds four. An integral Bézout identity for the known
primitive vector then leaves just two possible shortest vectors.
-/

namespace GRWTSK.QuantumComputation.EndpointEigenfield

/-- The congruence is precisely membership in the integral span of the basis. -/
theorem lattice_coordinates (D u x y : ℤ) :
    x ≡ u * y [ZMOD 2 * D] ↔ ∃ k : ℤ, x = (2 * D) * k + u * y := by
  calc
    _ ↔ u * y ≡ x [ZMOD 2 * D] := ⟨Int.ModEq.symm, Int.ModEq.symm⟩
    _ ↔ _ := by rw [Int.modEq_iff_add_fac]; simp only [add_comm]

/-- The determinant of any pair of lattice vectors is a multiple of the index. -/
theorem determinant_dvd {D u b c x y : ℤ}
    (hb : b ≡ u * c [ZMOD 2 * D]) (hx : x ≡ u * y [ZMOD 2 * D]) :
    2 * D ∣ b * y - c * x := by
  obtain ⟨j, hj⟩ := (lattice_coordinates D u b c).mp hb
  obtain ⟨k, hk⟩ := (lattice_coordinates D u x y).mp hx
  refine ⟨j * y - k * c, ?_⟩
  rw [hj, hk]
  ring

/-- The decoder has `d ≥ 7`. The determinant argument needs only `d > 4`.
At `d=4, D=1, u=0`, the independent lattice vectors `(0,1)` and `(2,0)`
both have squared length four. -/
theorem short_determinant_zero {D d u b c x y : ℤ}
    (hD : 0 < D) (hd : 4 < d)
    (hb : b ≡ u * c [ZMOD 2 * D]) (hx : x ≡ u * y [ZMOD 2 * D])
    (hnorm : b ^ 2 + d * c ^ 2 = 4 * D) (hshort : x ^ 2 + d * y ^ 2 ≤ 4 * D) :
    b * y - c * x = 0 := by
  by_contra hne
  have hdet := determinant_dvd hb hx
  have hlarge : 2 * D ≤ |b * y - c * x| :=
    Int.le_of_dvd (abs_pos.mpr hne) ((dvd_abs _ _).mpr hdet)
  have hsq := pow_le_pow_left₀ (by omega : 0 ≤ 2 * D) hlarge 2
  rw [sq_abs] at hsq
  have harea : (b * x + d * c * y) ^ 2 + d * (b * y - c * x) ^ 2 ≤ (4 * D) ^ 2 := calc
    _ = (b ^ 2 + d * c ^ 2) * (x ^ 2 + d * y ^ 2) := by ring
    _ ≤ _ := by rw [hnorm, sq (4 * D)]; exact mul_le_mul_of_nonneg_left hshort (by omega)
  have hstrict := mul_lt_mul_of_pos_right hd (by positivity : 0 < (2 * D) ^ 2)
  have hlower := mul_le_mul_of_nonneg_left hsq (by omega : 0 ≤ d)
  nlinarith only [harea, hstrict, hlower, sq_nonneg (b * x + d * c * y)]

/-- On a primitive integer line, every nonzero lattice vector at most as
short as its primitive representative is one of the two signed representatives. -/
theorem short_vector_eq_or_neg {D d u b c x y : ℤ}
    (hD : 0 < D) (hd : 4 < d)
    (hb : b ≡ u * c [ZMOD 2 * D]) (hx : x ≡ u * y [ZMOD 2 * D])
    (hnorm : b ^ 2 + d * c ^ 2 = 4 * D) (hshort : x ^ 2 + d * y ^ 2 ≤ 4 * D)
    (hprim : IsCoprime b c) (hnz : x ≠ 0 ∨ y ≠ 0) :
    (x = b ∧ y = c) ∨ (x = -b ∧ y = -c) := by
  have hdet := short_determinant_zero hD hd hb hx hnorm hshort
  obtain ⟨r, s, hrs⟩ := hprim
  let k := r * x + s * y
  have hkx : x = k * b := calc
    x = (r * b + s * c) * x := by rw [hrs, one_mul]
    _ = k * b := by dsimp [k]; linear_combination -s * hdet
  have hky : y = k * c := calc
    y = (r * b + s * c) * y := by rw [hrs, one_mul]
    _ = k * c := by dsimp [k]; linear_combination r * hdet
  have hksq : k ^ 2 ≤ 1 := by
    apply le_of_mul_le_mul_right (a := 4 * D) _ (by omega)
    calc
      k ^ 2 * (4 * D) = (k * b) ^ 2 + d * (k * c) ^ 2 := by rw [← hnorm]; ring
      _ = x ^ 2 + d * y ^ 2 := by rw [← hkx, ← hky]
      _ ≤ 1 * (4 * D) := by simpa using hshort
  have hlo : -1 ≤ k := by nlinarith only [hksq, sq_nonneg (k + 1)]
  have hhi : k ≤ 1 := by nlinarith only [hksq, sq_nonneg (k - 1)]
  rcases (show k = 1 ∨ k = 0 ∨ k = -1 by omega) with h | h | h
  · exact Or.inl ⟨by simpa [h] using hkx, by simpa [h] using hky⟩
  · simp [h] at hkx hky
    exact False.elim (hnz.elim (· hkx) (· hky))
  · exact Or.inr ⟨by simpa [h] using hkx, by simpa [h] using hky⟩

/-- The odd numerator forces primitivity when the norm is a power of two. -/
theorem primitive_of_norm {b c d : ℤ} {n : ℕ} (hodd : Odd b)
    (hnorm : b ^ 2 + d * c ^ 2 = 4 * 2 ^ n) : IsCoprime b c := by
  have hcop : IsCoprime b (2 ^ (n + 2)) := hodd.isCoprime_two.pow_right
  obtain ⟨r, s, hrs⟩ := hcop
  have hpow : (2 : ℤ) ^ (n + 2) = b ^ 2 + d * c ^ 2 := by
    rw [pow_add, hnorm]
    ring
  rw [hpow] at hrs
  exact ⟨r + s * b, s * d * c, by linear_combination hrs⟩

/-- A lift of a root of `r²-r+(d+1)/4` gives the correct congruence for
one of the two signs of `c`. Here `4m=d+1` and the modulus of the lift
is `D=2^n`. -/
theorem signed_congruence_of_root {b c d m r : ℤ} {n : ℕ}
    (hb : Odd b) (hc : Odd c) (hd : d + 1 = 4 * m)
    (hnorm : b ^ 2 + d * c ^ 2 = 4 * 2 ^ n) (hroot : 2 ^ n ∣ r ^ 2 - r + m) :
    b ≡ (1 - 2 * r) * c [ZMOD 2 * 2 ^ n] ∨
      b ≡ (1 - 2 * r) * (-c) [ZMOD 2 * 2 ^ n] := by
  obtain ⟨a, ha⟩ : ∃ a : ℤ, b = 2 * a + c := by
    obtain ⟨i, hi⟩ := hb
    obtain ⟨j, hj⟩ := hc
    exact ⟨i - j, by omega⟩
  let A := a + r * c
  let B := a + (1 - r) * c
  have hsum : A + B = b := by dsimp [A, B]; linear_combination -ha
  have hprod : 2 ^ n ∣ A * B := by
    obtain ⟨k, hk⟩ := hroot
    refine ⟨1 - k * c ^ 2, ?_⟩
    have hfour : 4 * (A * B + (r ^ 2 - r + m) * c ^ 2) = 4 * 2 ^ n := by
      dsimp [A, B]
      rw [ha] at hnorm
      linear_combination hnorm - c ^ 2 * hd
    rw [hk] at hfour
    nlinarith only [hfour]
  have hone : Odd A ∨ Odd B := by
    simp only [Int.odd_iff] at hb ⊢
    omega
  rcases hone with ho | ho
  · have hcop : IsCoprime (2 ^ n) A := ho.isCoprime_two.symm.pow_left
    obtain ⟨k, hk⟩ := hcop.dvd_of_dvd_mul_left hprod
    apply Or.inr
    apply (lattice_coordinates _ _ _ _).mpr
    exact ⟨k, by dsimp [B] at hk; linear_combination ha + 2 * hk⟩
  · have hcop : IsCoprime (2 ^ n) B := ho.isCoprime_two.symm.pow_left
    obtain ⟨k, hk⟩ := hcop.dvd_of_dvd_mul_right hprod
    apply Or.inl
    apply (lattice_coordinates _ _ _ _).mpr
    exact ⟨k, by dsimp [A] at hk; linear_combination ha + 2 * hk⟩

/-- Every shortest nonzero vector returned for the lifted lattice has the
correct absolute numerator. The input supplies only the root condition and
shortestness; signed membership of the norm representative and primitivity
are derived from oddness and the power-of-two norm. -/
theorem shortest_recovers_numerator {b c d m r x y : ℤ} {n : ℕ}
    (hb : Odd b) (hc : Odd c) (hd : 4 < d) (hdisc : d + 1 = 4 * m)
    (hnorm : b ^ 2 + d * c ^ 2 = 4 * 2 ^ n) (hroot : 2 ^ n ∣ r ^ 2 - r + m)
    (hx : x ≡ (1 - 2 * r) * y [ZMOD 2 * 2 ^ n]) (hnz : x ≠ 0 ∨ y ≠ 0)
    (hmin : ∀ X Y : ℤ, X ≡ (1 - 2 * r) * Y [ZMOD 2 * 2 ^ n] → X ≠ 0 ∨ Y ≠ 0 →
      x ^ 2 + d * y ^ 2 ≤ X ^ 2 + d * Y ^ 2) :
    |x| = |b| := by
  have hb0 : b ≠ 0 := by obtain ⟨k, hk⟩ := hb; omega
  have finish (t : ℤ) (ht : IsCoprime b t) (hlen : b ^ 2 + d * t ^ 2 = 4 * 2 ^ n)
      (hbt : b ≡ (1 - 2 * r) * t [ZMOD 2 * 2 ^ n]) : |x| = |b| := by
    have hshort := (hmin b t hbt (Or.inl hb0)).trans_eq hlen
    rcases short_vector_eq_or_neg (by positivity) hd hbt hx hlen hshort ht hnz with h | h
    · rw [h.1]
    · rw [h.1, abs_neg]
  have hprim := primitive_of_norm hb hnorm
  rcases signed_congruence_of_root hb hc hdisc hnorm hroot with h | h
  · exact finish c hprim hnorm h
  · exact finish (-c) hprim.neg_right (by simpa using hnorm) h

end GRWTSK.QuantumComputation.EndpointEigenfield
