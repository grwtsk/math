/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredSchurTranslates
import Mathlib.Data.Int.Interval
import Mathlib.Topology.Algebra.Group.SubmonoidClosure
import Mathlib.Analysis.Normed.Group.FunctionSeries
import Mathlib.Analysis.Complex.Circle

/-! # Sliding-block localization for the complete centered arithmetic Weil form

A pair of integer-indexed cells at distance d is retained by (m-d)₊ of the
m translated windows retaining either cell. The measured mixed interactions
absent from the local certificates must be paid for, including long-range
prime and pole terms. The loss depends on row moments, not the number of cells.
-/
noncomputable section
open Finset Filter MeasureTheory
open scoped Topology ComplexConjugate

namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.BlockLocalization

/-- Starts of all windows of m consecutive cells containing i. -/
def starts (m : ℕ) (i : ℤ) : Finset ℤ := Ioc (i-m) i

/-- Include every translate meeting the given finite support, also at its edges. -/
def translates (m : ℕ) (E : Finset ℤ) : Finset ℤ := E.biUnion (starts m)

def cells (m : ℕ) (E : Finset ℤ) (s : ℤ) : Finset ℤ := E.filter (fun i => s ∈ starts m i)

/-- The exact multiplicity of a pair in all sliding windows. -/
theorem overlap_count (m : ℕ) (i j : ℤ) :
    ((starts m i) ∩ (starts m j)).card = m - (i-j).natAbs := by
  rw [starts, starts, Ioc_inter_Ioc, Int.card_Ioc]
  omega

private theorem sum_indicator (m : ℕ) {E : Finset ℤ} {i j : ℤ} (hi : i ∈ E)
    (x : ℝ) : ∑ s ∈ translates m E, (if s ∈ starts m i ∩ starts m j then x else 0) =
      ((m - (i-j).natAbs : ℕ) : ℝ) * x := by
  rw [← sum_filter]
  have he : (translates m E).filter (fun s => s ∈ starts m i ∩ starts m j) =
      starts m i ∩ starts m j := by
    ext s
    simp only [mem_filter, mem_inter]
    exact ⟨And.right, fun h => ⟨mem_biUnion.2 ⟨i, hi, h.1⟩, h⟩⟩
  rw [he, sum_const, overlap_count, nsmul_eq_mul]

/-- The sum of the genuinely retained interactions has the triangular weights,
including the windows extending past the first and last occupied cell. -/
theorem sum_localized (m : ℕ) (E : Finset ℤ) (q : ℤ → ℤ → ℝ) :
    ∑ s ∈ translates m E, ∑ i ∈ cells m E s, ∑ j ∈ cells m E s, q i j =
      ∑ i ∈ E, ∑ j ∈ E, ((m - (i-j).natAbs : ℕ) : ℝ) * q i j := by
  have helm (s i : ℤ) :
      (if s ∈ starts m i then ∑ j ∈ E, (if s ∈ starts m j then q i j else 0) else 0) =
      ∑ j ∈ E, (if s ∈ starts m i ∩ starts m j then q i j else 0) := by
    by_cases h : s ∈ starts m i <;> simp [h]
  simp_rw [cells, sum_filter, helm]
  rw [sum_comm]
  apply sum_congr rfl
  intro i hi
  rw [sum_comm]
  exact sum_congr rfl fun j _ => sum_indicator m hi (q i j)

private theorem sum_masses (m : ℕ) (E : Finset ℤ) (e : ℤ → ℝ) :
    ∑ s ∈ translates m E, ∑ i ∈ cells m E s, e i = m * ∑ i ∈ E, e i := by
  simp_rw [cells, sum_filter]
  rw [sum_comm, mul_sum]
  exact sum_congr rfl fun i hi => by simpa using sum_indicator (j := i) m hi (e i)

private theorem symmetric_charge (E : Finset ℤ) (w : ℤ → ℤ → ℝ) (e : ℤ → ℝ)
    (hs : ∀ i j, w i j = w j i) :
    ∑ i ∈ E, ∑ j ∈ E, w i j * (e i + e j)/2 = ∑ i ∈ E, e i * ∑ j ∈ E, w i j := by
  have hrev : ∑ i ∈ E, ∑ j ∈ E, w i j * e j = ∑ i ∈ E, e i * ∑ j ∈ E, w i j := by
    rw [sum_comm]
    exact sum_congr rfl fun j _ => by
      rw [mul_sum]; exact sum_congr rfl fun i _ => by rw [hs i j, mul_comm]
  have hfwd : ∑ i ∈ E, ∑ j ∈ E, w i j * e i = ∑ i ∈ E, e i * ∑ j ∈ E, w i j :=
    sum_congr rfl fun i _ => by rw [← sum_mul, mul_comm]
  simp_rw [mul_add, add_div, sum_add_distrib, ← sum_div]
  rw [hrev, hfwd]
  ring

