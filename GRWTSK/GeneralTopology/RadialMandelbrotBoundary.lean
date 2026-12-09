/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.GeneralTopology.RadialHilbertSphere
import GRWTSK.DynamicalSystemsAndErgodicTheory.RadialBoundaryDynamics
import Mathlib.Analysis.InnerProductSpace.ProdL2
import Mathlib.Topology.Connected.Clopen
import Mathlib.Topology.Order.IntermediateValue

/-!
# A concrete universal boundary host in an axial Mandelbrot body

The bounded critical-orbit set is closed. Two certified parameters on the
positive imaginary axis supply a frontier point with positive imaginary part.
A local radial section puts its entire sphere slice in the axial frontier.
The explicit Hilbert-cube cap then gives a boundary embedding of every separable
metric space into a single, actual Hilbert-space axial Mandelbrot body.

Unlike the report's named cardioid parameter, the radius here is obtained
existentially in `[12/13,1]` from connectedness and exact orbit certificates.
-/

noncomputable section

open Set Topology TopologicalSpace Filter
open scoped Topology ENNReal
open GRWTSK.Radial.Axial GRWTSK.Radial.BoundaryDynamics

namespace GRWTSK.Topology.RadialMandelbrotBoundary

/-- The ordinary quadratic Mandelbrot set, defined by actual bounded critical orbits. -/
def mandelbrot : Set ℂ := {c | ComplexBounded c}

theorem continuous_complexOrbit (n : ℕ) : Continuous (fun c : ℂ => complexOrbit c n) := by
  induction n with
  | zero => exact continuous_const
  | succ n ih => simpa only [complexOrbit] using! (ih.pow 2).add continuous_id

theorem continuous_ofRealPair :
    Continuous (fun p : ℝ × ℝ => ofRealPair p.1 p.2) := by
  have h : Continuous (fun p : ℝ × ℝ => (p.1 : ℂ) + (p.2 : ℂ) * Complex.I) :=
    (Complex.continuous_ofReal.comp continuous_fst).add
      ((Complex.continuous_ofReal.comp continuous_snd).mul continuous_const)
  convert h using 1
  funext p
  apply Complex.ext <;> simp [ofRealPair]

/-- A parameter outside the radius-two disk forces its critical orbit to grow. -/
theorem parameter_escape_growth {c : ℂ} (hc : 2 < ‖c‖) (k : ℕ) :
    ‖c‖ + k * (‖c‖ - 2) ≤ ‖complexOrbit c (k + 1)‖ := by
  induction k with
  | zero => simp [complexOrbit]
  | succ k ih =>
    have hd : 0 ≤ ‖c‖ - 2 := by linarith
    have hr : ‖c‖ ≤ ‖complexOrbit c (k + 1)‖ :=
      (le_add_of_nonneg_right (mul_nonneg (Nat.cast_nonneg k) hd)).trans ih
    have hg := quadratic_norm_lower (complexOrbit c (k + 1)) c
    have hp := mul_nonneg
      (show 0 ≤ ‖complexOrbit c (k + 1)‖ - 1 by linarith)
      (show 0 ≤ ‖complexOrbit c (k + 1)‖ - 2 by linarith)
    have hstep : ‖complexOrbit c (k + 1)‖ + (‖c‖ - 2) ≤
        ‖complexOrbit c (k + 1) ^ 2 + c‖ := by nlinarith
    calc
      _ = (‖c‖ + (k : ℝ) * (‖c‖ - 2)) + (‖c‖ - 2) := by push_cast; ring
      _ ≤ ‖complexOrbit c (k + 1)‖ + (‖c‖ - 2) := by linarith
      _ ≤ ‖complexOrbit c ((k + 1) + 1)‖ := by
        simpa only [complexOrbit] using! hstep

