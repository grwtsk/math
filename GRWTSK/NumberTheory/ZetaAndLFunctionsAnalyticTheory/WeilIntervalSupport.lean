/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.MeasureTheory.Function.ConvergenceInMeasure
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Topology.Sequences
import Mathlib.Tactic.Linarith

/-!
# Closed physical interval support and varying-window limits

The ambient space is complex Lebesgue L² on the real line. Support means
vanishing almost everywhere outside the specified set, so zero extensions and
interval functions can be compared in one physical Hilbert space. The varying
endpoint theorem supplies the support step in the interval operator convergence
argument for issue 1864. It assumes norm convergence of the vectors and ordinary
convergence of the endpoints, not convergence of interval projections in norm.

These declarations do not construct a closed gamma form or its resolvent.
-/

open MeasureTheory Filter Set
open scoped Topology

namespace GRWTSK.NumberTheory.WeilIntervalSupport

noncomputable abbrev PhysicalL2 := Lp ℂ 2 (volume : Measure ℝ)

/-- Physical support of an L² equivalence class, expressed almost everywhere. -/
def SupportedOn (s : Set ℝ) (f : PhysicalL2) : Prop :=
  ∀ᵐ x : ℝ, x ∉ s → f x = 0

/-- The actual supported physical classes form a complex linear subspace. -/
def supportedSubmodule (s : Set ℝ) : Submodule ℂ PhysicalL2 where
  carrier := SupportedOn s
  zero_mem' := by
    have hz : ∀ᵐ x : ℝ, (0 : PhysicalL2) x = 0 :=
      Lp.eq_zero_iff_ae_eq_zero.mp rfl
    exact hz.mono fun _ hx _ => hx
  add_mem' := by
    intro f g hf hg
    filter_upwards [hf, hg, Lp.coeFn_add f g] with x hx hy hrep hout
    rw [hrep]
    simp only [Pi.add_apply, hx hout, hy hout, add_zero]
  smul_mem' := by
    intro c f hf
    filter_upwards [hf, Lp.coeFn_smul c f] with x hx hrep hout
    rw [hrep]
    simp only [Pi.smul_apply, hx hout, smul_zero]

@[simp]
theorem mem_supportedSubmodule (s : Set ℝ) (f : PhysicalL2) :
    f ∈ supportedSubmodule s ↔ SupportedOn s f := Iff.rfl

/-- Enlarging the permitted physical support preserves membership. -/
theorem SupportedOn.mono {s t : Set ℝ} {f : PhysicalL2}
    (hf : SupportedOn s f) (hst : s ⊆ t) : SupportedOn t f :=
  Filter.Eventually.mono hf fun _ hx hout => hx (fun hin => hout (hst hin))

/-- Norm limits preserve physical support; no measurability of the support set
is needed. An almost-everywhere convergent subsequence is extracted from L²
convergence. -/
theorem supportedOn_of_tendsto {s : Set ℝ} {f : ℕ → PhysicalL2} {g : PhysicalL2}
    (hf : ∀ n, SupportedOn s (f n)) (hlim : Tendsto f atTop (𝓝 g)) :
    SupportedOn s g := by
  obtain ⟨v, _, hv⟩ :=
    (tendstoInMeasure_of_tendsto_Lp hlim).exists_seq_tendsto_ae
  have hs : ∀ᵐ x : ℝ, ∀ n, x ∉ s → f n x = 0 := ae_all_iff.mpr hf
  filter_upwards [hv, hs] with x hx hsupport hout
  have hz : (fun n => f (v n) x) = fun _ => (0 : ℂ) :=
    funext fun n => hsupport (v n) hout
  rw [hz] at hx
  exact tendsto_nhds_unique hx tendsto_const_nhds

