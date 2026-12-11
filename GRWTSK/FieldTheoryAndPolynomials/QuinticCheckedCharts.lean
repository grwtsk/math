/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticBitDecoder
import GRWTSK.FieldTheoryAndPolynomials.QuinticConditionCheck

/-! # A rationally certified angular error for the returned two-pass value -/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticCheckedCharts
open QuinticFractionProgram QuinticKernelOrbit QuinticComposite QuinticNamedCenter
open QuinticRationalDisk QuinticFiniteDecoder QuinticConditionCheck CenteredQuintic QuinticRadialRecovery
open GRWTSK.FunctionsOfAComplexVariable.AngularRecovery

/-- Both rational comparisons in the chart test imply the real margin inequality.
    The returned error numerator can use the rational lower bound D-L on the margin. -/
theorem certified (d : Data) (S t : Fraction) (conditioning p n : ℕ) (M eps : ℚ) (r u : ℂ)
    (hn : 0<n) (hS : 0≤read S) (hsz : (read S:ℝ)≤2^conditioning.size)
    (hR : 0≤d.R) (hrz : (d.R:ℝ)≤2^conditioning.size) (ht : read t ≠ 0)
    (hu : ‖u‖=1) (htR : |(read t:ℝ)|≤d.R) (hM : 0≤M)
    (hr : value (lift d.coeff) r=0) (hin : ‖r-denote d.center‖≤read S)
    (hball : ‖denote d.center‖+read S+d.R≤M) (hK : (valueLip d.coeff M:ℝ)≤2^conditioning.size)
    (hy : ‖denote d.reading-value (lift d.coeff) (r+(read t:ℂ)*u)‖ ≤ eps)
    (seedCheck : accepts d.coeff d.center (read S) n conditioning.size=true) :
    let c := refine d.coeff d.center (read S) conditioning.size (p+2*conditioning.size+2)
    let μ := lower d.coeff c n-upper d.coeff c d.R n
    let E := (1/2:ℚ)^p + eps/μ
    let out := QuinticBitDecoder.execute d S t conditioning.size p hS hsz hR hrz
    accepts d.coeff c d.R n conditioning.size=true →
    E < |read t| →
    angularDist (denote ⟨read out.1.1,read out.1.2⟩) u ≤ Real.arcsin ((E:ℝ)/|(read t:ℝ)|) ∧
    out.2 ≤ QuinticBitDecoder.constant*(Hdata d S t+conditioning.size+p+1)^3 := by
  intro c μ E out chartCheck small
  obtain ⟨sm,_,sq⟩ := accepts_sound d.coeff d.center (read S) hS n _ hn seedCheck
  obtain ⟨_,cm,cq⟩ := accepts_sound d.coeff c d.R hR n _ hn chartCheck
  obtain ⟨_,hμ⟩ := of_decide_eq_true chartCheck
  have hμq : 0<μ := lt_of_lt_of_le (by positivity : 0<(1/2:ℚ)^conditioning.size) hμ
  have hμr : 0<(μ:ℝ) := by exact_mod_cast hμq
  let m := ‖linearCoefficient (lift d.coeff) (denote c)‖-nonlinearBound (lift d.coeff) (denote c) d.R
  have leM : (μ:ℝ)≤m := by
    dsimp [μ,m]
    rw [Rat.cast_sub]
    exact sub_le_sub (lower_valid _ _ _ hn) (upper_valid _ _ _ hR _ hn)
  have hε : 0≤(eps:ℝ) := (norm_nonneg _).trans hy
  have eLe : (1/2:ℝ)^p+(eps:ℝ)/m ≤ (E:ℝ) := by
    dsimp only [E]
    push_cast
    exact add_le_add le_rfl (div_le_div_of_nonneg_left hε hμr leM)
  have hsmall : (E:ℝ) < |(read t:ℝ)| := by exact_mod_cast small
  obtain ⟨ang,cost⟩ := QuinticBitDecoder.certified d S t conditioning p M r u eps hS hsz hR hrz ht hu htR hM
    hr hin sm sq hball hK hy cm cq (eLe.trans_lt hsmall)
  exact ⟨ang.trans (Real.arcsin_le_arcsin (div_le_div_of_nonneg_right eLe (abs_nonneg _))),cost⟩

end GRWTSK.FieldTheoryAndPolynomials.QuinticCheckedCharts
