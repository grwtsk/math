/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.FunctionalAnalysis.MonotoneFormFloor
import Mathlib.Topology.Algebra.Order.Field
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-!
# Convergent Schur spectral floors

A retained-space lower bound alone is not a lower bound for a full operator.
This module pays for the complementary block and the cross term, and proves
that the resulting certified lower bound converges when the complementary
floor escapes to infinity. The consumer is the interval-operator continuation
of `grwtsk/math#1864`.

All quadratic block estimates remain hypotheses on the actual form being
bounded. The theorem does not replace prime translations by a compact operator,
discard a pole direction, or assume the sign of the limiting spectral bottom.
-/

noncomputable section

open Filter Set
open scoped Topology

namespace GRWTSK.FunctionalAnalysis.ConvergentSchur

open MonotoneFormFloor

/-- The Schur-corrected lower bound. Its lower-bound interpretation requires
`a < c`; no claim is made for an early stage failing that inequality. -/
def schurFloor (a c d : ℝ) : ℝ := a - d ^ 2 / (c - a)

/-- Use an already proved full-space baseline until the Schur denominator
becomes positive. This yields a valid certificate at every stage. -/
def safeSchurFloor (a c d baseline : ℝ) : ℝ :=
  if a < c then schurFloor a c d else baseline

/-- Completing the square pays for the entire cross term. -/
theorem schurFloor_mul_sq_add_le {a c d : ℝ} (hac : a < c) (u v : ℝ) :
    schurFloor a c d * (u ^ 2 + v ^ 2) ≤
      a * u ^ 2 - 2 * d * u * v + c * v ^ 2 := by
  have hden : 0 < c - a := sub_pos.mpr hac
  have hs : 0 ≤ (d * u - (c - a) * v) ^ 2 / (c - a) :=
    div_nonneg (sq_nonneg _) hden.le
  have hc : 0 ≤ d ^ 2 / (c - a) * v ^ 2 :=
    mul_nonneg (div_nonneg (sq_nonneg _) hden.le) (sq_nonneg _)
  have hid :
      a * u ^ 2 - 2 * d * u * v + c * v ^ 2 -
          schurFloor a c d * (u ^ 2 + v ^ 2) =
        (d * u - (c - a) * v) ^ 2 / (c - a) + d ^ 2 / (c - a) * v ^ 2 := by
    unfold schurFloor
    field_simp [hden.ne']
    ring
  exact sub_nonneg.mp (hid ▸ add_nonneg hs hc)

variable {E : Type*} [NormedAddCommGroup E]

/-- Orthogonal energy splitting and a full block estimate give a lower bound
on every ambient vector, including vectors outside the retained space. -/
theorem schurFloor_le_form {q : E → ℝ} {x y : E → ℝ} {a c d : ℝ}
    (hac : a < c)
    (hsplit : ∀ f, ‖f‖ ^ 2 = (x f) ^ 2 + (y f) ^ 2)
    (hblock : ∀ f, a * (x f) ^ 2 - 2 * d * x f * y f + c * (y f) ^ 2 ≤ q f)
    (f : E) : schurFloor a c d * ‖f‖ ^ 2 ≤ q f := by
  rw [hsplit f]
  exact (schurFloor_mul_sq_add_le hac (x f) (y f)).trans (hblock f)

/-- The guarded certificate is a lower bound even at the early stages where
the complementary block does not yet dominate the retained endpoint. -/
theorem safeSchurFloor_le_form {q : E → ℝ} {x y : E → ℝ} {a c d baseline : ℝ}
    (hbase : ∀ f, baseline * ‖f‖ ^ 2 ≤ q f)
    (hsplit : ∀ f, ‖f‖ ^ 2 = (x f) ^ 2 + (y f) ^ 2)
    (hblock : ∀ f, a * (x f) ^ 2 - 2 * d * x f * y f + c * (y f) ^ 2 ≤ q f)
    (f : E) : safeSchurFloor a c d baseline * ‖f‖ ^ 2 ≤ q f := by
  unfold safeSchurFloor
  split_ifs with h
  · exact schurFloor_le_form h hsplit hblock f
  · exact hbase f

/-- A genuine full-space lower bound lies below the variational bottom. -/
theorem lower_le_unitBottom {q : E → ℝ} {bottom lower : ℝ}
    (hbottom : IsUnitBottom q Set.univ bottom)
    (hlower : ∀ f, lower * ‖f‖ ^ 2 ≤ q f) : lower ≤ bottom := by
  by_contra! hlt
  obtain ⟨f, _, hnorm, hnear⟩ := hbottom.near ((lower - bottom) / 2) (by linarith)
  have hf := hlower f
  rw [hnorm] at hf
  norm_num at hf
  linarith

/-- The residual-corrected Schur bound is below the actual spectral bottom. -/
theorem schurFloor_le_bottom {q : E → ℝ} {x y : E → ℝ} {a c d bottom : ℝ}
    (hac : a < c)
    (hsplit : ∀ f, ‖f‖ ^ 2 = (x f) ^ 2 + (y f) ^ 2)
    (hblock : ∀ f, a * (x f) ^ 2 - 2 * d * x f * y f + c * (y f) ^ 2 ≤ q f)
    (hbottom : IsUnitBottom q Set.univ bottom) : schurFloor a c d ≤ bottom :=
  lower_le_unitBottom hbottom (schurFloor_le_form hac hsplit hblock)

omit [NormedAddCommGroup E] in
/-- A fixed trial vector bounds the retained endpoint by `E₀`. This makes the
Schur loss quantitative even when the retained subspaces change with the stage. -/
theorem schurFloor_lower_error {bottom ε a c d E₀ : ℝ}
    (hnear : bottom - ε ≤ a) (htrial : a ≤ E₀) (hcomp : E₀ < c) :
    bottom - ε - d ^ 2 / (c - E₀) ≤ schurFloor a c d := by
  have hden : 0 < c - E₀ := sub_pos.mpr hcomp
  have hdiv : d ^ 2 / (c - a) ≤ d ^ 2 / (c - E₀) :=
    div_le_div_of_nonneg_left (sq_nonneg d) hden (by linarith)
  unfold schurFloor
  linarith

omit [NormedAddCommGroup E] in
/-- Certified Schur endpoints converge from below. The fixed cross bound need
not tend to zero: escape of the complementary floor absorbs it. -/
theorem tendsto_schurFloor {bottom a c ε : ℕ → ℝ} {β d E₀ : ℝ}
    (hbottom : Tendsto bottom atTop (𝓝 β))
    (herror : Tendsto ε atTop (𝓝 0)) (hcomp : Tendsto c atTop atTop)
    (hnear : ∀ n, bottom n - ε n ≤ a n) (htrial : ∀ n, a n ≤ E₀)
    (hlower : ∀ n, a n < c n → schurFloor (a n) (c n) d ≤ bottom n) :
    Tendsto (fun n => schurFloor (a n) (c n) d) atTop (𝓝 β) := by
  have hden : Tendsto (fun n => c n - E₀) atTop atTop := by
    apply tendsto_atTop.2
    intro b
    exact (hcomp.eventually (eventually_ge_atTop (b + E₀))).mono fun n hn => by
      linarith
  have hcorrection : Tendsto (fun n => d ^ 2 / (c n - E₀)) atTop (𝓝 0) :=
    hden.const_div_atTop (d ^ 2)
  have hlowlim :
      Tendsto (fun n => bottom n - ε n - d ^ 2 / (c n - E₀)) atTop (𝓝 β) := by
    simpa only [sub_zero] using (hbottom.sub herror).sub hcorrection
  have hlarge : ∀ᶠ n in atTop, E₀ < c n := hcomp.eventually (eventually_gt_atTop E₀)
  apply tendsto_of_tendsto_of_tendsto_of_le_of_le' hlowlim hbottom
  · exact hlarge.mono fun n hn => schurFloor_lower_error (hnear n) (htrial n) hn
  · exact hlarge.mono fun n hn => hlower n ((htrial n).trans_lt hn)

omit [NormedAddCommGroup E] in
/-- Guarding the finitely many initial stages does not change the limit. -/
theorem tendsto_safeSchurFloor {a c baseline : ℕ → ℝ} {β d E₀ : ℝ}
    (hlimit : Tendsto (fun n => schurFloor (a n) (c n) d) atTop (𝓝 β))
    (hcomp : Tendsto c atTop atTop) (htrial : ∀ n, a n ≤ E₀) :
    Tendsto (fun n => safeSchurFloor (a n) (c n) d (baseline n)) atTop (𝓝 β) := by
  apply hlimit.congr'
  filter_upwards [hcomp.eventually (eventually_gt_atTop E₀)] with n hn
  simp only [safeSchurFloor, ite_eq_left ((htrial n).trans_lt hn)]

/-- Convergence of actual full-space block certificates. The upper endpoint
inequality needed for the squeeze is proved from the form, not postulated. -/
theorem tendsto_schurFloor_of_blocks {q : ℕ → E → ℝ} {x y : ℕ → E → ℝ}
    {bottom a c ε : ℕ → ℝ} {β d E₀ : ℝ}
    (hbottom : ∀ n, IsUnitBottom (q n) Set.univ (bottom n))
    (hlimit : Tendsto bottom atTop (𝓝 β))
    (herror : Tendsto ε atTop (𝓝 0)) (hcomp : Tendsto c atTop atTop)
    (hnear : ∀ n, bottom n - ε n ≤ a n) (htrial : ∀ n, a n ≤ E₀)
    (hsplit : ∀ n f, ‖f‖ ^ 2 = (x n f) ^ 2 + (y n f) ^ 2)
    (hblock : ∀ n f,
      a n * (x n f) ^ 2 - 2 * d * x n f * y n f + c n * (y n f) ^ 2 ≤ q n f) :
    Tendsto (fun n => schurFloor (a n) (c n) d) atTop (𝓝 β) := by
  exact tendsto_schurFloor hlimit herror hcomp hnear htrial
    (fun n hn => schurFloor_le_bottom hn (hsplit n) (hblock n) (hbottom n))

/-- Combining compactness of bounded-energy sequences with convergent Schur
certificates supplies the missing lower-bound convergence input of the
interval spectral-floor consumer. Neither convergence nor positivity of the
finite-stage bottoms is assumed. -/
theorem tendsto_schurFloor_of_unitEnergyCompact {q : ℕ → E → ℝ}
    {x y : ℕ → E → ℝ} {bottom a c ε : ℕ → ℝ} {β d E₀ : ℝ}
    (hmono : ∀ f, Monotone (fun n => q n f)) (hcont : ∀ n, Continuous (q n))
    (hcompact : UnitEnergyCompact q)
    (hbottom : ∀ n, IsUnitBottom (q n) Set.univ (bottom n))
    (hexact : IsUnitBottom (limitValue q) (limitDomain q) β)
    (herror : Tendsto ε atTop (𝓝 0)) (hcomp : Tendsto c atTop atTop)
    (hnear : ∀ n, bottom n - ε n ≤ a n) (htrial : ∀ n, a n ≤ E₀)
    (hsplit : ∀ n f, ‖f‖ ^ 2 = (x n f) ^ 2 + (y n f) ^ 2)
    (hblock : ∀ n f,
      a n * (x n f) ^ 2 - 2 * d * x n f * y n f + c n * (y n f) ^ 2 ≤ q n f) :
    Tendsto (fun n => schurFloor (a n) (c n) d) atTop (𝓝 β) := by
  exact tendsto_schurFloor_of_blocks hbottom
    (tendsto_stageBottom hmono hcont hcompact hbottom hexact)
    herror hcomp hnear htrial hsplit hblock

end GRWTSK.FunctionalAnalysis.ConvergentSchur
