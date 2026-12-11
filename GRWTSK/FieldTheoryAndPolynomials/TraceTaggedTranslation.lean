/- Copyright (c) 2026 grwtsk contributors. Released under the MIT license. -/
import Mathlib.Algebra.CharP.Two
import Mathlib.Algebra.CharP.Lemmas
import Mathlib.Algebra.MvPolynomial.Eval
import Mathlib.Algebra.Polynomial.AlgebraMap
import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Algebra.Polynomial.Degree.Lemmas
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Digits.Defs
import Mathlib.FieldTheory.Finite.Trace
import Mathlib.RingTheory.MvPolynomial.Basic
import Mathlib.Tactic.Ring

/-!
# Tagging a displacement and encoding its coordinates in one variable

In characteristic two the affine tag has values `f` and `g` at zero and one. Translation
of its coefficients by an involution and of its tag by one interchanges the branches.
For univariate specialization, distinct radix-weighted leading degrees preserve the
monomials in a bounded exponent box. A tag of positive degree below the common degree
factor then separates the two tag coefficients.
-/

namespace GRWTSK.TraceTaggedTranslation

open Polynomial

section Tag

variable {A : Type*} [CommRing A] [CharP A 2]

/-- The tag variable is a formal indeterminate over the coefficient ring. -/
noncomputable def tag (f g : A) : A[X] := C f + X * C (f + g)

omit [CharP A 2] in
private theorem eval_zero_tag (f g : A) : (tag f g).eval 0 = f := by simp [tag]

private theorem eval_one_tag (f g : A) : (tag f g).eval 1 = g := by
  simp [tag, CharTwo.add_cancel_left]

theorem tag_eq_iff (f g f' g' : A) : tag f g = tag f' g' ↔ f = f' ∧ g = g' := by
  refine ⟨fun h ↦ ⟨?_, ?_⟩, by rintro ⟨rfl, rfl⟩; rfl⟩
  · simpa only [eval_zero_tag] using congrArg (eval 0) h
  · simpa only [eval_one_tag] using congrArg (eval 1) h

private theorem swap_tag (τ : A →+* A) (f g : A) :
    ((tag f g).map τ).comp (X + 1) = tag (τ g) (τ f) := by
  simp only [tag, Polynomial.map_add, Polynomial.map_mul, map_C, map_X,
    add_comp, mul_comp, C_comp, X_comp, map_add]
  calc
    _ = (C (τ f) + C (τ f)) + (C (τ g) + X * (C (τ g) + C (τ f))) := by ring
    _ = _ := by rw [← map_add, CharTwo.add_self_eq_zero, map_zero, zero_add]

/-- A tag-one period encodes the shift from the first input to the second, including
the converse branch, because the coefficient translation is involutive. -/
theorem mixed_period_iff (τ : A →+* A) (hτ : Function.Involutive τ) (f g : A) :
    ((tag f g).map τ).comp (X + 1) = tag f g ↔ τ f = g := by
  rw [swap_tag, tag_eq_iff]
  exact ⟨And.right, fun h ↦ ⟨h ▸ hτ f, h⟩⟩

end Tag

section Encoding

variable {K : Type*} [Field K]

/-- The polynomial representing the binary absolute trace in extension degree `m`. -/
noncomputable def tracePolynomial (K : Type*) [Field K] (m : ℕ) : K[X] :=
  ∑ j ∈ Finset.range m, X ^ (2 ^ j)

theorem tracePolynomial_eval [Finite K] [Algebra (ZMod 2) K] (s : K) :
    (tracePolynomial K (Module.finrank (ZMod 2) K)).eval s =
      algebraMap (ZMod 2) K (Algebra.trace (ZMod 2) K s) := by
  rw [FiniteField.algebraMap_trace_eq_sum_pow]
  simp [tracePolynomial, eval_finsetSum, Nat.card_eq_fintype_card]

theorem tracePolynomial_translate [CharP K 2] (s : K) (m : ℕ) :
    (tracePolynomial K m).comp (X + C s) =
      tracePolynomial K m + C ((tracePolynomial K m).eval s) := by
  simp [tracePolynomial, pow_comp, eval_finsetSum, add_pow_char_pow, Finset.sum_add_distrib]

theorem tracePolynomial_degree (m : ℕ) :
    (tracePolynomial K (m + 1)).natDegree = 2 ^ m := by
  induction m with
  | zero => simp [tracePolynomial]
  | succ m ih =>
    have h : tracePolynomial K (m + 1 + 1) =
        tracePolynomial K (m + 1) + X ^ (2 ^ (m + 1)) := Finset.sum_range_succ ..
    rw [h, natDegree_add_eq_right_of_natDegree_lt, natDegree_X_pow]
    rw [ih, natDegree_X_pow, pow_succ]
    have : 0 < 2 ^ m := pow_pos (by decide) _
    omega

