import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.CharP.Lemmas
import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.RingTheory.MvPolynomial.Basic

/-!
# Frobenius digits and translation of formal polynomials

In characteristic `p`, the digit variable indexed by `(i,j)` represents
`X i ^ (p ^ j)`. Translating `X i` by `a i` translates this digit variable
by `a i ^ (p ^ j)`. The commuting square below holds for arbitrary formal
polynomials. Digit bounds enter when distinguishing monomials after substitution.
-/

namespace GRWTSK.FieldTheoryAndPolynomials.FrobeniusDigitTranslation

open MvPolynomial

variable {σ R : Type*} {d : ℕ}

/-- Assemble the exponents of the original variables from bounded base-`p` digits. -/
def assemble (p : ℕ) (digits : σ → Fin d → Fin p) (i : σ) : ℕ :=
  ∑ j, (digits i j : ℕ) * p ^ (j : ℕ)

/-- Distinct bounded digit monomials give distinct exponent vectors, including
when leading zeroes pad a digit vector to its declared width. -/
theorem assemble_injective (p : ℕ) :
    Function.Injective (assemble (σ := σ) (d := d) p) := by
  intro e f h
  funext i
  apply finFunctionFinEquiv.injective
  apply Fin.ext
  simpa only [finFunctionFinEquiv_apply, assemble] using congrFun h i

variable [CommSemiring R]

/-- Send every variable of a formal polynomial to its translate. -/
noncomputable def translate (a : σ → R) : MvPolynomial σ R →ₐ[R] MvPolynomial σ R :=
  aeval fun i ↦ X i + C (a i)

/-- Translation cannot increase the degree in any one variable. -/
theorem degreeOf_translate_le [Fintype σ] [Nontrivial R] (a : σ → R)
    (f : MvPolynomial σ R) (i : σ) : ((translate a) f).degreeOf i ≤ f.degreeOf i := by
  classical
  conv_lhs => rw [f.as_sum, map_sum]
  apply (degreeOf_sum_le i _ _).trans
  apply Finset.sup_le
  intro e he
  rw [monomial_eq, e.prod_fintype _ fun _ ↦ pow_zero _, map_mul, map_prod]
  simp only [translate, aeval_C, algebraMap_eq, map_pow, aeval_X]
  apply (degreeOf_C_mul_le _ _ _).trans
  apply (degreeOf_prod_le i _ _).trans
  calc
    _ ≤ ∑ j, e j * (if i = j then 1 else 0) := by
      apply Finset.sum_le_sum
      intro j _
      apply (degreeOf_pow_le i _ _).trans
      apply Nat.mul_le_mul_left
      simpa only [degreeOf_C, degreeOf_X, Nat.max_zero] using
        degreeOf_add_le i (X j : MvPolynomial σ R) (C (a j))
    _ = e i := by simp [mul_ite]
    _ ≤ f.degreeOf i := monomial_le_degreeOf i he

/-- Specialize the independent digit variables to powers of the original ones. -/
noncomputable def specialize (p : ℕ) :
    MvPolynomial (σ × Fin d) R →ₐ[R] MvPolynomial σ R :=
  aeval fun ij ↦ X ij.1 ^ (p ^ (ij.2 : ℕ))

/-- Image exponent of a monomial under digit substitution. Its entries may carry
when the input exponents exceed the digit bounds. -/
noncomputable def pack [Fintype σ] (p : ℕ) (e : (σ × Fin d) →₀ ℕ) : σ →₀ ℕ :=
  Finsupp.equivFunOnFinite.symm fun i ↦ ∑ j : Fin d, e (i, j) * p ^ (j : ℕ)

/-- Digit substitution sends a single formal monomial to the packed monomial. -/
theorem specialize_monomial [Fintype σ] (p : ℕ) (e : (σ × Fin d) →₀ ℕ) (r : R) :
    specialize p (monomial e r) = monomial (pack p e) r := by
  classical
  rw [monomial_eq, monomial_eq, e.prod_fintype _ fun _ ↦ pow_zero _,
    (pack p e).prod_fintype _ fun _ ↦ pow_zero _, map_mul, map_prod, specialize, aeval_C,
    algebraMap_eq, Fintype.prod_prod_type]
  congr 1
  apply Finset.prod_congr rfl
  intro i _
  change (∏ j : Fin d, _) = X i ^ (∑ j : Fin d, e (i, j) * p ^ (j : ℕ))
  rw [← Finset.prod_pow_eq_pow_sum]
  apply Finset.prod_congr rfl
  intro j _
  rw [map_pow, aeval_X, ← pow_mul, Nat.mul_comm]

