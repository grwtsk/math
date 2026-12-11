/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.PSeries
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# The defect in the one-block arithmetic gamma multiplier

The parameter `x` is squared angular frequency. The reindexed gamma atoms have
mass `α⁻³` and Stieltjes node `α⁻²`, with `α = 2(J+i)+1/2`. The sign and
variance below concern the gamma difference; the prime and pole forms cancel
when subtracting the bounded approximation from the exact Weil form.
-/

namespace GRWTSK.WeilStieltjesWindowDefect

noncomputable section

/-- Scalar Stieltjes kernel in squared angular frequency. -/
def kernel (x u : ℝ) : ℝ := x / (1 + x * u)

/-- Twice the weighted quadratic remainder after centering a Stieltjes atom. -/
def atomDefect (w u v x : ℝ) : ℝ :=
  2 * w * (u - v)^2 * kernel x u * (kernel x v)^2

theorem kernel_nonneg {x u : ℝ} (hx : 0 ≤ x) (hu : 0 ≤ u) : 0 ≤ kernel x u := by
  unfold kernel
  positivity

theorem kernel_le_frequency {x u : ℝ} (hx : 0 ≤ x) (hu : 0 ≤ u) : kernel x u ≤ x := by
  unfold kernel
  apply (div_le_iff₀ (by positivity)).2
  nlinarith [mul_nonneg hx (mul_nonneg hx hu)]

theorem kernel_mono {x y u : ℝ} (hx : 0 ≤ x) (hxy : x ≤ y) (hu : 0 ≤ u) :
    kernel x u ≤ kernel y u := by
  have hy := hx.trans hxy
  unfold kernel
  apply (div_le_div_iff₀ (by positivity) (by positivity)).2
  nlinarith

theorem atomDefect_nonneg {w u v x : ℝ} (hw : 0 ≤ w) (hu : 0 ≤ u) (hx : 0 ≤ x) :
    0 ≤ atomDefect w u v x := by
  unfold atomDefect
  have := kernel_nonneg hx hu
  positivity

theorem atomDefect_mono {w u v x y : ℝ} (hw : 0 ≤ w) (hu : 0 ≤ u) (hv : 0 ≤ v)
    (hx : 0 ≤ x) (hxy : x ≤ y) : atomDefect w u v x ≤ atomDefect w u v y := by
  unfold atomDefect
  gcongr
  · have := kernel_nonneg (hx.trans hxy) hu
    positivity
  · exact kernel_mono hx hxy hu
  · exact kernel_nonneg hx hv
  · exact kernel_mono hx hxy hv

/-- Exact atom identity, including its linear term. -/
theorem atom_center (w : ℝ) {u v x : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) (hx : 0 ≤ x) :
    atomDefect w u v x =
      2 * w * kernel x u - 2 * w * kernel x v +
        2 * (w*u - w*v) * (kernel x v)^2 := by
  unfold atomDefect kernel
  field_simp [show 0 < 1 + x*u by positivity, show 0 < 1 + x*v by positivity]
  all_goals ring

def alpha (J i : ℕ) : ℝ := 2 * ((J:ℝ) + i) + 1/2
def weight (J i : ℕ) : ℝ := ((alpha J i)^3)⁻¹
def node (J i : ℕ) : ℝ := ((alpha J i)^2)⁻¹
def mass (J : ℕ) : ℝ := ∑' i, weight J i
def firstMoment (J : ℕ) : ℝ := ∑' i, weight J i * node J i
def meanNode (J : ℕ) : ℝ := firstMoment J / mass J
/-- The finite exact head cancels between the two multipliers. -/
def gammaTail (J : ℕ) (x : ℝ) : ℝ := ∑' i, 2 * weight J i * kernel x (node J i)
def compressedTail (J : ℕ) (x : ℝ) : ℝ := 2 * mass J * kernel x (meanNode J)

theorem weight_pos (J i : ℕ) : 0 < weight J i := by unfold weight alpha; positivity
theorem node_pos (J i : ℕ) : 0 < node J i := by unfold node alpha; positivity

theorem node_le {J : ℕ} (hJ : 1 ≤ J) (i : ℕ) : node J i ≤ 4/25 := by
  have hj : (1:ℝ) ≤ J := by exact_mod_cast hJ
  have ha : 5/2 ≤ alpha J i := by unfold alpha; linarith [show 0 ≤ (i:ℝ) by positivity]
  unfold node
  rw [inv_eq_one_div]
  apply (div_le_iff₀ (by positivity : 0 < (alpha J i)^2)).2
  nlinarith [sq_nonneg (alpha J i - 5/2)]

theorem summable_weight {J : ℕ} (hJ : 1 ≤ J) : Summable (weight J) := by
  have hj : (1:ℝ) ≤ J := by exact_mod_cast hJ
  have hs := (summable_nat_add_iff (f := fun n : ℕ => ((n:ℝ)^3)⁻¹) 1).2
    ((Real.summable_nat_pow_inv (p := 3)).2 (by decide))
  apply Summable.of_nonneg_of_le (fun i => (weight_pos J i).le) _ hs
  intro i
  unfold weight
  have ha : ((i+1:ℕ):ℝ) ≤ alpha J i := by
    push_cast
    unfold alpha
    linarith [show 0 ≤ (i:ℝ) by positivity]
  exact inv_anti₀ (by positivity) (by gcongr)

theorem summable_first {J : ℕ} (hJ : 1 ≤ J) :
    Summable (fun i => weight J i * node J i) := by
  apply Summable.of_nonneg_of_le (fun i => mul_nonneg (weight_pos J i).le (node_pos J i).le)
    (fun i => mul_le_mul_of_nonneg_left (node_le hJ i) (weight_pos J i).le)
    ((summable_weight hJ).mul_right (4/25))

theorem mass_pos {J : ℕ} (hJ : 1 ≤ J) : 0 < mass J := by
  exact (summable_weight hJ).tsum_pos (fun i => (weight_pos J i).le) 0 (weight_pos J 0)

theorem mean_bounds {J : ℕ} (hJ : 1 ≤ J) : 0 ≤ meanNode J ∧ meanNode J ≤ 4/25 := by
  have hm := mass_pos hJ
  have hf : 0 ≤ firstMoment J :=
    tsum_nonneg (fun i => mul_nonneg (weight_pos J i).le (node_pos J i).le)
  refine ⟨div_nonneg hf hm.le, (div_le_iff₀ hm).2 ?_⟩
  have h := (summable_first hJ).tsum_le_tsum
    (fun i => mul_le_mul_of_nonneg_left (node_le hJ i) (weight_pos J i).le)
    ((summable_weight hJ).mul_right (4/25))
  simpa [tsum_mul_right, mass, firstMoment, mul_comm (4/25:ℝ)] using h

