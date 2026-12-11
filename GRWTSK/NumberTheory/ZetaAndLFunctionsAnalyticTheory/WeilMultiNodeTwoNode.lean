/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesWindowDefect

/-!
# The explicit two-node Stieltjes formula

Four moments determine the coefficients of the degree-two monic orthogonal
polynomial. This file verifies both moment-orthogonality equations, the
two-by-two determinant and adjugate identities, and the exact positive-node
realization whenever two distinct positive-weight nodes supply the four
moments. Existence of such a Gaussian moment representation is a separate
mathematical input; the rational formula itself does not assert it.
-/

namespace GRWTSK.WeilStieltjesMultiNode.TwoNode

open GRWTSK.WeilStieltjesWindowDefect

noncomputable section

/-- Determinant of the two-by-two physical moment Gram matrix. -/
def gramDet (m₀ m₁ m₂ : ℝ) : ℝ := m₀*m₂-m₁^2

/-- Sum of the two Gaussian nodes, when a nondegenerate representation exists. -/
def nodeSum (m₀ m₁ m₂ m₃ : ℝ) : ℝ :=
  (m₀*m₃-m₁*m₂) / gramDet m₀ m₁ m₂

/-- Product of the two Gaussian nodes. -/
def nodeProduct (m₀ m₁ m₂ m₃ : ℝ) : ℝ :=
  (m₁*m₃-m₂^2) / gramDet m₀ m₁ m₂

/-- The four-moment rational tail in the gamma normalization. -/
def tail (m₀ m₁ m₂ m₃ x : ℝ) : ℝ :=
  2*x*(m₀+(m₀*nodeSum m₀ m₁ m₂ m₃-m₁)*x) /
    (1+nodeSum m₀ m₁ m₂ m₃*x+nodeProduct m₀ m₁ m₂ m₃*x^2)

/-- The determinant of the positive-frequency moment pencil. -/
def pencilDet (m₀ m₁ m₂ m₃ x : ℝ) : ℝ :=
  (m₀+x*m₁)*(m₂+x*m₃)-(m₁+x*m₂)^2

/-- Constant coefficient of the exact two-dimensional normal-equation solution. -/
def predictorConstant (m₀ m₁ m₂ m₃ x : ℝ) : ℝ :=
  ((m₂+x*m₃)*m₀-(m₁+x*m₂)*m₁) / pencilDet m₀ m₁ m₂ m₃ x

/-- Linear coefficient of the same normal-equation solution. -/
def predictorLinear (m₀ m₁ m₂ m₃ x : ℝ) : ℝ :=
  ((m₀+x*m₁)*m₁-(m₁+x*m₂)*m₀) / pencilDet m₀ m₁ m₂ m₃ x

/-- Coefficientwise sufficient positivity conditions for the pencil determinant. -/
theorem pencilDet_pos {m₀ m₁ m₂ m₃ x : ℝ}
    (hd : 0 < gramDet m₀ m₁ m₂) (ha : 0 ≤ m₀*m₃-m₁*m₂)
    (hb : 0 ≤ m₁*m₃-m₂^2) (hx : 0 ≤ x) :
    0 < pencilDet m₀ m₁ m₂ m₃ x := by
  have he : pencilDet m₀ m₁ m₂ m₃ x =
      gramDet m₀ m₁ m₂+x*(m₀*m₃-m₁*m₂)+x^2*(m₁*m₃-m₂^2) := by
    unfold pencilDet gramDet
    ring
  rw [he]
  exact add_pos_of_pos_of_nonneg
    (add_pos_of_pos_of_nonneg hd (mul_nonneg hx ha))
    (mul_nonneg (sq_nonneg x) hb)

/-- The explicit coefficients solve the first normal equation. -/
theorem predictor_normal_constant {m₀ m₁ m₂ m₃ x : ℝ}
    (hd : pencilDet m₀ m₁ m₂ m₃ x ≠ 0) :
    (m₀+x*m₁)*predictorConstant m₀ m₁ m₂ m₃ x +
      (m₁+x*m₂)*predictorLinear m₀ m₁ m₂ m₃ x = m₀ := by
  unfold predictorConstant predictorLinear
  field_simp [hd]
  unfold pencilDet
  ring

/-- The explicit coefficients solve the second normal equation. -/
theorem predictor_normal_linear {m₀ m₁ m₂ m₃ x : ℝ}
    (hd : pencilDet m₀ m₁ m₂ m₃ x ≠ 0) :
    (m₁+x*m₂)*predictorConstant m₀ m₁ m₂ m₃ x +
      (m₂+x*m₃)*predictorLinear m₀ m₁ m₂ m₃ x = m₁ := by
  unfold predictorConstant predictorLinear
  field_simp [hd]
  unfold pencilDet
  ring

