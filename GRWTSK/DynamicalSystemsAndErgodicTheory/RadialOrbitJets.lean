/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.DynamicalSystemsAndErgodicTheory.AxialQuadratic
import GRWTSK.FunctionalAnalysis.RadialCalculus

/-!
# All-order differential compatibility of the axial orbit

This is the analytic return from the exact algebraic orbit representation to
the report's all-dimension differential claim.  Each finite iterate is smooth
and analytic. Every iterated Fréchet derivative commutes with an isometric
inclusion, on every tuple of directions.  No infinite-iteration derivative
limit or boundary derivative is inferred.
-/

noncomputable section

namespace GRWTSK.Radial.OrbitJets

open GRWTSK.Radial.Axial GRWTSK.Analysis.RadialCalculus
open scoped ContDiff

variable {H K : Type*}
variable [NormedAddCommGroup H] [InnerProductSpace ℝ H]
variable [NormedAddCommGroup K] [InnerProductSpace ℝ K]

theorem contDiff_quadratic {n : WithTop ℕ∞} :
    ContDiff ℝ n (quadratic (H := H)) := by
  exact ((contDiff_fst.pow 2).sub (contDiff_snd.norm_sq ℝ)).prodMk
    ((contDiff_const.mul contDiff_fst).smul contDiff_snd)

theorem contDiff_orbit {n : WithTop ℕ∞} (m : ℕ) :
    ContDiff ℝ n (fun c : State H => orbit c m) := by
  induction m with
  | zero => simpa only [orbit] using
      (contDiff_const : ContDiff ℝ n (fun _ : State H => ((0 : ℝ), (0 : H))))
  | succ m ih =>
      simpa only [orbit, Function.comp_apply, id_eq] using!
        (contDiff_quadratic.comp ih).add contDiff_id

theorem analyticAt_orbit (m : ℕ) (c : State H) :
    AnalyticAt ℝ (fun c : State H => orbit c m) c :=
  (contDiff_orbit (n := ω) m).contDiffAt.analyticAt

theorem contDiff_profile {n : WithTop ℕ∞} (m : ℕ) :
    ContDiff ℝ n (fun p : ℝ × ℝ => profile p.1 p.2 m) := by
  induction m with
  | zero => simpa only [profile] using
      (contDiff_const : ContDiff ℝ n (fun _ : ℝ × ℝ => ((0 : ℝ), (0 : ℝ))))
  | succ m ih =>
      exact (((ih.fst.pow 2).sub (contDiff_snd.mul (ih.snd.pow 2))).add contDiff_fst).prodMk
        (((contDiff_const.mul ih.fst).mul ih.snd).add contDiff_const)

theorem analyticAt_profile (m : ℕ) (p : ℝ × ℝ) :
    AnalyticAt ℝ (fun p : ℝ × ℝ => profile p.1 p.2 m) p :=
  (contDiff_profile (n := ω) m).contDiffAt.analyticAt

/-- All mixed orbit derivatives commute with isometric dimension inclusion. -/
theorem iteratedFDeriv_orbit_dimensionInclusion (J : H →ₗᵢ[ℝ] K)
    (m k : ℕ) (c : State H) (v : Fin k → State H) :
    iteratedFDeriv ℝ k (fun d : State K => orbit d m) (dimensionInclusion J c)
      (fun i => dimensionInclusion J (v i)) =
      dimensionInclusion J (iteratedFDeriv ℝ k (fun d : State H => orbit d m) c v) := by
  let j := dimensionInclusion J
  have heq : (fun d : State K => orbit d m) ∘ j =
      j ∘ (fun d : State H => orbit d m) := by
    funext d
    exact orbit_lift J d m
  have hr := congrArg (fun A => A v)
    (j.iteratedFDeriv_comp_right (contDiff_orbit (n := ⊤) (H := K) m) c
      (show (k : WithTop ℕ∞) ≤ ⊤ from le_top))
  have hl := congrArg (fun A => A v)
    (j.iteratedFDeriv_comp_left (x := c) (contDiff_orbit (n := ⊤) (H := H) m).contDiffAt
      (show (k : WithTop ℕ∞) ≤ ⊤ from le_top))
  rw [heq] at hr
  simpa only [ContinuousMultilinearMap.compContinuousLinearMap_apply,
    ContinuousLinearMap.compContinuousMultilinearMap_coe, Function.comp_apply, j]
      using! hr.symm.trans hl

/-- The exact polynomial representation is also an equality of every derivative
tensor.  This connects scalar-profile differentiation back to the original orbit. -/
theorem iteratedFDeriv_orbit_eq_profiles (m k : ℕ) (c : State H) :
    iteratedFDeriv ℝ k (fun d : State H => orbit d m) c =
      iteratedFDeriv ℝ k
        (fun d : State H => realize (profile d.1 (‖d.2‖ ^ 2) m) d.2) c := by
  congr 1
  funext d
  exact orbit_eq_profile d.1 d.2 m

end GRWTSK.Radial.OrbitJets
