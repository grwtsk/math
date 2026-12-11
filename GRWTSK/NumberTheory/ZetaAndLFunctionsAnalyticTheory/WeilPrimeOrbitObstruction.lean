import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity

/-!
# An infinite endpoint orbit from primes 2, 3 and 5

Two legal return words act on [1,27/25]. Both forward return factors
increase the 2-adic valuation of a rational starting point by four.
This certifies infinitude at the exact endpoint 27/5, including its boundary.
-/
set_option autoImplicit false
namespace GRWTSK.NumberTheory.WeilPrimeOrbitObstruction

def Edge {K : Type*} [Semiring K] (a b : K) : Prop :=
  b=2*a ∨ a=2*b ∨ b=3*a ∨ a=3*b ∨ b=5*a ∨ a=5*b

instance {a b : ℚ} : Decidable (Edge a b) := by unfold Edge; infer_instance

/-- A set closed under each admissible arithmetic generator and inverse. -/
def ClosedOn (B : ℝ) (S : Set ℝ) : Prop :=
  ∀ x ∈ S, ∀ y, 1 ≤ y → y ≤ B → Edge x y → y ∈ S

private def route (lo hi stop : ℚ) (a : ℚ) : List ℚ → Bool
  | [] => decide (a=stop)
  | y::ys => decide (lo ≤ y ∧ y ≤ hi ∧ Edge a y) && route lo hi stop y ys

private theorem edge_scale {a b : ℚ} (h : Edge a b) (x : ℝ) :
    Edge (x*a) (x*b) := by
  unfold Edge at *
  rcases h with h|h|h|h|h|h
  all_goals
    have e := congrArg (fun q : ℚ => (q:ℝ)) h
    push_cast at e
    first
    | exact Or.inl (by linear_combination x*e)
    | exact Or.inr (Or.inl (by linear_combination x*e))
    | exact Or.inr (Or.inr (Or.inl (by linear_combination x*e)))
    | exact Or.inr (Or.inr (Or.inr (Or.inl (by linear_combination x*e))))
    | exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl (by linear_combination x*e)))))
    | exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (by linear_combination x*e)))))

private theorem follow_route {lo hi stop a : ℚ} {B x : ℝ} {S : Set ℝ}
    (hc : ClosedOn B S) (hx : 0 ≤ x) (hl : 1 ≤ x*lo) (hh : x*hi ≤ B)
    (start : x*a ∈ S) {xs : List ℚ} (h : route lo hi stop a xs = true) :
    x*stop ∈ S := by
  induction xs generalizing a with
  | nil =>
    have e : a=stop := of_decide_eq_true h
    rwa [← e]
  | cons y ys ih =>
    obtain ⟨ht,hr⟩ := Bool.and_eq_true_iff.mp h
    obtain ⟨hlo,hhi,he⟩ : lo ≤ y ∧ y ≤ hi ∧ Edge a y := of_decide_eq_true ht
    apply ih (a := y) _ hr
    exact hc _ start _ (hl.trans (mul_le_mul_of_nonneg_left (by exact_mod_cast hlo) hx))
      ((mul_le_mul_of_nonneg_left (by exact_mod_cast hhi) hx).trans hh) (edge_scale he x)

def next (x : ℚ) : ℚ := if x < 81/80 then x*(16/15) else x*(80/81)

def orbit : ℕ → ℚ
  | 0 => 1
  | n+1 => next (orbit n)

theorem orbit_in_base (n : ℕ) : 1 ≤ orbit n ∧ orbit n ≤ 27/25 := by
  induction n with
  | zero => norm_num [orbit]
  | succ n ih => dsimp [orbit,next]; split <;> constructor <;> linarith [ih.1,ih.2]

private theorem return_mem {B : ℝ} {S : Set ℝ} (hb : 27/5 ≤ B) (hc : ClosedOn B S)
    {x : ℚ} (hx : 1 ≤ x) (ht : x ≤ 27/25) (hm : (x:ℝ) ∈ S) : ((next x:ℚ):ℝ) ∈ S := by
  have hx' : (1:ℝ) ≤ x := by exact_mod_cast hx
  have ht' : (x:ℝ) ≤ 27/25 := by
    simpa using (Rat.cast_le (K := ℝ)).mpr ht
  by_cases h : x < 81/80
  · have h' : (x:ℝ) < 81/80 := by
      simpa using (Rat.cast_lt (K := ℝ)).mpr h
    have steps : route 1 (16/3) (16/15) 1 [2,4,4/3,8/3,16/3,16/15] = true := by decide +kernel
    have out := follow_route (x := (x:ℝ)) hc (by linarith) (by norm_num; linarith)
      (by norm_num; linarith) (by simpa using hm) steps
    simpa [next,h] using out
  · have h' : (81/80:ℝ) ≤ x := by
      simpa using (Rat.cast_le (K := ℝ)).mpr (le_of_not_gt h)
    have steps : route (80/81) 5 (80/81) 1 [5,5/3,10/3,10/9,20/9,40/9,40/27,80/27,80/81] = true :=
      by decide +kernel
    have out := follow_route (x := (x:ℝ)) hc (by linarith) (by norm_num; linarith)
      (by norm_num; linarith) (by simpa using hm) steps
    simpa [next,h] using out

theorem orbit_valuation (n : ℕ) : padicValRat 2 (orbit n) = 4*(n:ℤ) := by
  have : Fact (Nat.Prime 2) := ⟨by decide⟩
  have h1 : padicValRat 2 (16/15:ℚ) = 4 := by decide +kernel
  have h2 : padicValRat 2 (80/81:ℚ) = 4 := by decide +kernel
  induction n with
  | zero => simp [orbit]
  | succ n ih =>
    have hn : orbit n ≠ 0 := by linarith [(orbit_in_base n).1]
    dsimp [orbit,next]
    split <;> rw [padicValRat.mul hn (by norm_num),ih] <;> simp [h1,h2] <;> omega

/-- Every closed real set containing the endpoint 1 is infinite at and above the threshold. -/
theorem infinite_of_threshold {B : ℝ} {S : Set ℝ} (hb : 27/5 ≤ B)
    (h1 : (1:ℝ) ∈ S) (hc : ClosedOn B S) : S.Infinite := by
  have hm (n : ℕ) : ((orbit n:ℚ):ℝ) ∈ S := by
    induction n with
    | zero => simpa [orbit] using h1
    | succ n ih => exact return_mem hb hc (orbit_in_base n).1 (orbit_in_base n).2 ih
  have hinj : Function.Injective (fun n : ℕ => ((orbit n:ℚ):ℝ)) := by
    intro i j h
    have he : orbit i = orbit j := Rat.cast_injective (α := ℝ) h
    have hv := congrArg (padicValRat 2) he
    rw [orbit_valuation,orbit_valuation] at hv
    omega
  exact (Set.infinite_range_of_injective hinj).mono (by rintro _ ⟨n,rfl⟩; exact hm n)

end GRWTSK.NumberTheory.WeilPrimeOrbitObstruction
