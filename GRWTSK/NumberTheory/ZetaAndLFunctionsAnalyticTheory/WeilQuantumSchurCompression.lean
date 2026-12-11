import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# Source-preserving Schur compiler algebra

Local mathematical attribution: grwtsk contributors.
Source for issue #1880. The inequalities use finite weighted rates. The analytic instantiation is documented in the companion file.
-/
set_option autoImplicit false
noncomputable section
namespace GRWTSK.NumberTheory.WeilQuantumSchurCompression

/-- Exact second-order remainder for the transfer multiplier. -/
theorem reciprocal_remainder (x m s : ℝ)
    (hx : x + s ≠ 0) (hm : m + s ≠ 0) :
    s / (x + s) =
      s / (m + s) - s * (x - m) / (m + s)^2 +
      s * (x - m)^2 / ((m + s)^2 * (x + s)) := by
  field_simp [hx, hm]
  ring

/-- Squared-rate grouping is a lower approximation, not a sign clipping. -/
theorem weighted_group_lower {ι : Type*} [Fintype ι]
    (w x : ι → ℝ) (m s : ℝ)
    (hs : 0 ≤ s) (hm : 0 < m + s)
    (hx : ∀ i, 0 < x i + s) (hw : ∀ i, 0 ≤ w i)
    (hmean : ∑ i, w i * (x i - m) = 0) :
    (∑ i, w i) * (s / (m + s)) ≤ ∑ i, w i * (s / (x i + s)) := by
  classical
  have hp (i : ι) :
      w i * (s / (m + s)) - (s / (m + s)^2) * (w i * (x i - m)) ≤
        w i * (s / (x i + s)) := by
    calc
      _ ≤ w i * (s / (m + s)) - (s / (m + s)^2) * (w i * (x i - m)) +
          w i * (s * (x i - m)^2 / ((m + s)^2 * (x i + s))) :=
        le_add_of_nonneg_right (mul_nonneg (hw i) (div_nonneg
          (mul_nonneg hs (sq_nonneg _)) (mul_nonneg (sq_nonneg _) (hx i).le)))
      _ = w i * (s / (m + s) - s * (x i - m) / (m + s)^2 +
          s * (x i - m)^2 / ((m + s)^2 * (x i + s))) := by ring
      _ = _ := congrArg (fun z : ℝ => w i * z)
        (reciprocal_remainder (x i) m s (ne_of_gt (hx i)) (ne_of_gt hm)).symm
  calc
    _ = ∑ i, (w i * (s / (m + s)) -
        (s / (m + s)^2) * (w i * (x i - m))) := by
      rw [Finset.sum_sub_distrib, ← Finset.sum_mul, ← Finset.mul_sum,
        hmean, mul_zero, sub_zero]
    _ ≤ _ := Finset.sum_le_sum (fun i _ => hp i)

/-- The weighted squared-rate budget is preserved by the mean. -/
theorem weighted_mean_cancel {ι : Type*} [Fintype ι]
    (w x : ι → ℝ) (m : ℝ)
    (hm : (∑ i, w i) * m = ∑ i, w i * x i) :
    ∑ i, w i * (x i - m) = 0 := by
  simp_rw [mul_sub]
  rw [Finset.sum_sub_distrib, ← Finset.sum_mul, hm, sub_self]

/-- A commuting projection has no mixed residual from that operator.
The ring can be instantiated by bounded operators; the geometric commutation
hypothesis must be supplied separately. -/
theorem aligned_no_mixed {R : Type*} [Ring R] (P E : R)
    (hE : E * E = E) (hc : P * E = E * P) :
    (1 - E) * P * E = 0 := by
  calc
    _ = (1 - E) * (P * E) := mul_assoc _ _ _
    _ = (1 - E) * (E * P) := by rw [hc]
    _ = ((1 - E) * E) * P := (mul_assoc _ _ _).symm
    _ = 0 := by rw [sub_mul, one_mul, hE, sub_self, zero_mul]

/-- A one-sided mixed residual budget yields a whole-space floor once
the actual orthogonal splitting and retained estimate have been supplied. -/
theorem aligned_mixed_floor {d b x y μ q retained : ℝ}
    (hd : 0 < d)
    (hret : μ * x^2 + b^2 / d * x^2 ≤ retained)
    (hsplit : retained - 2*b*x*y + (d+μ)*y^2 ≤ q) :
    μ * (x^2 + y^2) ≤ q := by
  have he : d * (b^2 / d * x^2) = (b*x)^2 := by
    field_simp [ne_of_gt hd]
  have hr := mul_le_mul_of_nonneg_left hret hd.le
  have hq := mul_le_mul_of_nonneg_left hsplit hd.le
  rw [mul_add, he] at hr
  apply le_of_mul_le_mul_left (a := d) _ hd
  nlinarith [sq_nonneg (d*y-b*x)]

/-- Exact readout of the squared modulus of four cyclotomic coefficients.
Here r is the positive square root of two in the intended interpretation;
the polynomial identity only needs r^2 = 2. -/
theorem cyclotomic_norm (a b c d r : ℝ) (hr : r^2 = 2) :
    (a+r*(b-d)/2)^2 + (c+r*(b+d)/2)^2 =
      a^2+b^2+c^2+d^2+r*(a*b+b*c+c*d-a*d) := by
  calc
    _ = a^2+b^2+c^2+d^2+r*(a*b+b*c+c*d-a*d) +
        (r^2/2-1)*(b^2+d^2) := by ring
    _ = _ := by rw [hr]; ring

end GRWTSK.NumberTheory.WeilQuantumSchurCompression
