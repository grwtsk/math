/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesWindowDefect
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilMultiNodeConstants
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilMultiNodeSeparatedFloor
import Mathlib.Algebra.Order.BigOperators.Group.Finset

/-!
# Separated blocks of the actual arithmetic gamma atoms

For `k = 0,...,m`, use the `J` offsets in `[2kJ,(2k+1)J)`. Every atom in
these blocks has mass at least `((4m+4)J)⁻³`. The reciprocal-square nodes
are separated by the index distance times `4 / ((4m+4)^3 J^2)`.
This is an explicit conservative constant; it is not the sharper constant
from the original one-node argument.
-/

namespace GRWTSK.WeilGammaSeparatedBlocks

open GRWTSK.WeilStieltjesWindowDefect
open scoped BigOperators

noncomputable section

/-- A block of offsets for the gamma tail beginning at cutoff `J`. -/
def block (J k : ℕ) : Finset ℕ := Finset.Ico (2*k*J) ((2*k+1)*J)

/-- Common upper bound for alpha on the first `m+1` separated blocks. -/
def maxAlpha (J m : ℕ) : ℝ := (4*(m:ℝ)+4)*(J:ℝ)

/-- Common mass floor on those blocks. -/
def massFloor (J m : ℕ) : ℝ := ((maxAlpha J m)^3)⁻¹

/-- Minimum node spacing per unit block-index distance. -/
def spacing (J m : ℕ) : ℝ := 4 / ((4*(m:ℝ)+4)^3*(J:ℝ)^2)

@[simp] theorem block_card (J k : ℕ) : (block J k).card = J := by
  simp [block, Nat.card_Ico, add_mul]

theorem block_nonempty {J : ℕ} (hJ : 1 ≤ J) (k : ℕ) : (block J k).Nonempty := by
  apply Finset.card_pos.mp
  rw [block_card]
  omega

theorem maxAlpha_pos {J : ℕ} (hJ : 1 ≤ J) (m : ℕ) : 0 < maxAlpha J m := by
  have hj : 0 < (J:ℝ) := by exact_mod_cast (show 0 < J from hJ)
  unfold maxAlpha
  positivity

theorem massFloor_pos {J : ℕ} (hJ : 1 ≤ J) (m : ℕ) : 0 < massFloor J m := by
  unfold massFloor
  exact inv_pos.mpr (pow_pos (maxAlpha_pos hJ m) 3)

theorem spacing_pos {J : ℕ} (hJ : 1 ≤ J) (m : ℕ) : 0 < spacing J m := by
  have hj : 0 < (J:ℝ) := by exact_mod_cast (show 0 < J from hJ)
  unfold spacing
  positivity

/-- Alpha never exceeds the advertised common bound on these blocks. -/
theorem alpha_le_max {J m i : ℕ} (k : Fin (m+1)) (hi : i ∈ block J k) :
    alpha J i ≤ maxAlpha J m := by
  obtain ⟨_hl, hr⟩ := Finset.mem_Ico.mp hi
  have hi' : (i:ℝ)+1 ≤ (2*(k:ℝ)+1)*(J:ℝ) := by exact_mod_cast hr
  have hk : (k:ℝ) ≤ m := by exact_mod_cast (Nat.le_of_lt_succ k.isLt)
  have hj : 0 ≤ (J:ℝ) := by positivity
  have hp : 0 ≤ ((m:ℝ)-(k:ℝ))*(J:ℝ) := mul_nonneg (sub_nonneg.mpr hk) hj
  unfold alpha maxAlpha
  nlinarith

/-- The actual atom weights satisfy the common block mass floor. -/
theorem massFloor_le_weight {J m i : ℕ} (k : Fin (m+1)) (hi : i ∈ block J k) :
    massFloor J m ≤ weight J i := by
  have ha := alpha_le_max k hi
  have hp : 0 < alpha J i := by unfold alpha; positivity
  unfold massFloor weight
  exact inv_anti₀ (pow_pos hp 3) (by gcongr)

/-- Ordered blocks force a linear alpha separation in their index distance. -/
theorem alpha_gap {J m i j : ℕ} {k l : Fin (m+1)} (hkl : k < l)
    (hi : i ∈ block J k) (hj : j ∈ block J l) :
    2*(J:ℝ)*((l:ℝ)-(k:ℝ)) ≤ alpha J j-alpha J i := by
  obtain ⟨_hi0, hi1⟩ := Finset.mem_Ico.mp hi
  obtain ⟨hj0, _hj1⟩ := Finset.mem_Ico.mp hj
  have hi' : (i:ℝ)+1 ≤ (2*(k:ℝ)+1)*(J:ℝ) := by exact_mod_cast hi1
  have hj' : 2*(l:ℝ)*(J:ℝ) ≤ j := by exact_mod_cast hj0
  have hkl' : (k:ℝ)+1 ≤ l := by exact_mod_cast (Nat.succ_le_of_lt hkl)
  have hp : 0 ≤ ((l:ℝ)-(k:ℝ)-1)*(J:ℝ) :=
    mul_nonneg (by linarith) (by positivity)
  unfold alpha
  nlinarith

/-- The reciprocal-square map has a quantitative gap below a common upper endpoint. -/
theorem reciprocal_square_gap {a b M : ℝ} (ha : 0 < a) (hab : a ≤ b) (hbM : b ≤ M) :
    2*(b-a)/M^3 ≤ (a^2)⁻¹-(b^2)⁻¹ := by
  have hb : 0 < b := ha.trans_le hab
  have hM : 0 < M := hb.trans_le hbM
  have haM : a ≤ M := hab.trans hbM
  have hprod₁ : a^2*b ≤ M^3 := by
    calc
      a^2*b ≤ M^2*M := by gcongr
      _ = M^3 := by ring
  have hprod₂ : a*b^2 ≤ M^3 := by
    calc
      a*b^2 ≤ M*M^2 := by gcongr
      _ = M^3 := by ring
  have h₁ : (M^3)⁻¹ ≤ (a^2*b)⁻¹ := inv_anti₀ (by positivity) hprod₁
  have h₂ : (M^3)⁻¹ ≤ (a*b^2)⁻¹ := inv_anti₀ (by positivity) hprod₂
  have hsum : 2*(M^3)⁻¹ ≤ (a^2*b)⁻¹+(a*b^2)⁻¹ := by linarith
  calc
    2*(b-a)/M^3 = (b-a)*(2*(M^3)⁻¹) := by ring
    _ ≤ (b-a)*((a^2*b)⁻¹+(a*b^2)⁻¹) :=
      mul_le_mul_of_nonneg_left hsum (sub_nonneg.mpr hab)
    _ = (a^2)⁻¹-(b^2)⁻¹ := by
      field_simp [ha.ne', hb.ne']
      ring

/-- The algebraic relation between the chosen spacing and the alpha upper bound. -/
theorem spacing_eq {J : ℕ} (hJ : 1 ≤ J) (m : ℕ) :
    spacing J m = 4*(J:ℝ)/(maxAlpha J m)^3 := by
  have hj : (J:ℝ) ≠ 0 := by exact_mod_cast (show J ≠ 0 by omega)
  have hm : 4*(m:ℝ)+4 ≠ 0 := by positivity
  unfold spacing maxAlpha
  field_simp [hj, hm]

/-- An ordered pair of actual gamma blocks gives the signed node gap. -/
theorem node_gap_of_lt {J m i j : ℕ} (hJ : 1 ≤ J) {k l : Fin (m+1)}
    (hkl : k < l) (hi : i ∈ block J k) (hj : j ∈ block J l) :
    ((l:ℝ)-(k:ℝ))*spacing J m ≤ node J i-node J j := by
  have hai : 0 < alpha J i := by unfold alpha; positivity
  have haj : 0 < alpha J j := by unfold alpha; positivity
  have hM : 0 < maxAlpha J m := maxAlpha_pos hJ m
  have hg := alpha_gap hkl hi hj
  have hkl' : (k:ℝ) ≤ l := by exact_mod_cast hkl.le
  have hab : alpha J i ≤ alpha J j := by
    have hnn : 0 ≤ 2*(J:ℝ)*((l:ℝ)-(k:ℝ)) :=
      mul_nonneg (by positivity) (sub_nonneg.mpr hkl')
    linarith
  calc
    ((l:ℝ)-(k:ℝ))*spacing J m =
        2*(2*(J:ℝ)*((l:ℝ)-(k:ℝ)))/(maxAlpha J m)^3 := by
      rw [spacing_eq hJ m]
      ring
    _ ≤ 2*(alpha J j-alpha J i)/(maxAlpha J m)^3 := by gcongr
    _ ≤ node J i-node J j :=
      reciprocal_square_gap hai hab (alpha_le_max l hj)

/-- The index-distance separation certificate for every pair of selected atoms. -/
theorem node_separation {J m i j : ℕ} (hJ : 1 ≤ J) (k l : Fin (m+1))
    (hi : i ∈ block J k) (hj : j ∈ block J l) :
    |(k:ℝ)-(l:ℝ)| * spacing J m ≤ |node J i-node J j| := by
  rcases lt_trichotomy k l with hkl | heq | hlk
  · have hk : (k:ℝ) ≤ l := by exact_mod_cast hkl.le
    calc
      |(k:ℝ)-(l:ℝ)| * spacing J m = ((l:ℝ)-(k:ℝ))*spacing J m := by
        rw [abs_of_nonpos (sub_nonpos.mpr hk)]
        ring
      _ ≤ node J i-node J j := node_gap_of_lt hJ hkl hi hj
      _ ≤ |node J i-node J j| := le_abs_self _
  · subst l
    simp
  · have hl : (l:ℝ) ≤ k := by exact_mod_cast hlk.le
    calc
      |(k:ℝ)-(l:ℝ)| * spacing J m = ((k:ℝ)-(l:ℝ))*spacing J m := by
        rw [abs_of_nonneg (sub_nonneg.mpr hl)]
      _ ≤ node J j-node J i := node_gap_of_lt hJ hlk hj hi
      _ ≤ |node J j-node J i| := le_abs_self _
      _ = |node J i-node J j| := abs_sub_comm _ _

/-- The block spacing uses the same dimension constant as the logarithmic-cost proof. -/
theorem spacing_scaled (J m : ℕ) :
    spacing J m = GRWTSK.WeilMultiNodeConstants.spacing m / (J:ℝ)^2 := by
  unfold spacing GRWTSK.WeilMultiNodeConstants.spacing
  rw [div_div]
  congr 1
  ring

theorem massFloor_scaled (J m : ℕ) :
    massFloor J m = 1 / ((4*((m:ℝ)+1))^3*(J:ℝ)^3) := by
  unfold massFloor maxAlpha
  rw [mul_pow, one_div]
  congr 1
  ring

/-- Exact normalization of the factorial interpolation budget for the actual blocks. -/
theorem norm_budget_eq {J : ℕ} (hJ : 1 ≤ J) (m : ℕ) :
    (J:ℝ)*massFloor J m*(m.factorial:ℝ)^2*(spacing J m)^(2*m)/(4:ℝ)^m =
      GRWTSK.WeilMultiNodeConstants.normConstant m / (J:ℝ)^(4*m+2) := by
  have hj : (J:ℝ) ≠ 0 := by exact_mod_cast (show J ≠ 0 by omega)
  have ha : 4*((m:ℝ)+1) ≠ 0 := by positivity
  have h4 : (4:ℝ)^m ≠ 0 := by positivity
  rw [massFloor_scaled, spacing_scaled]
  unfold GRWTSK.WeilMultiNodeConstants.normConstant
  rw [div_pow, ← pow_mul]
  have hp : (J:ℝ)^(4*m+2) = (J:ℝ)^2*(J:ℝ)^(2*(2*m)) := by
    rw [← pow_add]
    congr 1
    omega
  rw [hp]
  field_simp [hj, ha, h4]

/-- Unconditional norm floor for every real monic degree-`m` polynomial on the
actual countable gamma measure. All block cardinality, mass, and separation
estimates are supplied by the source-specific construction above. -/
theorem gamma_polynomial_norm_floor {J m : ℕ} (hJ : 1 ≤ J)
    (P : Polynomial ℝ) (hP : P.Monic) (hdeg : P.natDegree = m) :
    GRWTSK.WeilMultiNodeConstants.normConstant m / (J:ℝ)^(4*m+2) ≤
      ∑' i, weight J i*(P.eval (node J i))^2 := by
  rw [← norm_budget_eq hJ m]
  exact GRWTSK.WeilMultiNodeSeparatedFloor.gamma_norm_floor_of_index_separated_blocks
    hJ P hP hdeg (fun k => block J k) (spacing_pos hJ m)
    (fun k => block_card J k)
    (fun k _i hi => massFloor_le_weight k hi)
    (fun k l _hkl _i hi _j hj => node_separation hJ k l hi hj)

end

end GRWTSK.WeilGammaSeparatedBlocks
