/-
Copyright (c) 2026 grwtsk contributors. MIT.
Local attribution: grwtsk contributors.
-/
import Mathlib.NumberTheory.ArithmeticFunction.Moebius
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.RingTheory.Coprime.Lemmas
import Mathlib.Algebra.Ring.Int.Parity
import Mathlib.Tactic

/-!
# Exact cofactor ports at the literal shift two

This source formalizes the arithmetic relation `d * u = m * n + 2`,
the exact Möbius sign transfer, and finite port reassembly retaining the
original pair mask and all supplied weights. Odd ports give an integral
determinant-one matrix. Two ports over a common base row give nonproportional
affine cofactor forms when their `n` labels differ.

These are exact arithmetic identities and finite support facts. No estimate
for the signed distinct-fiber remainder, Equation (38), or twin primes is
asserted. The adjacent provenance record gives the literal consumer and scope.
-/

set_option autoImplicit false

namespace GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorPorts

open scoped BigOperators ArithmeticFunction.Moebius Matrix

noncomputable section

/-- The actual Möbius product with its exact coprimality indicator. -/
theorem moebius_mul_mul_eq_indicator (d u : ℕ) :
    ArithmeticFunction.moebius (d * u) * ArithmeticFunction.moebius d =
      ArithmeticFunction.moebius d ^ 2 * ArithmeticFunction.moebius u *
        (if Nat.Coprime d u then 1 else 0) := by
  by_cases hc : Nat.Coprime d u
  · rw [ite_eq_left hc, ArithmeticFunction.isMultiplicative_moebius.map_mul_of_coprime hc]
    ring
  · have hns : ¬ Squarefree (d * u) := fun h => hc (Nat.coprime_of_squarefree_mul h)
    simp [hc, ArithmeticFunction.moebius_eq_zero_of_not_squarefree hns]

/-- Both discarded conditions give zero in the original arithmetic summand. -/
theorem moebius_mul_mul_eq_filtered (d u : ℕ) :
    ArithmeticFunction.moebius (d * u) * ArithmeticFunction.moebius d =
      if Squarefree d ∧ Nat.Coprime d u then ArithmeticFunction.moebius u else 0 := by
  by_cases hd : Squarefree d
  · rw [moebius_mul_mul_eq_indicator, ArithmeticFunction.moebius_sq_eq_one_of_squarefree hd]
    by_cases hc : Nat.Coprime d u <;> simp [hd, hc]
  · simp [hd, ArithmeticFunction.moebius_eq_zero_of_not_squarefree hd]

/-- Exact sign transfer on an admissible cofactor port. -/
theorem port_moebius_identity {m n d u : ℕ} (hport : d * u = m * n + 2)
    (hd : Squarefree d) (hc : Nat.Coprime d u) :
    ArithmeticFunction.moebius (m * n + 2) * ArithmeticFunction.moebius d =
      ArithmeticFunction.moebius u := by
  rw [← hport, moebius_mul_mul_eq_filtered, ite_eq_left ⟨hd, hc⟩]

/-- Every divisor of the shift-two value is coprime to its odd first factor. -/
theorem port_coprime_m_u {m n d u : ℕ} (hm : Odd m)
    (hport : d * u = m * n + 2) : Nat.Coprime m u := by
  have hc : Nat.Coprime m (m * n + 2) :=
    (Nat.coprime_mul_left_add_right m 2 n).mpr hm.coprime_two_right
  apply Nat.Coprime.of_dvd_right (b₂ := m * n + 2) _ hc
  rw [← hport]
  exact dvd_mul_left u d

/-- The second factor is coprime to the divisor at an odd shift-two port. -/
theorem port_coprime_n_d {m n d u : ℕ} (hn : Odd n)
    (hport : d * u = m * n + 2) : Nat.Coprime n d := by
  have hc : Nat.Coprime n (m * n + 2) := by
    simpa [mul_comm] using
      (Nat.coprime_mul_left_add_right n 2 m).mpr hn.coprime_two_right
  apply Nat.Coprime.of_dvd_right (b₂ := m * n + 2) _ hc
  rw [← hport]
  exact dvd_mul_right d u

/-- Odd original factors force both cofactor-port factors to be odd. -/
theorem port_factors_odd {m n d u : ℕ} (hm : Odd m) (hn : Odd n)
    (hport : d * u = m * n + 2) : Odd d ∧ Odd u := by
  apply Nat.odd_mul.mp
  rw [hport]
  exact (hm.mul hn).add_even (by decide : Even (2 : ℕ))

/-- Original pair labels, with their original positive divisor label retained. -/
abbrev DivisorLabel := (ℕ × ℕ) × ℕ

/-- The cofactor is appended; no original label is forgotten. -/
abbrev PortLabel := DivisorLabel × ℕ

/-- The active original pair mask, before unweighted counting arguments. -/
def activePairMask (I : Finset (ℕ × ℕ)) (b : ℕ × ℕ → ℝ) : Finset (ℕ × ℕ) :=
  I.filter (fun x => b x ≠ 0)

/-- Deleting zero-weight pairs is an exact source identity. Every further
radial support or pair-counting argument can use this active mask. -/
theorem weighted_pair_sum_active (I : Finset (ℕ × ℕ)) (b F : ℕ × ℕ → ℝ) :
    (∑ x ∈ I, b x * F x) = ∑ x ∈ activePairMask I b, b x * F x := by
  unfold activePairMask
  rw [Finset.sum_filter]
  apply Finset.sum_congr rfl
  intro x hx
  by_cases hzero : b x = 0 <;> simp [hzero]

/-- The exact original finite mask intersected with positive divisors at the cutoff. -/
def divisorLabels (I : Finset (ℕ × ℕ)) (D : ℕ) : Finset DivisorLabel :=
  (I ×ˢ Finset.Icc 1 D).filter (fun x => x.2 ∣ x.1.1 * x.1.2 + 2)

/-- The unique natural cofactor of a divisor label. -/
def cofactor (x : DivisorLabel) : ℕ := (x.1.1 * x.1.2 + 2) / x.2

/-- Exactly the labels whose original Möbius summand can survive. -/
def admissibleLabels (I : Finset (ℕ × ℕ)) (D : ℕ) : Finset DivisorLabel :=
  (divisorLabels I D).filter (fun x => Squarefree x.2 ∧ Nat.Coprime x.2 (cofactor x))

/-- Actual finite ports; arbitrary original progressions and cutoffs stay in `I`. -/
def ports (I : Finset (ℕ × ℕ)) (D : ℕ) : Finset PortLabel :=
  (admissibleLabels I D).image (fun x => (x, cofactor x))

/-- Cofactor construction satisfies the original arithmetic equation exactly. -/
theorem divisorLabel_relation {I : Finset (ℕ × ℕ)} {D : ℕ} {x : DivisorLabel}
    (hx : x ∈ divisorLabels I D) : x.2 * cofactor x = x.1.1 * x.1.2 + 2 := by
  exact Nat.mul_div_cancel' (Finset.mem_filter.mp hx).2

/-- Every constructed port retains its original mask, cutoff, arithmetic
equation, squarefreeness and coprimality. -/
theorem mem_ports_properties {I : Finset (ℕ × ℕ)} {D : ℕ} {p : PortLabel}
    (hp : p ∈ ports I D) :
    p.1.1 ∈ I ∧ 1 ≤ p.1.2 ∧ p.1.2 ≤ D ∧
      p.1.2 * p.2 = p.1.1.1 * p.1.1.2 + 2 ∧
      Squarefree p.1.2 ∧ Nat.Coprime p.1.2 p.2 := by
  rcases Finset.mem_image.mp hp with ⟨x, hx, rfl⟩
  have hraw := (Finset.mem_filter.mp hx).1
  have harith := (Finset.mem_filter.mp hx).2
  have hprod := Finset.mem_product.mp (Finset.mem_filter.mp hraw).1
  have hcut := Finset.mem_Icc.mp hprod.2
  exact ⟨hprod.1, hcut.1, hcut.2, divisorLabel_relation hraw, harith.1, harith.2⟩

