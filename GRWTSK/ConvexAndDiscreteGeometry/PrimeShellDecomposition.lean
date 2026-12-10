/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.Complex.Circle
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Data.Nat.Prime.Infinite
import Mathlib.Logic.Equiv.Option
import Mathlib.Logic.Equiv.Prod
import Mathlib.Tactic.Abel

/-!
# Canonical prime shells and exact polar codes

Each positive radius is assigned to the least prime at least its square.
The radius itself is retained inside that prime's fiber. These fibers partition
all positive radii, including radii between the earlier prime-root circles.
Polar normalization then gives an exact code for every complex point relative
to any fixed fulcrum. A separate `none` constructor represents the fulcrum.

The direction code is a parameter supplied with an actual equivalence to
`Circle`, allowing the typed circle decomposition to be substituted without
losing any point. See the adjacent companion for the complete argument,
declaration correspondence, and limits of the construction.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.ConvexAndDiscreteGeometry.PrimeShellDecomposition

open NormedSpace

/-- F1. A positive real radius, retaining its full value. -/
abbrev PositiveRadius := {r : ℝ // 0 < r}

/-- F2. Primes eventually bound the square of any real number. -/
theorem exists_prime_bound (r : ℝ) : ∃ p : ℕ, p.Prime ∧ r ^ 2 ≤ (p : ℝ) := by
  obtain ⟨n, hn⟩ := exists_nat_gt (r ^ 2)
  obtain ⟨p, hnp, hp⟩ := Nat.exists_infinite_primes n
  refine ⟨p, hp, (le_of_lt hn).trans ?_⟩
  exact_mod_cast hnp

/-- F3. The least prime bounding the squared radius. -/
def leastPrime (r : ℝ) : ℕ := Nat.find (exists_prime_bound r)

/-- F4. The canonical label is prime. -/
theorem leastPrime_prime (r : ℝ) : (leastPrime r).Prime :=
  (Nat.find_spec (exists_prime_bound r)).1

/-- F5. The canonical label bounds the squared radius. -/
theorem sq_le_leastPrime (r : ℝ) : r ^ 2 ≤ (leastPrime r : ℝ) :=
  (Nat.find_spec (exists_prime_bound r)).2

/-- F6. Every prime bounding the square is at least the canonical label. -/
theorem leastPrime_le (r : ℝ) (p : ℕ) (hp : p.Prime) (hrp : r ^ 2 ≤ (p : ℝ)) :
    leastPrime r ≤ p :=
  Nat.find_min' (exists_prime_bound r) ⟨hp, hrp⟩

/-- F7. Every smaller prime lies strictly below the squared radius. -/
theorem smaller_prime_lt_sq (r : ℝ) (q : ℕ) (hq : q.Prime)
    (hqlt : q < leastPrime r) : (q : ℝ) < r ^ 2 := by
  by_contra h
  exact (Nat.not_le_of_lt hqlt) (leastPrime_le r q hq (le_of_not_gt h))

/-- F8. Upper and strict lower prime bounds characterize the unique shell. -/
theorem leastPrime_eq_iff (r : ℝ) (p : ℕ) (hp : p.Prime) :
    leastPrime r = p ↔ r ^ 2 ≤ (p : ℝ) ∧
      ∀ q : ℕ, q.Prime → q < p → (q : ℝ) < r ^ 2 := by
  constructor
  · intro h
    subst p
    exact ⟨sq_le_leastPrime r, smaller_prime_lt_sq r⟩
  · rintro ⟨hupper, hlower⟩
    apply Nat.le_antisymm (leastPrime_le r p hp hupper)
    by_contra h
    exact (not_lt_of_ge (sq_le_leastPrime r))
      (hlower (leastPrime r) (leastPrime_prime r) (Nat.lt_of_not_ge h))

/-- F9. The square root of a prime receives that exact prime label. -/
theorem leastPrime_sqrt (p : ℕ) (hp : p.Prime) :
    leastPrime (Real.sqrt (p : ℝ)) = p := by
  have hsquare : Real.sqrt (p : ℝ) ^ 2 = (p : ℝ) :=
    Real.sq_sqrt (Nat.cast_nonneg p)
  apply Nat.le_antisymm (leastPrime_le _ p hp hsquare.le)
  have h := sq_le_leastPrime (Real.sqrt (p : ℝ))
  rw [hsquare] at h
  exact_mod_cast h

/-- F10. A canonical prime-valued label on positive radii. -/
def primeIndex (r : PositiveRadius) : Nat.Primes :=
  ⟨leastPrime r, leastPrime_prime r⟩

/-- F11. The fiber belonging to one prime; its elements still contain the radius. -/
def ShellRadius (p : Nat.Primes) := {r : PositiveRadius // primeIndex r = p}

/-- F12. The entire typed family of positive-radius loops. -/
abbrev LoopCode := Σ p : Nat.Primes, ShellRadius p

/-- F13. Exact decomposition and recomposition of positive radii by prime fibers. -/
def loopEquiv : LoopCode ≃ PositiveRadius := Equiv.sigmaFiberEquiv primeIndex

/-- F14. The decoded loop radius is the radius retained in its fiber. -/
@[simp] theorem loopEquiv_apply (p : Nat.Primes) (r : ShellRadius p) :
    loopEquiv ⟨p, r⟩ = r.1 := rfl

/-- F15. Every positive radius belongs to precisely one prime fiber. -/
theorem unique_shell (r : PositiveRadius) : ∃! p : Nat.Primes, primeIndex r = p := by
  exact ⟨primeIndex r, rfl, fun _ h => h.symm⟩

/-- F16. Distinct labels have disjoint fibers of positive radii. -/
theorem shell_disjoint (p q : Nat.Primes) (hpq : p ≠ q) :
    Disjoint {r : PositiveRadius | primeIndex r = p}
      {r : PositiveRadius | primeIndex r = q} := by
  apply Set.disjoint_left.2
  intro r hrp hrq
  exact hpq (hrp.symm.trans hrq)

/-- F17. A prime shell is exactly its upper bound and all strict lower prime bounds. -/
theorem shell_iff_bounds (r : PositiveRadius) (p : Nat.Primes) :
    primeIndex r = p ↔ (r : ℝ) ^ 2 ≤ ((p : ℕ) : ℝ) ∧
      ∀ q : ℕ, q.Prime → q < (p : ℕ) → (q : ℝ) < (r : ℝ) ^ 2 := by
  rw [← Nat.Primes.coe_nat_inj]
  exact leastPrime_eq_iff r p p.2

/-- F18. The prime-root circle lies at the upper boundary of its own shell. -/
def primeBoundary (p : Nat.Primes) : ShellRadius p :=
  ⟨⟨Real.sqrt (p : ℝ), Real.sqrt_pos.2 (by exact_mod_cast p.2.pos)⟩,
    Subtype.ext (leastPrime_sqrt p p.2)⟩

/-- F19. The boundary radius is exactly the positive square root of its label. -/
@[simp] theorem primeBoundary_radius (p : Nat.Primes) :
    ((primeBoundary p).1 : ℝ) = Real.sqrt (p : ℝ) := rfl

/-- F20. Every prime fiber is inhabited by its boundary circle. -/
theorem shell_nonempty (p : Nat.Primes) : Nonempty (ShellRadius p) :=
  ⟨primeBoundary p⟩

/-- F21. Exact polar coordinates for the points other than a fixed fulcrum. -/
def polarEquiv (c : ℂ) : PositiveRadius × Circle ≃ {z : ℂ // z ≠ c} where
  toFun v := ⟨c + (v.1 : ℝ) • (v.2 : ℂ), by
    rw [ne_eq, add_eq_left]
    exact smul_ne_zero v.1.2.ne' (Circle.coe_ne_zero v.2)⟩
  invFun z :=
    (⟨‖(z : ℂ) - c‖, norm_pos_iff.2 (sub_ne_zero.2 z.2)⟩,
      ⟨NormedSpace.normalize ((z : ℂ) - c),
        mem_sphere_zero_iff_norm.2 (norm_normalize (sub_ne_zero.2 z.2))⟩)
  left_inv v := by
    apply Prod.ext
    · apply Subtype.ext
      simp only [add_sub_cancel_left, norm_smul, Real.norm_eq_abs,
        Circle.norm_coe, mul_one, abs_of_pos v.1.2]
    · apply Circle.ext
      simp only [add_sub_cancel_left]
      rw [normalize_smul_of_pos v.1.2, normalize_eq_self_of_norm_eq_one (Circle.norm_coe v.2)]
  right_inv z := by
    apply Subtype.ext
    change c + ‖(z : ℂ) - c‖ • NormedSpace.normalize ((z : ℂ) - c) = (z : ℂ)
    rw [norm_smul_normalize]
    abel

/-- F22. Polar decoding is the actual point at the retained radius and direction. -/
@[simp] theorem polarEquiv_apply (c : ℂ) (r : PositiveRadius) (u : Circle) :
    (polarEquiv c (r, u) : ℂ) = c + (r : ℝ) • (u : ℂ) := rfl

/-- F23. The decoded noncentral point has exactly the retained radius. -/
theorem polarEquiv_norm (c : ℂ) (r : PositiveRadius) (u : Circle) :
    ‖(polarEquiv c (r, u) : ℂ) - c‖ = (r : ℝ) := by
  simp [Real.norm_eq_abs, abs_of_pos r.2]

/-- F24. A typed loop family together with a direction in each selected loop. -/
abbrev FamilyPointCode (Direction : Type) :=
  Σ p : Nat.Primes, ShellRadius p × Direction

/-- F25. Exact reconstruction of polar data from the typed loop family. -/
def familyPointEquiv {Direction : Type} (e : Direction ≃ Circle) :
    FamilyPointCode Direction ≃ PositiveRadius × Circle :=
  (Equiv.sigmaProdDistrib ShellRadius Direction).symm.trans (loopEquiv.prodCongr e)

/-- F26. The direction equivalence and retained radius determine decoded polar data. -/
@[simp] theorem familyPointEquiv_apply {Direction : Type} (e : Direction ≃ Circle)
    (p : Nat.Primes) (r : ShellRadius p) (d : Direction) :
    familyPointEquiv e ⟨p, (r, d)⟩ = (r.1, e d) := rfl

/-- F27. A center constructor plus the typed noncentral loop data. -/
abbrev RootCode (Direction : Type) := Option (FamilyPointCode Direction)

/-- F28. Every complex point has one exact code relative to the chosen fulcrum. -/
def rootEquiv {Direction : Type} (c : ℂ) (e : Direction ≃ Circle) :
    RootCode Direction ≃ ℂ :=
  (Equiv.optionCongr ((familyPointEquiv e).trans (polarEquiv c))).trans
    (Equiv.optionSubtypeNe c)

/-- F29. The separate center constructor decodes to the fulcrum. -/
@[simp] theorem rootEquiv_none {Direction : Type} (c : ℂ) (e : Direction ≃ Circle) :
    rootEquiv c e none = c := rfl

/-- F30. Noncentral decoding uses the full retained radius and exact direction. -/
@[simp] theorem rootEquiv_some {Direction : Type} (c : ℂ) (e : Direction ≃ Circle)
    (p : Nat.Primes) (r : ShellRadius p) (d : Direction) :
    rootEquiv c e (some ⟨p, (r, d)⟩) = c + (r.1 : ℝ) • (e d : ℂ) := rfl

/-- F31. Encoding followed by decoding recovers every complex point. -/
theorem decode_encode {Direction : Type} (c : ℂ) (e : Direction ≃ Circle) (z : ℂ) :
    rootEquiv c e ((rootEquiv c e).symm z) = z :=
  (rootEquiv c e).apply_symm_apply z

/-- F32. Decoding followed by encoding recovers every typed code. -/
theorem encode_decode {Direction : Type} (c : ℂ) (e : Direction ≃ Circle)
    (k : RootCode Direction) : (rootEquiv c e).symm (rootEquiv c e k) = k :=
  (rootEquiv c e).symm_apply_apply k

/-- F33. Only the center constructor represents the fulcrum. -/
theorem rootEquiv_eq_center_iff {Direction : Type} (c : ℂ) (e : Direction ≃ Circle)
    (k : RootCode Direction) : rootEquiv c e k = c ↔ k = none := by
  change rootEquiv c e k = rootEquiv c e none ↔ k = none
  exact (rootEquiv c e).injective.eq_iff

/-- F34. The decoded point has exactly the full radius retained by its shell. -/
theorem rootEquiv_norm {Direction : Type} (c : ℂ) (e : Direction ≃ Circle)
    (p : Nat.Primes) (r : ShellRadius p) (d : Direction) :
    ‖rootEquiv c e (some ⟨p, (r, d)⟩) - c‖ = (r.1 : ℝ) := by
  simp [Real.norm_eq_abs, abs_of_pos r.1.2]

/-- F35. The prime family label can be recovered from the decoded point. -/
theorem rootEquiv_label {Direction : Type} (c : ℂ) (e : Direction ≃ Circle)
    (p : Nat.Primes) (r : ShellRadius p) (d : Direction) :
    leastPrime ‖rootEquiv c e (some ⟨p, (r, d)⟩) - c‖ = (p : ℕ) := by
  rw [rootEquiv_norm]
  exact congrArg Subtype.val r.2

/-- F36. On a prime boundary, decoding recovers the earlier prime-root circle formula. -/
theorem rootEquiv_primeBoundary {Direction : Type} (c : ℂ) (e : Direction ≃ Circle)
    (p : Nat.Primes) (d : Direction) :
    rootEquiv c e (some ⟨p, (primeBoundary p, d)⟩) =
      c + (Real.sqrt (p : ℝ) : ℂ) * (e d : ℂ) := by
  rw [rootEquiv_some, primeBoundary_radius, Complex.real_smul]

/-- F37. Every individual positive-radius loop is exactly a copy of the unit circle. -/
def circleEquiv (c : ℂ) (r : PositiveRadius) :
    Circle ≃ {z : ℂ // ‖z - c‖ = (r : ℝ)} where
  toFun u := ⟨polarEquiv c (r, u), polarEquiv_norm c r u⟩
  invFun z := ⟨NormedSpace.normalize ((z : ℂ) - c),
    mem_sphere_zero_iff_norm.2 (norm_normalize (norm_pos_iff.1 (z.2.symm ▸ r.2)))⟩
  left_inv u := by
    apply Circle.ext
    change NormedSpace.normalize (c + (r : ℝ) • (u : ℂ) - c) = (u : ℂ)
    rw [add_sub_cancel_left, normalize_smul_of_pos r.2,
      normalize_eq_self_of_norm_eq_one (Circle.norm_coe u)]
  right_inv z := by
    apply Subtype.ext
    change c + (r : ℝ) • NormedSpace.normalize ((z : ℂ) - c) = (z : ℂ)
    calc
      c + (r : ℝ) • NormedSpace.normalize ((z : ℂ) - c) =
          c + ‖(z : ℂ) - c‖ • NormedSpace.normalize ((z : ℂ) - c) :=
        congrArg (fun t : ℝ => c + t • NormedSpace.normalize ((z : ℂ) - c)) z.2.symm
      _ = (z : ℂ) := by rw [norm_smul_normalize]; abel

/-- F38. The exact loop equivalence uses the same fixed-center affine placement. -/
@[simp] theorem circleEquiv_apply (c : ℂ) (r : PositiveRadius) (u : Circle) :
    (circleEquiv c r u : ℂ) = c + (r : ℝ) • (u : ℂ) := rfl

end GRWTSK.ConvexAndDiscreteGeometry.PrimeShellDecomposition
