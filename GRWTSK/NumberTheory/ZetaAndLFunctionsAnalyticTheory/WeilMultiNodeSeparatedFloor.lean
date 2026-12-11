/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesMomentMatrix
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.Data.Nat.Dist
import Mathlib.Data.Nat.Factorial.BigOperators
import Mathlib.Data.Nat.Choose.Cast
import Mathlib.Data.Nat.Choose.Sum
import Mathlib.Algebra.BigOperators.Intervals

/-!
# A separated-block lower floor for monic polynomial norms

Lagrange interpolation forces an entire node block to have large polynomial
values. A finite mass certificate then gives a countable weighted norm floor.
The interpolation denominator bound is explicit, rather than an assumed norm
floor. The final specialization uses the actual gamma atoms and proves the
required countable summability.

The factorial interpolation-denominator budget is derived from index-distance
spacing. Concrete arithmetic block geometry remains an input here and is
supplied separately by `WeilGammaSeparatedBlocks`.
-/

namespace GRWTSK.WeilMultiNodeSeparatedFloor

open GRWTSK.WeilStieltjesWindowDefect
open GRWTSK.WeilStieltjesMultiNode
open GRWTSK.WeilStieltjesMomentMatrix
open scoped BigOperators

noncomputable section

/-- Denominator of a Lagrange basis polynomial on `m+1` nodes. -/
def denominator {m : ℕ} (z : Fin (m+1) → ℝ) (k : Fin (m+1)) : ℝ :=
  ∏ l ∈ Finset.univ.erase k, (z k-z l)

theorem denominator_ne_zero {m : ℕ} {z : Fin (m+1) → ℝ}
    (hz : Function.Injective z) (k : Fin (m+1)) : denominator z k ≠ 0 := by
  classical
  unfold denominator
  apply Finset.prod_ne_zero_iff.2
  intro l hl
  apply sub_ne_zero.mpr
  intro heq
  exact (Finset.mem_erase.mp hl).1 (hz heq).symm

/-- Pairwise spacing is a direct certificate of distinct interpolation nodes. -/
theorem injective_of_separation {m : ℕ} (z : Fin (m+1) → ℝ) {d : ℝ}
    (hd : 0 < d) (hsep : ∀ k l, k ≠ l → d ≤ |z k-z l|) : Function.Injective z := by
  intro k l hkl
  by_contra hne
  have h := hsep k l hne
  rw [hkl, sub_self, abs_zero] at h
  linarith

/-- A coarse denominator floor using only a uniform pairwise separation.
Stronger spacing by index distance can improve this by factorial factors. -/
theorem denominator_abs_lower {m : ℕ} (z : Fin (m+1) → ℝ) {d : ℝ}
    (hd : 0 ≤ d) (hsep : ∀ k l, k ≠ l → d ≤ |z k-z l|) (k : Fin (m+1)) :
    d^m ≤ |denominator z k| := by
  classical
  calc
    d^m = ∏ _l ∈ Finset.univ.erase k, d := by simp
    _ ≤ ∏ l ∈ Finset.univ.erase k, |z k-z l| := by
      apply Finset.prod_le_prod₀ (fun _ _ => hd)
      intro l hl
      exact hsep k l (Finset.mem_erase.mp hl).1.symm
    _ = _ := (Finset.abs_prod _ _).symm

/-- A concrete reciprocal-denominator budget from uniform pairwise spacing. -/
theorem denominator_budget_of_separation {m : ℕ} (z : Fin (m+1) → ℝ) {d : ℝ}
    (hd : 0 < d) (hsep : ∀ k l, k ≠ l → d ≤ |z k-z l|) :
    (∑ k, 1/|denominator z k|) ≤ ((m : ℝ)+1)/d^m := by
  classical
  calc
    _ ≤ ∑ _k : Fin (m+1), 1/d^m := by
      apply Finset.sum_le_sum
      intro k _
      exact one_div_le_one_div_of_le (pow_pos hd m) (denominator_abs_lower z hd.le hsep k)
    _ = _ := by simp [nsmul_eq_mul, div_eq_mul_inv]