theorem norm_le_two_of_mem_mandelbrot {c : ℂ} (hc : c ∈ mandelbrot) : ‖c‖ ≤ 2 := by
  by_contra hn
  have hpos : 0 < ‖c‖ - 2 := by linarith
  obtain ⟨C, hC⟩ := (complexBounded_iff_norm_bounded c).mp hc
  obtain ⟨k, hk⟩ := exists_nat_gt ((C - ‖c‖) / (‖c‖ - 2))
  have hk' := (div_lt_iff₀ hpos).mp hk
  have hg := parameter_escape_growth (by linarith : 2 < ‖c‖) k
  have hb := hC (k + 1)
  linarith

/-- The exact escape-radius characterization uses every iterate. -/
theorem mem_mandelbrot_iff_orbit_norm_le_two (c : ℂ) :
    c ∈ mandelbrot ↔ ∀ n : ℕ, ‖complexOrbit c n‖ ≤ 2 := by
  constructor
  · intro hc n
    by_contra hn
    exact not_complexBounded_of_escape c n (norm_le_two_of_mem_mandelbrot hc)
      (by linarith) hc
  · intro hc
    exact (complexBounded_iff_norm_bounded c).mpr ⟨2, hc⟩

theorem isClosed_mandelbrot : IsClosed mandelbrot := by
  have heq : mandelbrot = ⋂ n : ℕ, {c : ℂ | ‖complexOrbit c n‖ ≤ 2} := by
    ext c
    simp only [mem_mandelbrot_iff_orbit_norm_le_two, mem_iInter, mem_ofPred_eq]
  rw [heq]
  exact isClosed_iInter (fun n => isClosed_le (continuous_complexOrbit n).norm continuous_const)