/-- Substitution is injective on the whole space of polynomials whose individual
digit exponents are below `p`. Consequently it can test formal identities there. -/
theorem specialize_injOn_digitBounded [Fintype σ] (p : ℕ) :
    Set.InjOn (specialize (σ := σ) (R := R) (d := d) p)
      {f | ∀ e ∈ f.support, ∀ ij, e ij < p} := by
  classical
  let bounded : Set ((σ × Fin d) →₀ ℕ) := {e | ∀ ij, e ij < p}
  have pack_inj : Set.InjOn (pack p) bounded := by
    intro e he f hf h
    let digits (s : (σ × Fin d) →₀ ℕ) (hs : s ∈ bounded) (i : σ) (j : Fin d) : Fin p :=
      ⟨s (i, j), hs (i, j)⟩
    have hv : assemble p (digits e he) = assemble p (digits f hf) :=
      funext fun i ↦ DFunLike.congr_fun h i
    have hd := assemble_injective p hv
    ext ⟨i, j⟩
    exact congrArg Fin.val (congrFun (congrFun hd i) j)
  have coeff_map (f : MvPolynomial (σ × Fin d) R) :
      (specialize p f).coeff = Finsupp.mapDomain (pack p) f.coeff := by
    conv_lhs => rw [f.as_sum, map_sum]
    simp only [specialize_monomial, Finsupp.mapDomain, Finsupp.sum]
    change (∑ e ∈ f.support, monomial (pack p e) (f.coeff e)).coeff = _
    simp only [AddMonoidAlgebra.coeff_sum, AddMonoidAlgebra.coeff_single, ← single_eq_monomial]
    rfl
  intro f hf g hg h
  apply AddMonoidAlgebra.coeff_injective
  apply Finsupp.mapDomain_injOn bounded pack_inj hf hg
  simpa only [coeff_map] using congrArg AddMonoidAlgebra.coeff h

/-- Translation and digit substitution commute on the entire formal polynomial ring. -/
theorem translate_comp_specialize (p : ℕ) [Fact p.Prime] [CharP R p] (a : σ → R) :
    (translate a).comp (specialize (d := d) p) =
      (specialize p).comp (translate fun ij : σ × Fin d ↦ a ij.1 ^ (p ^ (ij.2 : ℕ))) := by
  apply MvPolynomial.algHom_ext
  intro ij
  simp only [AlgHom.comp_apply, translate, specialize, aeval_X, map_pow, map_add, aeval_C,
    algebraMap_eq, add_pow_char_pow]

/-- Shift equivalence with a specified shift can be checked in the independent
digit variables by tying the shifts in each block to Frobenius powers. -/
theorem translate_specialize_eq_iff [Fintype σ] [Nontrivial R]
    (p : ℕ) [Fact p.Prime] [CharP R p] (a : σ → R) (f g : MvPolynomial (σ × Fin d) R)
    (hf : ∀ ij, f.degreeOf ij < p) (hg : ∀ ij, g.degreeOf ij < p) :
    translate a (specialize p f) = specialize p g ↔
      translate (fun ij : σ × Fin d ↦ a ij.1 ^ (p ^ (ij.2 : ℕ))) f = g := by
  let b (ij : σ × Fin d) := a ij.1 ^ (p ^ (ij.2 : ℕ))
  have comm : translate a (specialize p f) = specialize p (translate b f) :=
    DFunLike.congr_fun (translate_comp_specialize p a) f
  rw [comm]
  refine ⟨fun h ↦ specialize_injOn_digitBounded p ?_ ?_ h, congrArg (specialize p)⟩
  · intro e he ij
    exact (monomial_le_degreeOf ij he).trans_lt ((degreeOf_translate_le b f ij).trans_lt (hf ij))
  · intro e he ij
    exact (monomial_le_degreeOf ij he).trans_lt (hg ij)

/-- Explicit factorization of a translated, assembled monomial into its digit factors. -/
theorem translate_assembled_monomial [Fintype σ] (p : ℕ) [Fact p.Prime] [CharP R p]
    (a : σ → R) (digits : σ → Fin d → Fin p) :
    translate a (∏ i, X i ^ assemble p digits i) =
      ∏ i, ∏ j : Fin d,
        (X i ^ (p ^ (j : ℕ)) + C ((a i) ^ (p ^ (j : ℕ)))) ^ (digits i j : ℕ) := by
  rw [map_prod]
  apply Finset.prod_congr rfl
  intro i _
  rw [map_pow, translate, aeval_X, assemble, ← Finset.prod_pow_eq_pow_sum]
  apply Finset.prod_congr rfl
  intro j _
  rw [Nat.mul_comm, pow_mul, add_pow_char_pow, map_pow]

end GRWTSK.FieldTheoryAndPolynomials.FrobeniusDigitTranslation
