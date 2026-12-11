import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Module.ZMod
import Mathlib.Algebra.MvPolynomial.NoZeroDivisors
import Mathlib.LinearAlgebra.Quotient.Basic
import Mathlib.RepresentationTheory.Basic
import Mathlib.RingTheory.MvPolynomial.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Ring

/-!
# Refining translation equivalence along a filtration

Let an additive group of shifts act linearly on a module, with translations inducing the
identity between two successive filtration levels. The shifts preserving the upper-level
congruence form a submodule. Their displacement in the quotient by the lower level is
linear over `ZMod n` (in particular over a prime field). Solving a single linear equation
refines the coset of shifts to the next level. These statements concern the representation
and filtration; they require no particular encoding of polynomials or algorithm for
computing the map. The final section constructs the filtration steps for formal
multivariate polynomials, including the transition from constants to exact equality.
-/

namespace GRWTSK.FilteredTranslation

variable {n : ℕ} {G V : Type*} [AddCommGroup G] [AddCommGroup V] [Module (ZMod n) V]

/-- Translation by an element of the additive shift group. -/
abbrev translate (ρ : Representation (ZMod n) (Multiplicative G) V) (a : G) :=
  ρ (Multiplicative.ofAdd a)

private theorem translate_zero (ρ : Representation (ZMod n) (Multiplicative G) V) (x : V) :
    translate ρ 0 x = x := by
  change ρ 1 x = x
  rw [map_one]
  rfl

private theorem translate_add (ρ : Representation (ZMod n) (Multiplicative G) V) (a b : G)
    (x : V) : translate ρ (a + b) x = translate ρ a (translate ρ b x) := by
  change ρ (Multiplicative.ofAdd a * Multiplicative.ofAdd b) x = _
  rw [map_mul]
  rfl

/-- Two consecutive levels on which every translation lowers displacements by one level. -/
structure Step (ρ : Representation (ZMod n) (Multiplicative G) V) where
  upper : Submodule (ZMod n) V
  lower : Submodule (ZMod n) V
  lower_le : lower ≤ upper
  lowers (a : G) {x : V} : x ∈ upper → translate ρ a x - x ∈ lower

namespace Step

variable {ρ : Representation (ZMod n) (Multiplicative G) V} (S : Step ρ)

private theorem upper_stable (a : G) {x : V} (hx : x ∈ S.upper) :
    translate ρ a x ∈ S.upper := by
  simpa using S.upper.add_mem (S.lower_le (S.lowers a hx)) hx

private theorem upper_stable_iff (a : G) (x : V) :
    translate ρ a x ∈ S.upper ↔ x ∈ S.upper := by
  refine ⟨fun hx ↦ ?_, S.upper_stable a⟩
  have hy := S.upper_stable (-a) hx
  rwa [← translate_add, neg_add_cancel, translate_zero] at hy

private theorem displacement_add (a b : G) (f : V) :
    translate ρ (a + b) f - f =
      (translate ρ a f - f) + translate ρ a (translate ρ b f - f) := by
  rw [translate_add, map_sub]
  abel

/-- The shifts preserving the class of `f` modulo the upper level. -/
def shifts [Module (ZMod n) G] (f : V) : Submodule (ZMod n) G :=
  AddSubgroup.toZModSubmodule n {
    carrier := {a | translate ρ a f - f ∈ S.upper}
    zero_mem' := by simp [translate_zero]
    add_mem' := by
      intro a b ha hb
      change translate ρ (a + b) f - f ∈ S.upper
      rw [displacement_add]
      exact S.upper.add_mem ha (S.upper_stable a hb)
    neg_mem' := by
      intro a ha
      change translate ρ a f - f ∈ S.upper at ha
      change translate ρ (-a) f - f ∈ S.upper
      have h := S.upper.neg_mem (S.upper_stable (-a) ha)
      simpa only [map_sub, ← translate_add, neg_add_cancel, translate_zero, neg_sub] using h
  }

@[simp] theorem mem_shifts [Module (ZMod n) G] (f : V) (a : G) :
    a ∈ S.shifts f ↔ translate ρ a f - f ∈ S.upper := Iff.rfl

variable [Module (ZMod n) G]

/-- Upper-level displacements add in the quotient, since the translation term in the
displacement cocycle acts trivially there. -/
noncomputable def layer (f : V) : S.shifts f →ₗ[ZMod n] V ⧸ S.lower :=
  AddMonoidHom.toZModLinearMap n {
    toFun := fun h ↦ S.lower.mkQ (translate ρ h.1 f - f)
    map_zero' := by simp [translate_zero]
    map_add' := by
      intro h k
      change S.lower.mkQ (translate ρ (h.1 + k.1) f - f) = _
      rw [displacement_add, map_add]
      exact congrArg (_ + ·) ((Submodule.Quotient.eq S.lower).2 (S.lowers h.1 k.2))
  }

@[simp] theorem layer_apply (f : V) (h : S.shifts f) :
    S.layer f h = S.lower.mkQ (translate ρ h.1 f - f) := rfl

/-- The output is in the image of the upper level, the copy of the associated graded piece
inside the ambient quotient. -/
theorem layer_mem_graded_piece (f : V) (h : S.shifts f) :
    S.layer f h ∈ S.upper.map S.lower.mkQ :=
  ⟨_, h.2, rfl⟩

theorem mem_ker_layer (f : V) (h : S.shifts f) :
    h ∈ (S.layer f).ker ↔ translate ρ h.1 f - f ∈ S.lower :=
  Submodule.Quotient.mk_eq_zero S.lower

omit [Module (ZMod n) G] in
private theorem residual_equation (f g : V) (a h : G) :
    g - translate ρ (a + h) f =
      (g - translate ρ a f) - translate ρ a (translate ρ h f - f) := by
  rw [translate_add, map_sub]
  abel

/-- Starting from one candidate at the upper level, the full set of candidates is precisely
its coset of upper-level stabilizing shifts. -/
theorem upper_coset (f g : V) (a h : G) (ha : g - translate ρ a f ∈ S.upper) :
    g - translate ρ (a + h) f ∈ S.upper ↔ h ∈ S.shifts f := by
  rw [residual_equation, mem_shifts, ← S.upper_stable_iff a (translate ρ h f - f)]
  exact ⟨fun hx ↦ by simpa using S.upper.sub_mem ha hx, S.upper.sub_mem ha⟩

/-- On the upper candidate coset the lower congruence is one linear equation. -/
theorem lower_iff_layer (f g : V) (a : G) (h : S.shifts f) :
    g - translate ρ (a + h.1) f ∈ S.lower ↔
      S.layer f h = S.lower.mkQ (g - translate ρ a f) := by
  rw [residual_equation, ← Submodule.Quotient.eq S.lower]
  have heq : S.lower.mkQ (translate ρ a (translate ρ h.1 f - f)) = S.layer f h :=
    (Submodule.Quotient.eq S.lower).2 (S.lowers a h.2)
  exact heq ▸ eq_comm

