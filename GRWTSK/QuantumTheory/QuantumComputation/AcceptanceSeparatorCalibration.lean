/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.IntegerFactorizationReductions

/-! # Calibrating a Boolean separator on an integer grid

Reuse the dyadic search and its query transcript. Opposite endpoint values
suffice to locate a rising edge. Order preservation is used only when extending
its two labels to the entire grid interval. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.AcceptanceSeparatorCalibration

open IntegerFactorization.Reductions

private theorem bisect_crossing (ask : ℕ → Bool) (d lo : ℕ)
    (hl : ask lo = false) (hr : ask (lo + 2 ^ d) = true) :
    let edge := (bisect ask d lo).1
    lo < edge ∧ edge ≤ lo + 2 ^ d ∧ ask (edge - 1) = false ∧ ask edge = true := by
  induction d generalizing lo with
  | zero => simpa [bisect, hl] using hr
  | succ d ih =>
    let mid := lo + 2 ^ d
    have hmid : lo < mid := Nat.lt_add_of_pos_right (Nat.two_pow_pos d)
    have hend : mid + 2 ^ d = lo + 2 ^ (d + 1) := by dsimp [mid]; rw [pow_succ]; omega
    cases hm : ask mid with
    | false =>
      obtain ⟨hlo, hhi, hf, ht⟩ := ih mid hm (hend ▸ hr)
      change ask (lo + 2 ^ d) = false at hm
      simp only [bisect, hm, Bool.false_eq_true, ↓reduceIte]
      exact ⟨hmid.trans hlo, hhi.trans_eq hend, hf, ht⟩
    | true =>
      obtain ⟨hlo, hhi, hf, ht⟩ := ih lo hl hm
      have hlast : mid ≤ lo + 2 ^ (d + 1) := by omega
      change ask (lo + 2 ^ d) = true at hm
      simp only [bisect, hm, ↓reduceIte]
      exact ⟨hlo, hhi.trans hlast, hf, ht⟩

/-- Return the upper endpoint of an adjacent rising edge and the integer
thresholds queried along the way. The starting interval is `[lo, lo+2^d]`. -/
def calibrate (D : ℤ → Bool) (d : ℕ) (lo : ℤ) : ℤ × List ℤ :=
  let result := bisect (fun k => D (lo + k)) d 0
  (lo + result.1, result.2.map (fun k : ℕ => lo + (k : ℤ)))

/-- Exactly `d` midpoint queries, irrespective of the separator's answers. -/
theorem calibrate_length (D : ℤ → Bool) (d : ℕ) (lo : ℤ) :
    (calibrate D d lo).2.length = d := by simp [calibrate, bisect_length]

/-- Every midpoint query lies strictly between the supplied endpoints. -/
theorem calibrate_queries_inside (D : ℤ → Bool) (d : ℕ) (lo j : ℤ)
    (hj : j ∈ (calibrate D d lo).2) : lo < j ∧ j < lo + 2 ^ d := by
  change j ∈ (bisect (fun k => D (lo + k)) d 0).2.map (fun k : ℕ => lo + k) at hj
  obtain ⟨k, hk, rfl⟩ := List.mem_map.mp hj
  obtain ⟨h₁, h₂⟩ := bisect_query_bounds (fun k => D (lo + k)) d 0 k hk
  simp only [Nat.zero_add] at h₂
  have hk₁ : (0 : ℤ) < k := by exact_mod_cast h₁
  have hk₂ : (k : ℤ) < 2 ^ d := by exact_mod_cast h₂
  omega

/-- The result is the upper endpoint of a `false,true` edge, even if `D`
changes value many times between the two original endpoints. -/
theorem calibrate_crossing (D : ℤ → Bool) (d : ℕ) (lo : ℤ)
    (hl : D lo = false) (hr : D (lo + 2 ^ d) = true) :
    let e := (calibrate D d lo).1
    lo < e ∧ e ≤ lo + 2 ^ d ∧ D (e - 1) = false ∧ D e = true := by
  let ask (k : ℕ) := D (lo + k)
  have ha : ask 0 = false := by simpa [ask] using hl
  have hb : ask (0 + 2 ^ d) = true := by simpa [ask] using hr
  obtain ⟨hlo, hhi, hf, ht⟩ := bisect_crossing ask d 0 ha hb
  let k := (bisect ask d 0).1
  change 0 < k at hlo
  change k ≤ 0 + 2 ^ d at hhi
  change D (lo + ((k - 1 : ℕ) : ℤ)) = false at hf
  change D (lo + k) = true at ht
  change lo < lo + (k : ℤ) ∧ lo + (k : ℤ) ≤ lo + 2 ^ d ∧ _
  have hk : (0 : ℤ) < k := by exact_mod_cast hlo
  have hu : (k : ℤ) ≤ 2 ^ d := by exact_mod_cast (Nat.zero_add _ ▸ hhi)
  have he : lo + ((k - 1 : ℕ) : ℤ) = lo + (k : ℤ) - 1 := by omega
  exact ⟨by omega, by omega, he ▸ hf, ht⟩

/-- For an increasing separator on the queried interval, translating the
calibrated edge to `t` implements comparison with `t` wherever the query fits. -/
theorem translate_edge {D : ℤ → Bool} {lo hi e t x : ℤ}
    (hmono : MonotoneOn D (Set.Icc lo hi)) (he₀ : e - 1 ∈ Set.Icc lo hi)
    (he₁ : e ∈ Set.Icc lo hi) (hf : D (e - 1) = false) (ht : D e = true)
    (hx : e + x - t ∈ Set.Icc lo hi) : D (e + x - t) = true ↔ t ≤ x := by
  constructor
  · intro h
    by_contra! hlt
    have hbad := hmono hx he₀ (show e + x - t ≤ e - 1 by omega)
    rw [h, hf] at hbad
    exact absurd hbad (by decide)
  · intro h
    have hgood := hmono he₁ hx (show e ≤ e + x - t by omega)
    rw [ht] at hgood
    cases hb : D (e + x - t) with
    | false => rw [hb] at hgood; exact absurd hgood (by decide)
    | true => rfl

/-- The executable calibration supplies the edge used for the translated comparison. -/
theorem calibrated_threshold (D : ℤ → Bool) (d : ℕ) (lo t x : ℤ)
    (hl : D lo = false) (hr : D (lo + 2 ^ d) = true)
    (hmono : MonotoneOn D (Set.Icc lo (lo + 2 ^ d)))
    (hx : (calibrate D d lo).1 + x - t ∈ Set.Icc lo (lo + 2 ^ d)) :
    D ((calibrate D d lo).1 + x - t) = true ↔ t ≤ x := by
  obtain ⟨hlo, hhi, hf, ht⟩ := calibrate_crossing D d lo hl hr
  exact translate_edge hmono ⟨by omega, by omega⟩ ⟨hlo.le, hhi⟩ hf ht hx

/-- At distinct slopes, the two simultaneous intercepts determine the index,
regardless of the common shift assigned to that index. -/
theorem intercept_pair_injective (shift : ℤ → ℤ) {S T : ℤ} (hne : S ≠ T) :
    Function.Injective (fun j : ℤ => (shift j + j * S, shift j + j * T)) := by
  intro i j hij
  have h₁ : shift i + i * S = shift j + j * S := congrArg Prod.fst hij
  have h₂ : shift i + i * T = shift j + j * T := congrArg Prod.snd hij
  apply mul_right_cancel₀ (sub_ne_zero.mpr hne)
  rw [mul_sub, mul_sub]
  omega

/-- If more than `K²` distinct indices are sampled, at most one integer slope
can produce at most `K` distinct intercepts on that sample. -/
theorem slope_unique_of_few_intercepts (J : Finset ℤ) (shift : ℤ → ℤ) (K : ℕ) {S T : ℤ}
    (hJ : K ^ 2 < J.card)
    (hS : (J.image (fun j => shift j + j * S)).card ≤ K)
    (hT : (J.image (fun j => shift j + j * T)).card ≤ K) : S = T := by
  by_contra hne
  let A := J.image (fun j => shift j + j * S)
  let B := J.image (fun j => shift j + j * T)
  have hmap : J.card ≤ (A ×ˢ B).card := by
    apply Finset.card_le_card_of_injOn (fun j => (shift j + j * S, shift j + j * T))
    · intro j hj
      exact Finset.mem_product.mpr ⟨Finset.mem_image_of_mem _ hj, Finset.mem_image_of_mem _ hj⟩
    · exact (intercept_pair_injective shift hne).injOn
  rw [Finset.card_product] at hmap
  exact (Nat.not_le_of_lt hJ) (by simpa only [pow_two] using hmap.trans (Nat.mul_le_mul hS hT))

/-- A Boolean sequence with opposite endpoint labels contains a rising step. -/
theorem exists_rising_step (label : ℕ → Bool) (n : ℕ)
    (hl : label 0 = false) (hr : label n = true) :
    ∃ i < n, label i = false ∧ label (i + 1) = true := by
  induction n with
  | zero => simp [hl] at hr
  | succ n ih =>
    cases hn : label n with
    | false => exact ⟨n, by omega, hn, hr⟩
    | true =>
      obtain ⟨i, hi, h₀, h₁⟩ := ih hn
      exact ⟨i, by omega, h₀, h₁⟩

/-- A separator with a wide lower false band and upper true band must switch
across every positive stride up to `M`, with both indices in `[4M,12M]`.
The inequalities avoid rounding the one-third and two-thirds cutoffs. -/
theorem exists_central_stride_crossing (label : ℕ → Bool) (M h : ℕ)
    (hpos : 0 < h) (hsmall : h ≤ M)
    (low : ∀ z, 3 * z ≤ 16 * M → label z = false)
    (high : ∀ z, 32 * M ≤ 3 * z → z ≤ 16 * M → label z = true) :
    ∃ z, 4 * M ≤ z ∧ z + h ≤ 12 * M ∧ label z = false ∧ label (z + h) = true := by
  let k := 8 * M / h
  have hdiv : 8 * M % h + h * k = 8 * M := Nat.mod_add_div _ _
  have hrem := Nat.mod_lt (8 * M) hpos
  let point (i : ℕ) := 4 * M + h * i
  have h₀ : label (point 0) = false := by apply low; simp [point]; omega
  have h₁ : label (point k) = true := by apply high <;> dsimp [point] <;> omega
  obtain ⟨i, hi, hf, ht⟩ := exists_rising_step (fun i => label (point i)) k h₀ h₁
  have hnext : point (i + 1) = point i + h := by simp [point, Nat.mul_succ, Nat.add_assoc]
  have hbound : h * (i + 1) ≤ h * k := Nat.mul_le_mul_left h hi
  refine ⟨point i, by dsimp [point]; omega, ?_, hf, hnext ▸ ht⟩
  rw [← hnext]
  dsimp [point]
  omega

/-- The first true entry in a finite interval, with no restriction past it. -/
def FirstTrueOn (label : ℕ → Bool) (lo hi u : ℕ) : Prop :=
  lo ≤ u ∧ u ≤ hi ∧ label u = true ∧ ∀ i, lo ≤ i → i < u → label i = false

/-- Translating the table by `S` moves its first true entry from `u` to
`u−S` if the translated interval starts in the original prefix and reaches `u`. -/
theorem first_true_shift {label : ℕ → Bool} {lo hi u S start stop : ℕ}
    (hfirst : FirstTrueOn label lo hi u) (hstart : lo ≤ start + S)
    (hcover₀ : start + S ≤ u) (hcover₁ : u ≤ stop + S) :
    FirstTrueOn (fun i => label (i + S)) start stop (u - S) := by
  obtain ⟨_, _, hu, hprefix⟩ := hfirst
  have htranslate : u - S + S = u := by omega
  refine ⟨by omega, by omega, by simpa only [htranslate] using hu, ?_⟩
  intro i hi₀ hi₁
  exact hprefix (i + S) (by omega) (by omega)

end GRWTSK.QuantumComputation.AcceptanceSeparatorCalibration