/-- Connectedness supplies a strictly positive imaginary-axis frontier point. -/
theorem exists_positive_imaginary_frontier :
    ∃ r : ℝ, 12 / 13 ≤ r ∧ r ≤ 1 ∧ ofRealPair 0 r ∈ frontier mandelbrot := by
  let J := Icc (12 / 13 : ℝ) 1
  let : PreconnectedSpace J := Subtype.preconnectedSpace isPreconnected_Icc
  let f : J → ℂ := fun r => ofRealPair 0 r
  have hf : Continuous f := by
    exact continuous_ofRealPair.comp (continuous_const.prodMk continuous_subtype_val)
  have h1 : f ⟨1, by norm_num [J]⟩ ∈ mandelbrot := by
    change ComplexBounded (ofRealPair 0 1)
    convert imaginary_unit_bounded using 1
    rfl
  have h0 : f ⟨12 / 13, by norm_num [J]⟩ ∉ mandelbrot :=
    rational_imaginary_not_bounded
  have hne : f ⁻¹' mandelbrot ≠ univ := by
    intro h
    apply h0
    change (⟨12 / 13, by norm_num [J]⟩ : J) ∈ f ⁻¹' mandelbrot
    rw [h]
    exact mem_univ _
  obtain ⟨r, hr⟩ := (nonempty_frontier_iff (s := f ⁻¹' mandelbrot)).mpr
    ⟨⟨⟨1, by norm_num [J]⟩, h1⟩, hne⟩
  exact ⟨r, r.property.1, r.property.2, hf.frontier_preimage_subset mandelbrot hr⟩

section Axial

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]

/-- The actual bounded-orbit axial body. -/
def axialMandelbrot : Set (ℝ × H) := {p | EnergyBounded p}

theorem axialMandelbrot_eq_preimage :
    axialMandelbrot (H := H) = (fun p : ℝ × H => ofRealPair p.1 ‖p.2‖) ⁻¹' mandelbrot := by
  ext p
  exact energyBounded_iff_complexBounded p.1 p.2

omit [InnerProductSpace ℝ H] in
theorem continuous_axialParameter :
    Continuous (fun p : ℝ × H => ofRealPair p.1 ‖p.2‖) := by
  exact continuous_ofRealPair.comp (continuous_fst.prodMk continuous_snd.norm)

theorem isClosed_axialMandelbrot : IsClosed (axialMandelbrot (H := H)) := by
  rw [axialMandelbrot_eq_preimage]
  exact isClosed_mandelbrot.preimage continuous_axialParameter

/-- A local radial section transfers every positive-radius complex boundary
point to the full sphere slice of the axial body. -/
theorem sphere_slice_mem_frontier {a r : ℝ} (hr : 0 < r)
    (hc : ofRealPair a r ∈ frontier mandelbrot) {v : H} (hv : ‖v‖ = r) :
    (a, v) ∈ frontier (axialMandelbrot (H := H)) := by
  have hcmem : ofRealPair a r ∈ mandelbrot :=
    isClosed_mandelbrot.closure_subset hc.1
  have hxmem : (a, v) ∈ axialMandelbrot (H := H) := by
    rw [axialMandelbrot_eq_preimage]
    simpa only [mem_preimage, hv] using hcmem
  apply (mem_frontier_iff_notMem_interior hxmem).mpr
  intro hi
  let s : ℂ → ℝ × H := fun z => (z.re, (z.im / r) • v)
  have hs : Continuous s :=
    Complex.continuous_re.prodMk ((Complex.continuous_im.div_const r).smul continuous_const)
  have hsc : s (ofRealPair a r) = (a, v) := by simp [s, ofRealPair, hr.ne']
  have ht : Tendsto s (𝓝 (ofRealPair a r)) (𝓝 (a, v)) := by
    simpa only [hsc] using hs.tendsto (ofRealPair a r)
  have hevent : ∀ᶠ z in 𝓝 (ofRealPair a r), s z ∈ axialMandelbrot (H := H) :=
    ht (mem_interior_iff_mem_nhds.mp hi)
  have hpos : ∀ᶠ z in 𝓝 (ofRealPair a r), 0 < z.im :=
    (isOpen_lt continuous_const Complex.continuous_im).mem_nhds hr
  have hm : mandelbrot ∈ 𝓝 (ofRealPair a r) := by
    filter_upwards [hevent, hpos] with z hz hzpos
    have hn : ‖(s z).2‖ = z.im := by
      change ‖(z.im / r) • v‖ = z.im
      rw [norm_smul, Real.norm_eq_abs, abs_of_pos (div_pos hzpos hr), hv]
      exact div_mul_cancel₀ z.im hr.ne'
    rw [axialMandelbrot_eq_preimage] at hz
    change ofRealPair z.re ‖(s z).2‖ ∈ mandelbrot at hz
    rw [hn] at hz
    exact hz
  exact hc.2 (mem_interior_iff_mem_nhds.mpr hm)

/-- Away from the transverse axis, the axial frontier is exactly the inverse
image of the ordinary complex frontier. -/
theorem mem_frontier_axial_iff_of_pos {p : ℝ × H} (hp : 0 < ‖p.2‖) :
    p ∈ frontier (axialMandelbrot (H := H)) ↔
      ofRealPair p.1 ‖p.2‖ ∈ frontier mandelbrot := by
  constructor
  · intro h
    rw [axialMandelbrot_eq_preimage] at h
    exact continuous_axialParameter.frontier_preimage_subset mandelbrot h
  · intro h
    exact sphere_slice_mem_frontier hp h rfl

end Axial

open GRWTSK.Topology.RadialHilbertSphere

/-- A genuine real Hilbert space, with the L² product norm. -/
abbrev BoundaryHilbert := WithLp 2 (ℝ × RealL2)

/-- The explicit cube cap interpreted in the actual Hilbert norm. -/
def hilbertCubeCap (q : HilbertCube) : BoundaryHilbert := WithLp.toLp 2 (cubeCap q)

theorem continuous_hilbertCubeCap : Continuous hilbertCubeCap :=
  (WithLp.prod_continuous_toLp 2 ℝ RealL2).comp continuous_cubeCap

theorem isEmbedding_hilbertCubeCap : IsEmbedding hilbertCubeCap :=
  (WithLp.homeomorphProd 2 ℝ RealL2).symm.isEmbedding.comp isEmbedding_cubeCap

@[simp] theorem norm_hilbertCubeCap (q : HilbertCube) : ‖hilbertCubeCap q‖ = 1 := by
  have hs := WithLp.prod_norm_sq_eq_of_L2 (hilbertCubeCap q)
  have he := cubeCap_mem_energySphere q
  change (cubeCap q).1 ^ 2 + ‖(cubeCap q).2‖ ^ 2 = 1 at he
  have he' : ‖hilbertCubeCap q‖ ^ 2 = 1 := by
    simp only [hilbertCubeCap, WithLp.toLp_fst, WithLp.toLp_snd,
      Real.norm_eq_abs, sq_abs] at hs
    exact hs.trans he
  nlinarith [norm_nonneg (hilbertCubeCap q)]

/-- The actual fixed-radius cube slice in the axial parameter space. -/
def cubeBoundaryHost (r : ℝ) (q : HilbertCube) : ℝ × BoundaryHilbert :=
  (0, r • hilbertCubeCap q)

theorem continuous_cubeBoundaryHost (r : ℝ) : Continuous (cubeBoundaryHost r) :=
  continuous_const.prodMk (continuous_hilbertCubeCap.const_smul r)

theorem injective_cubeBoundaryHost {r : ℝ} (hr : r ≠ 0) :
    Function.Injective (cubeBoundaryHost r) := by
  intro q t h
  apply isEmbedding_hilbertCubeCap.injective
  exact smul_right_injective _ hr (congrArg Prod.snd h)

theorem isEmbedding_cubeBoundaryHost {r : ℝ} (hr : r ≠ 0) :
    IsEmbedding (cubeBoundaryHost r) :=
  ((continuous_cubeBoundaryHost r).isClosedEmbedding (injective_cubeBoundaryHost hr)).isEmbedding

theorem cubeBoundaryHost_mem_frontier {r : ℝ} (hr : 0 < r)
    (hc : ofRealPair 0 r ∈ frontier mandelbrot) (q : HilbertCube) :
    cubeBoundaryHost r q ∈ frontier (axialMandelbrot (H := BoundaryHilbert)) := by
  apply sphere_slice_mem_frontier hr hc
  simp only [norm_smul, norm_hilbertCubeCap, mul_one, Real.norm_eq_abs, abs_of_pos hr]

/-- The explicit cube host with its proved frontier membership in the codomain. -/
def cubeFrontierEmbedding {r : ℝ} (hr : 0 < r)
    (hc : ofRealPair 0 r ∈ frontier mandelbrot) (q : HilbertCube) :
    frontier (axialMandelbrot (H := BoundaryHilbert)) :=
  ⟨cubeBoundaryHost r q, cubeBoundaryHost_mem_frontier hr hc q⟩

theorem continuous_cubeFrontierEmbedding {r : ℝ} (hr : 0 < r)
    (hc : ofRealPair 0 r ∈ frontier mandelbrot) :
    Continuous (cubeFrontierEmbedding hr hc) :=
  (continuous_cubeBoundaryHost r).subtype_mk _

theorem isEmbedding_cubeFrontierEmbedding {r : ℝ} (hr : 0 < r)
    (hc : ofRealPair 0 r ∈ frontier mandelbrot) :
    IsEmbedding (cubeFrontierEmbedding hr hc) := by
  have hinj : Function.Injective (cubeFrontierEmbedding hr hc) := by
    intro q t h
    exact injective_cubeBoundaryHost hr.ne' (congrArg Subtype.val h)
  exact ((continuous_cubeFrontierEmbedding hr hc).isClosedEmbedding hinj).isEmbedding

/-- A single actual axial Hilbert-space Mandelbrot boundary contains a
topological copy of every separable metric space. -/
theorem exists_embedding_to_axialMandelbrot_frontier (X : Type*)
    [MetricSpace X] [SeparableSpace X] :
    ∃ F : X → frontier (axialMandelbrot (H := BoundaryHilbert)), IsEmbedding F := by
  obtain ⟨r, hrlo, _, hrboundary⟩ := exists_positive_imaginary_frontier
  have hr : 0 < r := by linarith
  obtain ⟨f, hf⟩ := Metric.PiNatEmbed.exists_embedding_to_hilbert_cube (X := X)
  exact ⟨cubeFrontierEmbedding hr hrboundary ∘ f,
    (isEmbedding_cubeFrontierEmbedding hr hrboundary).comp hf⟩

end GRWTSK.Topology.RadialMandelbrotBoundary
