/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.Normed.Module.Basic
import Mathlib.Analysis.Complex.Basic
import Mathlib.LinearAlgebra.Dimension.Finite
import Mathlib.Tactic.Linarith

/-!
# Semiboundedness, radical approximation, and strict local spectral bounds

These are the functional-analytic implications for the centered arithmetic Weil form.
The compact cutoff at each fixed approximant precedes the limit in the approximants.
No continuity of the quadratic form for the `L²` topology is assumed. The inputs to the
second theorem are supplied analytically by a finite-dimensional ground eigenspace
on the larger interval and by the translates of a smaller-interval ground state.
-/

open Filter
open scoped Topology

namespace GRWTSK.NumberTheory.WeilRadicalSemiboundedness

/-- A common lower allowance on the compact test class implies nonnegativity if one can
approximate in energy by radical vectors and pass to compact cutoffs in both scalar forms.
Here `energy` is the squared `L²` norm in the Weil application. -/
theorem nonneg_of_semibounded_dense_radical {E : Type*} [Sub E]
    (Q energy : E → ℝ) (test radical : Set E) (M : ℝ)
    (hfloor : ∀ f ∈ test, -M * energy f ≤ Q f)
    (hpair : ∀ f ∈ test, ∀ r ∈ radical, Q (f - r) = Q f)
    (hdense : ∀ f ∈ test, ∃ r : ℕ → E, (∀ k, r k ∈ radical) ∧
      Tendsto (fun k => energy (f - r k)) atTop (𝓝 0))
    (hcut : ∀ f ∈ test, ∀ r ∈ radical, ∃ z : ℕ → E, (∀ n, z n ∈ test) ∧
      Tendsto (fun n => energy (z n)) atTop (𝓝 (energy (f - r))) ∧
      Tendsto (fun n => Q (z n)) atTop (𝓝 (Q (f - r)))) :
    ∀ f ∈ test, 0 ≤ Q f := by
  intro f hf
  obtain ⟨r, hr, hrLim⟩ := hdense f hf
  have hbound (k : ℕ) : -M * energy (f - r k) ≤ Q f := by
    obtain ⟨z, hz, hzEnergy, hzForm⟩ := hcut f hf (r k) (hr k)
    rw [← hpair f hf (r k) (hr k)]
    exact le_of_tendsto_of_tendsto' (tendsto_const_nhds.mul hzEnergy) hzForm
      (fun n => hfloor (z n) (hz n))
  have hlim : -M * 0 ≤ Q f :=
    le_of_tendsto_of_tendsto' (tendsto_const_nhds.mul hrLim) tendsto_const_nhds hbound
  simpa using hlim

/-- If the bottom were unchanged on enlargement, all the normalized independent
translates would minimize on the larger interval, inside one finite-dimensional space. -/
theorem bottom_lt_of_independent_translates {E : Type*} [NormedAddCommGroup E]
    [NormedSpace ℂ E] (Q : E → ℝ) (ground : Submodule ℂ E) [Module.Finite ℂ ground]
    {largerBottom smallerBottom : ℝ} (hnest : largerBottom ≤ smallerBottom)
    (hground : ∀ f : E, ‖f‖ = 1 → Q f = largerBottom → f ∈ ground)
    (translates : ℕ → E) (hind : LinearIndependent ℂ translates)
    (hnorm : ∀ n, ‖translates n‖ = 1) (hvalue : ∀ n, Q (translates n) = smallerBottom) :
    largerBottom < smallerBottom := by
  apply lt_of_le_of_ne hnest
  intro heq
  have hmem (n : ℕ) : translates n ∈ ground :=
    hground (translates n) (hnorm n) ((hvalue n).trans heq.symm)
  let v : ℕ → ground := fun n => ⟨translates n, hmem n⟩
  have hlin : LinearIndependent ℂ v := LinearIndependent.of_comp ground.subtype hind
  exact Module.Finite.not_linearIndependent_of_infinite v hlin

/-- A nonnegative larger-window bottom, strict nesting and convergence of the
finite-stage bottoms yield a positive floor for every vector on the smaller window. -/
theorem exists_positive_window_floor {E : Type*} (energy : E → ℝ) (q : ℕ → E → ℝ)
    (lower : ℕ → ℝ) {largerBottom smallerBottom : ℝ} (hlarge : 0 ≤ largerBottom)
    (hstrict : largerBottom < smallerBottom) (hconv : Tendsto lower atTop (𝓝 smallerBottom))
    (henergy : ∀ f, 0 ≤ energy f) (hfloor : ∀ J f, lower J * energy f ≤ q J f) :
    ∃ J : ℕ, 1 ≤ J ∧ ∃ μ : ℝ, 0 < μ ∧ ∀ f, μ * energy f ≤ q J f := by
  have hpos : 0 < smallerBottom := lt_of_le_of_lt hlarge hstrict
  have hhalf : smallerBottom / 2 < smallerBottom := by linarith
  have hevent : ∀ᶠ n in atTop, smallerBottom / 2 < lower n := hconv.eventually_const_lt hhalf
  obtain ⟨J, hJ, hlow⟩ := ((eventually_ge_atTop 1).and hevent).exists
  refine ⟨J, hJ, smallerBottom / 2, by linarith, ?_⟩
  intro f
  exact (mul_le_mul_of_nonneg_right hlow.le (henergy f)).trans (hfloor J f)

/-- Strictly nested exact window bottoms have two possible asymptotic profiles when
normalized cutoffs have arbitrarily small energy and a uniform lower bound forces
nonnegativity on every window. The first alternative gives a positive gap at each
finite window, and the second gives arbitrarily negative normalized energies. -/
theorem bottom_profile_dichotomy (bottom : ℕ → ℝ) (hnest : StrictAnti bottom)
    (hsmall : ∀ ε : ℝ, 0 < ε → ∃ n, bottom n < ε)
    (hsemibounded : (∃ m : ℝ, ∀ n, m ≤ bottom n) → ∀ n, 0 ≤ bottom n) :
    ((∀ n, 0 < bottom n) ∧ Tendsto bottom atTop (𝓝 0)) ∨ Tendsto bottom atTop atBot := by
  classical
  by_cases hb : ∃ m : ℝ, ∀ n, m ≤ bottom n
  · have hnonneg := hsemibounded hb
    have hpos (n : ℕ) : 0 < bottom n :=
      (hnonneg (n + 1)).trans_lt (hnest (Nat.lt_succ_self n))
    refine Or.inl ⟨hpos, tendsto_order.mpr ⟨?_, ?_⟩⟩
    · intro a ha
      exact Eventually.of_forall fun n => ha.trans (hpos n)
    · intro b hb0
      obtain ⟨k, hk⟩ := hsmall b hb0
      exact (eventually_ge_atTop k).mono fun _ hn => (hnest.antitone hn).trans_lt hk
  · push Not at hb
    apply Or.inr
    apply tendsto_atBot.mpr
    intro b
    obtain ⟨k, hk⟩ := hb b
    exact (eventually_ge_atTop k).mono fun _ hn => (hnest.antitone hn).trans hk.le

end GRWTSK.NumberTheory.WeilRadicalSemiboundedness
