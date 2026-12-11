/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.MeasureTheory.Group.Measure
import Mathlib.LinearAlgebra.Dimension.Finite
import Mathlib.Tactic.Linarith

/-!
# Linear independence of translates on a bounded window

In a finite relation take its earliest translate with a nonzero coefficient.
On a short interval at its essential left edge every later term vanishes almost
everywhere. All support and equality assertions refer to Lebesgue equivalence classes.
-/

open MeasureTheory Filter Set

namespace GRWTSK.NumberTheory.WeilRadicalSemiboundedness

noncomputable abbrev WindowL2 := Lp ℂ 2 (volume : Measure ℝ)

/-- Right translation by `a` on the full real line. -/
noncomputable def translateL2 (a : ℝ) (f : WindowL2) : WindowL2 :=
  Lp.compMeasurePreserving (· - a) (measurePreserving_sub_right volume a) f

private def vanishesBefore (f : WindowL2) (a : ℝ) : Prop :=
  ∀ᵐ x : ℝ, x < a → f x = 0

private theorem exists_vanishing_edge {f : WindowL2} (hf : f ≠ 0) {lo hi : ℝ}
    (hsupp : ∀ᵐ x : ℝ, x ∉ Icc lo hi → f x = 0) {d : ℝ} (hd : 0 < d) :
    ∃ a, vanishesBefore f a ∧ ¬ vanishesBefore f (a + d) := by
  let Z := {a : ℝ | vanishesBefore f a}
  have hnonempty : Z.Nonempty := by
    refine ⟨lo, ?_⟩
    filter_upwards [hsupp] with x hx hlt using hx (fun h => (not_lt_of_ge h.1) hlt)
  have hbounded : BddAbove Z := by
    refine ⟨hi + 1, ?_⟩
    intro a ha
    by_contra! hlt
    apply hf
    apply Lp.eq_zero_iff_ae_eq_zero.mpr
    have hzero : vanishesBefore f a := ha
    filter_upwards [hzero, hsupp] with x hx hs
    by_cases hmem : x ∈ Icc lo hi
    · exact hx (lt_of_le_of_lt hmem.2 (by linarith))
    · exact hs hmem
  obtain ⟨a, ha, hnear⟩ := exists_lt_of_lt_csSup hnonempty (sub_lt_self (sSup Z) hd)
  refine ⟨a, ha, fun hnext => ?_⟩
  have hle : a + d ≤ sSup Z := le_csSup hbounded hnext
  linarith

/-- Every injectively indexed family of distinct translations of a nonzero function
supported almost everywhere in a bounded interval is linearly independent in `L²`. -/
theorem linearIndependent_translateL2 {ι : Type*} (a : ι → ℝ) (ha : Function.Injective a)
    {f : WindowL2} (hf : f ≠ 0) {lo hi : ℝ}
    (hsupp : ∀ᵐ x : ℝ, x ∉ Icc lo hi → f x = 0) :
    LinearIndependent ℂ (fun j => translateL2 (a j) f) := by
  classical
  apply linearIndependent_iff'.mpr
  intro t c hrel i hiMem
  by_contra hci
  let s := t.filter fun j => c j ≠ 0
  have hs : s.Nonempty := ⟨i, Finset.mem_filter.mpr ⟨hiMem, hci⟩⟩
  obtain ⟨k, hk, hmin⟩ := s.exists_min_image a hs
  have hkt : k ∈ t := (Finset.mem_filter.mp hk).1
  have hck : c k ≠ 0 := (Finset.mem_filter.mp hk).2
  let margins := insert (1 : ℝ) ((s.erase k).image fun j => a j - a k)
  have hm : margins.Nonempty := Finset.insert_nonempty _ _
  let d := margins.min' hm
  have hd : 0 < d := by
    have hdm := margins.min'_mem hm
    rcases Finset.mem_insert.mp hdm with heq | himage
    · change 0 < margins.min' hm
      rw [heq]
      norm_num
    · obtain ⟨j, hj, heq⟩ := Finset.mem_image.mp himage
      rw [show d = a j - a k from heq.symm]
      exact sub_pos.mpr (lt_of_le_of_ne (hmin j (Finset.mem_of_mem_erase hj))
        (fun e => Finset.ne_of_mem_erase hj (ha e).symm))
  obtain ⟨b, hb, hbn⟩ := exists_vanishing_edge hf hsupp hd
  apply hbn
  have hsum : ∀ᵐ x : ℝ, ∑ j ∈ t, c j * f (x - a j) = 0 := by
    have hrep : ∀ᵐ x : ℝ, ∀ j ∈ t, (c j • translateL2 (a j) f) x = c j * f (x - a j) := by
      apply (eventually_all_finset t).mpr
      intro j _
      filter_upwards [Lp.coeFn_smul (c j) (translateL2 (a j) f),
        Lp.coeFn_compMeasurePreserving f (measurePreserving_sub_right volume (a j))] with x hc ht
      calc
        _ = c j * (translateL2 (a j) f) x := hc
        _ = _ := congrArg (c j * ·) ht
    have hsumrep := Lp.coeFn_fun_finsetSum t (fun j => c j • translateL2 (a j) f)
    have hzero := Lp.eq_zero_iff_ae_eq_zero.mp hrel
    filter_upwards [hsumrep, hzero, hrep] with x hsx hzx hx
    exact (Finset.sum_congr rfl (fun j hj => (hx j hj).symm)).trans (hsx.symm.trans hzx)
  have hp : ∀ᵐ x : ℝ, ∀ j ∈ t, x + (a k - a j) < b → f (x + (a k - a j)) = 0 := by
    apply (eventually_all_finset t).mpr
    exact fun j _ => (measurePreserving_add_right volume (a k - a j)).quasiMeasurePreserving.ae hb
  filter_upwards [(measurePreserving_add_right volume (a k)).quasiMeasurePreserving.ae hsum,
    hp] with x hlin hx hlt
  have hisolate : ∑ j ∈ t, c j * f ((x + a k) - a j) = c k * f x := by
    rw [Finset.sum_eq_single_of_mem k hkt]
    · simp
    · intro j hj hjk
      by_cases hjc : c j = 0
      · simp [hjc]
      have hjs : j ∈ s.erase k := Finset.mem_erase.mpr ⟨hjk, Finset.mem_filter.mpr ⟨hj, hjc⟩⟩
      have hgap : d ≤ a j - a k := margins.min'_le _
        (Finset.mem_insert_of_mem (Finset.mem_image.mpr ⟨j, hjs, rfl⟩))
      rw [add_sub_assoc, hx j hj (by linarith), mul_zero]
  exact (mul_eq_zero.mp (hisolate.symm.trans hlin)).resolve_left hck

