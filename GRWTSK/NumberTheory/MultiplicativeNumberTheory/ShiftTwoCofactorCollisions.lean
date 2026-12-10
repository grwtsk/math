/-
Copyright (c) 2026 grwtsk contributors. MIT.
Local attribution: grwtsk contributors.
-/
import GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorPorts
import Mathlib.Algebra.Order.Chebyshev
import Mathlib.Data.Nat.ModEq
import Mathlib.Data.Nat.Cast.Order.Field
import Mathlib.Tactic

/-!
# Literal ordered-pair cofactor remainder and collision bounds

All sums below use the actual finite ports from `ShiftTwoCofactorPorts`.
The remainder is defined by its literal ordered-pair predicate, not as an
energy minus unspecified errors. Exact finite expansion partitions the energy
into equal-cofactor pairs, unequal-cofactor equal-`n` pairs, and the distinct
`n`, distinct-cofactor remainder. Coefficient and cardinality bounds then give
an unconditional lower bound for that remainder. Its upper cancellation bound
is not asserted. See the adjacent provenance record for the source consumer.
-/

set_option autoImplicit false

noncomputable section

namespace GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorCollisions

open scoped BigOperators
open GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorPorts

section FiniteFibers

universe u v
variable {α : Type u} {β : Type v} [DecidableEq β]

/-- Exact sum over a finite fiber. -/
def fiberSum (s : Finset α) (key : α → β) (f : α → ℝ) (j : β) : ℝ :=
  ∑ p ∈ s.filter (fun p => key p = j), f p

/-- Sum of actual squared fiber sums over a supplied finite set of keys. -/
def groupedEnergy (s : Finset α) (J : Finset β) (key : α → β) (f : α → ℝ) : ℝ :=
  ∑ j ∈ J, (fiberSum s key f j) ^ 2

/-- Finite reassembly requires coverage of the actual keys. -/
theorem sum_fiberSum_eq (s : Finset α) (J : Finset β) (key : α → β) (f : α → ℝ)
    (hmap : ∀ p ∈ s, key p ∈ J) :
    (∑ j ∈ J, fiberSum s key f j) = ∑ p ∈ s, f p :=
  Finset.sum_fiberwise_of_maps_to hmap f

/-- The square expansion retains every ordered pair in each actual fiber. -/
theorem groupedEnergy_eq_pairs (s : Finset α) (J : Finset β)
    (key : α → β) (f : α → ℝ) (hmap : ∀ p ∈ s, key p ∈ J) :
    groupedEnergy s J key f =
      ∑ pq ∈ (s ×ˢ s).filter (fun pq => key pq.1 = key pq.2), f pq.1 * f pq.2 := by
  classical
  calc
    _ = ∑ j ∈ J, ∑ p ∈ s.filter (fun p => key p = j), f p * fiberSum s key f j := by
      apply Finset.sum_congr rfl
      intro j hj
      rw [← Finset.sum_mul]
      change (fiberSum s key f j) ^ 2 = fiberSum s key f j * fiberSum s key f j
      ring
    _ = ∑ j ∈ J, ∑ p ∈ s.filter (fun p => key p = j),
        f p * fiberSum s key f (key p) := by
      apply Finset.sum_congr rfl
      intro j hj
      apply Finset.sum_congr rfl
      intro p hp
      rw [(Finset.mem_filter.mp hp).2]
    _ = ∑ p ∈ s, f p * fiberSum s key f (key p) :=
      Finset.sum_fiberwise_of_maps_to hmap _
    _ = _ := by
      rw [Finset.sum_filter, Finset.sum_product]
      apply Finset.sum_congr rfl
      intro p hp
      rw [fiberSum, Finset.mul_sum, Finset.sum_filter]
      apply Finset.sum_congr rfl
      intro q hq
      by_cases hkey : key p = key q
      · simp [hkey]
      · simp [hkey, Ne.symm hkey]

/-- Actual square energy is nonnegative without any cancellation premise. -/
theorem groupedEnergy_nonneg (s : Finset α) (J : Finset β)
    (key : α → β) (f : α → ℝ) : 0 ≤ groupedEnergy s J key f :=
  Finset.sum_nonneg (fun _ _ => sq_nonneg _)

/-- Cardinality and pointwise energy bounds control the actual grouped sum. -/
theorem groupedEnergy_le_card_bound (s : Finset α) (J : Finset β)
    (key : α → β) (f g : α → ℝ) (K : ℝ)
    (hmap : ∀ p ∈ s, key p ∈ J)
    (hcard : ∀ j ∈ J, ((s.filter (fun p => key p = j)).card : ℝ) ≤ K)
    (hg : ∀ p ∈ s, 0 ≤ g p) (hsq : ∀ p ∈ s, (f p) ^ 2 ≤ g p) :
    groupedEnergy s J key f ≤ K * ∑ p ∈ s, g p := by
  unfold groupedEnergy
  calc
    _ ≤ ∑ j ∈ J, K * fiberSum s key g j := by
      apply Finset.sum_le_sum
      intro j hj
      calc
        _ ≤ ((s.filter (fun p => key p = j)).card : ℝ) *
            ∑ p ∈ s.filter (fun p => key p = j), (f p) ^ 2 :=
          sq_sum_le_card_mul_sum_sq
        _ ≤ ((s.filter (fun p => key p = j)).card : ℝ) * fiberSum s key g j := by
          apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
          exact Finset.sum_le_sum (fun p hp => hsq p (Finset.mem_filter.mp hp).1)
        _ ≤ _ := mul_le_mul_of_nonneg_right (hcard j hj)
          (Finset.sum_nonneg (fun p hp => hg p (Finset.mem_filter.mp hp).1))
    _ = _ := by rw [← Finset.mul_sum, sum_fiberSum_eq s J key g hmap]

/-- A filtered pair contribution is controlled by the full positive fiber
energy when its actual summands admit the supplied absolute majorant. -/
theorem abs_pair_sum_le_groupedEnergy (s : Finset α) (J : Finset β)
    (key : α → β) (f g : α → ℝ) (rel : α × α → Prop) [DecidablePred rel]
    (hmap : ∀ p ∈ s, key p ∈ J)
    (hg : ∀ p ∈ s, 0 ≤ g p) (hfg : ∀ p ∈ s, |f p| ≤ g p)
    (hrel : ∀ pq ∈ s ×ˢ s, rel pq → key pq.1 = key pq.2) :
    |∑ pq ∈ (s ×ˢ s).filter rel, f pq.1 * f pq.2| ≤ groupedEnergy s J key g := by
  classical
  calc
    _ ≤ ∑ pq ∈ (s ×ˢ s).filter rel, |f pq.1 * f pq.2| :=
      Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ pq ∈ (s ×ˢ s).filter rel, g pq.1 * g pq.2 := by
      apply Finset.sum_le_sum
      intro pq hpq
      have hm := Finset.mem_product.mp (Finset.mem_filter.mp hpq).1
      rw [abs_mul]
      exact mul_le_mul (hfg _ hm.1) (hfg _ hm.2) (abs_nonneg _) (hg _ hm.1)
    _ ≤ ∑ pq ∈ (s ×ˢ s).filter (fun pq => key pq.1 = key pq.2), g pq.1 * g pq.2 := by
      apply Finset.sum_le_sum_of_subset_of_nonneg
      · intro pq hpq
        have hm := Finset.mem_filter.mp hpq
        exact Finset.mem_filter.mpr ⟨hm.1, hrel pq hm.1 hm.2⟩
      · intro pq hpq hnot
        have hm := Finset.mem_product.mp (Finset.mem_filter.mp hpq).1
        exact mul_nonneg (hg _ hm.1) (hg _ hm.2)
    _ = _ := (groupedEnergy_eq_pairs s J key g hmap).symm

end FiniteFibers

/-- The original row of an actual port. -/
def row (p : PortLabel) : ℕ := p.1.1.1

/-- The original second-factor label. -/
def nLabel (p : PortLabel) : ℕ := p.1.1.2

/-- The full original pair, retained before grouping by cofactor. -/
def pairKey (p : PortLabel) : ℕ × ℕ := p.1.1

/-- A cofactor fiber is indexed by the actual row and actual cofactor. -/
def cofactorKey (p : PortLabel) : ℕ × ℕ := (row p, p.2)

/-- Every original real coefficient is retained pointwise. -/
def portCoefficient (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (p : PortLabel) : ℝ :=
  b (pairKey p) * a p.1.2

/-- The actual Möbius phase, with no independent sign substitution. -/
def signedPortWeight (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (p : PortLabel) : ℝ :=
  portCoefficient b a p * (ArithmeticFunction.moebius p.2 : ℝ)

/-- The actual row sum over cofactor ports. -/
def rowSum (I : Finset (ℕ × ℕ)) (D m : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) : ℝ :=
  fiberSum (ports I D) row (signedPortWeight b a) m

/-- The actual nonnegative row energy; zero rows in the original mask remain. -/
def rowEnergy (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) : ℝ :=
  M * groupedEnergy (ports I D) (I.image Prod.fst) row (signedPortWeight b a)

/-- Equal-cofactor ordered pairs in the same original row. -/
def cofactorCollision (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) : ℝ :=
  M * ∑ pq ∈ ((ports I D) ×ˢ (ports I D)).filter
    (fun pq => row pq.1 = row pq.2 ∧ pq.1.2 = pq.2.2),
      signedPortWeight b a pq.1 * signedPortWeight b a pq.2

/-- Same-`n`, unequal-cofactor ordered pairs in the same original row. -/
def sameNCollision (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) : ℝ :=
  M * ∑ pq ∈ ((ports I D) ×ˢ (ports I D)).filter
    (fun pq => row pq.1 = row pq.2 ∧ nLabel pq.1 = nLabel pq.2 ∧ pq.1.2 ≠ pq.2.2),
      signedPortWeight b a pq.1 * signedPortWeight b a pq.2

/-- The literal signed remainder over ordered pairs with distinct original
`n` labels and distinct cofactors. It is not defined as an energy difference. -/
def signedRemainder (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) : ℝ :=
  M * ∑ pq ∈ ((ports I D) ×ˢ (ports I D)).filter
    (fun pq => row pq.1 = row pq.2 ∧ nLabel pq.1 ≠ nLabel pq.2 ∧ pq.1.2 ≠ pq.2.2),
      signedPortWeight b a pq.1 * signedPortWeight b a pq.2

/-- The finite absolute budget that enlarges same-`n` pairs to their full fiber. -/
def sameNAbsoluteBudget (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) : ℝ :=
  M * groupedEnergy (ports I D) I pairKey (fun p => |portCoefficient b a p|)

theorem port_pair_mem {I : Finset (ℕ × ℕ)} {D : ℕ} {p : PortLabel}
    (hp : p ∈ ports I D) : pairKey p ∈ I := (mem_ports_properties hp).1

theorem port_row_mem {I : Finset (ℕ × ℕ)} {D : ℕ} {p : PortLabel}
    (hp : p ∈ ports I D) : row p ∈ I.image Prod.fst :=
  Finset.mem_image_of_mem Prod.fst (port_pair_mem hp)

/-- Explicit expansion into the squares of the actual row sums. -/
theorem rowEnergy_eq_sum_sq (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) :
    rowEnergy M I D b a = M * ∑ m ∈ I.image Prod.fst, (rowSum I D m b a) ^ 2 := rfl

theorem rowEnergy_nonneg (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (hM : 0 ≤ M) : 0 ≤ rowEnergy M I D b a :=
  mul_nonneg hM (groupedEnergy_nonneg _ _ _ _)

/-- Each actual row sum is the original signed divisor source with its exact
row mask, supplied weights, and the literal shifted Möbius argument. -/
theorem rowSum_eq_divisor_source (I : Finset (ℕ × ℕ)) (D m : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) :
    rowSum I D m b a =
      ∑ x ∈ (divisorLabels I D).filter (fun x => x.1.1 = m),
        b x.1 * a x.2 *
          ((ArithmeticFunction.moebius (x.1.1 * x.1.2 + 2) *
            ArithmeticFunction.moebius x.2 : ℤ) : ℝ) := by
  have h := signed_port_reassembly I D (fun j => if j.1 = m then b j else 0) a
  unfold rowSum fiberSum
  simp only [Finset.sum_filter]
  convert h.symm using 1
  · apply Finset.sum_congr rfl
    intro p hp
    by_cases hr : p.1.1.1 = m <;>
      simp [signedPortWeight, portCoefficient, row, pairKey, hr]
  · apply Finset.sum_congr rfl
    intro x hx
    by_cases hr : x.1.1 = m <;> simp [hr]

/-- The three pair predicates form an exact disjoint partition of the
original row-square expansion. No collision bound is assumed. -/
theorem exact_energy_decomposition (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) :
    rowEnergy M I D b a = cofactorCollision M I D b a +
      sameNCollision M I D b a + signedRemainder M I D b a := by
  unfold rowEnergy
  rw [groupedEnergy_eq_pairs _ _ _ _ (fun p hp => port_row_mem hp)]
  unfold cofactorCollision sameNCollision signedRemainder
  simp only [Finset.sum_filter]
  rw [← mul_add, ← mul_add]
  congr 1
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro pq hpq
  by_cases hm : row pq.1 = row pq.2 <;>
    by_cases hn : nLabel pq.1 = nLabel pq.2 <;>
    by_cases hu : pq.1.2 = pq.2.2 <;> simp [hm, hn, hu]

/-- The equal-cofactor collision is itself an actual sum of squares. -/
theorem cofactorCollision_eq_groupedEnergy (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) :
    cofactorCollision M I D b a =
      M * groupedEnergy (ports I D) ((ports I D).image cofactorKey)
        cofactorKey (signedPortWeight b a) := by
  rw [groupedEnergy_eq_pairs _ _ _ _ (fun p hp => Finset.mem_image_of_mem cofactorKey hp)]
  simp only [cofactorCollision, cofactorKey, Prod.mk.injEq]

theorem cofactorCollision_nonneg (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (hM : 0 ≤ M) : 0 ≤ cofactorCollision M I D b a := by
  rw [cofactorCollision_eq_groupedEnergy]
  exact mul_nonneg hM (groupedEnergy_nonneg _ _ _ _)

/-- Exact coefficient mass of the actual `(m,u)` cofactor fiber. -/
def cofactorMass (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (j : ℕ × ℕ) : ℝ :=
  fiberSum (ports I D) cofactorKey (portCoefficient b a) j

/-- The actual Möbius phase is constant inside its cofactor fiber. -/
theorem cofactor_fiber_phase (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (j : ℕ × ℕ) :
    fiberSum (ports I D) cofactorKey (signedPortWeight b a) j =
      cofactorMass I D b a j * (ArithmeticFunction.moebius j.2 : ℝ) := by
  unfold cofactorMass fiberSum
  rw [Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro p hp
  have hu := congrArg Prod.snd (Finset.mem_filter.mp hp).2
  change p.2 = j.2 at hu
  rw [signedPortWeight, hu]

/-- The exact equal-cofactor contribution of the supplied reduction. -/
theorem cofactorCollision_eq_mu_sq_mass (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) :
    cofactorCollision M I D b a =
      M * ∑ j ∈ (ports I D).image cofactorKey,
        (ArithmeticFunction.moebius j.2 : ℝ) ^ 2 * (cofactorMass I D b a j) ^ 2 := by
  rw [cofactorCollision_eq_groupedEnergy]
  unfold groupedEnergy
  simp_rw [cofactor_fiber_phase]
  congr 1
  apply Finset.sum_congr rfl
  intro j hj
  ring

/-- Absolute coefficient mass over the actual ports of one original pair. -/
def pairAbsoluteMass (I : Finset (ℕ × ℕ)) (D : ℕ) (a : ℕ → ℝ) (j : ℕ × ℕ) : ℝ :=
  fiberSum (ports I D) pairKey (fun p => |a p.1.2|) j

/-- The original pair coefficient is constant in its pair fiber. -/
theorem pair_fiber_abs_coefficient (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (j : ℕ × ℕ) :
    fiberSum (ports I D) pairKey (fun p => |portCoefficient b a p|) j =
      |b j| * pairAbsoluteMass I D a j := by
  unfold pairAbsoluteMass fiberSum
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro p hp
  dsimp only [portCoefficient]
  rw [abs_mul, (Finset.mem_filter.mp hp).2]

/-- Exact finite absolute budget, with the original `b(m,n)` visible. -/
theorem sameNAbsoluteBudget_eq (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) :
    sameNAbsoluteBudget M I D b a =
      M * ∑ j ∈ I, (b j) ^ 2 * (pairAbsoluteMass I D a j) ^ 2 := by
  unfold sameNAbsoluteBudget groupedEnergy
  simp_rw [pair_fiber_abs_coefficient, mul_pow, sq_abs]

/-- Exact regrouping of coefficient energy by the original pair labels. -/
theorem coefficient_energy_by_pair (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) :
    (∑ p ∈ ports I D, (portCoefficient b a p) ^ 2) =
      ∑ j ∈ I, (b j) ^ 2 * fiberSum (ports I D) pairKey (fun p => (a p.1.2) ^ 2) j := by
  rw [← sum_fiberSum_eq (ports I D) I pairKey
    (fun p => (portCoefficient b a p) ^ 2) (fun p hp => port_pair_mem hp)]
  apply Finset.sum_congr rfl
  intro j hj
  unfold fiberSum
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro p hp
  dsimp only [portCoefficient]
  rw [mul_pow, (Finset.mem_filter.mp hp).2]

/-- Absolute value of the actual Möbius phase is at most one. -/
theorem signedPortWeight_abs_le (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (p : PortLabel) :
    |signedPortWeight b a p| ≤ |portCoefficient b a p| := by
  have hmu : |(ArithmeticFunction.moebius p.2 : ℝ)| ≤ 1 := by
    exact_mod_cast (ArithmeticFunction.abs_moebius_le_one (n := p.2))
  rw [signedPortWeight, abs_mul]
  simpa using mul_le_mul_of_nonneg_left hmu (abs_nonneg (portCoefficient b a p))

theorem signedPortWeight_sq_le (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (p : PortLabel) :
    (signedPortWeight b a p) ^ 2 ≤ (portCoefficient b a p) ^ 2 := by
  have h := (sq_le_sq₀ (abs_nonneg (signedPortWeight b a p))
    (abs_nonneg (portCoefficient b a p))).mpr (signedPortWeight_abs_le b a p)
  simpa only [sq_abs] using h

/-- Finite cofactor collision bound using the actual fiber sizes and actual
coefficient energy. This is independent of any signed remainder hypothesis. -/
theorem cofactorCollision_le_card_budget (M K : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (hM : 0 ≤ M)
    (hcard : ∀ j ∈ (ports I D).image cofactorKey,
      (((ports I D).filter (fun p => cofactorKey p = j)).card : ℝ) ≤ K) :
    cofactorCollision M I D b a ≤ M * K * ∑ p ∈ ports I D, (portCoefficient b a p) ^ 2 := by
  rw [cofactorCollision_eq_groupedEnergy]
  have h := groupedEnergy_le_card_bound (ports I D) ((ports I D).image cofactorKey)
    cofactorKey (signedPortWeight b a) (fun p => (portCoefficient b a p) ^ 2) K
    (fun p hp => Finset.mem_image_of_mem cofactorKey hp) hcard
    (fun p hp => sq_nonneg _) (fun p hp => signedPortWeight_sq_le b a p)
  simpa only [mul_assoc] using mul_le_mul_of_nonneg_left h hM

/-- Absolute same-`n` contribution is bounded after discarding only its
unequal-cofactor restriction and replacing the actual phase by its modulus. -/
theorem sameNCollision_abs_le (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (hM : 0 ≤ M) :
    |sameNCollision M I D b a| ≤ sameNAbsoluteBudget M I D b a := by
  unfold sameNCollision sameNAbsoluteBudget
  rw [abs_mul, abs_of_nonneg hM]
  apply mul_le_mul_of_nonneg_left _ hM
  apply abs_pair_sum_le_groupedEnergy
  · intro p hp
    exact port_pair_mem hp
  · intro p hp
    exact abs_nonneg _
  · intro p hp
    exact signedPortWeight_abs_le b a p
  · intro pq hpq hrel
    exact Prod.ext hrel.1 hrel.2.1

/-- Direct finite collision error for the literal remainder. -/
theorem energy_sub_remainder_abs_le (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (hM : 0 ≤ M) :
    |rowEnergy M I D b a - signedRemainder M I D b a| ≤
      cofactorCollision M I D b a + sameNAbsoluteBudget M I D b a := by
  rw [exact_energy_decomposition]
  have hc := cofactorCollision_nonneg M I D b a hM
  calc
    _ = |cofactorCollision M I D b a + sameNCollision M I D b a| := by congr 1; ring
    _ ≤ |cofactorCollision M I D b a| + |sameNCollision M I D b a| := abs_add_le _ _
    _ ≤ _ := by rw [abs_of_nonneg hc]; exact add_le_add le_rfl (sameNCollision_abs_le M I D b a hM)

/-- The literal signed remainder has a one-sided lower bound from positive
energy and proved finite collision bounds. No upper cancellation is supplied. -/
theorem signedRemainder_lower_bound (M K : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (hM : 0 ≤ M)
    (hcard : ∀ j ∈ (ports I D).image cofactorKey,
      (((ports I D).filter (fun p => cofactorKey p = j)).card : ℝ) ≤ K) :
    -(M * K * ∑ p ∈ ports I D, (portCoefficient b a p) ^ 2 +
      sameNAbsoluteBudget M I D b a) ≤ signedRemainder M I D b a := by
  have henergy := rowEnergy_nonneg M I D b a hM
  have hdecomp := exact_energy_decomposition M I D b a
  have hcof := cofactorCollision_le_card_budget M K I D b a hM hcard
  have hsame := le_trans (le_abs_self (sameNCollision M I D b a))
    (sameNCollision_abs_le M I D b a hM)
  linarith

/-- The actual divisor count of the literal shifted product. -/
def shiftedDivisorCount (j : ℕ × ℕ) : ℝ := ((j.1 * j.2 + 2).divisors.card : ℝ)

/-- The finite first moment on the original supplied pair mask. -/
def shiftedDivisorMoment1 (I : Finset (ℕ × ℕ)) : ℝ := ∑ j ∈ I, shiftedDivisorCount j

/-- The finite second moment on the original supplied pair mask. -/
def shiftedDivisorMoment2 (I : Finset (ℕ × ℕ)) : ℝ := ∑ j ∈ I, (shiftedDivisorCount j) ^ 2

theorem shiftedDivisorCount_nonneg (j : ℕ × ℕ) : 0 ≤ shiftedDivisorCount j := Nat.cast_nonneg _

/-- At a fixed original pair, a divisor label determines the entire port. -/
theorem pair_divisor_injective (I : Finset (ℕ × ℕ)) (D : ℕ) (j : ℕ × ℕ) :
    Set.InjOn (fun p : PortLabel => p.1.2)
      (((ports I D).filter (fun p => pairKey p = j) : Finset PortLabel) : Set PortLabel) := by
  intro p hp q hq hd
  have hpp := Finset.mem_filter.mp hp
  have hqq := Finset.mem_filter.mp hq
  have hlabel : p.1 = q.1 := Prod.ext (hpp.2.trans hqq.2.symm) hd
  obtain ⟨_, _, _, hprel, _, _⟩ := mem_ports_properties hpp.1
  obtain ⟨_, hqd, _, hqrel, _, _⟩ := mem_ports_properties hqq.1
  rw [hlabel] at hprel
  have hu : p.2 = q.2 := Nat.eq_of_mul_eq_mul_left (by omega : 0 < q.1.2)
    (hprel.trans hqrel.symm)
  exact Prod.ext hlabel hu

/-- The port divisor is a genuine divisor of its original shifted product. -/
theorem port_divisor_mem {I : Finset (ℕ × ℕ)} {D : ℕ} {j : ℕ × ℕ} {p : PortLabel}
    (hp : p ∈ ports I D) (hpair : pairKey p = j) : p.1.2 ∈ (j.1 * j.2 + 2).divisors := by
  obtain ⟨_, _, _, hrel, _, _⟩ := mem_ports_properties hp
  change p.1.2 * p.2 = (pairKey p).1 * (pairKey p).2 + 2 at hrel
  rw [hpair] at hrel
  exact Nat.mem_divisors.mpr ⟨⟨p.2, hrel.symm⟩, by omega⟩

/-- Positive divisor majorants may enlarge the actual admissible port fiber
to all divisors, without duplicating any divisor or changing its argument. -/
theorem pair_divisor_sum_le (I : Finset (ℕ × ℕ)) (D : ℕ) (j : ℕ × ℕ)
    (f : PortLabel → ℝ) (g : ℕ → ℝ)
    (hfg : ∀ p ∈ (ports I D).filter (fun p => pairKey p = j), f p ≤ g p.1.2)
    (hg : ∀ d ∈ (j.1 * j.2 + 2).divisors, 0 ≤ g d) :
    fiberSum (ports I D) pairKey f j ≤ ∑ d ∈ (j.1 * j.2 + 2).divisors, g d := by
  unfold fiberSum
  apply Finset.sum_le_sum_of_injOn (fun p : PortLabel => p.1.2)
  · exact pair_divisor_injective I D j
  · intro d hd
    obtain ⟨p, hp, rfl⟩ := Finset.mem_image.mp hd
    exact port_divisor_mem (Finset.mem_filter.mp hp).1 (Finset.mem_filter.mp hp).2
  · exact hfg
  · intro d hd hnot
    exact hg d hd

/-- Finite squared-coefficient bound with an explicit exceptional divisor-one
budget. No asymptotic divisor-moment estimate is assumed or concluded. -/
theorem pair_squared_coeff_le (I : Finset (ℕ × ℕ)) (D : ℕ) (a : ℕ → ℝ)
    (A A₀ : ℝ) (hA : 0 ≤ A) (hA₀ : 0 ≤ A₀)
    (ha₁ : |a 1| ≤ A₀) (ha : ∀ d, 1 < d → d ≤ D → |a d| ≤ A) (j : ℕ × ℕ) :
    fiberSum (ports I D) pairKey (fun p => (a p.1.2) ^ 2) j ≤
      A ^ 2 * shiftedDivisorCount j + A₀ ^ 2 := by
  have hmem : 1 ∈ (j.1 * j.2 + 2).divisors := Nat.one_mem_divisors.mpr (by omega)
  calc
    _ ≤ ∑ d ∈ (j.1 * j.2 + 2).divisors, (A ^ 2 + if d = 1 then A₀ ^ 2 else 0) := by
      apply pair_divisor_sum_le
      · intro p hp
        obtain ⟨_, hdpos, hdD, _, _, _⟩ := mem_ports_properties (Finset.mem_filter.mp hp).1
        by_cases hd : p.1.2 = 1
        · have hs : (a 1) ^ 2 ≤ A₀ ^ 2 := by
            simpa only [sq_abs] using (sq_le_sq₀ (abs_nonneg (a 1)) hA₀).mpr ha₁
          simp only [hd, ite_true]
          nlinarith [sq_nonneg A]
        · have hs : (a p.1.2) ^ 2 ≤ A ^ 2 := by
            simpa only [sq_abs] using (sq_le_sq₀ (abs_nonneg (a p.1.2)) hA).mpr
              (ha p.1.2 (by omega) hdD)
          simpa [hd] using hs
      · intro d hd
        split_ifs <;> positivity
    _ = _ := by simp [Finset.sum_add_distrib, hmem, shiftedDivisorCount, mul_comm]

/-- Finite absolute-coefficient bound on the actual pair fiber. -/
theorem pairAbsoluteMass_le (I : Finset (ℕ × ℕ)) (D : ℕ) (a : ℕ → ℝ)
    (A A₀ : ℝ) (hA : 0 ≤ A) (hA₀ : 0 ≤ A₀)
    (ha₁ : |a 1| ≤ A₀) (ha : ∀ d, 1 < d → d ≤ D → |a d| ≤ A) (j : ℕ × ℕ) :
    pairAbsoluteMass I D a j ≤ A * shiftedDivisorCount j + A₀ := by
  have hmem : 1 ∈ (j.1 * j.2 + 2).divisors := Nat.one_mem_divisors.mpr (by omega)
  change fiberSum (ports I D) pairKey (fun p => |a p.1.2|) j ≤ _
  calc
    _ ≤ ∑ d ∈ (j.1 * j.2 + 2).divisors, (A + if d = 1 then A₀ else 0) := by
      apply pair_divisor_sum_le
      · intro p hp
        obtain ⟨_, hdpos, hdD, _, _, _⟩ := mem_ports_properties (Finset.mem_filter.mp hp).1
        by_cases hd : p.1.2 = 1
        · simp only [hd, ite_true]
          linarith
        · simpa [hd] using ha p.1.2 (by omega) hdD
      · intro d hd
        split_ifs <;> positivity
    _ = _ := by simp [Finset.sum_add_distrib, hmem, shiftedDivisorCount, mul_comm]

/-- Finite coefficient energy in terms of the actual first shifted-divisor
moment. The coefficient-one exception is kept as a separate budget. -/
theorem coefficient_energy_le_moment (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (B A A₀ : ℝ)
    (hB : 0 ≤ B) (hA : 0 ≤ A) (hA₀ : 0 ≤ A₀)
    (hb : ∀ j ∈ I, |b j| ≤ B) (ha₁ : |a 1| ≤ A₀)
    (ha : ∀ d, 1 < d → d ≤ D → |a d| ≤ A) :
    (∑ p ∈ ports I D, (portCoefficient b a p) ^ 2) ≤
      B ^ 2 * (A ^ 2 * shiftedDivisorMoment1 I + A₀ ^ 2 * I.card) := by
  rw [coefficient_energy_by_pair]
  calc
    _ ≤ ∑ j ∈ I, B ^ 2 * (A ^ 2 * shiftedDivisorCount j + A₀ ^ 2) := by
      apply Finset.sum_le_sum
      intro j hj
      have hbsq : (b j) ^ 2 ≤ B ^ 2 := by
        simpa only [sq_abs] using (sq_le_sq₀ (abs_nonneg (b j)) hB).mpr (hb j hj)
      exact mul_le_mul hbsq (pair_squared_coeff_le I D a A A₀ hA hA₀ ha₁ ha j)
        (Finset.sum_nonneg (fun _ _ => sq_nonneg _)) (sq_nonneg B)
    _ = _ := by
      rw [← Finset.mul_sum, Finset.sum_add_distrib, ← Finset.mul_sum]
      simp [shiftedDivisorMoment1, mul_comm]

/-- Finite absolute same-`n` budget in terms of the actual second moment. -/
theorem sameNAbsoluteBudget_le_moment (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ) (B A A₀ : ℝ)
    (hM : 0 ≤ M) (hB : 0 ≤ B) (hA : 0 ≤ A) (hA₀ : 0 ≤ A₀)
    (hb : ∀ j ∈ I, |b j| ≤ B) (ha₁ : |a 1| ≤ A₀)
    (ha : ∀ d, 1 < d → d ≤ D → |a d| ≤ A) :
    sameNAbsoluteBudget M I D b a ≤
      2 * M * B ^ 2 * (A ^ 2 * shiftedDivisorMoment2 I + A₀ ^ 2 * I.card) := by
  rw [sameNAbsoluteBudget_eq]
  calc
    _ ≤ M * ∑ j ∈ I, B ^ 2 * (2 * (A ^ 2 * (shiftedDivisorCount j) ^ 2 + A₀ ^ 2)) := by
      apply mul_le_mul_of_nonneg_left _ hM
      apply Finset.sum_le_sum
      intro j hj
      have hbsq : (b j) ^ 2 ≤ B ^ 2 := by
        simpa only [sq_abs] using (sq_le_sq₀ (abs_nonneg (b j)) hB).mpr (hb j hj)
      have hmass0 : 0 ≤ pairAbsoluteMass I D a j :=
        Finset.sum_nonneg (fun _ _ => abs_nonneg _)
      have hrhs0 : 0 ≤ A * shiftedDivisorCount j + A₀ :=
        add_nonneg (mul_nonneg hA (shiftedDivisorCount_nonneg j)) hA₀
      have hsq := (sq_le_sq₀ hmass0 hrhs0).mpr (pairAbsoluteMass_le I D a A A₀ hA hA₀ ha₁ ha j)
      have hs : (pairAbsoluteMass I D a j) ^ 2 ≤
          2 * (A ^ 2 * (shiftedDivisorCount j) ^ 2 + A₀ ^ 2) := by
        nlinarith [sq_nonneg (A * shiftedDivisorCount j - A₀)]
      exact mul_le_mul hbsq hs (sq_nonneg _) (sq_nonneg B)
    _ = _ := by
      rw [← Finset.mul_sum, ← Finset.mul_sum, Finset.sum_add_distrib,
        ← Finset.mul_sum]
      simp [shiftedDivisorMoment2]
      ring

/-- The complete finite collision budget. The two moments are actual finite
sums; no asymptotic estimate for either moment is inserted into this definition. -/
def finiteCollisionBudget (M K B A A₀ : ℝ) (I : Finset (ℕ × ℕ)) : ℝ :=
  M * K * B ^ 2 * (A ^ 2 * shiftedDivisorMoment1 I + A₀ ^ 2 * I.card) +
    2 * M * B ^ 2 * (A ^ 2 * shiftedDivisorMoment2 I + A₀ ^ 2 * I.card)

/-- Quantitative finite collision error for the literal ordered-pair remainder. -/
theorem energy_sub_remainder_le_finite_budget (M K B A A₀ : ℝ)
    (I : Finset (ℕ × ℕ)) (D : ℕ) (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ)
    (hM : 0 ≤ M) (hK : 0 ≤ K) (hB : 0 ≤ B) (hA : 0 ≤ A) (hA₀ : 0 ≤ A₀)
    (hcard : ∀ j ∈ (ports I D).image cofactorKey,
      (((ports I D).filter (fun p => cofactorKey p = j)).card : ℝ) ≤ K)
    (hb : ∀ j ∈ I, |b j| ≤ B) (ha₁ : |a 1| ≤ A₀)
    (ha : ∀ d, 1 < d → d ≤ D → |a d| ≤ A) :
    |rowEnergy M I D b a - signedRemainder M I D b a| ≤ finiteCollisionBudget M K B A A₀ I := by
  have hcof := cofactorCollision_le_card_budget M K I D b a hM hcard
  have hcoeff := coefficient_energy_le_moment I D b a B A A₀ hB hA hA₀ hb ha₁ ha
  have hcof' : cofactorCollision M I D b a ≤
      M * K * B ^ 2 * (A ^ 2 * shiftedDivisorMoment1 I + A₀ ^ 2 * I.card) := by
    have h := mul_le_mul_of_nonneg_left hcoeff (mul_nonneg hM hK)
    exact hcof.trans (by simpa only [mul_assoc] using h)
  exact (energy_sub_remainder_abs_le M I D b a hM).trans
    (add_le_add hcof' (sameNAbsoluteBudget_le_moment M I D b a B A A₀ hM hB hA hA₀ hb ha₁ ha))

/-- The negative part of the actual signed remainder is controlled by proved
finite collision budgets. Its upper bound remains the arithmetic obligation. -/
theorem signedRemainder_lower_finite_budget (M K B A A₀ : ℝ)
    (I : Finset (ℕ × ℕ)) (D : ℕ) (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ)
    (hM : 0 ≤ M) (hK : 0 ≤ K) (hB : 0 ≤ B) (hA : 0 ≤ A) (hA₀ : 0 ≤ A₀)
    (hcard : ∀ j ∈ (ports I D).image cofactorKey,
      (((ports I D).filter (fun p => cofactorKey p = j)).card : ℝ) ≤ K)
    (hb : ∀ j ∈ I, |b j| ≤ B) (ha₁ : |a 1| ≤ A₀)
    (ha : ∀ d, 1 < d → d ≤ D → |a d| ≤ A) :
    -finiteCollisionBudget M K B A A₀ I ≤ signedRemainder M I D b a := by
  have he := rowEnergy_nonneg M I D b a hM
  have hdiff := energy_sub_remainder_le_finite_budget M K B A A₀ I D b a
    hM hK hB hA hA₀ hcard hb ha₁ ha
  have hupper := (abs_le.mp hdiff).2
  linarith

/-- The actual equal-cofactor fiber is a singleton or empty when each original
row is odd and larger than the divisor cutoff. The external multiplier `M`
does not appear in this support condition. -/
theorem cofactorFiber_card_le_one_of_large_rows
    (I : Finset (ℕ × ℕ)) (D : ℕ)
    (hodd : ∀ j ∈ I, Odd j.1 ∧ Odd j.2)
    (hlarge : ∀ j ∈ I, D < j.1) (j : ℕ × ℕ) :
    ((ports I D).filter (fun p => cofactorKey p = j)).card ≤ 1 := by
  apply Finset.card_le_one.mpr
  intro p hp q hq
  obtain ⟨hpP, hpj⟩ := Finset.mem_filter.mp hp
  obtain ⟨hqP, hqj⟩ := Finset.mem_filter.mp hq
  have hkey : cofactorKey p = cofactorKey q := hpj.trans hqj.symm
  have hrow : p.1.1.1 = q.1.1.1 := by
    simpa only [cofactorKey, row] using congrArg (fun x : ℕ × ℕ => x.1) hkey
  have hu : p.2 = q.2 := by
    simpa only [cofactorKey] using congrArg (fun x : ℕ × ℕ => x.2) hkey
  obtain ⟨hpI, _, hpD, hpRel, _, _⟩ := mem_ports_properties hpP
  obtain ⟨_, _, hqD, hqRel, _, _⟩ := mem_ports_properties hqP
  have hpo := mem_ports_odd hodd hpP
  have hqo := mem_ports_odd hodd hqP
  have hqRel' : q.1.2 * p.2 = p.1.1.1 * q.1.1.2 + 2 := by
    simpa only [hrow, hu] using hqRel
  obtain ⟨hd, hn⟩ := same_cofactor_unique_of_row_gt_cutoff
    hpo.1 hpo.2.2.1 hqo.2.2.1 hpRel hqRel' hpD hqD (hlarge _ hpI)
  exact Prod.ext (Prod.ext (Prod.ext hrow hn.symm) hd.symm) hu

/-- For actual odd rows beyond the cutoff, the finite collision budget uses
`K = 1` without any additional cardinality premise. -/
theorem energy_sub_remainder_le_large_row_budget (M B A A₀ : ℝ)
    (I : Finset (ℕ × ℕ)) (D : ℕ) (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ)
    (hM : 0 ≤ M) (hB : 0 ≤ B) (hA : 0 ≤ A) (hA₀ : 0 ≤ A₀)
    (hodd : ∀ j ∈ I, Odd j.1 ∧ Odd j.2)
    (hlarge : ∀ j ∈ I, D < j.1)
    (hb : ∀ j ∈ I, |b j| ≤ B) (ha₁ : |a 1| ≤ A₀)
    (ha : ∀ d, 1 < d → d ≤ D → |a d| ≤ A) :
    |rowEnergy M I D b a - signedRemainder M I D b a| ≤
      finiteCollisionBudget M 1 B A A₀ I := by
  apply energy_sub_remainder_le_finite_budget M 1 B A A₀ I D b a hM
    (by norm_num) hB hA hA₀ _ hb ha₁ ha
  intro j _
  exact_mod_cast cofactorFiber_card_le_one_of_large_rows I D hodd hlarge j

/-- Divisor quotients by the actual row distinguish ports in one cofactor
fiber. Coprimality, rather than a presumed interval density, gives injectivity. -/
theorem cofactorFiber_div_injective (I : Finset (ℕ × ℕ)) (D : ℕ)
    (hodd : ∀ j ∈ I, Odd j.1) (j : ℕ × ℕ) :
    Set.InjOn (fun p : PortLabel => p.1.2 / j.1)
      {p | p ∈ (ports I D).filter (fun p => cofactorKey p = j)} := by
  intro p hp q hq hdiv
  obtain ⟨hpP, hpj⟩ := Finset.mem_filter.mp hp
  obtain ⟨hqP, hqj⟩ := Finset.mem_filter.mp hq
  have hpm : p.1.1.1 = j.1 := by
    simpa only [cofactorKey, row] using congrArg (fun x : ℕ × ℕ => x.1) hpj
  have hqm : q.1.1.1 = j.1 := by
    simpa only [cofactorKey, row] using congrArg (fun x : ℕ × ℕ => x.1) hqj
  have hpu : p.2 = j.2 := by
    simpa only [cofactorKey] using congrArg (fun x : ℕ × ℕ => x.2) hpj
  have hqu : q.2 = j.2 := by
    simpa only [cofactorKey] using congrArg (fun x : ℕ × ℕ => x.2) hqj
  obtain ⟨hpI, _, _, hpRel, _, _⟩ := mem_ports_properties hpP
  obtain ⟨_, _, _, hqRel, _, _⟩ := mem_ports_properties hqP
  have hm : Odd j.1 := hpm ▸ hodd _ hpI
  have hmpos : 0 < j.1 := by
    have hmne : j.1 ≠ 0 := by intro hz; simp [hz] at hm
    omega
  have hpRel' : p.1.2 * j.2 = j.1 * p.1.1.2 + 2 := by
    simpa only [hpm, hpu] using hpRel
  have hqRel' : q.1.2 * j.2 = j.1 * q.1.1.2 + 2 := by
    simpa only [hqm, hqu] using hqRel
  have hc := port_coprime_m_u hm hpRel'
  have hprod : p.1.2 * j.2 ≡ q.1.2 * j.2 [MOD j.1] := by
    rw [hpRel', hqRel']
    simp [Nat.ModEq, Nat.add_mod]
  have hmod := Nat.ModEq.cancel_right_of_coprime hc hprod
  have hd : p.1.2 = q.1.2 := (Nat.modEq_iff_eq_of_div_eq hdiv).mp hmod
  have hn : p.1.1.2 = q.1.1.2 := by
    apply Nat.eq_of_mul_eq_mul_left hmpos
    rw [hd] at hpRel'
    omega
  exact Prod.ext (Prod.ext (Prod.ext (hpm.trans hqm.symm) hn) hd)
    (hpu.trans hqu.symm)

/-- Unconditional finite capacity of an actual odd-row cofactor fiber.
This coarser bound is enough for balanced-range collision estimates. -/
theorem cofactorFiber_card_le_div_add_one (I : Finset (ℕ × ℕ)) (D : ℕ)
    (hodd : ∀ j ∈ I, Odd j.1) (j : ℕ × ℕ) :
    ((ports I D).filter (fun p => cofactorKey p = j)).card ≤ D / j.1 + 1 := by
  have hcard := Finset.card_le_card_of_injOn (s := (ports I D).filter (fun p => cofactorKey p = j))
    (t := Finset.Icc 0 (D / j.1)) (fun p => p.1.2 / j.1) (by
      intro p hp
      have hpD := (mem_ports_properties (Finset.mem_filter.mp hp).1).2.2.1
      exact Finset.mem_Icc.mpr ⟨Nat.zero_le _, Nat.div_le_div_right hpD⟩)
    (cofactorFiber_div_injective I D hodd j)
  simpa using hcard

/-- A real lower endpoint for the actual odd rows gives the explicit uniform
capacity `1 + D / M`, including balanced and smaller rows. -/
theorem cofactorFiber_card_le_real_capacity (M : ℝ) (I : Finset (ℕ × ℕ)) (D : ℕ)
    (hM : 0 < M) (hodd : ∀ j ∈ I, Odd j.1)
    (hrow : ∀ j ∈ I, M ≤ (j.1 : ℝ))
    (j : ℕ × ℕ) (hj : j ∈ (ports I D).image cofactorKey) :
    (((ports I D).filter (fun p => cofactorKey p = j)).card : ℝ) ≤
      1 + (D : ℝ) / M := by
  have hMj : M ≤ (j.1 : ℝ) := by
    obtain ⟨p, hp, hpj⟩ := Finset.mem_image.mp hj
    have hpm : p.1.1.1 = j.1 := by
      simpa only [cofactorKey, row] using congrArg (fun x : ℕ × ℕ => x.1) hpj
    simpa only [hpm] using hrow _ (mem_ports_properties hp).1
  have hnat := cofactorFiber_card_le_div_add_one I D hodd j
  have hcast : (((ports I D).filter (fun p => cofactorKey p = j)).card : ℝ) ≤
      ((D / j.1 : ℕ) : ℝ) + 1 := by exact_mod_cast hnat
  calc
    _ ≤ ((D / j.1 : ℕ) : ℝ) + 1 := hcast
    _ ≤ (D : ℝ) / (j.1 : ℝ) + 1 := add_le_add Nat.cast_div_le le_rfl
    _ ≤ (D : ℝ) / M + 1 :=
      add_le_add (div_le_div_of_nonneg_left (Nat.cast_nonneg D) hM hMj) le_rfl
    _ = _ := add_comm _ _

/-- Exact finite collision error with the arithmetic cofactor capacity fully
discharged from the actual odd-row support, rather than supplied separately. -/
theorem energy_sub_remainder_le_row_capacity_budget (M B A A₀ : ℝ)
    (I : Finset (ℕ × ℕ)) (D : ℕ) (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ)
    (hM : 0 < M) (hB : 0 ≤ B) (hA : 0 ≤ A) (hA₀ : 0 ≤ A₀)
    (hodd : ∀ j ∈ I, Odd j.1) (hrow : ∀ j ∈ I, M ≤ (j.1 : ℝ))
    (hb : ∀ j ∈ I, |b j| ≤ B) (ha₁ : |a 1| ≤ A₀)
    (ha : ∀ d, 1 < d → d ≤ D → |a d| ≤ A) :
    |rowEnergy M I D b a - signedRemainder M I D b a| ≤
      finiteCollisionBudget M (1 + (D : ℝ) / M) B A A₀ I := by
  apply energy_sub_remainder_le_finite_budget M (1 + (D : ℝ) / M) B A A₀ I D b a hM.le
    (by positivity) hB hA hA₀ _ hb ha₁ ha
  exact cofactorFiber_card_le_real_capacity M I D hM hodd hrow

/-- One-sided bound for the literal remainder with the same explicit odd-row
capacity and actual finite divisor moments. -/
theorem signedRemainder_lower_row_capacity_budget (M B A A₀ : ℝ)
    (I : Finset (ℕ × ℕ)) (D : ℕ) (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ)
    (hM : 0 < M) (hB : 0 ≤ B) (hA : 0 ≤ A) (hA₀ : 0 ≤ A₀)
    (hodd : ∀ j ∈ I, Odd j.1) (hrow : ∀ j ∈ I, M ≤ (j.1 : ℝ))
    (hb : ∀ j ∈ I, |b j| ≤ B) (ha₁ : |a 1| ≤ A₀)
    (ha : ∀ d, 1 < d → d ≤ D → |a d| ≤ A) :
    -finiteCollisionBudget M (1 + (D : ℝ) / M) B A A₀ I ≤
      signedRemainder M I D b a := by
  apply signedRemainder_lower_finite_budget M (1 + (D : ℝ) / M) B A A₀ I D b a hM.le
    (by positivity) hB hA hA₀ _ hb ha₁ ha
  exact cofactorFiber_card_le_real_capacity M I D hM hodd hrow

/-- Algebraic form of the actual row-capacity budget, exposing the exact
`M + D` growth factor used by the asymptotic consumer. -/
theorem finiteCollisionBudget_row_capacity_eq (M B A A₀ : ℝ)
    (I : Finset (ℕ × ℕ)) (D : ℕ) (hM : M ≠ 0) :
    finiteCollisionBudget M (1 + (D : ℝ) / M) B A A₀ I =
      (M + (D : ℝ)) * B ^ 2 * (A ^ 2 * shiftedDivisorMoment1 I + A₀ ^ 2 * I.card) +
        2 * M * B ^ 2 * (A ^ 2 * shiftedDivisorMoment2 I + A₀ ^ 2 * I.card) := by
  have h : M * (1 + (D : ℝ) / M) = M + (D : ℝ) := by field_simp [hM]
  simp only [finiteCollisionBudget, h]

/-- Fully explicit finite error for balanced and larger actual odd rows. The
only remaining size suppliers are the displayed coefficient and finite moments. -/
theorem energy_sub_remainder_le_explicit_budget (M B A A₀ : ℝ)
    (I : Finset (ℕ × ℕ)) (D : ℕ) (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ)
    (hM : 0 < M) (hB : 0 ≤ B) (hA : 0 ≤ A) (hA₀ : 0 ≤ A₀)
    (hodd : ∀ j ∈ I, Odd j.1) (hrow : ∀ j ∈ I, M ≤ (j.1 : ℝ))
    (hb : ∀ j ∈ I, |b j| ≤ B) (ha₁ : |a 1| ≤ A₀)
    (ha : ∀ d, 1 < d → d ≤ D → |a d| ≤ A) :
    |rowEnergy M I D b a - signedRemainder M I D b a| ≤
      (M + (D : ℝ)) * B ^ 2 * (A ^ 2 * shiftedDivisorMoment1 I + A₀ ^ 2 * I.card) +
        2 * M * B ^ 2 * (A ^ 2 * shiftedDivisorMoment2 I + A₀ ^ 2 * I.card) := by
  simpa only [finiteCollisionBudget_row_capacity_eq M B A A₀ I D (ne_of_gt hM)] using
    energy_sub_remainder_le_row_capacity_budget M B A A₀ I D b a hM hB hA hA₀
      hodd hrow hb ha₁ ha

/-- Actual finite support and moment suppliers imply the displayed logarithmic
collision budget. `L` may be instantiated by `log X`; the two divisor-moment
inequalities remain explicit premises, with one common nonnegative constant. -/
theorem energy_sub_remainder_le_logarithmic_budget (X L C M : ℝ)
    (I : Finset (ℕ × ℕ)) (D : ℕ) (b : ℕ × ℕ → ℝ) (a : ℕ → ℝ)
    (hX : 0 ≤ X) (hL : 1 ≤ L) (hC : 0 ≤ C) (hM : 0 < M)
    (hodd : ∀ j ∈ I, Odd j.1) (hrow : ∀ j ∈ I, M ≤ (j.1 : ℝ))
    (hb : ∀ j ∈ I, |b j| ≤ C * L) (ha₁ : |a 1| ≤ C * L ^ 2)
    (ha : ∀ d, 1 < d → d ≤ D → |a d| ≤ C * L)
    (hS₁ : shiftedDivisorMoment1 I ≤ C * X * L ^ 3)
    (hS₂ : shiftedDivisorMoment2 I ≤ C * X * L ^ 7)
    (hI : (I.card : ℝ) ≤ C * X) :
    |rowEnergy M I D b a - signedRemainder M I D b a| ≤
      4 * C ^ 5 * (X * (M + (D : ℝ)) * L ^ 7 + M * X * L ^ 11) := by
  have hL0 : 0 ≤ L := le_trans zero_le_one hL
  have h45 : L ^ 4 ≤ L ^ 5 := pow_le_pow_right₀ hL (by norm_num)
  have h49 : L ^ 4 ≤ L ^ 9 := pow_le_pow_right₀ hL (by norm_num)
  have hinner₁ : (C * L) ^ 2 * shiftedDivisorMoment1 I +
      (C * L ^ 2) ^ 2 * I.card ≤ 2 * C ^ 3 * X * L ^ 5 := by
    calc
      _ ≤ (C * L) ^ 2 * (C * X * L ^ 3) + (C * L ^ 2) ^ 2 * (C * X) :=
        add_le_add (mul_le_mul_of_nonneg_left hS₁ (sq_nonneg _))
          (mul_le_mul_of_nonneg_left hI (sq_nonneg _))
      _ = C ^ 3 * X * (L ^ 5 + L ^ 4) := by ring
      _ ≤ C ^ 3 * X * (2 * L ^ 5) :=
        mul_le_mul_of_nonneg_left (by linarith) (mul_nonneg (pow_nonneg hC 3) hX)
      _ = _ := by ring
  have hinner₂ : (C * L) ^ 2 * shiftedDivisorMoment2 I +
      (C * L ^ 2) ^ 2 * I.card ≤ 2 * C ^ 3 * X * L ^ 9 := by
    calc
      _ ≤ (C * L) ^ 2 * (C * X * L ^ 7) + (C * L ^ 2) ^ 2 * (C * X) :=
        add_le_add (mul_le_mul_of_nonneg_left hS₂ (sq_nonneg _))
          (mul_le_mul_of_nonneg_left hI (sq_nonneg _))
      _ = C ^ 3 * X * (L ^ 9 + L ^ 4) := by ring
      _ ≤ C ^ 3 * X * (2 * L ^ 9) :=
        mul_le_mul_of_nonneg_left (by linarith) (mul_nonneg (pow_nonneg hC 3) hX)
      _ = _ := by ring
  have hfinite := energy_sub_remainder_le_explicit_budget M (C * L) (C * L) (C * L ^ 2)
    I D b a hM (mul_nonneg hC hL0) (mul_nonneg hC hL0)
    (mul_nonneg hC (sq_nonneg L)) hodd hrow hb ha₁ ha
  calc
    _ ≤ (M + (D : ℝ)) * (C * L) ^ 2 *
          ((C * L) ^ 2 * shiftedDivisorMoment1 I + (C * L ^ 2) ^ 2 * I.card) +
        2 * M * (C * L) ^ 2 *
          ((C * L) ^ 2 * shiftedDivisorMoment2 I + (C * L ^ 2) ^ 2 * I.card) := hfinite
    _ ≤ (M + (D : ℝ)) * (C * L) ^ 2 * (2 * C ^ 3 * X * L ^ 5) +
        2 * M * (C * L) ^ 2 * (2 * C ^ 3 * X * L ^ 9) :=
      add_le_add (mul_le_mul_of_nonneg_left hinner₁ (by positivity))
        (mul_le_mul_of_nonneg_left hinner₂ (by positivity))
    _ = 2 * C ^ 5 * (X * (M + (D : ℝ)) * L ^ 7) +
        4 * C ^ 5 * (M * X * L ^ 11) := by ring
    _ ≤ _ := by
      have ht : 0 ≤ C ^ 5 * (X * (M + (D : ℝ)) * L ^ 7) := by positivity
      nlinarith

end GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorCollisions
