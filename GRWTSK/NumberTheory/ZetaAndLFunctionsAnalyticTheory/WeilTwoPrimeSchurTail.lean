import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.Ring.Pow
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Infinite-row majorant for the cosine Schur charge

A discrete telescoping inequality pays every power tail past T. Weighted
Cauchy–Schwarz then sums a finite family of moment majorants over infinitely
many rows, keeping each signed moment together until taking its magnitude.
-/
set_option autoImplicit false
noncomputable section
namespace GRWTSK.NumberTheory.TwoPrimeSchurTail

private theorem step {T t : ℝ} (hT : 0 < T) (ht : 0 < t) {m : ℕ} (hm : 0 < m) :
    (T/(t+1))^(m+1) + T/m*(T/(t+1))^m ≤ T/m*(T/t)^m := by
  have hm' : (0:ℝ) < m := by exact_mod_cast hm
  have ht' : 0 < t+1 := by linarith
  have hB := one_add_mul_le_pow (a := (1/t:ℝ)) (by linarith [one_div_pos.mpr ht]) m
  have hdiv : (m:ℝ)/(t+1) ≤ (m:ℝ)/t := div_le_div_of_nonneg_left hm'.le ht (by linarith)
  have bound : (m:ℝ)/(t+1)+1 ≤ (1+1/t)^m := by rw [mul_one_div] at hB; linarith
  have product : T/(t+1)*(1+1/t) = T/t := by field_simp
  calc
    _ = (T/m*(T/(t+1))^m) * ((m:ℝ)/(t+1)+1) := by
      rw [pow_succ]
      field_simp [hm'.ne', ht'.ne']
    _ ≤ (T/m*(T/(t+1))^m) * (1+1/t)^m := mul_le_mul_of_nonneg_left bound (by positivity)
    _ = _ := by rw [mul_assoc, ← mul_pow, product]

private theorem partial_power_tail {T : ℝ} (hT : 0 < T) {m : ℕ} (hm : 0 < m) (N : ℕ) :
    ∑ k ∈ Finset.range N, (T/(T+k+1))^(m+1) ≤ T/m := by
  let b (k : ℕ) := T/m * (T/(T+k))^m
  have h (n : ℕ) : (∑ k ∈ Finset.range n, (T/(T+k+1))^(m+1)) + b n ≤ b 0 := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Finset.sum_range_succ]
      have hs : (T/(T+n+1))^(m+1) + b (n+1) ≤ b n := by
        simpa [b, add_assoc] using step hT (show 0 < T+(n:ℝ) by positivity) hm
      linarith
  have h₀ : b 0 = T/m := by simp [b,hT.ne']
  have hn : 0 ≤ b N := by dsimp [b]; positivity
  linarith [h N]

/-- Summability and the sharp integral-test allowance T/m for the power m+1.
The proof uses a discrete telescoping majorant and covers the infinite tail. -/
theorem power_tail {T : ℝ} (hT : 0 < T) {m : ℕ} (hm : 0 < m) :
    Summable (fun k : ℕ => (T/(T+k+1))^(m+1)) ∧
      (∑' k : ℕ, (T/(T+k+1))^(m+1)) ≤ T/m :=
  ⟨summable_of_sum_range_le (fun _ => by positivity) (partial_power_tail hT hm),
   Real.tsum_le_of_sum_range_le (fun _ => by positivity) (partial_power_tail hT hm)⟩

/-- A finite set of moments controls an infinite sequence of signed residual
rows. The exponents e and amplitudes C include both geometric-remainder terms. -/
theorem moment_charge {ι : Type*} [Fintype ι] {T : ℝ} (hT : 0 < T)
    (e : ι → ℕ) (he : ∀ i, 0 < e i) (w C : ι → ℝ) (hw : ∀ i, 0 < w i)
    (r : ℕ → ℝ) (hr : ∀ k : ℕ, |r k| ≤ ∑ i, C i*(T/(T+k+1))^(e i)) :
    Summable (fun k => r k^2) ∧
      (∑' k, r k^2) ≤ (∑ i, w i) * ∑ i, (C i^2/w i)*(T/(2*e i-1 : ℕ)) := by
  classical
  let a (k : ℕ) := T/(T+k+1)
  have row (k : ℕ) : r k^2 ≤ (∑ i, w i)*∑ i, C i^2/w i*(a k)^(2*e i) := by
    calc
      _ ≤ (∑ i, C i*a k^(e i))^2 := by
        rw [← sq_abs (r k)]
        exact (sq_le_sq₀ (abs_nonneg _) ((abs_nonneg _).trans (hr k))).mpr (hr k)
      _ ≤ _ := by
        apply Finset.sum_sq_le_sum_mul_sum_of_sq_le_mul Finset.univ
          (fun i _ => (hw i).le) (fun i _ =>
            mul_nonneg (div_nonneg (sq_nonneg _) (hw i).le) (pow_nonneg (by dsimp [a]; positivity) _))
        intro i _
        rw [mul_pow, show 2*e i=e i*2 by omega, pow_mul]
        have h : w i ≠ 0 := (hw i).ne'
        apply le_of_eq
        field_simp
  have hsum (N : ℕ) : (∑ k ∈ Finset.range N, r k^2) ≤
      (∑ i, w i)*∑ i, C i^2/w i*(T/(2*e i-1 : ℕ)) := by
    calc
      _ ≤ ∑ k ∈ Finset.range N, (∑ i, w i) * ∑ i, C i^2/w i*(a k)^(2*e i) :=
        Finset.sum_le_sum fun k _ => row k
      _ = (∑ i, w i)* ∑ i, (C i^2/w i) * ∑ k ∈ Finset.range N, (a k)^(2*e i) := by
        rw [← Finset.mul_sum, Finset.sum_comm]
        simp_rw [Finset.mul_sum]
      _ ≤ _ := by
        apply mul_le_mul_of_nonneg_left _ (Finset.sum_nonneg fun i _ => (hw i).le)
        apply Finset.sum_le_sum
        intro i _
        apply mul_le_mul_of_nonneg_left _ (div_nonneg (sq_nonneg _) (hw i).le)
        have hm : 0 < 2*e i-1 := by have := he i; omega
        have hpow : 2*e i-1+1=2*e i := by omega
        simpa only [a,hpow] using partial_power_tail hT hm N
  exact ⟨summable_of_sum_range_le (fun _ => sq_nonneg _) hsum,
    Real.tsum_le_of_sum_range_le (fun _ => sq_nonneg _) hsum⟩

end GRWTSK.NumberTheory.TwoPrimeSchurTail