/-- The leading-coefficient identity for a monic degree-`m` polynomial. -/
theorem monic_interpolation_identity {m : ℕ} (P : Polynomial ℝ)
    (hP : P.Monic) (hdeg : P.natDegree = m) (z : Fin (m+1) → ℝ)
    (hz : Function.Injective z) :
    (∑ k, P.eval (z k) / denominator z k) = 1 := by
  classical
  have hd : P.degree < (Finset.univ : Finset (Fin (m+1))).card := by
    rw [Polynomial.degree_eq_natDegree hP.ne_zero, hdeg]
    norm_cast
    simp
  have h := Lagrange.coeff_eq_sum (s := Finset.univ) hz.injOn hd
  have hc : P.coeff m = 1 := by rw [← hdeg]; exact hP.coeff_natDegree
  simpa only [Finset.card_univ, Fintype.card_fin, Nat.add_sub_cancel,
    hc, denominator] using h.symm

/-- If every selection of one node from each block has reciprocal-denominator
budget at most `C`, some whole block has `|P| ≥ 1/C`. -/
theorem exists_large_block {m : ℕ} (P : Polynomial ℝ)
    (hP : P.Monic) (hdeg : P.natDegree = m)
    (blocks : Fin (m+1) → Finset ℕ) (u : ℕ → ℝ) {C : ℝ} (hC : 0 < C)
    (hinj : ∀ choice : Fin (m+1) → ℕ, (∀ k, choice k ∈ blocks k) →
      Function.Injective (fun k => u (choice k)))
    (hbudget : ∀ choice : Fin (m+1) → ℕ, (∀ k, choice k ∈ blocks k) →
      (∑ k, 1 / |denominator (fun l => u (choice l)) k|) ≤ C) :
    ∃ k, ∀ i ∈ blocks k, 1/C ≤ |P.eval (u i)| := by
  classical
  by_contra! hbad
  choose choice hmem hsmall using hbad
  let z : Fin (m+1) → ℝ := fun k => u (choice k)
  have hz : Function.Injective z := hinj choice hmem
  have hid := monic_interpolation_identity P hP hdeg z hz
  have hpoint (k : Fin (m+1)) :
      |P.eval (z k) / denominator z k| < (1/C)*(1/|denominator z k|) := by
    have hd : 0 < |denominator z k| := abs_pos.mpr (denominator_ne_zero hz k)
    have he := div_lt_div_of_pos_right (hsmall k) hd
    simpa only [z, abs_div, div_eq_mul_inv, mul_assoc, abs_mul, abs_inv, one_mul] using he
  have hsmallSum : (∑ k, |P.eval (z k) / denominator z k|) <
      ∑ k, (1/C)*(1/|denominator z k|) :=
    Finset.sum_lt_sum (fun k _ => (hpoint k).le)
      ⟨0, Finset.mem_univ 0, hpoint 0⟩
  have hlower : (1 : ℝ) ≤ ∑ k, |P.eval (z k) / denominator z k| := by
    calc
      1 = |∑ k, P.eval (z k) / denominator z k| := by rw [hid]; norm_num
      _ ≤ _ := Finset.abs_sum_le_sum_abs _ _
  have hupper : (∑ k, (1/C)*(1/|denominator z k|)) ≤ 1 := by
    rw [← Finset.mul_sum]
    calc
      _ ≤ (1/C)*C := mul_le_mul_of_nonneg_left (hbudget choice hmem) (by positivity)
      _ = 1 := by field_simp
  linarith

/-- The generic countable norm floor. Every block contains `N` atoms, each
weighing at least `eta`; the interpolation certificate forces one block to
pay `N * eta / C^2` to the squared monic norm. -/
theorem weighted_norm_floor {m N : ℕ} (P : Polynomial ℝ)
    (hP : P.Monic) (hdeg : P.natDegree = m)
    (blocks : Fin (m+1) → Finset ℕ) (u w : ℕ → ℝ) {C η : ℝ}
    (hC : 0 < C) (hw : ∀ i, 0 ≤ w i)
    (hs : Summable (fun i => w i * (P.eval (u i))^2))
    (hcard : ∀ k, (blocks k).card = N)
    (hmass : ∀ k i, i ∈ blocks k → η ≤ w i)
    (hinj : ∀ choice : Fin (m+1) → ℕ, (∀ k, choice k ∈ blocks k) →
      Function.Injective (fun k => u (choice k)))
    (hbudget : ∀ choice : Fin (m+1) → ℕ, (∀ k, choice k ∈ blocks k) →
      (∑ k, 1 / |denominator (fun l => u (choice l)) k|) ≤ C) :
    (N : ℝ)*η/C^2 ≤ ∑' i, w i*(P.eval (u i))^2 := by
  classical
  obtain ⟨k, hk⟩ := exists_large_block P hP hdeg blocks u hC hinj hbudget
  have hterm (i : ℕ) (hi : i ∈ blocks k) :
      η*(1/C)^2 ≤ w i*(P.eval (u i))^2 := by
    have hp := pow_le_pow_left₀ (by positivity : 0 ≤ 1/C) (hk i hi) 2
    rw [sq_abs] at hp
    exact mul_le_mul (hmass k i hi) hp (sq_nonneg _) (hw i)
  calc
    (N : ℝ)*η/C^2 = ∑ _i ∈ blocks k, η*(1/C)^2 := by
      simp only [Finset.sum_const, hcard, nsmul_eq_mul]
      field_simp
    _ ≤ ∑ i ∈ blocks k, w i*(P.eval (u i))^2 :=
      Finset.sum_le_sum hterm
    _ ≤ _ := hs.sum_le_tsum (blocks k) (fun i _ => mul_nonneg (hw i) (sq_nonneg _))

