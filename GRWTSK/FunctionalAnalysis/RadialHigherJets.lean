/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FunctionalAnalysis.RadialCalculus
import Mathlib.Tactic

/-!
# Explicit singleton/pair formulas for all radial derivatives

The squared-radius map has no derivatives above order two. Unfolding the
actual higher chain rule and removing the resulting zero summands gives a
finite sum over partitions into singletons and pairs, with explicit vectors
for each block. This is the displayed all-order formula from report Section
3.4; the ordered-block representation counts each ordinary partition once.
-/

noncomputable section

open scoped RealInnerProductSpace ContDiff BigOperators
open GRWTSK.Analysis.RadialCalculus

namespace GRWTSK.Analysis.RadialHigherJets

variable {H F : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

theorem iteratedFDeriv_squaredRadialData_one (p : ℝ × H) (v : Fin 1 → ℝ × H) :
    iteratedFDeriv ℝ 1 squaredRadialData p v = ((v 0).1, 2 * ⟪p.2, (v 0).2⟫) := by
  simp only [iteratedFDeriv_one_apply, fderiv_squaredRadialData, squaredRadialDataDeriv_apply]

theorem iteratedFDeriv_squaredRadialData_two (p : ℝ × H) (v : Fin 2 → ℝ × H) :
    iteratedFDeriv ℝ 2 squaredRadialData p v = (0, 2 * ⟪(v 0).2, (v 1).2⟫) := by
  have hd : DifferentiableAt ℝ (iteratedFDeriv ℝ 1 (squaredRadialData (H := H))) p :=
    (contDiff_squaredRadialData (n := 2)).differentiable_iteratedFDeriv (by norm_num) p
  rw [hd.iteratedFDeriv_succ_apply_left']
  simp only [iteratedFDeriv_one_apply, fderiv_squaredRadialData]
  rw [(hasFDerivAt_squaredRadialDataDeriv_apply p (Fin.tail v 0)).fderiv]
  simp only [squaredRadialDataSecond_apply, Fin.tail, Fin.succ_zero_eq_one, real_inner_comm]

theorem iteratedFDeriv_squaredRadialData_three (p : ℝ × H) (v : Fin 3 → ℝ × H) :
    iteratedFDeriv ℝ 3 squaredRadialData p v = 0 := by
  have hd : DifferentiableAt ℝ (iteratedFDeriv ℝ 2 (squaredRadialData (H := H))) p :=
    (contDiff_squaredRadialData (n := 3)).differentiable_iteratedFDeriv (by norm_num) p
  rw [hd.iteratedFDeriv_succ_apply_left']
  simp only [iteratedFDeriv_squaredRadialData_two, fderiv_const_apply, zero_apply]

/-- Actual derivative cutoff of the quadratic squared-radius map. -/
theorem iteratedFDeriv_squaredRadialData_eq_zero {n : ℕ} (hn : 3 ≤ n) :
    iteratedFDeriv ℝ n (squaredRadialData (H := H)) = 0 := by
  induction n, hn using Nat.le_induction with
  | base =>
    funext p
    apply ContinuousMultilinearMap.ext
    intro v
    exact iteratedFDeriv_squaredRadialData_three p v
  | succ n hn ih =>
    funext p
    apply ContinuousMultilinearMap.ext
    intro v
    rw [iteratedFDeriv_succ_apply_left, ih]
    simp

/-- Explicit first- or second-order block vector. Blocks of other sizes
contribute zero; only nonempty blocks are used by a partition. -/
def squaredRadialBlock (p : ℝ × H) {m : ℕ} (v : Fin m → ℝ × H) : ℝ × ℝ :=
  if h : m = 1 then
    ((v (Fin.cast h.symm 0)).1, 2 * ⟪p.2, (v (Fin.cast h.symm 0)).2⟫)
  else if h : m = 2 then
    (0, 2 * ⟪(v (Fin.cast h.symm 0)).2, (v (Fin.cast h.symm 1)).2⟫)
  else 0

theorem squaredRadialBlock_eq_iteratedFDeriv (p : ℝ × H) {m : ℕ} (hm : 0 < m)
    (v : Fin m → ℝ × H) :
    squaredRadialBlock p v = iteratedFDeriv ℝ m squaredRadialData p v := by
  by_cases h1 : m = 1
  · subst m
    rw [iteratedFDeriv_squaredRadialData_one]
    simp [squaredRadialBlock]
  · by_cases h2 : m = 2
    · subst m
      rw [iteratedFDeriv_squaredRadialData_two]
      simp [squaredRadialBlock]
    · have h3 : 3 ≤ m := by omega
      simp [squaredRadialBlock, h1, h2, iteratedFDeriv_squaredRadialData_eq_zero h3]

/-- Canonically ordered set partitions having only singleton and pair blocks. -/
def singletonPairPartitions (n : ℕ) : Finset (OrderedFinpartition n) :=
  Finset.univ.filter (fun c => ∀ i, c.partSize i ≤ 2)

theorem mem_singletonPairPartitions {n : ℕ} (c : OrderedFinpartition n) :
    c ∈ singletonPairPartitions n ↔ ∀ i, c.partSize i = 1 ∨ c.partSize i = 2 := by
  simp only [singletonPairPartitions, Finset.mem_filter, Finset.mem_univ, true_and]
  constructor
  · intro h i
    have hp := c.partSize_pos i
    have hi := h i
    omega
  · intro h i
    rcases h i with hi | hi <;> omega

/-- The unabridged finite partition sum, obtained by unfolding the proved
higher chain rule, before removing the zero terms. -/
theorem iteratedFDeriv_radialLift_partition_sum {φ : ℝ × ℝ → F}
    {N : WithTop ℕ∞} {p : ℝ × H} (hφ : ContDiffAt ℝ N φ (squaredRadialData p))
    (n : ℕ) (hn : (n : WithTop ℕ∞) ≤ N) (v : Fin n → ℝ × H) :
    iteratedFDeriv ℝ n (radialLift φ) p v =
      ∑ c : OrderedFinpartition n,
        iteratedFDeriv ℝ c.length φ (squaredRadialData p)
          (fun i => iteratedFDeriv ℝ (c.partSize i) squaredRadialData p (v ∘ c.emb i)) := by
  rw [iteratedFDeriv_radialLift_at hφ n hn]
  simp only [FormalMultilinearSeries.taylorComp, sum_apply,
    FormalMultilinearSeries.compAlongOrderedFinpartition_apply,
    OrderedFinpartition.applyOrderedFinpartition_apply]
  rfl

/-- Complete mixed, radial, and tangential derivative formula at every order.
The summands are the actual first and second squared-radius block vectors. -/
theorem iteratedFDeriv_radialLift_singleton_pair_sum {φ : ℝ × ℝ → F}
    {N : WithTop ℕ∞} {p : ℝ × H} (hφ : ContDiffAt ℝ N φ (squaredRadialData p))
    (n : ℕ) (hn : (n : WithTop ℕ∞) ≤ N) (v : Fin n → ℝ × H) :
    iteratedFDeriv ℝ n (radialLift φ) p v =
      ∑ c ∈ singletonPairPartitions n,
        iteratedFDeriv ℝ c.length φ (squaredRadialData p)
          (fun i => squaredRadialBlock p (v ∘ c.emb i)) := by
  classical
  rw [iteratedFDeriv_radialLift_partition_sum hφ n hn]
  simp only [singletonPairPartitions, Finset.sum_filter]
  apply Finset.sum_congr rfl
  intro c hc
  by_cases hsmall : ∀ i, c.partSize i ≤ 2
  · rw [ite_eq_left hsmall]
    congr 1
    funext i
    exact (squaredRadialBlock_eq_iteratedFDeriv p (c.partSize_pos i) (v ∘ c.emb i)).symm
  · rw [ite_eq_right hsmall]
    push Not at hsmall
    obtain ⟨i, hi⟩ := hsmall
    apply (iteratedFDeriv ℝ c.length φ (squaredRadialData p)).map_coord_zero i
    simp only [iteratedFDeriv_squaredRadialData_eq_zero (by omega : 3 ≤ c.partSize i),
      Pi.zero_apply, zero_apply]

/-- Partitions made entirely of pairs. -/
def pairPartitions (n : ℕ) : Finset (OrderedFinpartition n) :=
  Finset.univ.filter (fun c => ∀ i, c.partSize i = 2)

theorem mem_pairPartitions {n : ℕ} (c : OrderedFinpartition n) :
    c ∈ pairPartitions n ↔ ∀ i, c.partSize i = 2 := by
  simp [pairPartitions]

/-- The inner-product contribution of a two-element block. -/
def transversePairFactor {m : ℕ} (v : Fin m → H) : ℝ :=
  if h : m = 2 then ⟪v (Fin.cast h.symm 0), v (Fin.cast h.symm 1)⟫ else 0

theorem squaredRadialBlock_axis_transverse (a : ℝ) {m : ℕ} (v : Fin m → H) :
    squaredRadialBlock (a, (0 : H)) (fun i => (0, v i)) =
      (2 * transversePairFactor v) • ((0 : ℝ), (1 : ℝ)) := by
  by_cases h1 : m = 1
  · subst m
    simp [squaredRadialBlock, transversePairFactor]
  · by_cases h2 : m = 2
    · subst m
      simp [squaredRadialBlock, transversePairFactor]
    · simp [squaredRadialBlock, transversePairFactor, h1, h2]

/-- Product of one inner product for each pair in a canonically ordered partition. -/
def pairingWeight {n : ℕ} (c : OrderedFinpartition n) (v : Fin n → H) : ℝ :=
  ∏ i, transversePairFactor (v ∘ c.emb i)

theorem pairingWeight_eq_zero_of_not_pairs {n : ℕ} (c : OrderedFinpartition n)
    (hc : ¬ ∀ i, c.partSize i = 2) (v : Fin n → H) : pairingWeight c v = 0 := by
  classical
  push Not at hc
  obtain ⟨i, hi⟩ := hc
  apply Finset.prod_eq_zero (Finset.mem_univ i)
  simp [transversePairFactor, hi]

/-- The profile derivative with all arguments in the squared-radius direction. -/
def verticalJet (φ : ℝ × ℝ → F) (a : ℝ) (m : ℕ) : F :=
  iteratedFDeriv ℝ m φ (a, 0) (fun _ => (0, 1))

theorem partition_axis_contraction (φ : ℝ × ℝ → F) (a : ℝ) {n : ℕ}
    (c : OrderedFinpartition n) (v : Fin n → H) :
    iteratedFDeriv ℝ c.length φ (a, 0)
      (fun i => squaredRadialBlock (a, (0 : H)) (fun j => (0, v (c.emb i j)))) =
      ((2 : ℝ) ^ c.length * pairingWeight c v) • verticalJet φ a c.length := by
  simp only [squaredRadialBlock_axis_transverse]
  rw [ContinuousMultilinearMap.map_smul_univ]
  simp only [Finset.prod_mul_distrib, Finset.prod_const, Finset.card_univ,
    Fintype.card_fin, pairingWeight, verticalJet, Function.comp_def]

/-- On the axis every singleton vanishes, leaving only pair partitions. -/
theorem iteratedFDeriv_radialLift_axis_pair_sum {φ : ℝ × ℝ → F}
    {N : WithTop ℕ∞} (a : ℝ) (hφ : ContDiffAt ℝ N φ (a, 0))
    (n : ℕ) (hn : (n : WithTop ℕ∞) ≤ N) (v : Fin n → H) :
    iteratedFDeriv ℝ n (radialLift (H := H) φ) (a, 0) (fun i => (0, v i)) =
      ∑ c ∈ pairPartitions n,
        ((2 : ℝ) ^ c.length * pairingWeight c v) • verticalJet φ a c.length := by
  classical
  have hp : ContDiffAt ℝ N φ (squaredRadialData (a, (0 : H))) := by
    simpa [squaredRadialData] using hφ
  rw [iteratedFDeriv_radialLift_partition_sum hp n hn]
  simp only [squaredRadialData, norm_zero, zero_pow (by norm_num : (2 : ℕ) ≠ 0)]
  simp only [pairPartitions, Finset.sum_filter]
  apply Finset.sum_congr rfl
  intro c hc
  have heq : (fun i => iteratedFDeriv ℝ (c.partSize i) squaredRadialData
      (a, (0 : H)) ((fun j => (0, v j)) ∘ c.emb i)) =
      (fun i => squaredRadialBlock (a, (0 : H)) (fun j => (0, v (c.emb i j)))) := by
    funext i
    exact (squaredRadialBlock_eq_iteratedFDeriv (a, (0 : H)) (c.partSize_pos i) _).symm
  rw [heq, partition_axis_contraction]
  by_cases hc2 : ∀ i, c.partSize i = 2
  · rw [ite_eq_left hc2]
  · rw [ite_eq_right hc2, pairingWeight_eq_zero_of_not_pairs c hc2 v, mul_zero, zero_smul]

/-- A partition into pairs has exactly half as many blocks as elements. -/
theorem pair_partition_length {m : ℕ} (c : OrderedFinpartition (2 * m))
    (hc : c ∈ pairPartitions (2 * m)) : c.length = m := by
  have hp := (mem_pairPartitions c).mp hc
  have hcard := Fintype.card_congr c.equivSigma
  simp only [Fintype.card_sigma, Fintype.card_fin] at hcard
  simp only [hp, Finset.sum_const, Finset.card_univ, Fintype.card_fin, smul_eq_mul] at hcard
  omega

/-- Exact even-axis coefficient and the complete sum over pairings. -/
theorem iteratedFDeriv_radialLift_axis_even_pairing {φ : ℝ × ℝ → F}
    {N : WithTop ℕ∞} (a : ℝ) (hφ : ContDiffAt ℝ N φ (a, 0))
    (m : ℕ) (hm : ((2 * m : ℕ) : WithTop ℕ∞) ≤ N) (v : Fin (2 * m) → H) :
    iteratedFDeriv ℝ (2 * m) (radialLift (H := H) φ) (a, 0) (fun i => (0, v i)) =
      ((2 : ℝ) ^ m * ∑ c ∈ pairPartitions (2 * m), pairingWeight c v) • verticalJet φ a m := by
  rw [iteratedFDeriv_radialLift_axis_pair_sum a hφ (2 * m) hm v]
  rw [Finset.mul_sum, Finset.sum_smul]
  apply Finset.sum_congr rfl
  intro c hc
  rw [pair_partition_length c hc]

end GRWTSK.Analysis.RadialHigherJets
