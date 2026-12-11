/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Dyadic inventory and finite normalized bounds for the original mask in #1884.
See ShiftTwoOddRowIndex.md for the limiting argument and verification scope.
-/
import GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoArithmeticCore

set_option autoImplicit false
noncomputable section

namespace GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoBlockInventory
open ShiftTwoArithmeticCore ShiftTwoRadialSource

theorem blockBand {X : ℕ} {b : BlockLabel} (hb : b ∈ blocks X)
    (hw : windowWidth X ≤ (X : ℝ)/2) :
    X < 8*(b.1*b.2) ∧ b.1*b.2 ≤ X := by
  obtain ⟨⟨m,n⟩, hj⟩ := (Finset.mem_filter.mp hb).2
  have hj' := Finset.mem_filter.mp hj
  obtain ⟨hm,hn⟩ := Finset.mem_product.mp hj'.1
  obtain ⟨hm₀,hm₁⟩ := Finset.mem_Ico.mp hm
  obtain ⟨hn₀,hn₁⟩ := Finset.mem_Ico.mp hn
  obtain ⟨hlo,hhi⟩ := hj'.2.2.2.2.2
  change (X : ℝ) - windowWidth X < ((m*n : ℕ) : ℝ) at hlo
  have htwiceR : (X : ℝ) < 2*((m*n : ℕ) : ℝ) := by linarith
  have htwice : X < 2*(m*n) := by exact_mod_cast htwiceR
  have hlt : m*n < (2*b.1)*(2*b.2) := by
    calc
      _ ≤ (2*b.1)*n := Nat.mul_le_mul_right n hm₁.le
      _ < _ := Nat.mul_lt_mul_of_pos_left hn₁ (by omega)
  exact ⟨by nlinarith, (Nat.mul_le_mul hm₀ hn₀).trans hhi⟩

private theorem exponentRep {X n : ℕ} (h : n ∈ dyadicValues X) :
    n = 2^(Nat.log2 n) := by
  obtain ⟨k,_,rfl⟩ := Finset.mem_image.mp h
  rw [Nat.log2_eq_log_two, Nat.log_pow Nat.one_lt_two]

private theorem columnGap {M N N' X i j : ℕ} (hN : N = 2^i) (hN' : N' = 2^j)
    (hlo : X < 8*(M*N)) (hhi : M*N' ≤ X) : ¬ i+3 ≤ j := by
  intro h
  have hpow : (2:ℕ)^(i+3) ≤ 2^j := Nat.pow_le_pow_right (by decide) h
  rw [pow_add] at hpow
  have hh : M*(N*8) ≤ M*N' := by
    apply Nat.mul_le_mul_left
    simpa [hN,hN'] using hpow
  nlinarith

/-- Column exponents having the same residue modulo three agree in each row.
Thus a row has at most three nonempty column scales. -/
private theorem blocks_card_le_rows {X : ℕ} (hw : windowWidth X ≤ (X : ℝ)/2)
    (S : Finset ℕ) (hS : ∀ b ∈ blocks X, b.1 ∈ S) :
    (blocks X).card ≤ 3*S.card := by
  classical
  let f := fun b : BlockLabel => (b.1, Nat.log2 b.2 % 3)
  have hinj : Set.InjOn f {b | b ∈ blocks X} := by
    rintro ⟨M,N⟩ hb ⟨M',N'⟩ hb' hf
    have hrow : M = M' := congrArg Prod.fst hf
    subst M'
    have hmod : Nat.log2 N % 3 = Nat.log2 N' % 3 := congrArg Prod.snd hf
    have hN := exponentRep (Finset.mem_product.mp (Finset.mem_filter.mp hb).1).2
    have hN' := exponentRep (Finset.mem_product.mp (Finset.mem_filter.mp hb').1).2
    have h := blockBand hb hw
    have h' := blockBand hb' hw
    have h₁ := columnGap hN hN' h.1 h'.2
    have h₂ := columnGap hN' hN h'.1 h.2
    change ¬ Nat.log2 N + 3 ≤ Nat.log2 N' at h₁
    change ¬ Nat.log2 N' + 3 ≤ Nat.log2 N at h₂
    have he : Nat.log2 N = Nat.log2 N' := by omega
    exact Prod.ext rfl (hN.trans ((congrArg (fun k => (2:ℕ)^k) he).trans hN'.symm))
  have hcap := Finset.card_le_card_of_injOn (s := blocks X)
    (t := S ×ˢ Finset.range 3) f (by
      intro b hb
      exact Finset.mem_product.mpr
        ⟨hS b hb,
          Finset.mem_range.mpr (Nat.mod_lt _ (by decide))⟩) hinj
  simpa [Nat.mul_comm] using hcap

theorem blocks_card_le {X : ℕ} (hw : windowWidth X ≤ (X : ℝ)/2) :
    (blocks X).card ≤ 3*(Nat.log2 X+1) := by
  have h := blocks_card_le_rows hw (dyadicValues X) (fun _ hb =>
    (Finset.mem_product.mp (Finset.mem_filter.mp hb).1).1)
  have hdy : (dyadicValues X).card ≤ Nat.log2 X + 1 := by
    exact (Finset.card_image_le).trans (le_of_eq (Finset.card_range _))
  omega

/-- The Vaughan cut forces n ≥ 2. Consequently the largest dyadic row
scale cannot occur, which sharpens the inventory constant for the actual mask. -/
theorem blocks_card_le_three_log2 {X : ℕ} (hX : 1 ≤ X)
    (hw : windowWidth X ≤ (X : ℝ)/2) :
    (blocks X).card ≤ 3 * Nat.log2 X := by
  classical
  let S := (Finset.range (Nat.log2 X)).image (fun k : ℕ => (2:ℕ)^k)
  have hv : 1 ≤ vaughanCut X := (Nat.one_le_floor_iff _).2
    (Real.one_le_rpow (by exact_mod_cast hX) (by norm_num))
  have hx : X < 2^(Nat.log2 X + 1) := by
    simpa [Nat.log2_eq_log_two] using Nat.lt_pow_succ_log_self Nat.one_lt_two X
  have hs : ∀ b ∈ blocks X, b.1 ∈ S := by
    intro b hb
    have hrows := (Finset.mem_product.mp (Finset.mem_filter.mp hb).1).1
    obtain ⟨k,hk,hM⟩ := Finset.mem_image.mp hrows
    obtain ⟨⟨m,n⟩,hj⟩ := (Finset.mem_filter.mp hb).2
    have hm : b.1 ≤ m := (Finset.mem_Ico.mp
      (Finset.mem_product.mp (Finset.mem_filter.mp hj).1).1).1
    have hn : vaughanCut X < n := (Finset.mem_filter.mp hj).2.2.1
    have hp : m*n ≤ X := (Finset.mem_filter.mp hj).2.2.2.2.2.2
    apply Finset.mem_image.mpr
    refine ⟨k, Finset.mem_range.mpr ?_, hM⟩
    by_contra! h
    have hpow : 2^(Nat.log2 X) ≤ (2:ℕ)^k := Nat.pow_le_pow_right (by decide) h
    have hbound : (2:ℕ)^(Nat.log2 X) * 2 ≤ m*n := Nat.mul_le_mul ((hpow.trans hM.le).trans hm) (show 2 ≤ n by omega)
    rw [pow_succ] at hx
    omega
  have hcount := blocks_card_le_rows hw S hs
  have hlen : S.card ≤ Nat.log2 X :=
    Finset.card_image_le.trans (le_of_eq (Finset.card_range _))
  omega

theorem gamma_uniform_finite {X : ℕ} (hw : windowWidth X ≤ (X : ℝ)/2)
    (hn : 0 ≤ normalization X) {q : ℝ} (hq : 0 ≤ q)
    (h : ∀ b ∈ blocks X, coreRemainder X b ≤ q^2) :
    gamma X ≤ normalization X * (3*((Nat.log2 X : ℝ)+1)*q) := by
  have hc := blocks_card_le hw
  have hc' : ((blocks X).card : ℝ) ≤ 3*((Nat.log2 X : ℝ)+1) := by exact_mod_cast hc
  exact mul_le_mul_of_nonneg_left ((coreRootSum_le_uniform X q hq h).trans
    (mul_le_mul_of_nonneg_right hc' hq)) hn

theorem gamma_uniform_three_log2 {X : ℕ} (hX : 1 ≤ X)
    (hw : windowWidth X ≤ (X : ℝ)/2) (hn : 0 ≤ normalization X) {q : ℝ}
    (hq : 0 ≤ q) (h : ∀ b ∈ blocks X, coreRemainder X b ≤ q^2) :
    gamma X ≤ normalization X * (3 * (Nat.log2 X : ℝ) * q) := by
  have hc : ((blocks X).card : ℝ) ≤ 3 * (Nat.log2 X : ℝ) := by
    exact_mod_cast blocks_card_le_three_log2 hX hw
  exact mul_le_mul_of_nonneg_left ((coreRootSum_le_uniform X q hq h).trans
    (mul_le_mul_of_nonneg_right hc hq)) hn

end GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoBlockInventory
