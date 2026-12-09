import GRWTSK.DynamicalSystemsAndErgodicTheory.RadialCantorTopology
import Mathlib.Topology.Homeomorph.Lemmas

/-!
# Binary itineraries of the escape frontier of `z ↦ z² − 3`

The bit at time `n` is true on the positive branch and false on the negative branch.
Every finite prefix is realized by prepending inverse branches to the fixed point
`β`. Compactness gives existence for an infinite itinerary; the quantitative
prefix estimate gives uniqueness. The coding conjugates iteration to left shift.
-/

namespace GRWTSK.Radial.CantorItinerary

noncomputable section

open GRWTSK.Radial.CantorJulia GRWTSK.Radial.CantorTopology
open Set Filter
open scoped Topology

abbrev Filled := ↥filledSet
abbrev Bits := ℕ → Bool

instance : CompactSpace Filled := isCompact_iff_compactSpace.mp isCompact_filledSet

def re (x : Filled) : ℝ := (x : ℂ).re

theorem continuous_re : Continuous re :=
  Complex.continuous_re.comp continuous_subtype_val

theorem ofReal_re (x : Filled) : ((re x : ℝ) : ℂ) = (x : ℂ) := by
  apply Complex.ext
  · simp [re]
  · simpa using (im_eq_zero_of_bounded (x : ℂ) x.property).symm

theorem survivor_re (x : Filled) : RealSurvivor (re x) :=
  (realSurvivor_iff_filledSet (re x)).mpr (by rw [ofReal_re]; exact x.property)

def point (x : ℝ) (hx : RealSurvivor x) : Filled :=
  ⟨(x : ℂ), (realSurvivor_iff_filledSet x).mp hx⟩

@[simp] theorem re_point (x : ℝ) (hx : RealSurvivor x) : re (point x hx) = x := by
  simp [re, point]

theorem ext_re {x y : Filled} (h : re x = re y) : x = y := by
  apply Subtype.ext
  rw [← ofReal_re x, ← ofReal_re y, h]

def advance (x : Filled) : Filled :=
  point (re x ^ 2 - 3) (realSurvivor_forward (survivor_re x))

@[simp] theorem re_advance (x : Filled) : re (advance x) = re x ^ 2 - 3 := re_point ..

theorem coe_advance (x : Filled) : ((advance x : Filled) : ℂ) = (x : ℂ)^2 - 3 := by
  change (((re x ^ 2 - 3 : ℝ)) : ℂ) = _
  push_cast
  rw [ofReal_re]

theorem continuous_advance : Continuous advance := by
  apply continuous_induced_rng.2
  change Continuous (fun x : Filled => (advance x : ℂ))
  simp only [coe_advance]
  exact (continuous_subtype_val.pow 2).sub continuous_const

theorem abs_re_ge_alpha (x : Filled) : alpha ≤ |re x| := by
  simpa [orbit, re] using abs_re_lower_of_bounded (x : ℂ) x.property 0

theorem re_ne_zero (x : Filled) : re x ≠ 0 := by
  intro h
  have hgap := abs_re_ge_alpha x
  rw [h, abs_zero] at hgap
  linarith [alpha_gt_half]

def symbol (x : Filled) : Bool := decide (0 < re x)

theorem continuous_symbol : Continuous symbol := by
  rw [continuous_def]
  intro U _
  rw [isOpen_iff_mem_nhds]
  intro x hx
  by_cases h : 0 < re x
  · have hN : re ⁻¹' Ioi 0 ∈ 𝓝 x :=
      (isOpen_Ioi.preimage continuous_re).mem_nhds h
    apply Filter.mem_of_superset hN
    intro y hy
    change 0 < re y at hy
    change symbol y ∈ U
    change symbol x ∈ U at hx
    simpa [symbol, hy, h] using hx
  · have hxneg : re x < 0 := lt_of_le_of_ne (le_of_not_gt h) (re_ne_zero x)
    have hN : re ⁻¹' Iio 0 ∈ 𝓝 x :=
      (isOpen_Iio.preimage continuous_re).mem_nhds hxneg
    apply Filter.mem_of_superset hN
    intro y hy
    change re y < 0 at hy
    change symbol y ∈ U
    change symbol x ∈ U at hx
    simpa [symbol, h, not_lt_of_ge hy.le] using hx

def itinerary (x : Filled) : Bits
  | 0 => symbol x
  | n + 1 => itinerary (advance x) n

def shift (s : Bits) : Bits := fun n => s (n + 1)

theorem itinerary_advance (x : Filled) : itinerary (advance x) = shift (itinerary x) := rfl

theorem orbit_succ_from_advance (x : Filled) (n : ℕ) :
    orbit (x : ℂ) (n + 1) = orbit (advance x : ℂ) n := by
  induction n with
  | zero => exact (coe_advance x).symm
  | succ n ih => simpa only [orbit] using congrArg (fun w : ℂ => w ^ 2 - 3) ih

theorem itinerary_eq_orbit_sign (x : Filled) (n : ℕ) :
    itinerary x n = decide (0 < (orbit (x : ℂ) n).re) := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    change itinerary (advance x) n = _
    rw [orbit_succ_from_advance]
    exact ih (advance x)

theorem continuous_itinerary : Continuous itinerary := by
  apply continuous_pi
  intro n
  induction n with
  | zero => exact continuous_symbol
  | succ n ih => exact ih.comp continuous_advance

def selector (b : Bool) : ℝ := if b then 1 else -1

def prepend (b : Bool) (x : Filled) : Filled :=
  point (branchAt (selector b) (re x)) (branchAt_survivor _ (survivor_re x))

@[simp] theorem re_prepend (b : Bool) (x : Filled) :
    re (prepend b x) = branchAt (selector b) (re x) := re_point ..

@[simp] theorem advance_prepend (b : Bool) (x : Filled) :
    advance (prepend b x) = x := by
  apply ext_re
  rw [re_advance, re_prepend]
  exact branchAt_right_inverse _ _ (realSurvivor_mem_interval (survivor_re x))

@[simp] theorem symbol_prepend (b : Bool) (x : Filled) :
    symbol (prepend b x) = b := by
  have hx := realSurvivor_mem_interval (survivor_re x)
  have hp := positiveBranch_mem (re x) hx
  have hn := negativeBranch_mem (re x) hx
  cases b with
  | false =>
    have hz : re (prepend false x) < 0 := by
      rw [re_prepend]
      have ht : ¬ (0 : ℝ) ≤ -1 := by norm_num
      simpa [selector, branchAt, ht] using (lt_of_le_of_lt hn.2 (by linarith [alpha_gt_half] : -alpha < 0))
    simp only [symbol, not_lt_of_ge hz.le, decide_false]
  | true =>
    have hz : 0 < re (prepend true x) := by
      rw [re_prepend]
      simpa [selector, branchAt] using (lt_of_lt_of_le (by linarith [alpha_gt_half] : 0 < alpha) hp.1)
    simp only [symbol, hz, decide_true]

theorem re_reconstruct (x : Filled) :
    branchAt (selector (symbol x)) (re (advance x)) = re x := by
  rw [re_advance]
  by_cases h : 0 < re x
  · simpa [symbol, selector, branchAt, h, h.le] using branchAt_left_inverse (re x)
  · have h' : ¬ 0 ≤ re x := not_le.mpr (lt_of_le_of_ne (le_of_not_gt h) (re_ne_zero x))
    have ht : ¬ (0 : ℝ) ≤ -1 := by norm_num
    simpa [symbol, selector, branchAt, h, h', ht] using branchAt_left_inverse (re x)

def Prefix (s : Bits) (n : ℕ) : Set Filled :=
  {x | ∀ k < n, itinerary x k = s k}

theorem isClosed_prefix (s : Bits) (n : ℕ) : IsClosed (Prefix s n) := by
  have heq : Prefix s n = ⋂ k : Fin n, {x : Filled | itinerary x k = s k} := by
    ext x
    simp only [Prefix, mem_ofPred_eq, mem_iInter]
    exact ⟨fun h k => h k k.isLt, fun h k hk => h ⟨k, hk⟩⟩
  rw [heq]
  exact isClosed_iInter (fun k =>
    isClosed_eq ((continuous_apply (↑k : ℕ)).comp continuous_itinerary) continuous_const)

theorem prefix_nonempty (s : Bits) (n : ℕ) : (Prefix s n).Nonempty := by
  induction n generalizing s with
  | zero =>
    exact ⟨point beta realSurvivor_beta, fun k hk => (Nat.not_lt_zero k hk).elim⟩
  | succ n ih =>
    obtain ⟨x, hx⟩ := ih (shift s)
    refine ⟨prepend (s 0) x, ?_⟩
    intro k hk
    cases k with
    | zero => exact symbol_prepend _ _
    | succ k =>
      change itinerary (advance (prepend (s 0) x)) k = s (k + 1)
      rw [advance_prepend]
      exact hx k (Nat.lt_of_succ_lt_succ hk)

theorem itinerary_surjective : Function.Surjective itinerary := by
  intro s
  obtain ⟨x, hx⟩ := IsCompact.nonempty_iInter_of_sequence_nonempty_isCompact_isClosed
    (Prefix s) (fun n x hx k hk => hx k (Nat.lt_succ_of_lt hk))
    (prefix_nonempty s) (isClosed_prefix s 0).isCompact (isClosed_prefix s)
  refine ⟨x, funext (fun k => ?_)⟩
  exact (mem_iInter.mp hx (k + 1)) k (Nat.lt_succ_self k)

/-- Points agreeing on the first `n` bits lie within `2β qⁿ` on the real axis. -/
theorem abs_sub_le_of_prefix (x y : Filled) (n : ℕ)
    (h : ∀ k < n, itinerary x k = itinerary y k) :
    |re x - re y| ≤ 2 * beta * contraction ^ n := by
  induction n generalizing x y with
  | zero =>
    have hx := realSurvivor_mem_interval (survivor_re x)
    have hy := realSurvivor_mem_interval (survivor_re y)
    rw [pow_zero, mul_one, abs_le]
    constructor <;> linarith [hx.1, hx.2, hy.1, hy.2]
  | succ n ih =>
    have hs : symbol x = symbol y := h 0 (Nat.zero_lt_succ n)
    have ht := ih (advance x) (advance y)
      (fun k hk => h (k + 1) (Nat.succ_lt_succ hk))
    have hx := realSurvivor_mem_interval (survivor_re (advance x))
    have hy := realSurvivor_mem_interval (survivor_re (advance y))
    calc
      |re x - re y| =
          |branchAt (selector (symbol x)) (re (advance x)) -
            branchAt (selector (symbol x)) (re (advance y))| := by
        conv_rhs => rw [re_reconstruct x, hs, re_reconstruct y]
      _ ≤ contraction * |re (advance x) - re (advance y)| :=
        branchAt_lipschitz _ _ _ hx hy
      _ ≤ contraction * (2 * beta * contraction ^ n) :=
        mul_le_mul_of_nonneg_left ht inverse_branch_contraction_constant.1.le
      _ = 2 * beta * contraction ^ (n + 1) := by rw [pow_succ]; ring

theorem dist_le_of_prefix (x y : Filled) (n : ℕ)
    (h : ∀ k < n, itinerary x k = itinerary y k) :
    dist (x : ℂ) (y : ℂ) ≤ 2 * beta * contraction ^ n := by
  calc
    dist (x : ℂ) (y : ℂ) = dist (re x : ℂ) (re y : ℂ) := by
      rw [ofReal_re, ofReal_re]
    _ = |re x - re y| := by
      rw [dist_eq_norm, ← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs]
    _ ≤ _ := abs_sub_le_of_prefix x y n h

theorem itinerary_injective : Function.Injective itinerary := by
  intro x y h
  apply ext_re
  have hq : 0 ≤ contraction := inverse_branch_contraction_constant.1.le
  have hq' : contraction < 1 := inverse_branch_contraction_constant.2
  have ht : Tendsto (fun n : ℕ => 2 * beta * contraction ^ n) atTop (𝓝 0) := by
    simpa only [mul_zero] using
      (tendsto_pow_atTop_nhds_zero_of_lt_one hq hq').const_mul (2 * beta)
  have hle : |re x - re y| ≤ 0 :=
    le_of_tendsto_of_tendsto' tendsto_const_nhds ht (fun n =>
      abs_sub_le_of_prefix x y n (fun k _ => congrFun h k))
  exact sub_eq_zero.mp (abs_eq_zero.mp (le_antisymm hle (abs_nonneg _)))

/-- The concrete filled Julia set is homeomorphic to the binary product space. -/
def itineraryHomeomorph : Filled ≃ₜ Bits :=
  Continuous.homeoOfEquivCompactToT2
    (f := Equiv.ofBijective itinerary ⟨itinerary_injective, itinerary_surjective⟩)
    continuous_itinerary

theorem itineraryHomeomorph_conj :
    Function.Semiconj itineraryHomeomorph advance shift := itinerary_advance

/-- The same coding on the actual frontier of the complex escape basin. -/
def frontierHomeomorph : ↥(frontier escapeBasin) ≃ₜ Bits :=
  (Homeomorph.setCongr frontier_escapeBasin).trans itineraryHomeomorph

def frontierAdvance (x : ↥(frontier escapeBasin)) : ↥(frontier escapeBasin) :=
  ⟨(x : ℂ)^2 - 3, by
    let z : Filled := Homeomorph.setCongr frontier_escapeBasin x
    have h : (z : ℂ)^2 - 3 ∈ filledSet := by
      have hz := (advance z).property
      rwa [coe_advance] at hz
    exact Eq.mpr (congrArg (fun s : Set ℂ => (x : ℂ)^2 - 3 ∈ s) frontier_escapeBasin) h⟩

theorem frontierHomeomorph_conj : Function.Semiconj frontierHomeomorph frontierAdvance shift := by
  intro x
  change itinerary (⟨(x : ℂ)^2 - 3, _⟩ : Filled) =
    shift (itinerary (⟨(x : ℂ), _⟩ : Filled))
  rw [← itinerary_advance]
  congr 1
  apply Subtype.ext
  exact (coe_advance (Homeomorph.setCongr frontier_escapeBasin x)).symm

end

end GRWTSK.Radial.CantorItinerary
