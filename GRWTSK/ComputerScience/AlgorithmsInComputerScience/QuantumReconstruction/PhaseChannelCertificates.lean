/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.PhaseChannels
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.ResidualReconstruction

/-!
# Certified channel refinement and parity composition
Local attribution: grwtsk contributors. Finite certificates with explicit suppliers.
See PhaseChannelContraction.md for source-bound evidence and remaining bridges.
A certificate is indexed by the actual signature set and actual weight function.
The radius is not a free estimate: each constructor requires the corresponding
mathematical inequality. No universal polynomial-size schedule is asserted.
-/
open scoped BigOperators
noncomputable section
namespace GRWTSK.QuantumReconstruction.PhaseChannelCertificates

section Rank
variable {F V W : Type*} [Field F] [AddCommGroup V] [Module F V]
  [AddCommGroup W] [Module F W]

/-- A common restriction of a family of polarization maps has image
contained in each full image. This is the rank lower-bound mechanism. -/
theorem common_action_le_range (S : Submodule F V) (B0 B : V →ₗ[F] W)
    (h : ∀ v ∈ S, B v = B0 v) : S.map B0 ≤ LinearMap.range B := by
  intro w hw
  obtain ⟨v, hv, rfl⟩ := Submodule.mem_map.mp hw
  exact ⟨v, h v hv⟩

theorem common_action_rank_lower [FiniteDimensional F W]
    (S : Submodule F V) (B0 B : V →ₗ[F] W)
    (h : ∀ v ∈ S, B v = B0 v) :
    Module.finrank F (S.map B0) ≤ Module.finrank F (LinearMap.range B) :=
  Submodule.finrank_mono (common_action_le_range S B0 B h)

end Rank

/-- Exact linear consequences of radical survival equations cannot remove
a signature satisfying every original equation. -/
theorem linear_consequence_zero {I : Type*} [Fintype I]
    (a f : I → ZMod 2) (h : ∀ i, f i = 0) :
    (∑ i, a i * f i) = 0 := by
  simp [h]

section Bounds
variable {S : Type*}

theorem finite_mass_bound (s : Finset S) (w : S → ℝ) (b : ℝ)
    (h : ∀ e ∈ s, |w e| ≤ b) :
    |∑ e ∈ s, w e| ≤ (s.card : ℝ) * b := by
  classical
  calc
    |∑ e ∈ s, w e| ≤ ∑ e ∈ s, |w e| := by
      simpa [Real.norm_eq_abs] using (norm_sum_le s w)
    _ ≤ ∑ _e ∈ s, b := Finset.sum_le_sum h
    _ = _ := by simp

/-- The cell bound uses a cardinal bound and a pointwise Gauss-magnitude
bound. Powers may be in a numerator/denominator, avoiding negative Nat powers. -/
theorem dyadic_cell_bound (s : Finset S) (w : S → ℝ) (k a h : Nat)
    (hcard : s.card ≤ 2^k)
    (hpoint : ∀ e ∈ s, |w e| ≤ (2:ℝ)^a / (2:ℝ)^h) :
    |∑ e ∈ s, w e| ≤ (2:ℝ)^(k+a) / (2:ℝ)^h := by
  have hc : (s.card : ℝ) ≤ (2:ℝ)^k := by exact_mod_cast hcard
  have hb : 0 ≤ (2:ℝ)^a / (2:ℝ)^h := by positivity
  calc
    _ ≤ (s.card : ℝ) * ((2:ℝ)^a / (2:ℝ)^h) :=
      finite_mass_bound s w _ hpoint
    _ ≤ (2:ℝ)^k * ((2:ℝ)^a / (2:ℝ)^h) :=
      mul_le_mul_of_nonneg_right hc hb
    _ = _ := by rw [pow_add, mul_div_assoc]

/-- Conservative integer exponent used in the tail estimate. -/
theorem rank_rounding_exponent (D rho : Nat) (hr : rho ≤ D) :
    2*D-rho ≤ 2*(D-rho/2) := by omega

/-- Proof-bearing interval around the actual sum over a specified cell. -/
structure Certificate (w : S → ℝ) (s : Finset S) where
  center : ℝ
  radius : ℝ
  sound : |(∑ e ∈ s, w e) - center| ≤ radius

def exactCell (w : S → ℝ) (s : Finset S) (v : ℝ)
    (h : (∑ e ∈ s, w e) = v) : Certificate w s where
  center := v
  radius := 0
  sound := by simp [h]

def unresolvedCell (w : S → ℝ) (s : Finset S) (r : ℝ)
    (h : |∑ e ∈ s, w e| ≤ r) : Certificate w s where
  center := 0
  radius := r
  sound := by simpa using h

/-- Restricting a cell is valid only when every discarded signature has
zero original contribution. -/
def refineCell (w : S → ℝ) {s t : Finset S} (hst : t ⊆ s)
    (hz : ∀ e ∈ s, e ∉ t → w e = 0)
    (C : Certificate w t) : Certificate w s where
  center := C.center
  radius := C.radius
  sound := by
    classical
    have hsum : (∑ e ∈ s, w e) = ∑ e ∈ t, w e := by
      symm
      exact Finset.sum_subset hst hz
    rw [hsum]
    exact C.sound

/-- The exact invariant is preserved by disjoint union: no overlap or
unaccounted residual is permitted. -/
def mergeCells [DecidableEq S] (w : S → ℝ) {s t : Finset S} (hd : Disjoint s t)
    (A : Certificate w s) (B : Certificate w t) : Certificate w (s ∪ t) where
  center := A.center + B.center
  radius := A.radius + B.radius
  sound := by
    rw [Finset.sum_union hd]
    calc
      |(∑ e ∈ s, w e) + (∑ e ∈ t, w e) - (A.center + B.center)| =
          |((∑ e ∈ s, w e) - A.center) + ((∑ e ∈ t, w e) - B.center)| := by
            congr 1
            ring
      _ ≤ |(∑ e ∈ s, w e) - A.center| + |(∑ e ∈ t, w e) - B.center| :=
        abs_add_le _ _
      _ ≤ A.radius + B.radius := add_le_add A.sound B.sound

theorem certified_additive_precision (w : S → ℝ) (s : Finset S)
    (C : Certificate w s) (eps : ℝ) (h : C.radius ≤ eps) :
    |(∑ e ∈ s, w e) - C.center| ≤ eps :=
  C.sound.trans h

theorem certified_interval (w : S → ℝ) (s : Finset S) (C : Certificate w s) :
    C.center - C.radius ≤ (∑ e ∈ s, w e) ∧
      (∑ e ∈ s, w e) ≤ C.center + C.radius := by
  have h := abs_le.mp C.sound
  constructor <;> linarith [h.1, h.2]

theorem normalized_to_raw (p approx eps D : ℝ) (hD : 0 ≤ D)
    (h : |p-approx| ≤ eps) :
    |D*p-D*approx| ≤ D*eps := by
  rw [← mul_sub, abs_mul, abs_of_nonneg hD]
  exact mul_le_mul_of_nonneg_left h hD

theorem promise_separation (p approx : ℝ) (h : |p-approx| ≤ 1/32) :
    (p ≤ 1/3 → approx < 1/2) ∧ (2/3 ≤ p → 1/2 < approx) := by
  have h' := abs_le.mp h
  constructor <;> intro hp <;> linarith [h'.1, h'.2]

end Bounds

section Parity
def parityCombine (p q : ℝ) : ℝ := p + q - 2*p*q

theorem parity_bias (p q : ℝ) :
    1 - 2*parityCombine p q = (1-2*p)*(1-2*q) := by
  unfold parityCombine
  ring