/-- The invariant part of each coordinate has leading degree `q * e`. -/
theorem coordinate_degree (L : K[X]) {q e : ℕ} (hq : 1 < q) (he : 0 < e)
    (hL : L.natDegree < q) :
    (L + (X ^ q - X) ^ e).natDegree = q * e := by
  have hbase : ((X : K[X]) ^ q - X).natDegree = q := by
    rw [natDegree_sub_eq_left_of_natDegree_lt, natDegree_X_pow]
    simpa using hq
  have hhigh : (((X : K[X]) ^ q - X) ^ e).natDegree = q * e := by
    rw [natDegree_pow, hbase, Nat.mul_comm]
  rw [natDegree_add_eq_right_of_natDegree_lt, hhigh]
  rw [hhigh]
  exact hL.trans_le (Nat.le_mul_of_pos_right _ he)

/-- When `s` belongs to the field of order `2^m`, the invariant summand
`(X^(2^m) - X)^e` leaves the translation of the linearized coordinate unchanged. -/
theorem coordinate_translate [CharP K 2] (L : K[X]) (s a : K) (m e : ℕ)
    (hs : s ^ (2 ^ m) = s) (hL : L.comp (X + C s) = L + C a) :
    (L + (X ^ (2 ^ m) - X) ^ e).comp (X + C s) =
      (L + (X ^ (2 ^ m) - X) ^ e) + C a := by
  rw [add_comp, hL, pow_comp, sub_comp, pow_comp, X_comp, add_pow_char_pow,
    ← map_pow, hs]
  ring

private theorem radix_sum (b : ℕ) {n : ℕ} (v : Fin n → ℕ) :
    (∑ i, b ^ i.val * v i) = Nat.ofDigits b (List.ofFn v) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Fin.sum_univ_succ, List.ofFn_succ, Nat.ofDigits_cons]
    simp only [Fin.val_zero, pow_zero, one_mul, Fin.val_succ, pow_succ', mul_assoc,
      ← Finset.mul_sum, ih]

private theorem radix_injective {b n : ℕ} (hb : 1 < b) {u v : Fin n → ℕ}
    (hu : ∀ i, u i < b) (hv : ∀ i, v i < b)
    (h : ∑ i, b ^ i.val * u i = ∑ i, b ^ i.val * v i) : u = v := by
  apply List.ofFn_injective
  apply Nat.ofDigits_inj_of_len_eq hb (by simp)
    (List.forall_mem_ofFn_iff.mpr hu) (List.forall_mem_ofFn_iff.mpr hv)
  simpa only [radix_sum] using h

