/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.InnerProductSpace.Calculus
import Mathlib.Analysis.Calculus.ContDiff.Comp

/-!
# Squared-radius calculus in arbitrary real inner product spaces

The mathematical consumer is the radial Mandelbrot construction and its smooth
finite-orbit observables.  The map `(a,b) ↦ (a, ‖b‖²)` has no axis singularity.
We prove regularity, first and second derivatives, and transport of every
iterated Fréchet derivative along linear isometric dimension inclusions.

`ℝ × H` has Lean's product (maximum) norm.  No assertion identifies that norm
with a Hilbert sum norm.  The squared radial coordinate is explicitly `‖b‖²`.
Neither finite dimensionality nor completeness of `H` is assumed.

These are direct local consequences of Mathlib's inner-product calculus and
linear-composition theorems.  They do not assert differentiability of a fractal
set, its membership indicator, or an infinite unweighted Hessian trace.
-/

noncomputable section

namespace GRWTSK.Analysis.RadialCalculus

open scoped RealInnerProductSpace ContDiff

variable {H K F : Type*}
variable [NormedAddCommGroup H] [InnerProductSpace ℝ H]
variable [NormedAddCommGroup K] [InnerProductSpace ℝ K]
variable [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- Axial coordinate and squared transverse radius. -/
def squaredRadialData (p : ℝ × H) : ℝ × ℝ := (p.1, ‖p.2‖ ^ 2)

/-- A smooth radial observable is pulled back through squared radial data. -/
def radialLift (φ : ℝ × ℝ → F) (p : ℝ × H) : F := φ (squaredRadialData p)

/-- Exact first derivative of squared radial data. -/
def squaredRadialDataDeriv (p : ℝ × H) : (ℝ × H) →L[ℝ] (ℝ × ℝ) :=
  (ContinuousLinearMap.fst ℝ ℝ H).prod
    (2 • (innerSL ℝ p.2).comp (ContinuousLinearMap.snd ℝ ℝ H))

@[simp] theorem squaredRadialDataDeriv_apply (p h : ℝ × H) :
    squaredRadialDataDeriv p h = (h.1, 2 * ⟪p.2, h.2⟫) := by
  simp [squaredRadialDataDeriv]

theorem hasFDerivAt_squaredRadialData (p : ℝ × H) :
    HasFDerivAt squaredRadialData (squaredRadialDataDeriv p) p := by
  exact hasFDerivAt_fst.prodMk hasFDerivAt_snd.norm_sq

theorem fderiv_squaredRadialData (p : ℝ × H) :
    fderiv ℝ squaredRadialData p = squaredRadialDataDeriv p :=
  (hasFDerivAt_squaredRadialData p).fderiv

theorem contDiff_squaredRadialData {n : WithTop ℕ∞} :
    ContDiff ℝ n (squaredRadialData (H := H)) :=
  contDiff_fst.prodMk (contDiff_snd.norm_sq ℝ)

theorem analyticAt_squaredRadialData (p : ℝ × H) :
    AnalyticAt ℝ squaredRadialData p :=
  (contDiff_squaredRadialData (n := ω)).contDiffAt.analyticAt

theorem contDiff_radialLift {φ : ℝ × ℝ → F} {n : WithTop ℕ∞}
    (hφ : ContDiff ℝ n φ) : ContDiff ℝ n (radialLift (H := H) φ) :=
  hφ.comp contDiff_squaredRadialData

theorem contDiffAt_radialLift {φ : ℝ × ℝ → F} {n : WithTop ℕ∞} {p : ℝ × H}
    (hφ : ContDiffAt ℝ n φ (squaredRadialData p)) :
    ContDiffAt ℝ n (radialLift (H := H) φ) p :=
  hφ.comp p contDiff_squaredRadialData.contDiffAt

/-- Local regularity is sufficient for the complete higher chain rule. -/
theorem iteratedFDeriv_radialLift_at {φ : ℝ × ℝ → F} {n : WithTop ℕ∞}
    {p : ℝ × H} (hφ : ContDiffAt ℝ n φ (squaredRadialData p))
    (k : ℕ) (hk : (k : WithTop ℕ∞) ≤ n) :
    iteratedFDeriv ℝ k (radialLift (H := H) φ) p =
      (ftaylorSeries ℝ φ (squaredRadialData p)).taylorComp
        (ftaylorSeries ℝ (squaredRadialData (H := H)) p) k :=
  iteratedFDeriv_comp hφ contDiff_squaredRadialData.contDiffAt hk

/-- The complete higher chain rule, represented by Mathlib's Taylor-series
composition.  No derivative order or direction is omitted. -/
theorem iteratedFDeriv_radialLift {φ : ℝ × ℝ → F} {n : WithTop ℕ∞}
    (hφ : ContDiff ℝ n φ) (p : ℝ × H) (k : ℕ) (hk : (k : WithTop ℕ∞) ≤ n) :
    iteratedFDeriv ℝ k (radialLift (H := H) φ) p =
      (ftaylorSeries ℝ φ (squaredRadialData p)).taylorComp
        (ftaylorSeries ℝ (squaredRadialData (H := H)) p) k :=
  iteratedFDeriv_comp hφ.contDiffAt contDiff_squaredRadialData.contDiffAt hk

theorem analyticAt_radialLift {φ : ℝ × ℝ → F} {p : ℝ × H}
    (hφ : AnalyticAt ℝ φ (squaredRadialData p)) :
    AnalyticAt ℝ (radialLift φ) p :=
  hφ.comp (analyticAt_squaredRadialData p)

theorem hasFDerivAt_radialLift {φ : ℝ × ℝ → F} {p : ℝ × H}
    {φ' : (ℝ × ℝ) →L[ℝ] F}
    (hφ : HasFDerivAt φ φ' (squaredRadialData p)) :
    HasFDerivAt (radialLift φ) (φ'.comp (squaredRadialDataDeriv p)) p :=
  hφ.comp p (hasFDerivAt_squaredRadialData p)

theorem fderiv_radialLift_apply {φ : ℝ × ℝ → F} {p : ℝ × H}
    (hφ : DifferentiableAt ℝ φ (squaredRadialData p)) (h : ℝ × H) :
    fderiv ℝ (radialLift φ) p h =
      fderiv ℝ φ (squaredRadialData p) (h.1, 2 * ⟪p.2, h.2⟫) := by
  rw [(hasFDerivAt_radialLift hφ.hasFDerivAt).fderiv]
  simp

/-- On the axis, all first transverse derivatives vanish. -/
theorem fderiv_radialLift_axis {φ : ℝ × ℝ → F} (a : ℝ)
    (hφ : DifferentiableAt ℝ φ (a, 0)) (h : ℝ × H) :
    fderiv ℝ (radialLift φ) (a, (0 : H)) h =
      fderiv ℝ φ (a, 0) (h.1, 0) := by
  simpa [squaredRadialData] using
    fderiv_radialLift_apply (p := (a, (0 : H))) (by simpa [squaredRadialData] using hφ) h

theorem fderiv_radialLift_axis_transverse {φ : ℝ × ℝ → F} (a : ℝ)
    (hφ : DifferentiableAt ℝ φ (a, 0)) (h : H) :
    fderiv ℝ (radialLift φ) (a, (0 : H)) (0, h) = 0 := by
  rw [fderiv_radialLift_axis a hφ]
  exact (fderiv ℝ φ (a, 0)).map_zero

/-- Derivative, in the base point, of the first derivative applied to `h`. -/
def squaredRadialDataSecond (h : ℝ × H) : (ℝ × H) →L[ℝ] (ℝ × ℝ) :=
  (0 : (ℝ × H) →L[ℝ] ℝ).prod
    (2 • (innerSL ℝ h.2).comp (ContinuousLinearMap.snd ℝ ℝ H))

@[simp] theorem squaredRadialDataSecond_apply (h k : ℝ × H) :
    squaredRadialDataSecond h k = (0, 2 * ⟪h.2, k.2⟫) := by
  simp [squaredRadialDataSecond]

theorem hasFDerivAt_squaredRadialDataDeriv_apply (p h : ℝ × H) :
    HasFDerivAt (fun q : ℝ × H => squaredRadialDataDeriv q h)
      (squaredRadialDataSecond h) p := by
  simpa [real_inner_comm] using
    ((squaredRadialDataSecond h).hasFDerivAt (x := p)).const_add (h.1, 0)

/-- Full second-derivative chain rule, including axial/transverse mixed terms. -/
theorem secondFDeriv_radialLift_apply {φ : ℝ × ℝ → F} {p : ℝ × H}
    (hφ : Differentiable ℝ φ)
    {φ'' : (ℝ × ℝ) →L[ℝ] ((ℝ × ℝ) →L[ℝ] F)}
    (hφ' : HasFDerivAt (fderiv ℝ φ) φ'' (squaredRadialData p))
    (h k : ℝ × H) :
    fderiv ℝ (fun q : ℝ × H => fderiv ℝ (radialLift φ) q h) p k =
      φ'' (k.1, 2 * ⟪p.2, k.2⟫) (h.1, 2 * ⟪p.2, h.2⟫) +
      fderiv ℝ φ (squaredRadialData p) (0, 2 * ⟪h.2, k.2⟫) := by
  have heq : (fun q : ℝ × H => fderiv ℝ (radialLift φ) q h) =
      (fun q : ℝ × H => fderiv ℝ φ (squaredRadialData q)
        (squaredRadialDataDeriv q h)) := by
    funext q
    simpa using fderiv_radialLift_apply (hφ (squaredRadialData q)) h
  rw [heq]
  have hd := ((hφ'.comp p (hasFDerivAt_squaredRadialData p)).clm_apply
    (hasFDerivAt_squaredRadialDataDeriv_apply p h)).fderiv
  simpa [Function.comp_def, ContinuousLinearMap.comp_apply, add_comm] using
    congrArg (fun A => A k) hd

/-- A `C²` profile supplies both differentiability premises in the full Hessian
formula; no separately postulated derivative formula is needed. -/
theorem secondFDeriv_radialLift_of_contDiff {φ : ℝ × ℝ → F}
    (hφ : ContDiff ℝ 2 φ) (p h k : ℝ × H) :
    fderiv ℝ (fun q : ℝ × H => fderiv ℝ (radialLift φ) q h) p k =
      fderiv ℝ (fderiv ℝ φ) (squaredRadialData p)
        (k.1, 2 * ⟪p.2, k.2⟫) (h.1, 2 * ⟪p.2, h.2⟫) +
      fderiv ℝ φ (squaredRadialData p) (0, 2 * ⟪h.2, k.2⟫) := by
  have hφ₁ : ContDiff ℝ 1 (fderiv ℝ φ) := hφ.fderiv_right (by norm_num)
  exact secondFDeriv_radialLift_apply (hφ.differentiable (by norm_num))
    (hφ₁.differentiable_one _).hasFDerivAt h k

private theorem map_vertical (L : (ℝ × ℝ) →L[ℝ] F) (t : ℝ) :
    L (0, t) = t • L (0, 1) := by
  simpa using L.map_smul t ((0 : ℝ), (1 : ℝ))

/-- Scalar transverse Hessian in squared-radius coordinates.  This identifies
the actual second derivative with the form used for finite and weighted traces. -/
theorem secondFDeriv_radialLift_transverse {φ : ℝ × ℝ → ℝ} {p : ℝ × H}
    (hφ : Differentiable ℝ φ)
    {φ'' : (ℝ × ℝ) →L[ℝ] ((ℝ × ℝ) →L[ℝ] ℝ)}
    (hφ' : HasFDerivAt (fderiv ℝ φ) φ'' (squaredRadialData p)) (h k : H) :
    fderiv ℝ (fun q : ℝ × H => fderiv ℝ (radialLift φ) q (0, h)) p (0, k) =
      2 * fderiv ℝ φ (squaredRadialData p) (0, 1) * ⟪h, k⟫ +
      4 * φ'' (0, 1) (0, 1) * ⟪p.2, h⟫ * ⟪p.2, k⟫ := by
  rw [secondFDeriv_radialLift_apply hφ hφ']
  change φ'' (0, 2 * ⟪p.2, k⟫) (0, 2 * ⟪p.2, h⟫) +
    fderiv ℝ φ (squaredRadialData p) (0, 2 * ⟪h, k⟫) = _
  rw [map_vertical φ'' (2 * ⟪p.2, k⟫)]
  simp only [smul_apply, smul_eq_mul]
  rw [map_vertical (φ'' (0, 1)) (2 * ⟪p.2, h⟫),
    map_vertical (fderiv ℝ φ (squaredRadialData p)) (2 * ⟪h, k⟫)]
  simp only [smul_eq_mul]
  ring

theorem secondFDeriv_radialLift_transverse_of_contDiff {φ : ℝ × ℝ → ℝ}
    (hφ : ContDiff ℝ 2 φ) (p : ℝ × H) (h k : H) :
    fderiv ℝ (fun q : ℝ × H => fderiv ℝ (radialLift φ) q (0, h)) p (0, k) =
      2 * fderiv ℝ φ (squaredRadialData p) (0, 1) * ⟪h, k⟫ +
      4 * fderiv ℝ (fderiv ℝ φ) (squaredRadialData p) (0, 1) (0, 1) *
        ⟪p.2, h⟫ * ⟪p.2, k⟫ := by
  have hφ₁ : ContDiff ℝ 1 (fderiv ℝ φ) := hφ.fderiv_right (by norm_num)
  exact secondFDeriv_radialLift_transverse (hφ.differentiable (by norm_num))
    (hφ₁.differentiable_one _).hasFDerivAt h k

/-- The entire transverse Hessian on the axis, with no radial division. -/
theorem secondFDeriv_radialLift_axis_transverse {φ : ℝ × ℝ → F} (a : ℝ)
    (hφ : Differentiable ℝ φ)
    {φ'' : (ℝ × ℝ) →L[ℝ] ((ℝ × ℝ) →L[ℝ] F)}
    (hφ' : HasFDerivAt (fderiv ℝ φ) φ'' (a, 0)) (h k : H) :
    fderiv ℝ (fun q : ℝ × H => fderiv ℝ (radialLift φ) q (0, h))
      (a, (0 : H)) (0, k) =
      fderiv ℝ φ (a, 0) (0, 2 * ⟪h, k⟫) := by
  simpa [squaredRadialData, show ((0 : ℝ), (0 : ℝ)) = (0 : ℝ × ℝ) from rfl] using
    secondFDeriv_radialLift_apply (p := (a, (0 : H))) hφ
      (by simpa [squaredRadialData] using hφ') (0, h) (0, k)

/-- Add dimensions by a linear isometry, preserving the axial coordinate. -/
def dimensionInclusion (j : H →ₗᵢ[ℝ] K) : (ℝ × H) →L[ℝ] (ℝ × K) :=
  (ContinuousLinearMap.fst ℝ ℝ H).prod
    (j.toContinuousLinearMap.comp (ContinuousLinearMap.snd ℝ ℝ H))

@[simp] theorem dimensionInclusion_apply (j : H →ₗᵢ[ℝ] K) (p : ℝ × H) :
    dimensionInclusion j p = (p.1, j p.2) := rfl

@[simp] theorem squaredRadialData_dimensionInclusion (j : H →ₗᵢ[ℝ] K) (p : ℝ × H) :
    squaredRadialData (dimensionInclusion j p) = squaredRadialData p := by
  simp [squaredRadialData]

omit [NormedAddCommGroup F] [NormedSpace ℝ F] in
@[simp] theorem radialLift_dimensionInclusion (j : H →ₗᵢ[ℝ] K)
    (φ : ℝ × ℝ → F) (p : ℝ × H) :
    radialLift φ (dimensionInclusion j p) = radialLift φ p := by
  simp only [radialLift, squaredRadialData_dimensionInclusion]

/-- Every mixed derivative, to any available order, commutes with isometric
dimension inclusion.  This is a theorem about all direction tuples. -/
theorem iteratedFDeriv_radialLift_dimensionInclusion
    (j : H →ₗᵢ[ℝ] K) {φ : ℝ × ℝ → F} {n : WithTop ℕ∞}
    (hφ : ContDiff ℝ n φ) (p : ℝ × H) (k : ℕ) (hk : (k : WithTop ℕ∞) ≤ n)
    (v : Fin k → ℝ × H) :
    iteratedFDeriv ℝ k (radialLift (H := H) φ) p v =
      iteratedFDeriv ℝ k (radialLift (H := K) φ) (dimensionInclusion j p)
        (fun i => dimensionInclusion j (v i)) := by
  have heq : radialLift (H := K) φ ∘ dimensionInclusion j =
      radialLift (H := H) φ := by
    funext q
    exact radialLift_dimensionInclusion j φ q
  have h := congrArg (fun A => A v)
    ((dimensionInclusion j).iteratedFDeriv_comp_right
      (contDiff_radialLift hφ) p hk)
  simpa only [heq, ContinuousMultilinearMap.compContinuousLinearMap_apply] using h

/-- Reflection symmetry forces every available odd transverse jet to vanish
on the axis.  This holds for arbitrary tuples of transverse directions. -/
theorem iteratedFDeriv_radialLift_axis_odd {φ : ℝ × ℝ → F}
    {n : WithTop ℕ∞} (hφ : ContDiff ℝ n φ) (a : ℝ) (k : ℕ)
    (hk : (k : WithTop ℕ∞) ≤ n) (hodd : Odd k) (v : Fin k → H) :
    iteratedFDeriv ℝ k (radialLift (H := H) φ) (a, (0 : H))
      (fun i => (0, v i)) = 0 := by
  let A := iteratedFDeriv ℝ k (radialLift (H := H) φ) (a, (0 : H))
  have ht : A (fun i => (0, v i)) = A (fun i => (0, -v i)) := by
    simpa [A] using iteratedFDeriv_radialLift_dimensionInclusion
      (LinearIsometryEquiv.neg ℝ : H ≃ₗᵢ[ℝ] H).toLinearIsometry
      hφ (a, 0) k hk (fun i => (0, v i))
  have hn : A (fun i => (0, -v i)) = -A (fun i => (0, v i)) := by
    simpa [hodd.neg_one_pow] using
      A.map_smul_univ (fun _ : Fin k => (-1 : ℝ)) (fun i => (0, v i))
  have hz : (2 : ℝ) • A (fun i => (0, v i)) = 0 := by
    rw [two_smul]
    calc
      A (fun i => (0, v i)) + A (fun i => (0, v i)) =
          A (fun i => (0, v i)) + -A (fun i => (0, v i)) :=
        congrArg (fun x => A (fun i => (0, v i)) + x) (ht.trans hn)
      _ = 0 := add_neg_cancel _
  exact (smul_eq_zero.mp hz).resolve_left (by norm_num)

section Retraction

variable {E G : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedAddCommGroup G] [NormedSpace ℝ G]

/-- A differentiable recovery map recovers every first derivative of its lift.
The differentiability hypotheses are essential for applying this to a boundary
encoding; a merely continuous section does not supply them. -/
theorem derivative_leftInverse {L : E → G} {P : G → E}
    (hPL : Function.LeftInverse P L) {x : E}
    {L' : E →L[ℝ] G} {P' : G →L[ℝ] E}
    (hL : HasFDerivAt L L' x) (hP : HasFDerivAt P P' (L x)) :
    P'.comp L' = ContinuousLinearMap.id ℝ E := by
  have hfun : P ∘ L = id := funext hPL
  have hcomp := hP.comp x hL
  rw [hfun] at hcomp
  exact hcomp.unique (hasFDerivAt_id x)

theorem derivative_leftInverse_injective {L : E → G} {P : G → E}
    (hPL : Function.LeftInverse P L) {x : E}
    {L' : E →L[ℝ] G} {P' : G →L[ℝ] E}
    (hL : HasFDerivAt L L' x) (hP : HasFDerivAt P P' (L x)) :
    Function.Injective L' := by
  have hid := derivative_leftInverse hPL hL hP
  have hrec : Function.LeftInverse P' L' := by
    intro v
    exact congrArg (fun A : E →L[ℝ] E => A v) hid
  exact hrec.injective

end Retraction

end GRWTSK.Analysis.RadialCalculus