/-- Coefficient vectors recover arbitrary real polynomials at every point. -/
theorem evaluate_polynomial_coefficients (P : Polynomial ℝ) (u : ℝ) :
    evaluate (fun r : Fin (P.natDegree+1) => P.coeff r) u = P.eval u := by
  unfold evaluate
  calc
    _ = ∑ k ∈ Finset.range (P.natDegree+1), P.coeff k*u^k :=
      Fin.sum_univ_eq_sum_range (fun k => P.coeff k*u^k) (P.natDegree+1)
    _ = P.eval u := (Polynomial.eval_eq_sum_range u).symm

/-- The actual countable gamma measure has finite squared polynomial moments. -/
theorem summable_gamma_polynomial_square {J : ℕ} (hJ : 1 ≤ J) (P : Polynomial ℝ) :
    Summable (fun i => weight J i*(P.eval (node J i))^2) := by
  have h := (hasSum_quadratic (weight J) (node J)
    (fun r : Fin (P.natDegree+1) => P.coeff r) 0
    (fun k _ => summable_moment hJ k)).summable
  simpa only [evaluate_polynomial_coefficients, zero_mul, add_zero, mul_one] using h

/-- Specialization to the actual gamma atoms. No summability hypothesis or
polynomial representation hypothesis remains. The finite block cardinality,
weight floor, and interpolation-denominator budget are the exposed arithmetic
certificates still needed for a concrete separated-block constant. -/
theorem gamma_polynomial_norm_floor {J m N : ℕ} (hJ : 1 ≤ J) (P : Polynomial ℝ)
    (hP : P.Monic) (hdeg : P.natDegree = m)
    (blocks : Fin (m+1) → Finset ℕ) {C η : ℝ}
    (hC : 0 < C)
    (hcard : ∀ k, (blocks k).card = N)
    (hmass : ∀ k i, i ∈ blocks k → η ≤ weight J i)
    (hinj : ∀ choice : Fin (m+1) → ℕ, (∀ k, choice k ∈ blocks k) →
      Function.Injective (fun k => node J (choice k)))
    (hbudget : ∀ choice : Fin (m+1) → ℕ, (∀ k, choice k ∈ blocks k) →
      (∑ k, 1 / |denominator (fun l => node J (choice l)) k|) ≤ C) :
    (N : ℝ)*η/C^2 ≤ ∑' i, weight J i*(P.eval (node J i))^2 :=
  weighted_norm_floor P hP hdeg blocks (node J) (weight J) hC
    (fun i => (weight_pos J i).le) (summable_gamma_polynomial_square hJ P)
    hcard hmass hinj hbudget