/-- The real shifts `δ/(n+1)` all fit in an enlargement by `δ`. A finite-dimensional
larger-window ground eigenspace therefore forces strict descent of the spectral bottom.
The remaining analytic inputs are attainment, invariance of the energy under admissible
translations, and the finite-dimensionality of the ground eigenspace. -/
theorem bottom_lt_of_window_ground_translates (Q : WindowL2 → ℝ)
    (ground : Submodule ℂ WindowL2) [Module.Finite ℂ ground] {lo hi δ : ℝ} (hδ : 0 < δ)
    {largerBottom smallerBottom : ℝ} (hnest : largerBottom ≤ smallerBottom)
    (hground : ∀ u : WindowL2, ‖u‖ = 1 →
      (∀ᵐ x : ℝ, x ∉ Icc (lo - δ) (hi + δ) → u x = 0) → Q u = largerBottom → u ∈ ground)
    (f : WindowL2) (hunit : ‖f‖ = 1) (hsupp : ∀ᵐ x : ℝ, x ∉ Icc lo hi → f x = 0)
    (henergy : ∀ t : ℝ, 0 < t → t ≤ δ → Q (translateL2 t f) = smallerBottom) :
    largerBottom < smallerBottom := by
  classical
  let a : ℕ → ℝ := fun n => δ / ((n : ℝ) + 1)
  have ha : Function.Injective a := by
    intro i j hij
    have heq : (i : ℝ) + 1 = (j : ℝ) + 1 := by
      have heq := (div_eq_div_iff (by positivity : (i : ℝ) + 1 ≠ 0)
        (by positivity : (j : ℝ) + 1 ≠ 0)).mp hij
      nlinarith
    exact_mod_cast (add_right_cancel heq)
  have hpos (n : ℕ) : 0 < a n := div_pos hδ (by positivity)
  have hle (n : ℕ) : a n ≤ δ := div_le_self hδ.le (by simp)
  apply lt_of_le_of_ne hnest
  intro heq
  have hmem (n : ℕ) : translateL2 (a n) f ∈ ground := by
    apply hground
    · exact (Lp.norm_compMeasurePreserving _ _).trans hunit
    · have hshift := (measurePreserving_sub_right volume (a n)).quasiMeasurePreserving.ae hsupp
      filter_upwards [hshift, Lp.coeFn_compMeasurePreserving f (measurePreserving_sub_right volume (a n))]
        with x hx hrep hout
      rw [show (translateL2 (a n) f) x = f (x - a n) from hrep]
      refine hx (fun h => hout ⟨?_, ?_⟩)
      · linarith [h.1, hpos n]
      · linarith [h.2, hle n]
    · exact (henergy _ (hpos n) (hle n)).trans heq.symm
  have hf : f ≠ 0 := by intro h; simp [h] at hunit
  let v : ℕ → ground := fun n => ⟨translateL2 (a n) f, hmem n⟩
  have hind : LinearIndependent ℂ v :=
    LinearIndependent.of_comp ground.subtype (linearIndependent_translateL2 a ha hf hsupp)
  exact Module.Finite.not_linearIndependent_of_infinite v hind

end GRWTSK.NumberTheory.WeilRadicalSemiboundedness