/-- A local margin propagates with loss at most B/m if every truncated
first row moment is ≤ B, even when the number of occupied cells grows. -/
theorem finite_block_floor (m : ℕ) (hm : 0 < m) (E : Finset ℤ)
    (q c : ℤ → ℤ → ℝ) (e : ℤ → ℝ) (μ B : ℝ)
    (he : ∀ i ∈ E, 0 ≤ e i) (hs : ∀ i j, c i j = c j i)
    (hlocal : ∀ s ∈ translates m E, μ * ∑ i ∈ cells m E s, e i ≤
      ∑ i ∈ cells m E s, ∑ j ∈ cells m E s, q i j)
    (hmixed : ∀ i ∈ E, ∀ j ∈ E, i ≠ j → -(c i j * (e i + e j)/2) ≤ q i j)
    (hrow : ∀ i ∈ E, ∑ j ∈ E, ((min m (i-j).natAbs : ℕ) : ℝ) * c i j ≤ B) :
    (μ - B/m) * ∑ i ∈ E, e i ≤ ∑ i ∈ E, ∑ j ∈ E, q i j := by
  let w (i j : ℤ) := ((min m (i-j).natAbs : ℕ) : ℝ) * c i j
  have hw (i j : ℤ) : w i j = w j i := by
    dsimp [w]; rw [show (i-j).natAbs = (j-i).natAbs by omega, hs i j]
  have hcost : ∑ i ∈ E, ∑ j ∈ E, w i j * (e i + e j)/2 ≤ B * ∑ i ∈ E, e i := by
    rw [symmetric_charge E w e hw, mul_sum]
    exact sum_le_sum fun i hi => by
      rw [mul_comm B]; exact mul_le_mul_of_nonneg_left (hrow i hi) (he i hi)
  have hd (i j : ℤ) : (((m - (i-j).natAbs : ℕ) : ℝ) + ((min m (i-j).natAbs : ℕ) : ℝ)) = m :=
    by exact_mod_cast (show m - (i-j).natAbs + min m (i-j).natAbs = m by omega)
  have hsplit : ∑ i ∈ E, ∑ j ∈ E, ((m - (i-j).natAbs : ℕ) : ℝ) * q i j ≤
      m * (∑ i ∈ E, ∑ j ∈ E, q i j) + ∑ i ∈ E, ∑ j ∈ E, w i j * (e i + e j)/2 := by
    simp_rw [mul_sum, ← sum_add_distrib]
    exact sum_le_sum fun i hi => sum_le_sum fun j hj => by
      by_cases hij : i = j
      · subst j; simp [w]
      have h := mul_le_mul_of_nonneg_left (hmixed i hi j hj hij)
        (Nat.cast_nonneg (α := ℝ) (min m (i-j).natAbs))
      dsimp [w]
      linarith [congrArg (fun v : ℝ => v * q i j) (hd i j)]
  have hl := sum_le_sum hlocal
  rw [← mul_sum, sum_masses, sum_localized] at hl
  apply (mul_le_mul_iff_right₀ (show (0:ℝ) < m by exact_mod_cast hm)).mp
  have hcancel : (m:ℝ) * ((μ-B/m) * ∑ i ∈ E, e i) =
      μ*(m*∑ i ∈ E, e i) - B * ∑ i ∈ E, e i := by
    field_simp
  rw [hcancel]
  linarith

/-- A fixed real displacement can meet just two destination-cell offsets.
Coordinates x and u are measured in cell widths, with half-open cells. -/
theorem shift_hits_two_offsets (x u : ℝ) :
    ⌊x+u⌋ = ⌊x⌋+⌊u⌋ ∨ ⌊x+u⌋ = ⌊x⌋+⌊u⌋+1 := by
  have hlo : ⌊x⌋+⌊u⌋ ≤ ⌊x+u⌋ := by
    apply Int.le_floor.mpr
    push_cast
    linarith [Int.floor_le x, Int.floor_le u]
  have hhi : ⌊x+u⌋ < ⌊x⌋+⌊u⌋+2 := by
    apply Int.floor_lt.mpr
    push_cast
    linarith [Int.lt_floor_add_one x, Int.lt_floor_add_one u]
  omega

/-- The fractional position determines which of the two rows receives the
translation, including exact cell-edge displacements. -/
theorem shift_offset_exact (x u : ℝ) :
    ⌊x+u⌋ = ⌊x⌋+⌊u⌋ + (if Int.fract x + Int.fract u < 1 then 0 else 1) := by
  by_cases h : Int.fract x + Int.fract u < 1
  · rw [ite_eq_left h, add_zero]
    rcases shift_hits_two_offsets x u with he | he
    · exact he
    · have he' := Int.floor_le (x+u)
      rw [he] at he'
      push_cast at he'
      unfold Int.fract at h
      linarith
  · rw [ite_eq_right h]
    rcases shift_hits_two_offsets x u with he | he
    · have he' := Int.lt_floor_add_one (x+u)
      rw [he] at he'
      push_cast at he'
      unfold Int.fract at h
      linarith
    · exact he

/-- The exact number of directed pairs of cells in an N-cell interval with
nonnegative offset q. It is zero once the offset leaves the interval. -/
theorem pair_count_at_offset (N q : ℕ) :
    (((range N) ×ˢ (range N)).filter (fun ij => ij.2 = ij.1+q)).card = N-q := by
  have he : ((range N) ×ˢ (range N)).filter (fun ij => ij.2 = ij.1+q) =
      (range (N-q)).image (fun i => (i,i+q)) := by
    ext ⟨i,j⟩
    simp only [mem_filter, Finset.mem_product, mem_range, mem_image, Prod.mk.injEq]
    constructor
    · rintro ⟨⟨_, hj⟩, rfl⟩
      exact ⟨i, by omega, rfl, rfl⟩
    · rintro ⟨k, hk, rfl, rfl⟩
      exact ⟨⟨by omega, by omega⟩, rfl⟩
  rw [he, card_image_of_injective _ (fun _ _ heq => congrArg Prod.fst heq), card_range]

private def leftPair (g : testSpace.Vector) : testSpace.Vector →+ ℂ where
  toFun f := hermitianForm.toFun f g
  map_zero' := by simpa using hermitianForm.map_smul_left 0 (0 : testSpace.Vector) g
  map_add' f h := hermitianForm.map_add_left f h g

private def rightPair (f : testSpace.Vector) : testSpace.Vector →+ ℂ where
  toFun g := hermitianForm.toFun f g
  map_zero' := by simpa using hermitianForm.map_smul_right 0 f (0 : testSpace.Vector)
  map_add' g h := hermitianForm.map_add_right f g h

private theorem form_sum (F : ℤ → testSpace.Vector) (E : Finset ℤ) :
    form (∑ i ∈ E, F i).val = ∑ i ∈ E, ∑ j ∈ E, (hermitianForm.toFun (F i) (F j)).re := by
  rw [← hermitianForm_diagonal]
  change ((leftPair (∑ j ∈ E, F j)) (∑ i ∈ E, F i)).re = _
  rw [map_sum, Complex.re_sum]
  apply sum_congr rfl
  intro i _
  change ((rightPair (F i)) (∑ j ∈ E, F j)).re = _
  rw [map_sum, Complex.re_sum]
  rfl

/-- Locally verified arithmetic floors and a measured first moment of the
actual polarized arithmetic interactions propagate to their full sum. -/
theorem arithmetic_floor_of_local_blocks (m : ℕ) (hm : 0 < m) (E : Finset ℤ)
    (F : ℤ → testSpace.Vector) (c : ℤ → ℤ → ℝ) (e : ℤ → ℝ) (μ B : ℝ)
    (he : ∀ i ∈ E, 0 ≤ e i) (hs : ∀ i j, c i j = c j i)
    (hlocal : ∀ s ∈ translates m E, μ * ∑ i ∈ cells m E s, e i ≤
      form (∑ i ∈ cells m E s, F i).val)
    (hmixed : ∀ i ∈ E, ∀ j ∈ E, i ≠ j → -(c i j * (e i + e j)/2) ≤ (hermitianForm.toFun (F i) (F j)).re)
    (hrow : ∀ i ∈ E, ∑ j ∈ E, ((min m (i-j).natAbs : ℕ) : ℝ) * c i j ≤ B) :
    (μ - B/m) * ∑ i ∈ E, e i ≤ form (∑ i ∈ E, F i).val := by
  simp_rw [form_sum] at hlocal ⊢
  exact finite_block_floor m hm E _ c e μ B he hs hlocal hmixed hrow

/-- A global positive Gram component may be retained exactly. Only the signed
residual mixed interactions consume the row budget, and the translated
window certificates must cover the local residual diagonals. -/
theorem arithmetic_floor_after_gram {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (m : ℕ) (hm : 0 < m) (E : Finset ℤ) (F : ℤ → testSpace.Vector) (Y : ℤ → H)
    (c : ℤ → ℤ → ℝ) (e : ℤ → ℝ) (μ B : ℝ)
    (he : ∀ i ∈ E, 0 ≤ e i) (hs : ∀ i j, c i j = c j i)
    (hlocal : ∀ s ∈ translates m E, μ * ∑ i ∈ cells m E s, e i ≤
      form (∑ i ∈ cells m E s, F i).val - ‖∑ i ∈ cells m E s, Y i‖^2)
    (hmixed : ∀ i ∈ E, ∀ j ∈ E, i ≠ j → -(c i j * (e i + e j)/2) ≤
      (hermitianForm.toFun (F i) (F j)).re - (inner ℂ (Y i) (Y j)).re)
    (hrow : ∀ i ∈ E, ∑ j ∈ E, ((min m (i-j).natAbs : ℕ) : ℝ) * c i j ≤ B) :
    ‖∑ i ∈ E, Y i‖^2 + (μ - B/m) * ∑ i ∈ E, e i ≤ form (∑ i ∈ E, F i).val := by
  have hid (D : Finset ℤ) : form (∑ i ∈ D, F i).val - ‖∑ i ∈ D, Y i‖^2 =
      ∑ i ∈ D, ∑ j ∈ D, ((hermitianForm.toFun (F i) (F j)).re - (inner ℂ (Y i) (Y j)).re) := by
    rw [form_sum, norm_sq_eq_re_inner (𝕜 := ℂ), sum_inner]
    simp [inner_sum, RCLike.re_to_complex, sum_sub_distrib]
  simp_rw [hid] at hlocal
  have h := finite_block_floor m hm E _ c e μ B he hs hlocal hmixed hrow
  linarith [hid E]


/-- An absolutely convergent discrete spectrum returns arbitrarily close to its
zero-separation real correlation at arbitrarily late integer translates. -/
theorem phase_recurrence {ι : Type*} (phase : ι → Circle) (weight : ι → ℝ)
    (hsum : Summable (fun i => |weight i|)) {a : ℝ} (ha : a < ∑' i, weight i) :
    ∀ N : ℕ, ∃ n ≥ N, a < ∑' i, weight i * ((phase i : ℂ)^n).re := by
  let observe (t : ι → Circle) := ∑' i, weight i * (t i : ℂ).re
  have hc : Continuous observe := by
    apply continuous_tsum (u := fun i => |weight i|) (fun i => by fun_prop) hsum
    intro i t
    rw [Real.norm_eq_abs, abs_mul]
    simpa using mul_le_mul_of_nonneg_left (Complex.abs_re_le_norm (t i : ℂ)) (abs_nonneg (weight i))
  have h0 : a < observe 1 := by simpa [observe] using ha
  have hr := (mapClusterPt_one_atTop_pow phase).frequently (hc.continuousAt.tendsto.eventually_const_lt h0)
  simpa [observe] using frequently_atTop.1 hr

/-- Under RH the actual translated Weil correlation of a given test returns
above every real number strictly below its own quadratic mass. Thus a positive
diagonal forbids absolute decay at all distant translates on any fixed lattice. -/
theorem translated_correlation_recurrence (hRH : _root_.RiemannHypothesis)
    (f : testSpace.Vector) (h : ℝ) {a : ℝ} (ha : a < form f.val) :
    ∀ N : ℕ, ∃ n ≥ N, a < (hermitianForm.toFun f (SchurTranslates.shift (n*h) f)).re := by
  let weight (ρ : ZetaZero) := (WeilNegativeWitness.zeroMultiplicity (1 : DirichletCharacter ℂ 1) ρ : ℝ) *
    Complex.normSq (transform f.val ρ.val)
  let phase (ρ : ZetaZero) := Circle.exp (ρ.val.im*h)
  have h0 (ρ : ZetaZero) : 0 ≤ weight ρ := mul_nonneg (Nat.cast_nonneg _) (Complex.normSq_nonneg _)
  have hsum : HasSum weight (form f.val) := form_hasSum_squares hRH f.property
  have habs : Summable (fun ρ => |weight ρ|) := by simpa only [abs_of_nonneg (h0 _)] using hsum.summable
  have hnear := phase_recurrence phase weight habs (hsum.tsum_eq ▸ ha)
  intro N
  obtain ⟨n, hn, hn'⟩ := hnear N
  refine ⟨n, hn, ?_⟩
  have hs : Summable (fun ρ => (weight ρ : ℂ) * (phase ρ : ℂ)^n) := by
    apply Summable.of_norm_bounded (g := fun ρ => |weight ρ|) habs
    intro ρ
    simp
  have hsum' := Complex.hasSum_re hs.hasSum
  simp only [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero] at hsum'
  rw [hsum'.tsum_eq] at hn'
  suffices hpair : hermitianForm.toFun f (SchurTranslates.shift (n*h) f) =
      ∑' ρ, (weight ρ : ℂ) * (phase ρ : ℂ)^n by simpa only [hpair] using hn'
  change (∑' ρ : ZetaZero, (_ : ℂ)/2 *
    (conj (centeredEvaluation (1-conj ρ.val) f) * centeredEvaluation ρ.val (SchurTranslates.shift (n*h) f) +
    conj (centeredEvaluation ρ.val f) * centeredEvaluation (1-conj ρ.val) (SchurTranslates.shift (n*h) f))) = _
  apply tsum_congr
  intro ρ
  have hz : riemannZeta ρ.val = 0 := by
    simpa only [DirichletCharacter.LFunction_modOne_eq] using ρ.property.1
  have hre := hRH ρ.val hz (by
    rintro ⟨k, hk⟩
    have hv := congrArg Complex.re hk
    simp at hv
    linarith [ρ.property.2.1, Nat.cast_nonneg (α := ℝ) k]) (WeilNegativeWitness.CriticalStripZero.ne_one ρ)
  have href : 1 - conj ρ.val = ρ.val := by
    apply Complex.ext
    · simp; linarith
    · simp
  have him : ρ.val - 1/2 = (ρ.val.im : ℂ)*Complex.I := by
    apply Complex.ext <;> simp [hre]
  have htransform : centeredEvaluation ρ.val (SchurTranslates.shift ((n:ℝ)*h) f) =
      (phase ρ : ℂ)^n * transform f.val ρ.val := by
    change transform _ _ = _
    rw [SchurTranslates.transform_shift, him]
    dsimp [phase]
    rw [← Complex.exp_nat_mul]
    push_cast
    ring_nf
  rw [href, htransform]
  change _ = (((WeilNegativeWitness.zeroMultiplicity (1 : DirichletCharacter ℂ 1) ρ : ℝ) *
    Complex.normSq (transform f.val ρ.val) : ℝ):ℂ) * _
  rw [Complex.ofReal_mul, Complex.ofReal_natCast, Complex.normSq_eq_conj_mul_self]
  change _ / 2 * (conj (transform f.val ρ.val) * _ + conj (transform f.val ρ.val) * _) = _
  ring

/-- For every fixed positive localization width the absolute row charge of
f against suitable finitely many of its distant translates exceeds any budget
under RH. A common positive Gram or other signed cancellation is essential
for a uniform absolute-row argument on these test families. -/
theorem translated_absolute_row_unbounded (hRH : _root_.RiemannHypothesis)
    (f : testSpace.Vector) (h : ℝ) (hf : 0 < form f.val) (m : ℕ) (hm : 0 < m) (B : ℝ) :
    ∃ J : Finset ℕ, (∀ n ∈ J, m ≤ n) ∧
      B < ∑ n ∈ J, ((min m n : ℕ) : ℝ) *
        |(hermitianForm.toFun f (SchurTranslates.shift (n*h) f)).re| := by
  let a := form f.val / 2
  have ha : 0 < a := by dsimp [a]; positivity
  have hmf : 0 < (m:ℝ)*a := mul_pos (by exact_mod_cast hm) ha
  obtain ⟨k, hk⟩ := exists_nat_gt (B/((m:ℝ)*a))
  let g (n : ℕ) := (hermitianForm.toFun f (SchurTranslates.shift (n*h) f)).re
  have hfreq : ∃ᶠ n : ℕ in atTop, a < g n := frequently_atTop.2
    (translated_correlation_recurrence hRH f h (a := a) (by dsimp [a]; linarith))
  have hi := Nat.frequently_atTop_iff_infinite.1 (hfreq.and_eventually (eventually_ge_atTop m))
  obtain ⟨J, hJ, hcard⟩ := hi.exists_subset_card_eq k
  refine ⟨J, fun n hn => (hJ hn).2, ?_⟩
  calc
    B < (k:ℝ)*((m:ℝ)*a) := (div_lt_iff₀ hmf).1 hk
    _ = ∑ _n ∈ J, (m:ℝ)*a := by simp [hcard]
    _ ≤ _ := sum_le_sum fun n hn => by
      obtain ⟨hgn, hmn⟩ := hJ hn
      rw [min_eq_left hmn]
      exact mul_le_mul_of_nonneg_left (hgn.le.trans (le_abs_self _)) (Nat.cast_nonneg _)

end GRWTSK.NumberTheory.WeilCenteredArithmetic.BlockLocalization