/-- If the actual original mask is odd, all four entries of every port are odd. -/
theorem mem_ports_odd {I : Finset (ℕ × ℕ)} {D : ℕ} {p : PortLabel}
    (hI : ∀ x ∈ I, Odd x.1 ∧ Odd x.2) (hp : p ∈ ports I D) :
    Odd p.1.1.1 ∧ Odd p.1.1.2 ∧ Odd p.1.2 ∧ Odd p.2 := by
  obtain ⟨hpair, _, _, hrel, _, _⟩ := mem_ports_properties hp
  have ho := hI _ hpair
  have hdu := port_factors_odd ho.1 ho.2 hrel
  exact ⟨ho.1, ho.2, hdu.1, hdu.2⟩

/-- Exact finite reindexing, valid for every supplied real label weight. -/
theorem sum_ports_eq (I : Finset (ℕ × ℕ)) (D : ℕ) (F : PortLabel → ℝ) :
    (∑ p ∈ ports I D, F p) =
      ∑ x ∈ admissibleLabels I D, F (x, cofactor x) := by
  unfold ports
  apply Finset.sum_image
  intro x hx y hy heq
  exact congrArg Prod.fst heq

/-- Reassembly of the actual Möbius divisor source. The original pair mask,
the complete supplied `b`, and every coefficient `a` remain unchanged. -/
theorem signed_port_reassembly (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) :
    (∑ x ∈ divisorLabels I D,
      b x.1 * a x.2 *
        ((ArithmeticFunction.moebius (x.1.1 * x.1.2 + 2) *
          ArithmeticFunction.moebius x.2 : ℤ) : ℝ)) =
      ∑ p ∈ ports I D, b p.1.1 * a p.1.2 * (ArithmeticFunction.moebius p.2 : ℝ) := by
  rw [sum_ports_eq]
  unfold admissibleLabels
  rw [Finset.sum_filter]
  apply Finset.sum_congr rfl
  intro x hx
  have hmu : ArithmeticFunction.moebius (x.1.1 * x.1.2 + 2) *
      ArithmeticFunction.moebius x.2 =
      if Squarefree x.2 ∧ Nat.Coprime x.2 (cofactor x) then
        ArithmeticFunction.moebius (cofactor x) else 0 := by
    rw [← divisorLabel_relation hx]
    exact moebius_mul_mul_eq_filtered _ _
  rw [hmu]
  split_ifs <;> simp

/-- At `d=1`, the cofactor is the complete shifted argument. Thus the
centering coefficient at this divisor is retained in the port source. -/
theorem cofactor_one (m n : ℕ) : cofactor ((m, n), 1) = m * n + 2 := by
  simp [cofactor]

/-- The centering divisor is an actual port whenever it lies below the cutoff. -/
theorem one_port_mem {I : Finset (ℕ × ℕ)} {D m n : ℕ}
    (hpair : (m, n) ∈ I) (hD : 1 ≤ D) :
    (((m, n), 1), m * n + 2) ∈ ports I D := by
  unfold ports
  apply Finset.mem_image.mpr
  refine ⟨((m, n), 1), ?_, ?_⟩
  · apply Finset.mem_filter.mpr
    constructor
    · apply Finset.mem_filter.mpr
      refine ⟨Finset.mem_product.mpr ⟨hpair, Finset.mem_Icc.mpr ⟨le_refl 1, hD⟩⟩, ?_⟩
      exact one_dvd _
    · exact ⟨squarefree_one, Nat.coprime_one_left _⟩
  · simp [cofactor]

/-- The integral matrix used in the exact shift-two construction. -/
def portMatrix (m n d u : ℤ) : Matrix (Fin 2) (Fin 2) ℤ :=
  !![m, (m - d) / 2; u, (u - n) / 2]