/-- A failed range test excludes every shift, including those outside the current coset. -/
theorem lower_solvable_iff_mem_range (f g : V) (a : G)
    (ha : g - translate ρ a f ∈ S.upper) :
    (∃ z : G, g - translate ρ z f ∈ S.lower) ↔
      S.lower.mkQ (g - translate ρ a f) ∈ (S.layer f).range := by
  constructor
  · rintro ⟨z, hz⟩
    have hz' : g - translate ρ (a + (z - a)) f ∈ S.lower := by
      simpa [add_sub_cancel_left] using hz
    let h : S.shifts f := ⟨z - a, (S.upper_coset f g a (z - a) ha).1 (S.lower_le hz')⟩
    exact ⟨h, (S.lower_iff_layer f g a h).1 hz'⟩
  · rintro ⟨h, heq⟩
    exact ⟨a + h.1, (S.lower_iff_layer f g a h).2 heq⟩

/-- If the layer equation is solvable, all lower-level solutions in the entire shift group
are exactly the translate of its kernel. -/
theorem refined_coset (f g : V) (a : G) (ha : g - translate ρ a f ∈ S.upper)
    (h₀ : S.shifts f) (hlift : S.layer f h₀ = S.lower.mkQ (g - translate ρ a f)) (z : G) :
    g - translate ρ z f ∈ S.lower ↔
      ∃ k : S.shifts f, k ∈ (S.layer f).ker ∧ z = a + h₀.1 + k.1 := by
  constructor
  · intro hz
    have hz' : g - translate ρ (a + (z - a)) f ∈ S.lower := by
      simpa [add_sub_cancel_left] using hz
    let h : S.shifts f := ⟨z - a, (S.upper_coset f g a (z - a) ha).1 (S.lower_le hz')⟩
    have heq : S.layer f h = S.layer f h₀ := (S.lower_iff_layer f g a h).1 hz' |>.trans hlift.symm
    refine ⟨h - h₀, ?_, ?_⟩
    · exact LinearMap.mem_ker.mpr (by rw [map_sub, heq, sub_self])
    · change z = a + h₀.1 + ((z - a) - h₀.1)
      abel
  · rintro ⟨k, hk, rfl⟩
    rw [add_assoc]
    apply (S.lower_iff_layer f g a (h₀ + k)).2
    rw [map_add, LinearMap.mem_ker.mp hk, add_zero, hlift]

end Step

namespace Polynomial

open MvPolynomial

variable {σ K : Type*} [Field K]

/-- Substitution of `X i + C (a i)` for each variable in a formal polynomial. -/
noncomputable def substitution (a : σ → K) :
    MvPolynomial σ K →ₐ[K] MvPolynomial σ K :=
  aeval fun i ↦ X i + C (a i)

private theorem fixes_constants (a : σ → K) (r : K) :
    substitution a (C r) = C r :=
  aeval_C _ _

private theorem fixes_degree_zero (a : σ → K) {f : MvPolynomial σ K}
    (hf : f.totalDegree = 0) : substitution a f = f := by
  obtain ⟨r, hr⟩ : ∃ r, f = C r := ⟨_, totalDegree_eq_zero_iff_eq_C.mp hf⟩
  rw [hr, fixes_constants]

private theorem degree_sub_monomial (a : σ → K) (s : σ →₀ ℕ) (r : K) :
    (substitution a (monomial s r) - monomial s r).totalDegree ≤
      (monomial s r).totalDegree - 1 := by
  apply induction_on_monomial (motive := fun f : MvPolynomial σ K ↦
    (substitution a f - f).totalDegree ≤ f.totalDegree - 1) _ _ s r
  · intro c
    simp
  · intro f i ih
    by_cases hzero : f = 0
    · simp [hzero]
    have hprod := totalDegree_mul_of_isDomain hzero (X_ne_zero i)
    rw [hprod, totalDegree_X, Nat.add_sub_cancel]
    have hexpand : substitution a (f * X i) - f * X i =
        (substitution a f - f) * (X i + C (a i)) + f * C (a i) := by
      rw [map_mul, show substitution a (X i) = X i + C (a i) from aeval_X _ _]
      ring
    rw [hexpand]
    refine (totalDegree_add _ _).trans (max_le ?_ ?_)
    · by_cases hd : f.totalDegree = 0
      · simp [fixes_degree_zero a hd]
      · have hlin : (X i + C (a i)).totalDegree ≤ 1 := by
          simpa using totalDegree_add (X i) (C (a i))
        exact (totalDegree_mul _ _).trans ((Nat.add_le_add ih hlin).trans (by omega))
    · simpa using totalDegree_mul f (C (a i))

/-- Formal translation lowers the degree of the difference, in arbitrary characteristic. -/
theorem degree_substitution_sub_le (a : σ → K) (f : MvPolynomial σ K) :
    (substitution a f - f).totalDegree ≤ f.totalDegree - 1 := by
  classical
  rw [← mem_restrictTotalDegree]
  have hexpand : substitution a f - f =
      ∑ s ∈ f.support, (substitution a (monomial s (f.coeff s)) - monomial s (f.coeff s)) := by
    rw [Finset.sum_sub_distrib, ← map_sum, ← f.as_sum]
  rw [hexpand]
  apply Submodule.sum_mem
  intro s hs
  apply (mem_restrictTotalDegree _ _ _).2
  exact (degree_sub_monomial a s _).trans (Nat.sub_le_sub_right
    ((totalDegree_monomial_le s (f.coeff s)).trans (le_totalDegree hs)) 1)

/-- The additive shift representation on formal multivariate polynomials. -/
noncomputable def representation (σ : Type*) (p : ℕ) [Fact p.Prime] :
    Representation (ZMod p) (Multiplicative (σ → ZMod p)) (MvPolynomial σ (ZMod p)) where
  toFun a := (substitution a.toAdd).toLinearMap
  map_one' := by
    have hid : substitution (0 : σ → ZMod p) = AlgHom.id _ _ := by
      apply algHom_ext
      intro i
      simp [substitution]
    exact congrArg AlgHom.toLinearMap hid
  map_mul' a b := by
    have hadd : substitution (a * b).toAdd =
        (substitution a.toAdd).comp (substitution b.toAdd) := by
      apply algHom_ext
      intro i
      simp [substitution, algebraMap_eq, add_assoc]
    exact congrArg AlgHom.toLinearMap hadd

/-- Degree bound `k` together with the exact lower bound `k-1`. At `k = 0` the lower level
is the zero submodule. -/
noncomputable def totalDegreeStep (σ : Type*) (p : ℕ) [Fact p.Prime] (k : ℕ) :
    Step (representation σ p) where
  upper := restrictTotalDegree σ (ZMod p) k
  lower := match k with
    | 0 => ⊥
    | d + 1 => restrictTotalDegree σ (ZMod p) d
  lower_le := by
    cases k with
    | zero => exact bot_le
    | succ d =>
      intro f hf
      exact (mem_restrictTotalDegree _ _ _).2
        (((mem_restrictTotalDegree _ _ _).1 hf).trans (Nat.le_succ d))
  lowers a f hf := by
    have hd := (mem_restrictTotalDegree _ _ _).1 hf
    cases k with
    | zero =>
      change substitution a f - f = 0
      exact sub_eq_zero.mpr (fixes_degree_zero a (Nat.eq_zero_of_le_zero hd))
    | succ d =>
      apply (mem_restrictTotalDegree _ _ _).2
      exact (degree_substitution_sub_le a f).trans (Nat.sub_le_of_le_add hd)

end Polynomial

end GRWTSK.FilteredTranslation