/-- The normal equations identify quadratic and linear moments on this predictor. -/
theorem predictor_energy_identity {m₀ m₁ m₂ m₃ x : ℝ}
    (hd : pencilDet m₀ m₁ m₂ m₃ x ≠ 0) :
    (m₀+x*m₁)*(predictorConstant m₀ m₁ m₂ m₃ x)^2 +
      2*(m₁+x*m₂)*predictorConstant m₀ m₁ m₂ m₃ x*
        predictorLinear m₀ m₁ m₂ m₃ x +
      (m₂+x*m₃)*(predictorLinear m₀ m₁ m₂ m₃ x)^2 =
      m₀*predictorConstant m₀ m₁ m₂ m₃ x +
        m₁*predictorLinear m₀ m₁ m₂ m₃ x := by
  have h₀ := congrArg (fun z : ℝ => z*predictorConstant m₀ m₁ m₂ m₃ x)
    (predictor_normal_constant hd)
  have h₁ := congrArg (fun z : ℝ => z*predictorLinear m₀ m₁ m₂ m₃ x)
    (predictor_normal_linear hd)
  nlinarith only [h₀, h₁]

/-- The constant orthogonality equation for `u² - nodeSum*u + nodeProduct`. -/
theorem orthogonal_constant {m₀ m₁ m₂ m₃ : ℝ}
    (hd : gramDet m₀ m₁ m₂ ≠ 0) :
    m₂-nodeSum m₀ m₁ m₂ m₃*m₁+nodeProduct m₀ m₁ m₂ m₃*m₀ = 0 := by
  unfold nodeSum nodeProduct
  field_simp [hd]
  unfold gramDet
  ring

/-- The linear orthogonality equation for the same monic polynomial. -/
theorem orthogonal_linear {m₀ m₁ m₂ m₃ : ℝ}
    (hd : gramDet m₀ m₁ m₂ ≠ 0) :
    m₃-nodeSum m₀ m₁ m₂ m₃*m₂+nodeProduct m₀ m₁ m₂ m₃*m₁ = 0 := by
  unfold nodeSum nodeProduct
  field_simp [hd]
  unfold gramDet
  ring

/-- Exact denominator comparison with the pencil `H + xS`. -/
theorem pencil_determinant {m₀ m₁ m₂ m₃ : ℝ} (hd : gramDet m₀ m₁ m₂ ≠ 0)
    (x : ℝ) :
    (m₀+x*m₁)*(m₂+x*m₃)-(m₁+x*m₂)^2 =
      gramDet m₀ m₁ m₂ *
        (1+nodeSum m₀ m₁ m₂ m₃*x+nodeProduct m₀ m₁ m₂ m₃*x^2) := by
  unfold nodeSum nodeProduct
  field_simp [hd]
  unfold gramDet
  ring

/-- Exact numerator comparison with the two-by-two adjugate quadratic form. -/
theorem adjugate_numerator {m₀ m₁ m₂ m₃ : ℝ} (hd : gramDet m₀ m₁ m₂ ≠ 0)
    (x : ℝ) :
    (m₂+x*m₃)*m₀^2-2*(m₁+x*m₂)*m₀*m₁+(m₀+x*m₁)*m₁^2 =
      gramDet m₀ m₁ m₂*(m₀+(m₀*nodeSum m₀ m₁ m₂ m₃-m₁)*x) := by
  unfold nodeSum
  field_simp [hd]
  unfold gramDet
  ring

/-- The explicit transfer equals the determinant/adjugate resolvent quotient. -/
theorem tail_eq_resolvent_quotient {m₀ m₁ m₂ m₃ : ℝ}
    (hd : gramDet m₀ m₁ m₂ ≠ 0) (x : ℝ) :
    tail m₀ m₁ m₂ m₃ x =
      2*x*((m₂+x*m₃)*m₀^2-2*(m₁+x*m₂)*m₀*m₁+(m₀+x*m₁)*m₁^2) /
        ((m₀+x*m₁)*(m₂+x*m₃)-(m₁+x*m₂)^2) := by
  rw [adjugate_numerator hd x, pencil_determinant hd x]
  unfold tail
  rw [mul_left_comm (2*x) (gramDet m₀ m₁ m₂), mul_div_mul_left _ _ hd]

/-- Root-free transfer of the explicit predictor into the four-moment formula. -/
theorem tail_eq_linear_predictor {m₀ m₁ m₂ m₃ x : ℝ}
    (hg : gramDet m₀ m₁ m₂ ≠ 0) (hd : pencilDet m₀ m₁ m₂ m₃ x ≠ 0) :
    tail m₀ m₁ m₂ m₃ x =
      2*x*(m₀*predictorConstant m₀ m₁ m₂ m₃ x +
        m₁*predictorLinear m₀ m₁ m₂ m₃ x) := by
  rw [tail_eq_resolvent_quotient hg x]
  unfold predictorConstant predictorLinear
  change 2*x*(_ : ℝ) / pencilDet m₀ m₁ m₂ m₃ x = _
  field_simp [hd]
  ring

/-- The Gram determinant of two atoms is their positive mass product times
their squared node separation. -/
theorem gramDet_two_atoms (a b u v : ℝ) :
    gramDet (a+b) (a*u+b*v) (a*u^2+b*v^2) = a*b*(u-v)^2 := by
  unfold gramDet
  ring