/-- Oddness supplies exact halves; the literal shift two supplies determinant one. -/
theorem portMatrix_det_one {m n d u : ℤ}
    (hm : Odd m) (hn : Odd n) (hd : Odd d) (hu : Odd u)
    (hport : d * u = m * n + 2) : Matrix.det (portMatrix m n d u) = 1 := by
  have hmd := Int.mul_ediv_cancel' (hm.sub_odd hd).two_dvd
  have hun := Int.mul_ediv_cancel' (hu.sub_odd hn).two_dvd
  simp only [portMatrix, Matrix.det_fin_two, Matrix.of_apply, Matrix.cons_val_zero,
    Matrix.cons_val_one, Matrix.cons_val_fin_one]
  nlinarith [congrArg (fun x : ℤ => x * u) hmd, congrArg (fun x : ℤ => m * x) hun]

/-- Every actual odd natural port gives an integral determinant-one matrix. -/
theorem natural_portMatrix_det_one {m n d u : ℕ}
    (hm : Odd m) (hn : Odd n) (hport : d * u = m * n + 2) :
    Matrix.det (portMatrix m n d u) = 1 := by
  obtain ⟨hd, hu⟩ := port_factors_odd hm hn hport
  apply portMatrix_det_one
  · exact_mod_cast hm
  · exact_mod_cast hn
  · exact_mod_cast hd
  · exact_mod_cast hu
  · exact_mod_cast hport

/-- The explicit upper unipotent matrix. -/
def upperUnipotent (t : ℤ) : Matrix (Fin 2) (Fin 2) ℤ := !![1, t; 0, 1]

/-- The unipotent action also has determinant one. -/
theorem upperUnipotent_det (t : ℤ) : Matrix.det (upperUnipotent t) = 1 := by
  simp [upperUnipotent, Matrix.det_fin_two]

/-- Exact right-unipotent action. Increasing `(d,n)` by `(2mt,2ut)`
corresponds to right multiplication by `U(-t)`. -/
theorem portMatrix_unipotent_action {m n d u : ℤ}
    (hm : Odd m) (hn : Odd n) (hd : Odd d) (hu : Odd u) (t : ℤ) :
    portMatrix m (n + 2 * u * t) (d + 2 * m * t) u =
      portMatrix m n d u * upperUnipotent (-t) := by
  have hmd := Int.mul_ediv_cancel' (hm.sub_odd hd).two_dvd
  have hun := Int.mul_ediv_cancel' (hu.sub_odd hn).two_dvd
  have htop : (m - (d + 2 * m * t)) / 2 = (m - d) / 2 - m * t := by
    have hnum : m - (d + 2 * m * t) = 2 * ((m - d) / 2 - m * t) := by
      linear_combination -hmd
    rw [hnum, Int.mul_ediv_cancel_left _ (by decide : (2 : ℤ) ≠ 0)]
  have hbottom : (u - (n + 2 * u * t)) / 2 = (u - n) / 2 - u * t := by
    have hnum : u - (n + 2 * u * t) = 2 * ((u - n) / 2 - u * t) := by
      linear_combination -hun
    rw [hnum, Int.mul_ediv_cancel_left _ (by decide : (2 : ℤ) ≠ 0)]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [portMatrix, upperUnipotent, Matrix.mul_apply, Fin.sum_univ_two, htop, hbottom] <;> ring

