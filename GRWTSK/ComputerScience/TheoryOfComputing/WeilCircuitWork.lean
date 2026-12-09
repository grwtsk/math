/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic

/-!
# Finite work and energy accounting for the Weil circuit program

These are finite algebraic consequences, not a proof that Weil positivity supplies
a universal circuit representation. In particular, `quadratic_energy_drop` takes
the quadratic update identity and correlation estimate as explicit hypotheses.
An application to the complete Weil form must independently establish that
identity, all comparisons, the source-specific selector, and its charged costs.

Consumers: prospective credits for parity refinement, transported residual
algorithms, and the conditional source-comparison work contract. The adjacent
Markdown file records the exact source correspondence and remaining obligations.

Contribution: OpenAI ChatGPT assisted derivation, Lean implementation and audit.
-/

set_option autoImplicit false

namespace GRWTSK.Complexity.WeilCircuitWork

open scoped BigOperators

/-! ## Exact binary-tree credits -/

/-- Credit for a complete binary tree of `remaining` splitting levels. -/
def treeCredit (remaining : ℕ) : ℕ := 2 ^ (remaining + 1) - 1

/-- Credit for a pending prefix; the splitting theorem assumes `depth < dimension`. -/
def pendingCredit (dimension depth : ℕ) : ℕ := treeCredit (dimension - depth)

theorem treeCredit_zero : treeCredit 0 = 1 := by
  norm_num [treeCredit]

theorem treeCredit_balance (remaining : ℕ) :
    treeCredit remaining + 1 = 2 * 2 ^ remaining := by
  have hp : 0 < (2 : ℕ) ^ remaining := pow_pos (by decide) _
  unfold treeCredit
  rw [pow_succ]
  omega

theorem treeCredit_pos (remaining : ℕ) : 0 < treeCredit remaining := by
  have hp : 0 < (2 : ℕ) ^ remaining := pow_pos (by decide) _
  have hb := treeCredit_balance remaining
  omega

theorem treeCredit_succ (remaining : ℕ) :
    treeCredit (remaining + 1) = 1 + 2 * treeCredit remaining := by
  have h0 := treeCredit_balance remaining
  have h1 := treeCredit_balance (remaining + 1)
  rw [pow_succ] at h1
  omega

theorem pendingCredit_closure (dimension : ℕ) :
    pendingCredit dimension dimension = 1 := by
  simp [pendingCredit, treeCredit_zero]

theorem pendingCredit_split (dimension depth : ℕ) (h : depth < dimension) :
    pendingCredit dimension depth = 1 + 2 * pendingCredit dimension (depth + 1) := by
  have hd : dimension - depth = (dimension - (depth + 1)) + 1 := by omega
  simp only [pendingCredit, hd, treeCredit_succ]

variable {ι : Type*}

/-- The source-computed route work, including one initial construction unit. -/
def routeWork (s : Finset ι) (dimension : ι → ℕ) : ℕ :=
  1 + ∑ j ∈ s, 2 ^ dimension j

/-- Total exact split and closure credit. -/
def routeNodes (s : Finset ι) (dimension : ι → ℕ) : ℕ :=
  ∑ j ∈ s, treeCredit (dimension j)

/-- Subtraction-free form of `V = 2 (W - 1) - card s`. -/
theorem route_balance (s : Finset ι) (dimension : ι → ℕ) :
    routeNodes s dimension + s.card + 2 = 2 * routeWork s dimension := by
  classical
  induction s using Finset.induction_on with
  | empty => simp [routeNodes, routeWork]
  | @insert j s hj ih =>
      have hb := treeCredit_balance (dimension j)
      simp only [routeNodes, routeWork, Finset.sum_insert hj,
        Finset.card_insert_of_notMem hj] at *
      omega

theorem routeNodes_le_twice_work (s : Finset ι) (dimension : ι → ℕ) :
    routeNodes s dimension ≤ 2 * routeWork s dimension := by
  have h := route_balance s dimension
  omega

theorem leaves_le_treeCredit (remaining : ℕ) :
    2 ^ remaining ≤ treeCredit remaining := by
  have hp : 0 < (2 : ℕ) ^ remaining := pow_pos (by decide) _
  have hb := treeCredit_balance remaining
  omega

theorem work_le_nodes_add_one (s : Finset ι) (dimension : ι → ℕ) :
    routeWork s dimension ≤ routeNodes s dimension + 1 := by
  have hs : (∑ j ∈ s, 2 ^ dimension j) ≤ ∑ j ∈ s, treeCredit (dimension j) :=
    Finset.sum_le_sum fun j _ => leaves_le_treeCredit (dimension j)
  unfold routeWork routeNodes
  omega

/-! ## Prospective finite work accounting -/

/-- Every local charged-work inequality telescopes, including all injections. -/
theorem potential_telescoping (potential rate work injection : ℕ → ℝ) (n : ℕ) :
    (∀ t < n, potential (t + 1) + rate t * work t ≤ potential t + injection t) →
    potential n + (∑ t ∈ Finset.range n, rate t * work t) ≤
      potential 0 + ∑ t ∈ Finset.range n, injection t := by
  induction n with
  | zero => intro _; simp
  | succ n ih =>
      intro hstep
      have hprefix := ih (fun t ht => hstep t (lt_trans ht (Nat.lt_succ_self n)))
      have hlast := hstep n (Nat.lt_succ_self n)
      rw [Finset.sum_range_succ, Finset.sum_range_succ]
      linarith

/-- A state-only potential cannot finance positive work on a closed cycle for free. -/
theorem closed_cycle_work (potential rate work injection : ℕ → ℝ) (n : ℕ)
    (hstep : ∀ t < n,
      potential (t + 1) + rate t * work t ≤ potential t + injection t)
    (hclose : potential n = potential 0) :
    (∑ t ∈ Finset.range n, rate t * work t) ≤
      ∑ t ∈ Finset.range n, injection t := by
  have ht := potential_telescoping potential rate work injection n hstep
  rw [hclose] at ht
  linarith

/-- A uniform lower charge converts paid work into a bound on all structural work. -/
theorem uniform_charge_bound (potential rate work injection : ℕ → ℝ)
    (n : ℕ) (minimumRate budget : ℝ)
    (hstep : ∀ t < n,
      potential (t + 1) + rate t * work t ≤ potential t + injection t)
    (hterminal : 0 ≤ potential n)
    (hwork : ∀ t < n, 0 ≤ work t)
    (hrate : ∀ t < n, minimumRate ≤ rate t)
    (hbudget : potential 0 + (∑ t ∈ Finset.range n, injection t) ≤ budget) :
    minimumRate * (∑ t ∈ Finset.range n, work t) ≤ budget := by
  have hpaid := potential_telescoping potential rate work injection n hstep
  have hlower : minimumRate * (∑ t ∈ Finset.range n, work t) ≤
      ∑ t ∈ Finset.range n, rate t * work t := by
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun t ht =>
      mul_le_mul_of_nonneg_right (hrate t (Finset.mem_range.mp ht))
        (hwork t (Finset.mem_range.mp ht))
  linarith

/-- This is a consequence for explicit costs, not an assertion about an implementation. -/
theorem polynomial_total_cost (base work total : ℝ) (a r c : ℕ)
    (hbase : 0 < base)
    (hpaid : (base ^ r)⁻¹ * work ≤ base ^ a)
    (htotal : total ≤ work * base ^ c) :
    total ≤ base ^ (a + r + c) := by
  have hr : 0 < base ^ r := pow_pos hbase _
  have heq : ((base ^ r)⁻¹ * work) * base ^ r = work := by
    calc
      ((base ^ r)⁻¹ * work) * base ^ r =
          ((base ^ r)⁻¹ * base ^ r) * work := by ring
      _ = work := by rw [inv_mul_cancel₀ (ne_of_gt hr), one_mul]
  have hwork : work ≤ base ^ (a + r) := by
    have hh := mul_le_mul_of_nonneg_right hpaid (le_of_lt hr)
    rw [heq, ← pow_add] at hh
    exact hh
  calc
    total ≤ work * base ^ c := htotal
    _ ≤ base ^ (a + r) * base ^ c :=
      mul_le_mul_of_nonneg_right hwork (le_of_lt (pow_pos hbase _))
    _ = base ^ (a + r + c) := (pow_add base (a + r) c).symm

/-- Combined work theorem. Any extra scheduling or replay cost must be included in
`htotal`; the theorem does not infer a bound for zero-work control iterations. -/
theorem polynomial_potential_cost (potential rate work injection : ℕ → ℝ)
    (n : ℕ) (base total : ℝ) (a r c : ℕ)
    (hbase : 0 < base)
    (hstep : ∀ t < n,
      potential (t + 1) + rate t * work t ≤ potential t + injection t)
    (hterminal : 0 ≤ potential n)
    (hwork : ∀ t < n, 0 ≤ work t)
    (hrate : ∀ t < n, (base ^ r)⁻¹ ≤ rate t)
    (hbudget : potential 0 + (∑ t ∈ Finset.range n, injection t) ≤ base ^ a)
    (htotal : total ≤ (∑ t ∈ Finset.range n, work t) * base ^ c) :
    total ≤ base ^ (a + r + c) := by
  apply polynomial_total_cost base _ total a r c hbase _ htotal
  exact uniform_charge_bound potential rate work injection n (base ^ r)⁻¹
    (base ^ a) hstep hterminal hwork hrate hbudget

/-! ## Explicit scalar energy decrement -/

/-- The scalar estimate obtained from an approximate real correlation. -/
theorem real_correlation_lower (coefficient correlation tolerance : ℝ)
    (herror : |correlation - coefficient| ≤ tolerance) :
    coefficient ^ 2 - |coefficient| * tolerance ≤ coefficient * correlation := by
  have hh : |coefficient * (correlation - coefficient)| ≤
      |coefficient| * tolerance := by
    rw [abs_mul]
    exact mul_le_mul_of_nonneg_left herror (abs_nonneg coefficient)
  have hl := (abs_le.mp hh).1
  nlinarith

/-- `cross` is the real cross term (for example `Re(conj c * <d,r>)`).
The identity and lower cross-term estimate are hypotheses: no Weil-to-circuit
comparison or arithmetic evaluation is granted by this theorem. -/
theorem quadratic_energy_drop (energy nextEnergy atomEnergy magnitude cross tolerance : ℝ)
    (hatom : atomEnergy ≤ 1)
    (hidentity : nextEnergy = energy - 2 * cross + magnitude ^ 2 * atomEnergy)
    (hcross : magnitude ^ 2 - magnitude * tolerance ≤ cross) :
    magnitude ^ 2 - 2 * magnitude * tolerance ≤ energy - nextEnergy := by
  have hterm := mul_le_mul_of_nonneg_left hatom (sq_nonneg magnitude)
  nlinarith

/-- Real-correlation specialization of the explicit quadratic identity. -/
theorem real_quadratic_energy_drop
    (energy nextEnergy atomEnergy coefficient correlation tolerance : ℝ)
    (hatom : atomEnergy ≤ 1)
    (hidentity : nextEnergy = energy - 2 * coefficient * correlation +
      coefficient ^ 2 * atomEnergy)
    (herror : |correlation - coefficient| ≤ tolerance) :
    coefficient ^ 2 - 2 * |coefficient| * tolerance ≤ energy - nextEnergy := by
  have hcross := real_correlation_lower coefficient correlation tolerance herror
  have hsq : |coefficient| ^ 2 = coefficient ^ 2 := sq_abs coefficient
  have hid : nextEnergy = energy - 2 * (coefficient * correlation) +
      |coefficient| ^ 2 * atomEnergy := by rw [hsq]; nlinarith [hidentity]
  have hh := quadratic_energy_drop energy nextEnergy atomEnergy |coefficient|
    (coefficient * correlation) tolerance hatom hid (by simpa only [hsq] using hcross)
  simpa only [hsq] using hh

/-- Threshold slack supplies a verified positive decrement. -/
theorem threshold_decrement (magnitude threshold tolerance : ℝ)
    (hthreshold : 0 ≤ threshold) (hselected : threshold ≤ magnitude)
    (htolerance : tolerance ≤ threshold / 4) :
    threshold ^ 2 / 2 ≤ magnitude ^ 2 - 2 * magnitude * tolerance := by
  have hleft : 0 ≤ magnitude - threshold := sub_nonneg.mpr hselected
  have hright : 0 ≤ magnitude + threshold - 2 * tolerance := by linarith
  have hprod := mul_nonneg hleft hright
  have hsmall := mul_nonneg hthreshold (sub_nonneg.mpr htolerance)
  nlinarith

/-- Correlation tolerance for fixed probability radius `1/32`. -/
noncomputable def correlationTolerance (comparison : ℝ) : ℝ := 1 / (256 * comparison)

/-- Certified selection threshold for fixed probability radius `1/32`. -/
noncomputable def selectionThreshold (comparison : ℝ) : ℝ := 1 / (64 * comparison)

/-- Minimum energy decrease for fixed probability radius `1/32`. -/
noncomputable def refinementDrop (comparison : ℝ) : ℝ := 1 / (8192 * comparison ^ 2)

theorem correlationTolerance_eq_quarter (comparison : ℝ) (h : 0 < comparison) :
    correlationTolerance comparison = selectionThreshold comparison / 4 := by
  unfold correlationTolerance selectionThreshold
  field_simp
  ring

theorem refinementDrop_eq_half_threshold_sq (comparison : ℝ) (h : 0 < comparison) :
    refinementDrop comparison = (selectionThreshold comparison) ^ 2 / 2 := by
  unfold refinementDrop selectionThreshold
  field_simp
  ring

theorem refinementDrop_pos (comparison : ℝ) (h : 0 < comparison) :
    0 < refinementDrop comparison := by
  unfold refinementDrop
  positivity

/-- The fixed-width energy decrease, under explicit local quadratic premises. -/
theorem selected_energy_drop
    (energy nextEnergy atomEnergy magnitude cross comparison : ℝ)
    (hcomparison : 0 < comparison)
    (hatom : atomEnergy ≤ 1)
    (hidentity : nextEnergy = energy - 2 * cross + magnitude ^ 2 * atomEnergy)
    (hcross : magnitude ^ 2 - magnitude * correlationTolerance comparison ≤ cross)
    (hselected : selectionThreshold comparison ≤ magnitude) :
    nextEnergy + refinementDrop comparison ≤ energy := by
  have hthreshold : 0 ≤ selectionThreshold comparison := by
    unfold selectionThreshold
    positivity
  have hd := threshold_decrement magnitude (selectionThreshold comparison)
    (correlationTolerance comparison) hthreshold hselected
    (le_of_eq (correlationTolerance_eq_quarter comparison hcomparison))
  have he := quadratic_energy_drop energy nextEnergy atomEnergy magnitude cross
    (correlationTolerance comparison) hatom hidentity hcross
  rw [refinementDrop_eq_half_threshold_sq comparison hcomparison]
  linarith

/-- Normalization turns every successful refinement into at least one paid unit. -/
theorem normalized_potential_drop (energy nextEnergy comparison : ℝ)
    (hcomparison : 0 < comparison)
    (hstep : nextEnergy + refinementDrop comparison ≤ energy) :
    nextEnergy / refinementDrop comparison + 1 ≤ energy / refinementDrop comparison := by
  have hp := refinementDrop_pos comparison hcomparison
  have hh := (div_le_div_iff_of_pos_right hp).2 hstep
  simpa [add_div, ne_of_gt hp] using hh

theorem normalized_potential_nonneg (energy comparison : ℝ)
    (hcomparison : 0 < comparison) (henergy : 0 ≤ energy) :
    0 ≤ energy / refinementDrop comparison :=
  div_nonneg henergy (le_of_lt (refinementDrop_pos comparison hcomparison))

/-- The prospective initial credit is exactly `8192 * A * B^2`. -/
theorem initial_refinement_credit (initialBound comparison : ℝ)
    (hcomparison : 0 < comparison) :
    initialBound / refinementDrop comparison = 8192 * initialBound * comparison ^ 2 := by
  unfold refinementDrop
  field_simp

/-- A bound on the number of completed refinements. Nonnegative terminal energy
is the precise positivity input; constructing a useful source energy remains separate. -/
theorem fixed_precision_refinement_bound (energy : ℕ → ℝ) (n : ℕ)
    (initialBound comparison : ℝ)
    (hcomparison : 0 < comparison)
    (hinitial : energy 0 ≤ initialBound)
    (hterminal : 0 ≤ energy n)
    (hstep : ∀ t < n, energy (t + 1) + refinementDrop comparison ≤ energy t) :
    (n : ℝ) ≤ 8192 * initialBound * comparison ^ 2 := by
  have ht := potential_telescoping energy (fun _ => refinementDrop comparison)
    (fun _ => 1) (fun _ => 0) n (by intro t htn; simpa using hstep t htn)
  have hs : energy n + (n : ℝ) * refinementDrop comparison ≤ energy 0 := by
    simpa using ht
  have hpaid : (n : ℝ) * refinementDrop comparison ≤ initialBound := by linarith
  have hp := refinementDrop_pos comparison hcomparison
  have hcount : (n : ℝ) ≤ initialBound / refinementDrop comparison :=
    (le_div_iff₀ hp).2 hpaid
  rwa [initial_refinement_credit initialBound comparison hcomparison] at hcount

/-- All of the terminal comparison, comparison-tail and rounding charges fit in
the same probability radius; this statement does not supply any of those bounds. -/
theorem terminal_error_budget (residual correlation comparison tail rounding : ℝ)
    (hcomparison : 0 < comparison)
    (hreadout : |residual| ≤ comparison * correlation + tail)
    (hcorrelation : correlation ≤
      selectionThreshold comparison + correlationTolerance comparison)
    (htail : tail ≤ 1 / 128) (hrounding : rounding ≤ 1 / 256) :
    |residual| + rounding ≤ 1 / 32 := by
  have hmul := mul_le_mul_of_nonneg_left hcorrelation (le_of_lt hcomparison)
  have hconstant : comparison *
      (selectionThreshold comparison + correlationTolerance comparison) = 5 / 256 := by
    unfold selectionThreshold correlationTolerance
    field_simp
    ring
  rw [hconstant] at hmul
  linarith

end GRWTSK.Complexity.WeilCircuitWork
