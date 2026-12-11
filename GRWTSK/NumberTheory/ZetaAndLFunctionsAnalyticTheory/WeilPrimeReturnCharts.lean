import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilPrimeReturnData
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Order.MinMax
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Tactic.NormNum

/-!
# Soundness of the two rational return tables

Every prefix outside the interior of the base interval belongs to a continuing
chart. Every legal next step into the base interval appears in a return chart.
The shared endpoint is eligible in both cases. The induction covers arbitrary
finite paths, including paths that revisit a factor. The starting coordinate
may be real; only the accumulated multiplier and the certificate are rational.
-/
set_option autoImplicit false
namespace GRWTSK.NumberTheory.WeilPrimeReturn

variable {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]

def Contains (t : Chart) (x : K) (f : ℚ) : Prop := t.gain = f ∧ (t.lo:K) ≤ x ∧ x ≤ (t.hi:K)

private theorem covers_sound (rows : List Chart) {f l h : ℚ} {x : K}
    (hc : covers rows f l h = true) (hl : (l:K) ≤ x) (hh : x ≤ (h:K)) :
    ∃ t ∈ rows, Contains t x f := by
  have hn := not_lt_of_ge ((Rat.cast_le (K := K)).mp (hl.trans hh))
  simp only [covers, decide_eq_false hn, Bool.false_or, List.any_eq_true, decide_eq_true_eq] at hc
  obtain ⟨t,ht,hf,ha,hb⟩ := hc
  exact ⟨t,ht,hf,(Rat.cast_mono ha).trans hl,hh.trans (Rat.cast_mono hb)⟩

/-- A prefix from x inside the base. Each later vertex is inside the large
window and on or above the upper end of the base. Division by the positive
relative factor writes each physical window constraint in source coordinates. -/
inductive Prefix (cap : Option ℚ) (x : K) : ℚ → Prop
  | start (hl : 1 ≤ x) (hh : x ≤ (base:K)) : Prefix cap x 1
  | more {f q : ℚ} (previous : Prefix cap x f) (hq : q ∈ moves)
      (hcap : permits cap (f*q) = true) (hl : ((1/(f*q):ℚ):K) ≤ x) (hh : x ≤ ((top/(f*q):ℚ):K))
      (hbase : ((base/(f*q):ℚ):K) ≤ x) : Prefix cap x (f*q)

private theorem checked_step {cap : Option ℚ} {rows ret : List Chart}
    (hc : closed cap rows ret = true) {t : Chart} (ht : t ∈ seed::rows)
    {q : ℚ} (hq : q ∈ moves) (hp : permits cap (t.gain*q) = true) :
    let f := t.gain*q
    let l := max t.lo (1/f)
    let h := min t.hi (top/f)
    covers ret f l (min h (base/f)) = true ∧ covers rows f (max l (base/f)) h = true := by
  have h := List.all_eq_true.mp (List.all_eq_true.mp hc t ht) q hq
  simpa only [stepOK,hp,Bool.not_true,Bool.false_or,Bool.and_eq_true] using h

theorem prefix_covered {cap : Option ℚ} {rows ret : List Chart} (hc : closed cap rows ret = true)
    {x : K} {f : ℚ} (path : Prefix cap x f) : ∃ t ∈ seed::rows, Contains t x f := by
  induction path with
  | start hl hh => exact ⟨seed,List.mem_cons_self, rfl,by simpa [seed] using hl,hh⟩
  | more _ hq hp hl hh hb ih =>
    obtain ⟨t,ht,rfl,htl,hth⟩ := ih
    obtain ⟨u,hu,had⟩ := covers_sound (x := x) _ (checked_step hc ht hq hp).2
      (by simpa only [Rat.cast_max] using max_le (max_le htl hl) hb)
      (by simpa only [Rat.cast_min] using le_min hth hh)
    exact ⟨u,List.mem_cons_of_mem _ hu,had⟩

theorem first_return_covered {cap : Option ℚ} {rows ret : List Chart} (hc : closed cap rows ret = true)
    {x : K} {f q : ℚ} (path : Prefix cap x f) (hq : q ∈ moves) (hp : permits cap (f*q) = true)
    (hl : ((1/(f*q):ℚ):K) ≤ x) (hh : x ≤ ((top/(f*q):ℚ):K)) (hb : x ≤ ((base/(f*q):ℚ):K)) :
    ∃ t ∈ ret, Contains t x (f*q) := by
  obtain ⟨t,ht,rfl,htl,hth⟩ := prefix_covered hc path
  exact covers_sound (x := x) _ (checked_step hc ht hq hp).1 (by simpa only [Rat.cast_max] using max_le htl hl)
    (by simpa only [Rat.cast_min] using le_min (le_min hth hh) hb)

/-- Above the identity, only 81/80 survives the strict relative cap. -/
theorem capped_gain {x : K} {f q : ℚ} (path : Prefix (some (16/3)) x f) (hq : q ∈ moves)
    (hp : permits (some (16/3)) (f*q) = true) (hl : ((1/(f*q):ℚ):K) ≤ x) (hh : x ≤ ((top/(f*q):ℚ):K))
    (hb : x ≤ ((base/(f*q):ℚ):K)) (hpos : 1 < f*q) : f*q = 81/80 := by
  obtain ⟨t,ht,hgain,_,_⟩ := first_return_covered capped_closed path hq hp hl hh hb
  simp only [cappedReturns, List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl|rfl|rfl|rfl|rfl <;> rw [← hgain] at hpos ⊢ <;> norm_num at *

end GRWTSK.NumberTheory.WeilPrimeReturn