/-- An explicit mass-and-separation version on the actual gamma measure.
The floor is coarse, since it uses only pairwise spacing and does not insert
the sharper factorial improvement available for ordered blocks. -/
theorem gamma_norm_floor_of_separated_blocks {J m N : ℕ} (hJ : 1 ≤ J)
    (P : Polynomial ℝ) (hP : P.Monic) (hdeg : P.natDegree = m)
    (blocks : Fin (m+1) → Finset ℕ) {d η : ℝ} (hd : 0 < d)
    (hcard : ∀ k, (blocks k).card = N)
    (hmass : ∀ k i, i ∈ blocks k → η ≤ weight J i)
    (hsep : ∀ k l, k ≠ l → ∀ i ∈ blocks k, ∀ j ∈ blocks l,
      d ≤ |node J i-node J j|) :
    (N : ℝ)*η*d^(2*m)/((m : ℝ)+1)^2 ≤
      ∑' i, weight J i*(P.eval (node J i))^2 := by
  classical
  have hC : 0 < ((m : ℝ)+1)/d^m := by positivity
  have hselected (choice : Fin (m+1) → ℕ) (hc : ∀ k, choice k ∈ blocks k) :
      ∀ k l, k ≠ l → d ≤ |node J (choice k)-node J (choice l)| := by
    intro k l hkl
    exact hsep k l hkl (choice k) (hc k) (choice l) (hc l)
  have h := gamma_polynomial_norm_floor hJ P hP hdeg blocks hC hcard hmass
    (fun choice hc => injective_of_separation _ hd (hselected choice hc))
    (fun choice hc => denominator_budget_of_separation _ hd (hselected choice hc))
  have heq : (N : ℝ)*η/(((m : ℝ)+1)/d^m)^2 =
      (N : ℝ)*η*d^(2*m)/((m : ℝ)+1)^2 := by
    rw [div_pow, div_div_eq_mul_div, ← pow_mul, Nat.mul_comm m 2]
  exact heq ▸ h

/-- Natural index distance agrees with absolute real distance. -/
theorem cast_nat_dist (k l : ℕ) : (Nat.dist k l : ℝ) = |(k : ℝ)-(l : ℝ)| := by
  rcases le_total k l with h | h
  · rw [Nat.dist_eq_sub_of_le h, Nat.cast_sub h,
      abs_of_nonpos (sub_nonpos.mpr (by exact_mod_cast h))]
    ring
  · rw [Nat.dist_eq_sub_of_le_right h, Nat.cast_sub h,
      abs_of_nonneg (sub_nonneg.mpr (by exact_mod_cast h))]

/-- Product of the nonzero integer distances from index `k`. -/
theorem range_distance_product (m k : ℕ) (hk : k ≤ m) :
    (∏ l ∈ (Finset.range (m+1)).erase k, Nat.dist k l) =
      k.factorial*(m-k).factorial := by
  classical
  induction m generalizing k with
  | zero =>
      have he : k = 0 := by omega
      subst k
      simp
  | succ m ih =>
      by_cases he : k = m+1
      · subst k
        rw [Finset.range_add_one, Finset.erase_insert (by simp)]
        calc
          _ = ∏ l ∈ Finset.range (m+1), (m+1-l) := by
            apply Finset.prod_congr rfl
            intro l hl
            exact Nat.dist_eq_sub_of_le_right (Finset.mem_range.mp hl).le
          _ = (m+1).factorial := by
            rw [← Nat.descFactorial_eq_prod_range, Nat.descFactorial_self]
          _ = _ := by simp
      · have hkm : k ≤ m := by omega
        rw [Finset.range_add_one, Finset.erase_insert_of_ne (Ne.symm he),
          Finset.prod_insert (by simp)]
        rw [ih k hkm, Nat.dist_eq_sub_of_le (show k ≤ m+1 by omega),
          show m+1-k = (m-k)+1 by omega, Nat.factorial_succ]
        ring

/-- The product of real index distances on `Fin (m+1)` has the factorial value
needed by the sharp interpolation estimate. -/
theorem index_distance_product (m : ℕ) (k : Fin (m+1)) :
    (∏ l ∈ Finset.univ.erase k, |((k : ℕ) : ℝ)-((l : ℕ) : ℝ)|) =
      (k.val.factorial : ℝ)*((m-k.val).factorial : ℝ) := by
  classical
  calc
    _ = ∏ l ∈ (Finset.range (m+1)).erase k.val,
        |((k : ℕ) : ℝ)-(l : ℝ)| := by
      refine Finset.prod_bij (fun l _ => (l : ℕ)) ?_ ?_ ?_ ?_
      · intro l hl
        apply Finset.mem_erase.mpr
        refine ⟨?_, Finset.mem_range.mpr l.isLt⟩
        intro he
        exact (Finset.mem_erase.mp hl).1 (Fin.ext he)
      · intro a _ b _ he
        exact Fin.ext he
      · intro l hl
        refine ⟨⟨l, Finset.mem_range.mp (Finset.mem_erase.mp hl).2⟩, ?_, rfl⟩
        apply Finset.mem_erase.mpr
        refine ⟨?_, Finset.mem_univ _⟩
        intro he
        exact (Finset.mem_erase.mp hl).1 (congrArg Fin.val he)
      · intro l _
        rfl
    _ = ∏ l ∈ (Finset.range (m+1)).erase k.val, (Nat.dist k.val l : ℝ) := by
      apply Finset.prod_congr rfl
      intro l _
      exact (cast_nat_dist k.val l).symm
    _ = ((∏ l ∈ (Finset.range (m+1)).erase k.val, Nat.dist k.val l : ℕ) : ℝ) := by
      norm_cast
    _ = _ := by
      rw [range_distance_product m k.val (by omega), Nat.cast_mul]

/-- Index-distance spacing gives the factorial denominator floor. -/
theorem denominator_abs_lower_sharp {m : ℕ} (z : Fin (m+1) → ℝ) {d : ℝ}
    (hd : 0 ≤ d)
    (hsep : ∀ k l : Fin (m+1), k ≠ l →
      |((k : ℕ) : ℝ)-((l : ℕ) : ℝ)| * d ≤ |z k-z l|) (k : Fin (m+1)) :
    d^m*((k.val.factorial : ℝ)*((m-k.val).factorial : ℝ)) ≤ |denominator z k| := by
  classical
  calc
    _ = (∏ l ∈ Finset.univ.erase k, |((k : ℕ) : ℝ)-((l : ℕ) : ℝ)|) *
        (∏ _l ∈ Finset.univ.erase k, d) := by
      rw [index_distance_product]
      simp only [Finset.prod_const, Finset.card_erase_of_mem (Finset.mem_univ k),
        Finset.card_univ, Fintype.card_fin, Nat.add_sub_cancel]
      ring
    _ = ∏ l ∈ Finset.univ.erase k, |((k : ℕ) : ℝ)-((l : ℕ) : ℝ)| * d :=
      (Finset.prod_mul_distrib).symm
    _ ≤ ∏ l ∈ Finset.univ.erase k, |z k-z l| := by
      apply Finset.prod_le_prod₀ (fun l _ => mul_nonneg (abs_nonneg _) hd)
      intro l hl
      exact hsep k l (Finset.mem_erase.mp hl).1.symm
    _ = _ := (Finset.abs_prod _ _).symm

/-- A nonzero integer index distance is at least one. -/
theorem index_separation_implies_separation {m : ℕ} (z : Fin (m+1) → ℝ) {d : ℝ}
    (hd : 0 ≤ d)
    (hsep : ∀ k l : Fin (m+1), k ≠ l →
      |((k : ℕ) : ℝ)-((l : ℕ) : ℝ)| * d ≤ |z k-z l|) :
    ∀ k l, k ≠ l → d ≤ |z k-z l| := by
  intro k l hkl
  have hdist : 1 ≤ Nat.dist k.val l.val := by
    apply Nat.pos_of_ne_zero
    intro he
    exact hkl (Fin.ext (Nat.eq_of_dist_eq_zero he))
  have hr : (1 : ℝ) ≤ |((k : ℕ) : ℝ)-((l : ℕ) : ℝ)| := by
    rw [← cast_nat_dist]
    exact_mod_cast hdist
  have hmul : d ≤ |((k : ℕ) : ℝ)-((l : ℕ) : ℝ)| * d := by
    simpa using mul_le_mul_of_nonneg_right hr hd
  exact hmul.trans (hsep k l hkl)

/-- Binomial summation computes the sharp reciprocal-factorial budget. -/
theorem reciprocal_factorial_sum (m : ℕ) :
    (∑ k : Fin (m+1), 1/((k.val.factorial : ℝ)*((m-k.val).factorial : ℝ))) =
      (2 : ℝ)^m/(m.factorial : ℝ) := by
  have hfac : (m.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_ne_zero m)
  have hterm (k : Fin (m+1)) :
      1/((k.val.factorial : ℝ)*((m-k.val).factorial : ℝ)) =
        (m.choose k.val : ℝ)/(m.factorial : ℝ) := by
    rw [Nat.cast_choose ℝ (show k.val ≤ m by omega)]
    field_simp [hfac]
  simp_rw [hterm, div_eq_mul_inv]
  rw [← Finset.sum_mul]
  have hsum : (∑ k : Fin (m+1), m.choose k.val) = 2^m :=
    (Fin.sum_univ_eq_sum_range (fun k => m.choose k) (m+1)).trans (Nat.sum_range_choose m)
  have hsumR : (∑ k : Fin (m+1), (m.choose k.val : ℝ)) = (2 : ℝ)^m := by
    exact_mod_cast hsum
  rw [hsumR]

/-- Factorial-sharp denominator budget from spacing proportional to index
distance. This is the `2^m/(m! d^m)` bound used by the multi-node floor. -/
theorem denominator_budget_of_index_separation {m : ℕ} (z : Fin (m+1) → ℝ) {d : ℝ}
    (hd : 0 < d)
    (hsep : ∀ k l : Fin (m+1), k ≠ l →
      |((k : ℕ) : ℝ)-((l : ℕ) : ℝ)| * d ≤ |z k-z l|) :
    (∑ k, 1/|denominator z k|) ≤ (2 : ℝ)^m/((m.factorial : ℝ)*d^m) := by
  classical
  calc
    _ ≤ ∑ k : Fin (m+1),
        1/(d^m*((k.val.factorial : ℝ)*((m-k.val).factorial : ℝ))) := by
      apply Finset.sum_le_sum
      intro k _
      have hfact₁ : (0 : ℝ) < k.val.factorial := by exact_mod_cast Nat.factorial_pos k.val
      have hfact₂ : (0 : ℝ) < (m-k.val).factorial := by
        exact_mod_cast Nat.factorial_pos (m-k.val)
      exact one_div_le_one_div_of_le (by positivity)
        (denominator_abs_lower_sharp z hd.le hsep k)
    _ = (1/d^m)*(∑ k : Fin (m+1),
        1/((k.val.factorial : ℝ)*((m-k.val).factorial : ℝ))) := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro k _
      rw [one_div_mul_one_div]
    _ = _ := by
      rw [reciprocal_factorial_sum]
      field_simp [hd.ne', show (m.factorial : ℝ) ≠ 0 by
        exact_mod_cast Nat.factorial_ne_zero m]

/-- The factorial-sharp countable gamma norm floor, from concrete block
cardinality, mass and index-distance certificates. -/
theorem gamma_norm_floor_of_index_separated_blocks {J m N : ℕ} (hJ : 1 ≤ J)
    (P : Polynomial ℝ) (hP : P.Monic) (hdeg : P.natDegree = m)
    (blocks : Fin (m+1) → Finset ℕ) {d η : ℝ} (hd : 0 < d)
    (hcard : ∀ k, (blocks k).card = N)
    (hmass : ∀ k i, i ∈ blocks k → η ≤ weight J i)
    (hsep : ∀ k l : Fin (m+1), k ≠ l → ∀ i ∈ blocks k, ∀ j ∈ blocks l,
      |((k : ℕ) : ℝ)-((l : ℕ) : ℝ)| * d ≤ |node J i-node J j|) :
    (N : ℝ)*η*(m.factorial : ℝ)^2*d^(2*m)/(4 : ℝ)^m ≤
      ∑' i, weight J i*(P.eval (node J i))^2 := by
  classical
  have hmfac : (0 : ℝ) < m.factorial := by exact_mod_cast Nat.factorial_pos m
  have hC : 0 < (2 : ℝ)^m/((m.factorial : ℝ)*d^m) := by positivity
  have hselected (choice : Fin (m+1) → ℕ) (hc : ∀ k, choice k ∈ blocks k) :
      ∀ k l : Fin (m+1), k ≠ l → |((k : ℕ) : ℝ)-((l : ℕ) : ℝ)| * d ≤
        |node J (choice k)-node J (choice l)| := by
    intro k l hkl
    exact hsep k l hkl (choice k) (hc k) (choice l) (hc l)
  have h := gamma_polynomial_norm_floor hJ P hP hdeg blocks hC hcard hmass
    (fun choice hc => injective_of_separation _ hd
      (index_separation_implies_separation _ hd.le (hselected choice hc)))
    (fun choice hc => denominator_budget_of_index_separation _ hd (hselected choice hc))
  have hp2 : ((2 : ℝ)^m)^2 = (4 : ℝ)^m := by
    rw [← pow_mul, Nat.mul_comm m 2, pow_mul]
    norm_num
  have hpd : d^(2*m) = (d^m)^2 := by rw [← pow_mul, Nat.mul_comm m 2]
  have heq : (N : ℝ)*η/((2 : ℝ)^m/((m.factorial : ℝ)*d^m))^2 =
      (N : ℝ)*η*(m.factorial : ℝ)^2*d^(2*m)/(4 : ℝ)^m := by
    rw [div_pow, div_div_eq_mul_div, mul_pow, hp2, hpd]
    ring
  exact heq ▸ h

end

end GRWTSK.WeilMultiNodeSeparatedFloor