theorem parity_unit_interval (p q : ℝ)
    (hp : 0 ≤ p ∧ p ≤ 1) (hq : 0 ≤ q ∧ q ≤ 1) :
    0 ≤ parityCombine p q ∧ parityCombine p q ≤ 1 := by
  unfold parityCombine
  have ha := mul_nonneg hp.1 (sub_nonneg.mpr hq.2)
  have hb := mul_nonneg hq.1 (sub_nonneg.mpr hp.2)
  have hc := mul_nonneg hp.1 hq.1
  have hd := mul_nonneg (sub_nonneg.mpr hp.2) (sub_nonneg.mpr hq.2)
  constructor <;> nlinarith

theorem bias_abs_le_one (p : ℝ) (hp : 0 ≤ p ∧ p ≤ 1) :
    |1-2*p| ≤ 1 := by
  apply abs_le.mpr
  constructor <;> linarith [hp.1, hp.2]

theorem parity_error (p q p' q' : ℝ)
    (hq : 0 ≤ q ∧ q ≤ 1) (hp' : 0 ≤ p' ∧ p' ≤ 1) :
    |parityCombine p q - parityCombine p' q'| ≤ |p-p'| + |q-q'| := by
  have hq1 := bias_abs_le_one q hq
  have hp1 := bias_abs_le_one p' hp'
  calc
    _ = |(p-p')*(1-2*q) + (q-q')*(1-2*p')| := by
      congr 1
      unfold parityCombine
      ring
    _ ≤ |(p-p')*(1-2*q)| + |(q-q')*(1-2*p')| := abs_add_le _ _
    _ ≤ |p-p'| + |q-q'| := by
      rw [abs_mul, abs_mul]
      have h1 := mul_le_mul_of_nonneg_left hq1 (abs_nonneg (p-p'))
      have h2 := mul_le_mul_of_nonneg_left hp1 (abs_nonneg (q-q'))
      linarith

def parityFold : List ℝ → ℝ
  | [] => 0
  | p :: ps => parityCombine p (parityFold ps)

theorem parityFold_bias (ps : List ℝ) :
    1 - 2*parityFold ps = (ps.map (fun p => 1-2*p)).prod := by
  induction ps with
  | nil => norm_num [parityFold]
  | cons p ps ih => simp [parityFold, parity_bias, ih]

theorem parityFold_unit (ps : List ℝ)
    (h : ∀ p ∈ ps, 0 ≤ p ∧ p ≤ 1) :
    0 ≤ parityFold ps ∧ parityFold ps ≤ 1 := by
  induction ps with
  | nil => norm_num [parityFold]
  | cons p ps ih =>
    have hp := h p (by simp)
    have ht : ∀ x ∈ ps, 0 ≤ x ∧ x ≤ 1 := by
      intro x hx
      exact h x (by simp [hx])
    exact parity_unit_interval p (parityFold ps) hp (ih ht)

theorem parityFold_error (ps : List (ℝ × ℝ))
    (h : ∀ z ∈ ps, (0 ≤ z.1 ∧ z.1 ≤ 1) ∧ (0 ≤ z.2 ∧ z.2 ≤ 1)) :
    |parityFold (ps.map Prod.fst) - parityFold (ps.map Prod.snd)| ≤
      (ps.map (fun z => |z.1-z.2|)).sum := by
  induction ps with
  | nil => norm_num [parityFold]
  | cons z ps ih =>
    have hz := h z (by simp)
    have ht : ∀ x ∈ ps,
        (0 ≤ x.1 ∧ x.1 ≤ 1) ∧ (0 ≤ x.2 ∧ x.2 ≤ 1) := by
      intro x hx
      exact h x (by simp [hx])
    have hu : 0 ≤ parityFold (ps.map Prod.fst) ∧
        parityFold (ps.map Prod.fst) ≤ 1 := by
      apply parityFold_unit
      intro p hp
      obtain ⟨x, hx, rfl⟩ := List.mem_map.mp hp
      exact (ht x hx).1
    simp only [List.map_cons, parityFold, List.sum_cons]
    exact (parity_error z.1 (parityFold (ps.map Prod.fst)) z.2
      (parityFold (ps.map Prod.snd)) hu hz.2).trans
        (add_le_add (le_refl _) (ih ht))

end Parity
end GRWTSK.QuantumReconstruction.PhaseChannelCertificates