/-- Every supported physical subspace is closed in the ambient L² norm. -/
theorem isClosed_supportedSubmodule (s : Set ℝ) :
    IsClosed (supportedSubmodule s : Set PhysicalL2) := by
  apply IsSeqClosed.isClosed
  intro f g hf hlim
  exact supportedOn_of_tendsto hf hlim

/-- Complete physical interval spaces may be realized as closed subspaces of
one ambient real-line L² space. -/
instance completeSpace_supportedSubmodule (s : Set ℝ) :
    CompleteSpace (supportedSubmodule s) :=
  (isClosed_supportedSubmodule s).completeSpace_coe

/-- Strong convergence of physical vectors together with convergence of both
endpoints preserves the limiting interval support. The intervals may expand,
shrink, or alternate. -/
theorem supportedIcc_of_tendsto_endpoints
    {lo hi : ℕ → ℝ} {a b : ℝ} {f : ℕ → PhysicalL2} {g : PhysicalL2}
    (hlo : Tendsto lo atTop (𝓝 a)) (hhi : Tendsto hi atTop (𝓝 b))
    (hf : ∀ n, SupportedOn (Icc (lo n) (hi n)) (f n))
    (hlim : Tendsto f atTop (𝓝 g)) : SupportedOn (Icc a b) g := by
  obtain ⟨v, hvmono, hv⟩ :=
    (tendstoInMeasure_of_tendsto_Lp hlim).exists_seq_tendsto_ae
  have hs : ∀ᵐ x : ℝ, ∀ n, x ∉ Icc (lo n) (hi n) → f n x = 0 :=
    ae_all_iff.mpr hf
  have hlo' := hlo.comp hvmono.tendsto_atTop
  have hhi' := hhi.comp hvmono.tendsto_atTop
  filter_upwards [hv, hs] with x hx hsupport hout
  have hz : ∀ᶠ n in atTop, f (v n) x = 0 := by
    by_cases hax : a ≤ x
    · have hbx : b < x := by
        by_contra! h
        exact hout ⟨hax, h⟩
      filter_upwards [hhi'.eventually_lt_const hbx] with n hn
      exact hsupport (v n) (fun h => (not_lt_of_ge h.2) hn)
    · have hxa : x < a := lt_of_not_ge hax
      filter_upwards [hlo'.eventually_const_lt hxa] with n hn
      exact hsupport (v n) (fun h => (not_lt_of_ge h.1) hn)
  have hz' : (fun n => f (v n) x) =ᶠ[atTop] (fun _ : ℕ => (0 : ℂ)) := hz
  exact tendsto_nhds_unique hx (tendsto_const_nhds.congr' hz'.symm)

/-- The centered physical window of length `L`. The definition also makes
sense at zero or negative length without adding a positivity hypothesis. -/
def window (L : ℝ) : Submodule ℂ PhysicalL2 :=
  supportedSubmodule (Icc (-L / 2) (L / 2))

@[simp]
theorem mem_window (L : ℝ) (f : PhysicalL2) :
    f ∈ window L ↔ SupportedOn (Icc (-L / 2) (L / 2)) f := Iff.rfl

/-- Centered-window inclusion follows the order of interval lengths. -/
theorem window_mono {L K : ℝ} (hLK : L ≤ K) : window L ≤ window K := by
  intro f hf
  apply SupportedOn.mono hf
  intro x hx
  constructor <;> linarith [hx.1, hx.2]

/-- The support step in joint interval and transfer-stage convergence. -/
theorem mem_window_of_tendsto {L : ℕ → ℝ} {ell : ℝ}
    {f : ℕ → PhysicalL2} {g : PhysicalL2}
    (hL : Tendsto L atTop (𝓝 ell)) (hf : ∀ n, f n ∈ window (L n))
    (hlim : Tendsto f atTop (𝓝 g)) : g ∈ window ell := by
  exact supportedIcc_of_tendsto_endpoints
    (hL.neg.div_const 2) (hL.div_const 2) hf hlim

end GRWTSK.NumberTheory.WeilIntervalSupport
