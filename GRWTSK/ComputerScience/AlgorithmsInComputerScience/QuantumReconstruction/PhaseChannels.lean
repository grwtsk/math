/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.QuantumPathCompiler

/-!
# Exact paired-path phase channels
Local attribution: grwtsk contributors. Finite identities with explicit suppliers.
See PhaseChannelContraction.md for source-bound evidence and remaining bridges.
The sums retain the original path witnesses. The additive path carrier
specializes to a binary vector space. Quadratic polarization and the
character law are explicit suppliers, not assumptions of efficient counting.
-/

open scoped BigOperators
noncomputable section
namespace GRWTSK.QuantumReconstruction.PhaseChannels

def bitInt (a : Bool) : ℤ := if a then 1 else 0

/-- Exact lift of a Boolean phase difference, before reduction modulo eight. -/
theorem bit_difference (a e : Bool) :
    bitInt a - bitInt (xor a e) =
      2 * bitInt e * bitInt a - bitInt e := by
  cases a <;> cases e <;> decide

theorem odd_phase_difference {J : Type*} [Fintype J] (a e : J → Bool) :
    (∑ j, bitInt (a j)) - (∑ j, bitInt (xor (a j) (e j))) =
      2 * (∑ j, bitInt (e j) * bitInt (a j)) - ∑ j, bitInt (e j) := by
  classical
  rw [← Finset.sum_sub_distrib, Finset.mul_sum, ← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro j _
  rw [bit_difference]
  ring

section Difference
variable {V X : Type*} [AddCommGroup V] [AddCommGroup X]

/-- The transformation (u,d) ↦ (u,u+d) is bijective on the original pairs. -/
def pairChange : V × V ≃ V × V where
  toFun p := (p.1, p.1 + p.2)
  invFun p := (p.1, p.2 - p.1)
  left_inv p := by
    rcases p with ⟨u,d⟩
    change (u, u + d - u) = (u,d)
    congr 1
    abel
  right_inv p := by
    rcases p with ⟨u,v⟩
    change (u, u + (v-u)) = (u,v)
    congr 1
    abel

theorem endpoint_equal_iff (E : V →+ X) (b : X) (u d : V) :
    E u + b = E (u+d) + b ↔ E d = 0 := by
  rw [map_add]
  constructor
  · intro h
    have h' : E u = E u + E d := add_right_cancel h
    exact add_left_cancel (show E u + E d = E u + 0 by simpa using h'.symm)
  · intro h
    simp [h]

variable [Fintype V]

/-- Equality and acceptance are kept as explicit filters, rather than
projecting away multiple witnesses with the same endpoint. -/
noncomputable def pairWeight (E : V →+ X) (b : X) (accept : X → Bool)
    (a : V → ℂ) (p : V × V) : ℂ := by
  classical
  exact if E p.1 + b = E p.2 + b ∧ accept (E p.1 + b) = true then
    a p.1 * star (a p.2) else 0

noncomputable def differenceWeight (E : V →+ X) (b : X) (accept : X → Bool)
    (a : V → ℂ) (p : V × V) : ℂ := by
  classical
  exact if E p.2 = 0 ∧ accept (E p.1 + b) = true then
    a p.1 * star (a (p.1 + p.2)) else 0

omit [Fintype V] in
theorem pairWeight_change (E : V →+ X) (b : X) (accept : X → Bool)
    (a : V → ℂ) (p : V × V) :
    pairWeight E b accept a (pairChange p) = differenceWeight E b accept a p := by
  classical
  rcases p with ⟨u,d⟩
  simp [pairWeight, differenceWeight, pairChange]

theorem paired_sum_difference (E : V →+ X) (b : X) (accept : X → Bool)
    (a : V → ℂ) :
    (∑ p : V × V, pairWeight E b accept a p) =
      ∑ p : V × V, differenceWeight E b accept a p := by
  classical
  calc
    _ = ∑ p : V × V, pairWeight E b accept a (pairChange p) :=
      (Equiv.sum_comp pairChange (pairWeight E b accept a)).symm
    _ = _ := by simp only [pairWeight_change]

end Difference

section Fibers
variable {A S : Type*} [Fintype A] [Fintype S] [DecidableEq S]

def channel (label : A → S) (weight : A → ℂ) (s : S) : ℂ :=
  ∑ a, if label a = s then weight a else 0

/-- All signatures are retained, including those with zero total phase. -/
theorem sum_channels (label : A → S) (weight : A → ℂ) :
    (∑ s, channel label weight s) = ∑ a, weight a := by
  classical
  unfold channel
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro a _
  simp [eq_comm]

end Fibers

section Gauss
variable {V : Type*} [AddCommGroup V] [Fintype V]

def translate (z : V) : V ≃ V where
  toFun x := x + z
  invFun x := x - z
  left_inv x := add_sub_cancel_right x z
  right_inv x := sub_add_cancel x z

/-- A sign-reversing permutation kills the complete finite sum. -/
theorem sum_sign_cancel (f : V → ℂ) (z : V)
    (h : ∀ x, f (x+z) = -f x) : (∑ x, f x) = 0 := by
  classical
  have hs : (∑ x, f (x+z)) = ∑ x, f x :=
    Equiv.sum_comp (translate z) f
  have hn : (∑ x, f (x+z)) = -(∑ x, f x) := by
    simp [h]
  have he : (∑ x, f x) = -(∑ x, f x) := hs.symm.trans hn
  have hd : (2 : ℂ) * (∑ x, f x) = 0 := by
    calc
      _ = (∑ x, f x) + (∑ x, f x) := two_mul _
      _ = -(∑ x, f x) + (∑ x, f x) :=
        congrArg (fun w : ℂ => w + (∑ x, f x)) he
      _ = 0 := neg_add_cancel _
  exact (mul_eq_zero.mp hd).resolve_left (by norm_num)

def sign (b : Bool) : ℂ := if b then -1 else 1

theorem even_phase_factor (b : Bool) :
    1 + sign b = if b then 0 else 2 := by
  cases b <;> norm_num [sign]

theorem even_negative_phase_factor (b : Bool) :
    1 - sign b = if b then 2 else 0 := by
  cases b <;> norm_num [sign]

theorem odd_positive_phase_factor (b : Bool) :
    1 + Complex.I * sign b = (1 + Complex.I) * (if b then -Complex.I else 1) := by
  cases b <;> simp [sign, add_mul, Complex.I_mul_I]

theorem odd_negative_phase_factor (b : Bool) :
    1 - Complex.I * sign b = (1 - Complex.I) * (if b then Complex.I else 1) := by
  cases b <;> simp [sign, sub_mul, Complex.I_mul_I]
  ring

/-- The radical-character zero rule applies simultaneously to every member
of a signature cell with a common sign-reversing witness. -/
theorem common_witness_zero {S : Type*} (cell : Finset S)
    (f : S → V → ℂ) (z : V)
    (h : ∀ e ∈ cell, ∀ x, f e (x+z) = -f e x) :
    ∀ e ∈ cell, (∑ x, f e x) = 0 := by
  intro e he
  exact sum_sign_cancel (f e) z (h e he)

def autocorrelation (f : V → ℂ) (z : V) : ℂ :=
  ∑ x, f (x+z) * star (f x)

/-- Squared Gauss sum by an exact translation of the original double sum. -/
theorem gauss_autocorrelation (f : V → ℂ) :
    (∑ z, autocorrelation f z) = (∑ x, f x) * star (∑ x, f x) := by
  classical
  unfold autocorrelation
  rw [Finset.sum_comm]
  calc
    _ = ∑ x, (∑ y, f y) * star (f x) := by
      apply Finset.sum_congr rfl
      intro x _
      rw [← Finset.sum_mul]
      congr 1
      simpa [translate, add_comm] using (Equiv.sum_comp (translate x) f)
    _ = _ := by simp [Finset.mul_sum]

/-- Finite character orthogonality gives the energy on precisely the
supplied radical. The polarization law is explicitly tied to f. -/
theorem gauss_energy_on_radical [DecidableEq V] (f : V → ℂ) (χ : V → V → ℂ)
    (R : Finset V)
    (hpolar : ∀ x z, f (x+z) * star (f x) =
      (f z * star (f 0)) * χ x z)
    (htrivial : ∀ z ∈ R, ∀ x, χ x z = 1)
    (hnontrivial : ∀ z ∉ R, ∃ w, ∀ x, χ (x+w) z = -χ x z) :
    (∑ x, f x) * star (∑ x, f x) =
      (Fintype.card V : ℂ) *
        ∑ z, if z ∈ R then f z * star (f 0) else 0 := by
  classical
  rw [← gauss_autocorrelation]
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro z _
  unfold autocorrelation
  simp_rw [hpolar]
  rw [← Finset.mul_sum]
  by_cases hz : z ∈ R
  · simp [hz, htrivial z hz, mul_comm]
  · obtain ⟨w, hw⟩ := hnontrivial z hz
    rw [sum_sign_cancel (fun x => χ x z) w hw]
    simp [hz]

end Gauss
end GRWTSK.QuantumReconstruction.PhaseChannels