private theorem sumCenter {J : ℕ} (hJ : 1 ≤ J) (x : ℝ) (hx : 0 ≤ x) :
    HasSum (fun i => atomDefect (weight J i) (node J i) (meanNode J) x)
      (gammaTail J x - compressedTail J x) := by
  let w := weight J
  let u := node J
  let v := meanNode J
  have hw := summable_weight hJ
  have hu := summable_first hJ
  have hv := (mean_bounds hJ).1
  have hE : Summable (fun i => 2*w i * kernel x (u i)) := by
    apply Summable.of_nonneg_of_le
    · intro i; exact mul_nonneg (by have := weight_pos J i; dsimp [w]; positivity)
        (kernel_nonneg hx (node_pos J i).le)
    · intro i
      exact mul_le_mul_of_nonneg_left (kernel_le_frequency hx (node_pos J i).le)
        (by have := weight_pos J i; dsimp [w]; positivity)
    · exact (hw.mul_left 2).mul_right x
  have hc := (hw.hasSum.mul_left 2).mul_right (kernel x v)
  have hlin := ((hu.hasSum.sub (hw.hasSum.mul_right v)).mul_left 2).mul_right ((kernel x v)^2)
  have h := (hE.hasSum.sub hc).add hlin
  have hzero : firstMoment J - mass J * v = 0 := by
    dsimp [v, meanNode]
    field_simp [(mass_pos hJ).ne']
    all_goals ring
  change HasSum _ (gammaTail J x - compressedTail J x +
    2 * (firstMoment J - mass J * v) * (kernel x v)^2) at h
  rw [hzero] at h
  simp only [mul_zero, zero_mul, add_zero] at h
  exact h.congr_fun fun i => atom_center (w i) (node_pos J i).le hv hx

/-- Countable one-block Jensen remainder for the actual reindexed gamma atoms. -/
theorem gammaTail_sub_compressed {J : ℕ} (hJ : 1 ≤ J) {x : ℝ} (hx : 0 ≤ x) :
    gammaTail J x - compressedTail J x =
      ∑' i, atomDefect (weight J i) (node J i) (meanNode J) x :=
  (sumCenter hJ x hx).tsum_eq.symm

theorem loss_mono {J : ℕ} (hJ : 1 ≤ J) {x y : ℝ} (hx : 0 ≤ x) (hxy : x ≤ y) :
    gammaTail J x - compressedTail J x ≤ gammaTail J y - compressedTail J y := by
  rw [gammaTail_sub_compressed hJ hx, gammaTail_sub_compressed hJ (hx.trans hxy)]
  exact (sumCenter hJ x hx).summable.tsum_le_tsum
    (fun i => atomDefect_mono (weight_pos J i).le (node_pos J i).le (mean_bounds hJ).1 hx hxy)
    (sumCenter hJ y (hx.trans hxy)).summable

private theorem atom_floor {w u v x : ℝ} (hw : 0 ≤ w) (hu : 0 ≤ u) (hu' : u ≤ 4/25)
    (hv : 0 ≤ v) (hv' : v ≤ 4/25) (hx : 0 ≤ x) (hx' : x ≤ 1) :
    w * (u-v)^2 * x^3 ≤ atomDefect w u v x := by
  have hbound (z : ℝ) (hz : 0 ≤ z) (hz' : z ≤ 4/25) : x*(25/29) ≤ kernel x z := by
    unfold kernel
    apply (le_div_iff₀ (by positivity)).2
    have h := mul_le_mul hx' hz' hz (by norm_num)
    nlinarith [mul_nonneg hx (sub_nonneg.mpr h)]
  calc
    _ ≤ 2*w*(u-v)^2*(x*(25/29))*(x*(25/29))^2 := by
      nlinarith [mul_nonneg (mul_nonneg hw (sq_nonneg (u-v))) (pow_nonneg hx 3)]
    _ ≤ _ := by
      unfold atomDefect
      have hk := hbound u hu hu'
      have hk' := hbound v hv hv'
      have := kernel_nonneg hx hu
      gcongr

/-- Each of the two blocks has J indices and each mass is at least (8J)⁻³. -/
private theorem blockWeight {J i : ℕ} (hi : i < 3*J) :
    ((8 * (J:ℝ))^3)⁻¹ ≤ weight J i := by
  have h : i+1 ≤ 3*J := hi
  have hi' : (i:ℝ) + 1 ≤ 3 * (J:ℝ) := by exact_mod_cast h
  have ha : alpha J i ≤ 8 * (J:ℝ) := by unfold alpha; linarith
  have hpos : 0 ≤ alpha J i := by unfold alpha; positivity
  exact inv_anti₀ (by unfold alpha; positivity) (by gcongr)

private theorem nearNode {J i : ℕ} (hi : i < J) : ((4*(J:ℝ))^2)⁻¹ ≤ node J i := by
  have hi' : (i:ℝ) + 1 ≤ J := by exact_mod_cast (show i+1 ≤ J from hi)
  have ha : alpha J i ≤ 4 * (J:ℝ) := by unfold alpha; linarith
  have hpos : 0 ≤ alpha J i := by unfold alpha; positivity
  exact inv_anti₀ (by unfold alpha; positivity) (by gcongr)

private theorem farNode {J i : ℕ} (hJ : 1 ≤ J) (hi : 2*J ≤ i) :
    node J i ≤ ((6*(J:ℝ))^2)⁻¹ := by
  have hi' : 2*(J:ℝ) ≤ i := by exact_mod_cast hi
  have hj : 0 < (J:ℝ) := by exact_mod_cast (show 0 < J from hJ)
  have ha : 6*(J:ℝ) ≤ alpha J i := by unfold alpha; linarith
  exact inv_anti₀ (by positivity) (by gcongr)

private theorem separatedBlock {J : ℕ} (hJ : 1 ≤ J) (v : ℝ) :
    ∃ s : Finset ℕ, s.card = J ∧ ∀ i ∈ s, i < 3*J ∧
        (5 / (288 * (J:ℝ)^2))^2 ≤ (node J i - v)^2 := by
  have hj : 0 < (J:ℝ) := by exact_mod_cast (show 0 < J from hJ)
  let lo : ℝ := ((6*(J:ℝ))^2)⁻¹
  let hi : ℝ := ((4*(J:ℝ))^2)⁻¹
  let gap : ℝ := 5/(288*(J:ℝ)^2)
  have eg : hi - lo = 2*gap := by
    dsimp [hi, lo, gap]
    field_simp [hj.ne']
    all_goals ring
  have hg : 0 ≤ gap := by dsimp [gap]; positivity
  by_cases hm : v ≤ (lo+hi)/2
  · refine ⟨Finset.range J, Finset.card_range _, ?_⟩
    intro i hi_mem
    have hlt := Finset.mem_range.mp hi_mem
    have hn : hi ≤ node J i := nearNode hlt
    exact ⟨by omega, pow_le_pow_left₀ hg (by linarith : gap ≤ node J i - v) 2⟩
  · refine ⟨Finset.Ico (2*J) (3*J), ?_, ?_⟩
    · rw [Nat.card_Ico]; omega
    · intro i hi_mem
      obtain ⟨hl,hr⟩ := Finset.mem_Ico.mp hi_mem
      have hn : node J i ≤ lo := farNode hJ hl
      have he := pow_le_pow_left₀ hg (by linarith : gap ≤ v - node J i) 2
      exact ⟨hr, by nlinarith⟩

/-- The multiplier loss is bounded below on every high-frequency band.
The bound holds for every cutoff, including J=1. -/
theorem separated_gamma_floor {J : ℕ} (hJ : 1 ≤ J) {x y : ℝ}
    (hx : 0 ≤ x) (hx' : x ≤ 1) (hxy : x ≤ y) :
    25 / (512 * 288^2) * x^3 / (J:ℝ)^6 ≤ gammaTail J y - compressedTail J y := by
  have hj : 0 < (J:ℝ) := by exact_mod_cast (show 0 < J from hJ)
  let v := meanNode J
  let m : ℝ := ((8 * (J:ℝ))^3)⁻¹
  let g : ℝ := 5 / (288 * (J:ℝ)^2)
  obtain ⟨s, hc, hs⟩ := separatedBlock hJ v
  have hS := (sumCenter hJ x hx).summable.sum_le_tsum s (fun i _ =>
    atomDefect_nonneg (weight_pos J i).le (node_pos J i).le hx)
  apply le_trans _ (loss_mono hJ hx hxy)
  rw [gammaTail_sub_compressed hJ hx]
  apply le_trans _ hS
  calc
    _ = ∑ _i ∈ s, m*g^2*x^3 := by
      simp [hc, m, g]
      field_simp [hj.ne']
      all_goals ring
    _ ≤ _ := by
      apply Finset.sum_le_sum
      intro i hi
      obtain ⟨hb, hd⟩ := hs i hi
      calc
        _ ≤ weight J i * (node J i - v)^2 * x^3 := by
          have hw : m ≤ weight J i := blockWeight hb
          change g^2 ≤ _ at hd
          have := (weight_pos J i).le
          gcongr
        _ ≤ _ := atom_floor (weight_pos J i).le (node_pos J i).le (node_le hJ i)
          (mean_bounds hJ).1 (mean_bounds hJ).2 hx hx'

/-- Scalar Plancherel accounting: if low-band mass is at most N/π and the
rest pays the pointwise floor, then the total defect pays (1−1/π) of it. -/
theorem window_mass_floor {massLow massHigh normSq loss floor : ℝ} (hf : 0 ≤ floor)
    (hsplit : massLow + massHigh = normSq) (hband : massLow ≤ normSq / Real.pi)
    (hloss : floor * massHigh ≤ loss) :
    (1 - 1/Real.pi)*floor*normSq ≤ loss := by
  calc
    _ = floor * (normSq - normSq / Real.pi) := by ring
    _ ≤ floor * massHigh := by gcongr; linarith
    _ ≤ loss := hloss

end

end GRWTSK.WeilStieltjesWindowDefect