/-- Every nonzero bounded source polynomial has a nonzero image whose degree is a
multiple of `q`. The coordinate polynomials may have arbitrary lower-order terms. -/
theorem radix_image {n b q : ℕ} (hb : 1 < b) (hq : 0 < q)
    (P : Fin n → K[X]) (hP : ∀ i, (P i).natDegree = q * b ^ i.val)
    (f : MvPolynomial (Fin n) K) (hf : f ≠ 0)
    (hbox : ∀ u ∈ f.support, ∀ i, u i < b) :
    MvPolynomial.aeval P f ≠ 0 ∧ q ∣ (MvPolynomial.aeval P f).natDegree := by
  classical
  let term (u : Fin n →₀ ℕ) : K[X] :=
    C (f.coeff u) * ∏ i, P i ^ u i
  have hPi (i : Fin n) : P i ≠ 0 := by
    intro h
    have := hP i
    rw [h, natDegree_zero] at this
    exact (Nat.mul_pos hq (pow_pos (show 0 < b by omega) i.val)).ne this
  have hterm (u) (hu : u ∈ f.support) : term u ≠ 0 := by
    exact mul_ne_zero (C_ne_zero.mpr (MvPolynomial.mem_support_iff.mp hu))
      (Finset.prod_ne_zero_iff.mpr fun i _ ↦ pow_ne_zero _ (hPi i))
  have hdeg (u) (hu : u ∈ f.support) :
      (term u).natDegree = q * ∑ i, b ^ i.val * u i := by
    unfold term
    rw [natDegree_mul (C_ne_zero.mpr (MvPolynomial.mem_support_iff.mp hu))
      (Finset.prod_ne_zero_iff.mpr fun i _ ↦ pow_ne_zero _ (hPi i)), natDegree_C, zero_add,
      natDegree_prod _ _ (fun i _ ↦ pow_ne_zero _ (hPi i)), Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro i _
    rw [natDegree_pow, hP]
    ac_rfl
  have hsum : MvPolynomial.aeval P f = ∑ u ∈ f.support, term u := by
    conv_lhs => rw [f.as_sum]
    rw [map_sum]
    apply Finset.sum_congr rfl
    intro u _
    rw [MvPolynomial.aeval_monomial, Finsupp.prod_fintype _ _ (fun _ ↦ pow_zero _)]
    rfl
  obtain ⟨v, hv, hmax⟩ := Finset.exists_max_image f.support
    (fun u ↦ (term u).natDegree) (MvPolynomial.support_nonempty.mpr hf)
  have hlt (u) (hu : u ∈ f.support) (hne : u ≠ v) : (term u).natDegree < (term v).natDegree := by
    apply lt_of_le_of_ne (hmax u hu)
    rw [hdeg u hu, hdeg v hv]
    intro heq
    exact hne (DFunLike.ext' (radix_injective hb (hbox u hu) (hbox v hv)
      (Nat.eq_of_mul_eq_mul_left hq heq)))
  have hcoeff : (MvPolynomial.aeval P f).coeff (term v).natDegree = (term v).leadingCoeff := by
    rw [hsum, finsetSum_coeff, Finset.sum_eq_single v, ← leadingCoeff]
    · intro u hu hne
      exact coeff_eq_zero_of_natDegree_lt (hlt u hu hne)
    · exact fun h ↦ (h hv).elim
  have hnonzero := (leadingCoeff_ne_zero.mpr (hterm v hv))
  have himg : MvPolynomial.aeval P f ≠ 0 := by
    intro hz
    exact hnonzero (by simpa [hz] using hcoeff.symm)
  refine ⟨himg, ?_⟩
  have htop : (MvPolynomial.aeval P f).natDegree = (term v).natDegree := by
    apply le_antisymm
    · rw [hsum]
      exact (natDegree_sum_le _ _).trans (Finset.sup_le hmax)
    · exact le_natDegree_of_ne_zero (hcoeff ▸ hnonzero)
  exact ⟨_, htop.trans (hdeg v hv)⟩

/-- A tag whose degree occupies a distinct residue modulo `q` cannot cancel against
an untagged nonzero encoded coefficient. -/
theorem separate_tag {q : ℕ} (W U V : K[X]) (hW : 0 < W.natDegree)
    (hWq : W.natDegree < q) (hU : q ∣ U.natDegree) (hV : q ∣ V.natDegree) :
    U + W * V = 0 ↔ U = 0 ∧ V = 0 := by
  refine ⟨fun h ↦ ?_, by rintro ⟨rfl, rfl⟩; simp⟩
  by_cases hv : V = 0
  · exact ⟨by simpa [hv] using h, hv⟩
  have hw : W ≠ 0 := by intro heq; simp [heq] at hW
  have heq : U = -(W * V) := eq_neg_of_add_eq_zero_left h
  have hdegree : U.natDegree = W.natDegree + V.natDegree := by
    rw [heq, natDegree_neg, natDegree_mul hw hv]
  have hd : q ∣ W.natDegree := (Nat.dvd_add_iff_left hV).mpr (hdegree ▸ hU)
  exact False.elim (hWq.not_ge (Nat.le_of_dvd hW hd))

/-- The specialized tag is injective on pairs of bounded coefficient polynomials
at zero. This combines the radix witness and the distinct degree residue of the tag. -/
theorem encoded_tag_zero_iff {n b q : ℕ} (hb : 1 < b) (hq : 0 < q)
    (P : Fin n → K[X]) (hP : ∀ i, (P i).natDegree = q * b ^ i.val)
    (W : K[X]) (hW : 0 < W.natDegree) (hWq : W.natDegree < q)
    (u v : MvPolynomial (Fin n) K) (hu : ∀ d ∈ u.support, ∀ i, d i < b)
    (hv : ∀ d ∈ v.support, ∀ i, d i < b) :
    MvPolynomial.aeval P u + W * MvPolynomial.aeval P v = 0 ↔ u = 0 ∧ v = 0 := by
  have himage (f : MvPolynomial (Fin n) K) (hf : ∀ d ∈ f.support, ∀ i, d i < b) :
      (MvPolynomial.aeval P f = 0 ↔ f = 0) ∧ q ∣ (MvPolynomial.aeval P f).natDegree := by
    by_cases hz : f = 0
    · simp [hz]
    · obtain ⟨hne, hd⟩ := radix_image hb hq P hP f hz hf
      exact ⟨iff_of_false hne hz, hd⟩
  rw [separate_tag W _ _ hW hWq (himage u hu).2 (himage v hv).2,
    (himage u hu).1, (himage v hv).1]

