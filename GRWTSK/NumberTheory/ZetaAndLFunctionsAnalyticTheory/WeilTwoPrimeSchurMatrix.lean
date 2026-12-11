import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilTwoPrimeSchurCertificate
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilTwoPrimeSchurAffineCertificate
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Realization of the finite Schur interval matrices

Round an approximate Cholesky factor to integers and **check** the resulting
Gram entrywise against the dyadic endpoints. No accuracy property of the
algorithm that proposes the factor is used. The diagonal allowance pays for
all entry errors for every real vector, including vectors with mixed signs.
-/
set_option autoImplicit false

namespace GRWTSK.NumberTheory.TwoPrimeSchurMatrix
open Matrix

private theorem gramN_eq (l : Rows) (i j n : ℕ) :
    gramN l i j n = ∑ k ∈ Finset.range n, factor l i k * factor l j k := by
  induction n with
  | zero => simp [gramN]
  | succ n ih => simp [gramN, ih, Finset.sum_range_succ]

private theorem checked_at {a : Triangle} {l : Rows} {n : ℕ} (h : checked a l n = true)
    (i j : Fin n) : checkEntry a l n i j = true := by
  have hi := List.all_eq_true.mp h i.val (List.mem_range.mpr i.isLt)
  exact List.all_eq_true.mp hi j.val (List.mem_range.mpr j.isLt)

/-- The comparison uses the physical matrix in the unscaled dyadic units. -/
def Encloses {n : ℕ} (a : Triangle) (M : Matrix (Fin n) (Fin n) ℝ) : Prop :=
  ∀ i j : Fin n, ((box a i j).1 : ℝ) ≤ (scale:ℝ)*M i j ∧ (scale:ℝ)*M i j ≤ ((box a i j).2 : ℝ)

private theorem entry_lower (z u v ε : ℝ) (he : 0 ≤ ε) (hz : |z| ≤ ε) :
    -(ε/2)*(u^2+v^2) ≤ u*(z*v) := by
  have young : 2 * (|u| * |v|) ≤ u^2 + v^2 := by
    nlinarith [sq_nonneg (|u| - |v|), sq_abs u, sq_abs v]
  calc
    _ ≤ -(ε * (|u| * |v|)) := by nlinarith [mul_le_mul_of_nonneg_left young he]
    _ ≤ -|u*(z*v)| := by
      rw [abs_mul, abs_mul]
      nlinarith [mul_le_mul_of_nonneg_left hz (mul_nonneg (abs_nonneg u) (abs_nonneg v))]
    _ ≤ _ := neg_abs_le _

private theorem error_lower {n : ℕ} (D : Matrix (Fin n) (Fin n) ℝ) (ε : ℝ)
    (he : 0 ≤ ε) (h : ∀ i j, |D i j| ≤ ε) (x : Fin n → ℝ) :
    -(n*ε)*(∑ i, x i^2) ≤ x ⬝ᵥ D.mulVec x := by
  calc
    _ = ∑ i : Fin n, ∑ j : Fin n, -(ε/2)*(x i^2+x j^2) := by
      simp only [mul_add,Finset.sum_add_distrib,Finset.sum_const,Finset.card_univ,
        Fintype.card_fin,nsmul_eq_mul,← Finset.mul_sum]
      ring
    _ ≤ ∑ i : Fin n, ∑ j : Fin n, x i*(D i j*x j) :=
      Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ =>
        entry_lower _ _ _ _ he (h i j)
    _ = _ := by simp [dotProduct,Matrix.mulVec,Finset.mul_sum]

/-- An accepted integer factor gives a quantitative bound for every matrix in the boxes. -/
theorem floor_of_checked {n : ℕ} (a : Triangle) (l : Rows)
    (hc : checked a l n = true)
    (M : Matrix (Fin n) (Fin n) ℝ) (hm : Encloses a M) (x : Fin n → ℝ) :
    (((pad:ℝ) - n*(tol:ℝ))/(scale:ℝ))*(∑ i, x i^2) ≤ x ⬝ᵥ M.mulVec x := by
  classical
  let F : Matrix (Fin n) (Fin n) ℝ := fun i k => (factor l i k : ℝ)
  let G := F * F.transpose
  let D : Matrix (Fin n) (Fin n) ℝ := (scale:ℝ) • M - (G+(pad:ℝ) • 1)
  have hgram (i j : Fin n) : G i j = ((gramN l i j n : ℤ) : ℝ) := by
    change (F * F.transpose) i j = _
    rw [Matrix.mul_apply, gramN_eq, ← Fin.sum_univ_eq_sum_range]
    push_cast
    rfl
  have herr (i j : Fin n) : |D i j| ≤ (tol:ℝ) := by
    have test := checked_at hc i j
    unfold checkEntry at test
    obtain ⟨hlo,_,hhi⟩ := of_decide_eq_true test
    obtain ⟨hml,hmh⟩ := hm i j
    let m := gramN l i j n + if (i:ℕ)=(j:ℕ) then pad else 0
    have lo : (m:ℝ) - (tol:ℝ) ≤ ((box a i j).1:ℝ) := by exact_mod_cast hlo
    have hi : ((box a i j).2:ℝ) ≤ (m:ℝ) + (tol:ℝ) := by exact_mod_cast hhi
    have hb : |(scale:ℝ)*M i j - (m:ℝ)| ≤ (tol:ℝ) :=
      abs_le.mpr ⟨by linarith, by linarith⟩
    change |(scale:ℝ)*M i j - (G i j + (pad:ℝ) * (1 : Matrix (Fin n) (Fin n) ℝ) i j)| ≤ _
    rw [hgram]
    by_cases e : i = j
    · subst j
      simpa [m] using hb
    · have hv : (i:ℕ) ≠ (j:ℕ) := fun eq => e (Fin.ext eq)
      simpa [m,e,hv,Matrix.one_apply] using hb
  have hedge := error_lower D (tol:ℝ) (by norm_num [tol]) herr x
  have hpos : 0 ≤ x ⬝ᵥ G.mulVec x := by
    change 0 ≤ x ⬝ᵥ (F * F.transpose).mulVec x
    rw [← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec, Matrix.mulVec_transpose]
    exact Finset.sum_nonneg fun i _ => mul_self_nonneg _
  have hdot : x ⬝ᵥ x = ∑ i, x i^2 := by simp [dotProduct,pow_two]
  simp only [D,sub_mulVec,add_mulVec,smul_mulVec,one_mulVec,dotProduct_sub,
    dotProduct_add,dotProduct_smul,smul_eq_mul,hdot] at hedge
  have hs : 0 < (scale:ℝ) := by norm_num [scale]
  rw [div_mul_eq_mul_div,div_le_iff₀ hs]
  nlinarith

/-- Quantitative sign for every real matrix in the stored even enclosures. -/
theorem even_floor (M : Matrix (Fin 29) (Fin 29) ℝ) (hM : Encloses evenBoxes M)
    (x : Fin 29 → ℝ) :
    (((pad:ℝ)-29*(tol:ℝ))/(scale:ℝ))*(∑ i, x i^2) ≤ x ⬝ᵥ M.mulVec x :=
  floor_of_checked _ _ even_checked M hM x

theorem even_margin_pos : (0:ℝ) < ((pad:ℝ)-29*(tol:ℝ))/(scale:ℝ) := by
  norm_num [pad,tol,scale]

/-- Quantitative sign for every real matrix in the stored odd enclosures. -/
theorem odd_floor (M : Matrix (Fin 28) (Fin 28) ℝ) (hM : Encloses oddBoxes M)
    (x : Fin 28 → ℝ) :
    (((pad:ℝ)-28*(tol:ℝ))/(scale:ℝ))*(∑ i, x i^2) ≤ x ⬝ᵥ M.mulVec x :=
  floor_of_checked _ _ odd_checked M hM x

theorem odd_margin_pos : (0:ℝ) < ((pad:ℝ)-28*(tol:ℝ))/(scale:ℝ) := by
  norm_num [pad,tol,scale]

/-- The independently aligned affine matrix is the enclosure of K-G/10^10. -/
theorem affine_floor (M : Matrix (Fin 28) (Fin 28) ℝ) (hM : Encloses affineBoxes M)
    (x : Fin 28 → ℝ) :
    (((pad:ℝ)-28*(tol:ℝ))/(scale:ℝ))*(∑ i, x i^2) ≤ x ⬝ᵥ M.mulVec x :=
  floor_of_checked _ _ affine_checked M hM x

end GRWTSK.NumberTheory.TwoPrimeSchurMatrix