/-- Distinct positive-weight atoms make the moment Gram matrix nondegenerate. -/
theorem gramDet_two_atoms_pos {a b u v : ℝ} (ha : 0 < a) (hb : 0 < b)
    (huv : u ≠ v) : 0 < gramDet (a+b) (a*u+b*v) (a*u^2+b*v^2) := by
  rw [gramDet_two_atoms]
  exact mul_pos (mul_pos ha hb) (sq_pos_of_ne_zero (sub_ne_zero.mpr huv))

/-- The numerator of the node sum factors by the moment determinant. -/
theorem sum_numerator_two_atoms (a b u v : ℝ) :
    (a+b)*(a*u^3+b*v^3)-(a*u+b*v)*(a*u^2+b*v^2) =
      gramDet (a+b) (a*u+b*v) (a*u^2+b*v^2)*(u+v) := by
  unfold gramDet
  ring

/-- The numerator of the node product factors by the same determinant. -/
theorem product_numerator_two_atoms (a b u v : ℝ) :
    (a*u+b*v)*(a*u^3+b*v^3)-(a*u^2+b*v^2)^2 =
      gramDet (a+b) (a*u+b*v) (a*u^2+b*v^2)*(u*v) := by
  unfold gramDet
  ring

theorem nodeSum_two_atoms (a b u v : ℝ)
    (hd : gramDet (a+b) (a*u+b*v) (a*u^2+b*v^2) ≠ 0) :
    nodeSum (a+b) (a*u+b*v) (a*u^2+b*v^2) (a*u^3+b*v^3) = u+v := by
  unfold nodeSum
  apply (div_eq_iff hd).2
  rw [sum_numerator_two_atoms]
  ring

theorem nodeProduct_two_atoms (a b u v : ℝ)
    (hd : gramDet (a+b) (a*u+b*v) (a*u^2+b*v^2) ≠ 0) :
    nodeProduct (a+b) (a*u+b*v) (a*u^2+b*v^2) (a*u^3+b*v^3) = u*v := by
  unfold nodeProduct
  apply (div_eq_iff hd).2
  rw [product_numerator_two_atoms]
  ring

/-- The explicit four-moment formula is exactly the two positive-node transfer. -/
theorem tail_two_atoms {a b u v x : ℝ} (ha : 0 < a) (hb : 0 < b)
    (hu : 0 ≤ u) (hv : 0 ≤ v) (huv : u ≠ v) (hx : 0 ≤ x) :
    tail (a+b) (a*u+b*v) (a*u^2+b*v^2) (a*u^3+b*v^3) x =
      2*a*kernel x u + 2*b*kernel x v := by
  have hd := (gramDet_two_atoms_pos ha hb huv).ne'
  unfold tail
  rw [nodeSum_two_atoms a b u v hd, nodeProduct_two_atoms a b u v hd]
  have hden : 1+(u+v)*x+u*v*x^2 = (1+x*u)*(1+x*v) := by ring
  rw [hden]
  unfold kernel
  field_simp [show 0 < 1+x*u by positivity, show 0 < 1+x*v by positivity]
  ring

/-- Consumer for a two-node certificate matching the first four moments. -/
theorem tail_eq_of_four_moments {m₀ m₁ m₂ m₃ a b u v x : ℝ}
    (ha : 0 < a) (hb : 0 < b) (hu : 0 ≤ u) (hv : 0 ≤ v)
    (huv : u ≠ v) (hx : 0 ≤ x)
    (h₀ : m₀ = a+b) (h₁ : m₁ = a*u+b*v)
    (h₂ : m₂ = a*u^2+b*v^2) (h₃ : m₃ = a*u^3+b*v^3) :
    tail m₀ m₁ m₂ m₃ x = 2*a*kernel x u + 2*b*kernel x v := by
  rw [h₀, h₁, h₂, h₃]
  exact tail_two_atoms ha hb hu hv huv hx

/-- Nonnegativity of the explicit formula when supplied a positive representation. -/
theorem tail_nonneg_of_four_moments {m₀ m₁ m₂ m₃ a b u v x : ℝ}
    (ha : 0 < a) (hb : 0 < b) (hu : 0 ≤ u) (hv : 0 ≤ v)
    (huv : u ≠ v) (hx : 0 ≤ x)
    (h₀ : m₀ = a+b) (h₁ : m₁ = a*u+b*v)
    (h₂ : m₂ = a*u^2+b*v^2) (h₃ : m₃ = a*u^3+b*v^3) :
    0 ≤ tail m₀ m₁ m₂ m₃ x := by
  rw [tail_eq_of_four_moments ha hb hu hv huv hx h₀ h₁ h₂ h₃]
  exact add_nonneg
    (mul_nonneg (mul_nonneg (by norm_num) ha.le) (kernel_nonneg hx hu))
    (mul_nonneg (mul_nonneg (by norm_num) hb.le) (kernel_nonneg hx hv))

end

end GRWTSK.WeilStieltjesMultiNode.TwoNode