/-- Translate the source variables in the formal polynomial ring. -/
noncomputable def sourceShift {n : ℕ} (a : Fin n → K) :
    MvPolynomial (Fin n) K →ₐ[K] MvPolynomial (Fin n) K :=
  MvPolynomial.aeval (fun i ↦ MvPolynomial.X i + MvPolynomial.C (a i))

private theorem sourceShift_twice [CharP K 2] {n : ℕ} (a : Fin n → K)
    (f : MvPolynomial (Fin n) K) : sourceShift a (sourceShift a f) = f := by
  induction f using MvPolynomial.induction_on with
  | C c => simp [sourceShift, MvPolynomial.algebraMap_eq]
  | add f g hf hg => simp [hf, hg]
  | mul_X f i hf =>
    rw [map_mul, map_mul, hf]
    simp [sourceShift, MvPolynomial.algebraMap_eq, CharTwo.add_cancel_right]

/-- Equivariance on the coordinate polynomials extends to every formal source polynomial. -/
theorem encoded_translate {n : ℕ} (P : Fin n → K[X]) (s : K) (a : Fin n → K)
    (hP : ∀ i, (P i).comp (X + C s) = P i + C (a i)) (f : MvPolynomial (Fin n) K) :
    (MvPolynomial.aeval P f).comp (X + C s) = MvPolynomial.aeval P (sourceShift a f) := by
  induction f using MvPolynomial.induction_on with
  | C c => simp [sourceShift, MvPolynomial.algebraMap_eq,
      Polynomial.algebraMap_eq]
  | add f g hf hg => simp [add_comp, hf, hg]
  | mul_X f i hf =>
    simp [sourceShift, Polynomial.algebraMap_eq, mul_comp, hP, hf]

/-- A shift that changes the trace tag by one is a period of the single encoded
polynomial exactly when its coordinate displacement carries `f` to `g`. The support
bounds apply to the two source differences whose encoded images have to be separated. -/
theorem encoded_mixed_period_iff [CharP K 2] {n b q : ℕ} (hb : 1 < b) (hq : 0 < q)
    (P : Fin n → K[X]) (hdegree : ∀ i, (P i).natDegree = q * b ^ i.val)
    (W : K[X]) (hW : 0 < W.natDegree) (hWq : W.natDegree < q)
    (s : K) (a : Fin n → K) (hP : ∀ i, (P i).comp (X + C s) = P i + C (a i))
    (hWs : W.comp (X + C s) = W + 1) (f g : MvPolynomial (Fin n) K)
    (hu : ∀ d ∈ (sourceShift a g + f).support, ∀ i, d i < b)
    (hv : ∀ d ∈ ((sourceShift a f + sourceShift a g) + (f + g)).support, ∀ i, d i < b) :
    let E := MvPolynomial.aeval P
    let F := E f + W * (E f + E g)
    F.comp (X + C s) = F ↔ sourceShift a f = g := by
  dsimp only
  let E : MvPolynomial (Fin n) K →ₐ[K] K[X] := MvPolynomial.aeval P
  have hexpand :
      (E f + W * (E f + E g)).comp (X + C s) + (E f + W * (E f + E g)) =
        E (sourceShift a g + f) + W * E ((sourceShift a f + sourceShift a g) + (f + g)) := by
    simp only [add_comp, mul_comp, hWs, E, encoded_translate P s a hP, map_add]
    calc
      _ = (E (sourceShift a f) + E (sourceShift a f)) +
          ((E (sourceShift a g) + E f) + W * ((E (sourceShift a f) +
          E (sourceShift a g)) + (E f + E g))) := by dsimp [E]; ring
      _ = _ := by rw [CharTwo.add_self_eq_zero, zero_add]
  rw [← CharTwo.add_eq_zero, hexpand,
    encoded_tag_zero_iff hb hq P hdegree W hW hWq _ _ hu hv, CharTwo.add_eq_zero]
  constructor
  · rintro ⟨h, _⟩
    exact (congrArg (sourceShift a) h).symm.trans (sourceShift_twice a g)
  · intro h
    have hg : sourceShift a g = f := h ▸ sourceShift_twice a f
    exact ⟨hg, by rw [h, hg, add_comm g f, CharTwo.add_self_eq_zero]⟩

end Encoding

end GRWTSK.TraceTaggedTranslation