/-- A fixed coprime first column determines one odd integral solution orbit.
Positivity, cutoffs and all original masks still restrict the allowed `t`. -/
theorem same_cofactor_odd_orbit {m u n d n' d' : ℤ}
    (hm : Odd m) (hd : Odd d) (hd' : Odd d') (hc : IsCoprime m u)
    (hport : d * u = m * n + 2) (hport' : d' * u = m * n' + 2) :
    ∃ t : ℤ, d' = d + 2 * m * t ∧ n' = n + 2 * u * t := by
  have hm0 : m ≠ 0 := by intro hz; simp [hz] at hm
  have hdiv : m ∣ u * (d' - d) := ⟨n' - n, by nlinarith⟩
  obtain ⟨k, hk⟩ := hc.dvd_of_dvd_mul_left hdiv
  have heven : Even (m * k) := hk ▸ hd'.sub_odd hd
  have hkEven : Even k := (Int.even_mul.mp heven).resolve_left
    (Int.not_even_iff_odd.mpr hm)
  obtain ⟨t, ht⟩ := hkEven
  have hnrel : n' - n = u * k := by
    apply mul_left_cancel₀ hm0
    linear_combination hport - hport' + u * hk
  refine ⟨t, ?_, ?_⟩
  · linear_combination hk + m * ht
  · linear_combination hnrel + u * ht

/-- A large row has at most one actual port with a specified cofactor.
This is a support fact and supplies no Möbius cancellation. -/
theorem same_cofactor_unique_of_row_gt_cutoff
    {m u n d n' d' D : ℕ} (hm : Odd m) (hd : Odd d) (hd' : Odd d')
    (hport : d * u = m * n + 2) (hport' : d' * u = m * n' + 2)
    (hdD : d ≤ D) (hd'D : d' ≤ D) (hDm : D < m) : d' = d ∧ n' = n := by
  have hc : IsCoprime (m : ℤ) (u : ℤ) := (port_coprime_m_u hm hport).isCoprime
  obtain ⟨t, htD, htN⟩ := same_cofactor_odd_orbit
    (m := (m : ℤ)) (u := (u : ℤ)) (n := (n : ℤ)) (d := (d : ℤ))
    (n' := (n' : ℤ)) (d' := (d' : ℤ))
    (by exact_mod_cast hm) (by exact_mod_cast hd) (by exact_mod_cast hd') hc
    (by exact_mod_cast hport) (by exact_mod_cast hport')
  have hmpos : (0 : ℤ) < m := by exact_mod_cast (lt_of_le_of_lt (Nat.zero_le D) hDm)
  have hdD' : (d : ℤ) ≤ D := by exact_mod_cast hdD
  have hd'D' : (d' : ℤ) ≤ D := by exact_mod_cast hd'D
  have hDm' : (D : ℤ) < m := by exact_mod_cast hDm
  have hdz : (0 : ℤ) ≤ d := Int.natCast_nonneg d
  have hd'z : (0 : ℤ) ≤ d' := Int.natCast_nonneg d'
  have ht : t = 0 := by
    by_contra hne
    rcases lt_or_gt_of_ne hne with hneg | hpos
    · have ht1 : t ≤ -1 := by omega
      have hprod := mul_le_mul_of_nonneg_left ht1 hmpos.le
      nlinarith
    · have ht1 : 1 ≤ t := by omega
      have hprod := mul_le_mul_of_nonneg_left ht1 hmpos.le
      nlinarith
  constructor
  · have heq : (d' : ℤ) = d := by simpa [ht] using htD
    exact_mod_cast heq
  · have heq : (n' : ℤ) = n := by simpa [ht] using htN
    exact_mod_cast heq

/-- Determinant of the two affine cofactor forms, including both intercepts. -/
def affineDet (α₁ b₁ α₂ b₂ : ℤ) : ℤ := α₁ * b₂ - α₂ * b₁

/-- The undivided identity exposes all integrality hypotheses. It is valid
before choosing an lcm or dividing by a gcd. -/
theorem affine_det_undivided (m₀ n₁ n₂ d₁ d₂ ℓ α₁ α₂ b₁ b₂ : ℤ)
    (hα₁ : d₁ * α₁ = n₁ * ℓ) (hα₂ : d₂ * α₂ = n₂ * ℓ)
    (hb₁ : d₁ * b₁ = n₁ * m₀ + 2) (hb₂ : d₂ * b₂ = n₂ * m₀ + 2) :
    d₁ * d₂ * affineDet α₁ b₁ α₂ b₂ = 2 * ℓ * (n₁ - n₂) := by
  calc
    _ = (d₁ * α₁) * (d₂ * b₂) - (d₂ * α₂) * (d₁ * b₁) := by
      unfold affineDet
      ring
    _ = (n₁ * ℓ) * (n₂ * m₀ + 2) - (n₂ * ℓ) * (n₁ * m₀ + 2) := by
      rw [hα₁, hα₂, hb₁, hb₂]
    _ = _ := by ring

/-- Cancel the nonzero common period only after its product identity is supplied. -/
theorem affine_det_gcd_identity (m₀ n₁ n₂ d₁ d₂ ℓ g α₁ α₂ b₁ b₂ : ℤ)
    (hα₁ : d₁ * α₁ = n₁ * ℓ) (hα₂ : d₂ * α₂ = n₂ * ℓ)
    (hb₁ : d₁ * b₁ = n₁ * m₀ + 2) (hb₂ : d₂ * b₂ = n₂ * m₀ + 2)
    (hlg : ℓ * g = d₁ * d₂) (hℓ : ℓ ≠ 0) :
    g * affineDet α₁ b₁ α₂ b₂ = 2 * (n₁ - n₂) := by
  have hdet := affine_det_undivided m₀ n₁ n₂ d₁ d₂ ℓ α₁ α₂ b₁ b₂
    hα₁ hα₂ hb₁ hb₂
  apply mul_left_cancel₀ hℓ
  calc
    ℓ * (g * affineDet α₁ b₁ α₂ b₂) = d₁ * d₂ * affineDet α₁ b₁ α₂ b₂ := by
      rw [← hlg]
      ring
    _ = 2 * ℓ * (n₁ - n₂) := hdet
    _ = ℓ * (2 * (n₁ - n₂)) := by ring

/-- The divided formula is an integer identity, not real-number rounding. -/
theorem affine_det_eq_div {g n₁ n₂ α₁ b₁ α₂ b₂ : ℤ}
    (hg : g ≠ 0) (hdet : g * affineDet α₁ b₁ α₂ b₂ = 2 * (n₁ - n₂)) :
    affineDet α₁ b₁ α₂ b₂ = (2 * (n₁ - n₂)) / g := by
  rw [← hdet, Int.mul_ediv_cancel_left _ hg]

/-- Distinct original `n` labels force nonproportional affine forms. -/
theorem affine_det_ne_zero {g n₁ n₂ α₁ b₁ α₂ b₂ : ℤ}
    (hdet : g * affineDet α₁ b₁ α₂ b₂ = 2 * (n₁ - n₂))
    (hne : n₁ ≠ n₂) : affineDet α₁ b₁ α₂ b₂ ≠ 0 := by
  intro hz
  rw [hz, mul_zero] at hdet
  exact hne (by omega)

/-- With odd `g,n₁,n₂`, every nondegenerate affine determinant is a multiple
of four. This is arithmetic structure, not a cancellation estimate. -/
theorem four_dvd_affine_det {g n₁ n₂ α₁ b₁ α₂ b₂ : ℤ}
    (hg : Odd g) (hn₁ : Odd n₁) (hn₂ : Odd n₂)
    (hdet : g * affineDet α₁ b₁ α₂ b₂ = 2 * (n₁ - n₂)) :
    (4 : ℤ) ∣ affineDet α₁ b₁ α₂ b₂ := by
  have hc : IsCoprime (4 : ℤ) g := by
    simpa using (hg.isCoprime_two.symm.pow_left (m := 2))
  apply hc.dvd_of_dvd_mul_left
  rw [hdet]
  obtain ⟨k, hk⟩ := hn₁.sub_odd hn₂
  exact ⟨k, by nlinarith⟩

/-- The genuine lcm slope, represented in the integers without truncating a
signed difference. The quotient is exact whenever `d` divides `ℓ`. -/
def cofactorSlope (n ℓ d : ℕ) : ℤ := (n : ℤ) * (ℓ / d : ℕ)

/-- The slope has exactly the required divisibility identity. -/
theorem cofactorSlope_mul (n ℓ d : ℕ) (hd : d ∣ ℓ) :
    (d : ℤ) * cofactorSlope n ℓ d = (n : ℤ) * ℓ := by
  have hcancel : d * (ℓ / d) = ℓ := Nat.mul_div_cancel' hd
  unfold cofactorSlope
  calc
    _ = (n : ℤ) * ((d * (ℓ / d) : ℕ) : ℤ) := by push_cast; ring
    _ = _ := by rw [hcancel]

/-- Along the exact progression `m₀+ℓk`, the constructed affine cofactor
satisfies the original port equation, including its intercept. -/
theorem affine_cofactor_relation (m₀ n d u ℓ : ℕ) (k : ℤ)
    (hport : d * u = m₀ * n + 2) (hd : d ∣ ℓ) :
    (d : ℤ) * (cofactorSlope n ℓ d * k + u) =
      ((m₀ : ℤ) + ℓ * k) * n + 2 := by
  have hs := cofactorSlope_mul n ℓ d hd
  have hp : (d : ℤ) * u = (m₀ : ℤ) * n + 2 := by exact_mod_cast hport
  calc
    _ = ((d : ℤ) * cofactorSlope n ℓ d) * k + (d : ℤ) * u := by ring
    _ = _ := by rw [hs, hp]; ring

/-- Concrete affine determinant identity for two actual ports over the same
base row. The gcd and lcm are their actual natural-number gcd and lcm. -/
theorem cofactor_pair_affine_det (m₀ n₁ n₂ d₁ d₂ u₁ u₂ : ℕ)
    (hp₁ : d₁ * u₁ = m₀ * n₁ + 2) (hp₂ : d₂ * u₂ = m₀ * n₂ + 2) :
    (Nat.gcd d₁ d₂ : ℤ) *
      affineDet (cofactorSlope n₁ (Nat.lcm d₁ d₂) d₁) u₁
        (cofactorSlope n₂ (Nat.lcm d₁ d₂) d₂) u₂ =
      2 * ((n₁ : ℤ) - n₂) := by
  have hd₁ : d₁ ≠ 0 := by intro hz; simp [hz] at hp₁
  have hd₂ : d₂ ≠ 0 := by intro hz; simp [hz] at hp₂
  apply affine_det_gcd_identity (m₀ : ℤ) n₁ n₂ d₁ d₂ (Nat.lcm d₁ d₂)
    (Nat.gcd d₁ d₂)
  · exact cofactorSlope_mul _ _ _ (Nat.dvd_lcm_left _ _)
  · exact cofactorSlope_mul _ _ _ (Nat.dvd_lcm_right _ _)
  · have hp : (d₁ : ℤ) * u₁ = (m₀ : ℤ) * n₁ + 2 := by exact_mod_cast hp₁
    nlinarith
  · have hp : (d₂ : ℤ) * u₂ = (m₀ : ℤ) * n₂ + 2 := by exact_mod_cast hp₂
    nlinarith
  · exact_mod_cast (by rw [mul_comm]; exact Nat.gcd_mul_lcm d₁ d₂)
  · exact_mod_cast Nat.lcm_ne_zero hd₁ hd₂

/-- The requested divided determinant formula for the actual base-row ports.
The quotient is exact in the integers because its numerator is `g * det`. -/
theorem cofactor_pair_affine_det_eq_div (m₀ n₁ n₂ d₁ d₂ u₁ u₂ : ℕ)
    (hp₁ : d₁ * u₁ = m₀ * n₁ + 2) (hp₂ : d₂ * u₂ = m₀ * n₂ + 2) :
    affineDet (cofactorSlope n₁ (Nat.lcm d₁ d₂) d₁) u₁
      (cofactorSlope n₂ (Nat.lcm d₁ d₂) d₂) u₂ =
      (2 * ((n₁ : ℤ) - n₂)) / (Nat.gcd d₁ d₂ : ℤ) := by
  have hd₁ : d₁ ≠ 0 := by intro hz; simp [hz] at hp₁
  apply affine_det_eq_div
  · exact_mod_cast (Nat.gcd_ne_zero_left (n := d₂) hd₁)
  · exact cofactor_pair_affine_det m₀ n₁ n₂ d₁ d₂ u₁ u₂ hp₁ hp₂

/-- Concrete nonzero determinant on the surviving distinct-`n` port pairs. -/
theorem cofactor_pair_affine_det_ne_zero (m₀ n₁ n₂ d₁ d₂ u₁ u₂ : ℕ)
    (hp₁ : d₁ * u₁ = m₀ * n₁ + 2) (hp₂ : d₂ * u₂ = m₀ * n₂ + 2)
    (hne : n₁ ≠ n₂) :
    affineDet (cofactorSlope n₁ (Nat.lcm d₁ d₂) d₁) u₁
      (cofactorSlope n₂ (Nat.lcm d₁ d₂) d₂) u₂ ≠ 0 := by
  exact affine_det_ne_zero (cofactor_pair_affine_det m₀ n₁ n₂ d₁ d₂ u₁ u₂ hp₁ hp₂)
    (by exact_mod_cast hne)

/-- The exact divisor four survives the actual gcd/lcm specialization. -/
theorem cofactor_pair_affine_det_four_dvd (m₀ n₁ n₂ d₁ d₂ u₁ u₂ : ℕ)
    (hp₁ : d₁ * u₁ = m₀ * n₁ + 2) (hp₂ : d₂ * u₂ = m₀ * n₂ + 2)
    (hn₁ : Odd n₁) (hn₂ : Odd n₂) (hd₁ : Odd d₁) :
    (4 : ℤ) ∣ affineDet (cofactorSlope n₁ (Nat.lcm d₁ d₂) d₁) u₁
      (cofactorSlope n₂ (Nat.lcm d₁ d₂) d₂) u₂ := by
  have hg : Odd (Nat.gcd d₁ d₂) := by
    obtain ⟨k, hk⟩ := Nat.gcd_dvd_left d₁ d₂
    have hprod : Odd (Nat.gcd d₁ d₂ * k) := by rw [← hk]; exact hd₁
    exact (Nat.odd_mul.mp hprod).1
  apply four_dvd_affine_det (g := (Nat.gcd d₁ d₂ : ℤ))
    (n₁ := (n₁ : ℤ)) (n₂ := (n₂ : ℤ))
  · exact_mod_cast hg
  · exact_mod_cast hn₁
  · exact_mod_cast hn₂
  · exact cofactor_pair_affine_det m₀ n₁ n₂ d₁ d₂ u₁ u₂ hp₁ hp₂

/-- An actual distinct-`n` odd port pair has determinant magnitude at least four. -/
theorem cofactor_pair_affine_det_abs_ge_four (m₀ n₁ n₂ d₁ d₂ u₁ u₂ : ℕ)
    (hp₁ : d₁ * u₁ = m₀ * n₁ + 2) (hp₂ : d₂ * u₂ = m₀ * n₂ + 2)
    (hn₁ : Odd n₁) (hn₂ : Odd n₂) (hd₁ : Odd d₁) (hne : n₁ ≠ n₂) :
    (4 : ℤ) ≤ |affineDet (cofactorSlope n₁ (Nat.lcm d₁ d₂) d₁) u₁
      (cofactorSlope n₂ (Nat.lcm d₁ d₂) d₂) u₂| := by
  have hnonzero := cofactor_pair_affine_det_ne_zero m₀ n₁ n₂ d₁ d₂ u₁ u₂ hp₁ hp₂ hne
  obtain ⟨k, hk⟩ := cofactor_pair_affine_det_four_dvd m₀ n₁ n₂ d₁ d₂ u₁ u₂
    hp₁ hp₂ hn₁ hn₂ hd₁
  have hk0 : k ≠ 0 := by intro hz; simp [hz] at hk; exact hnonzero hk
  have hka : (1 : ℤ) ≤ |k| := by
    have hleft := le_abs_self k
    have hright := neg_le_abs k
    omega
  rw [hk, abs_mul]
  norm_num
  omega

end
end GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorPorts
