/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Algebra.CharP.Two
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.FinCases

/-! Common fixed vectors for binary translations and the kernel of an equivariant sketch. -/

namespace GRWTSK.TranslationSpan

/-- Commuting square-zero operators on a stable set have a common nonzero
kernel vector whenever the stable set contains a nonzero vector. -/
theorem common_kernel {I V : Type*} [Zero V] (d : I → V → V) (S : Set V)
    (zero : ∀ i, d i 0 = 0) (square : ∀ i v, d i (d i v) = 0)
    (comm : ∀ i j v, d i (d j v) = d j (d i v))
    (stable : ∀ i v, v ∈ S → d i v ∈ S) (start : ∃ v ∈ S, v ≠ 0)
    (indices : List I) : ∃ v ∈ S, v ≠ 0 ∧ ∀ i ∈ indices, d i v = 0 := by
  classical
  induction indices with
  | nil =>
    obtain ⟨v, hS, hv⟩ := start
    exact ⟨v, hS, hv, by simp⟩
  | cons i is ih =>
    obtain ⟨v, hS, hv, hall⟩ := ih
    by_cases hi : d i v = 0
    · exact ⟨v, hS, hv, fun j hj => (List.mem_cons.mp hj).elim
        (fun eq => eq.symm ▸ hi) (hall j)⟩
    · refine ⟨d i v, stable i v hS, hi, ?_⟩
      intro j hj
      rcases List.mem_cons.mp hj with rfl | hj
      · exact square _ _
      · rw [comm, hall j hj, zero]

variable {G : Type*} [AddCommGroup G]

/-- The binary difference operator on an entire function. -/
def diff (a : G) (f : G → ZMod 2) : G → ZMod 2 := fun x => f (x + a) + f x

/-- Every nonzero translation-stable kernel on the regular function space
contains the same function, namely the constant one. Stability under binary
differences suffices, and follows from translation stability and additivity. -/
theorem one_mem_of_stable [Fintype G] (htwo : ∀ a : G, a + a = 0)
    (S : Set (G → ZMod 2)) (stable : ∀ a f, f ∈ S → diff a f ∈ S)
    (start : ∃ f ∈ S, f ≠ 0) : (fun _ : G => (1 : ZMod 2)) ∈ S := by
  classical
  have hzero (i : G) : diff i (0 : G → ZMod 2) = 0 := by ext; simp [diff]
  have hsq (i : G) (f : G → ZMod 2) : diff i (diff i f) = 0 := by
    funext x
    change (f (x + i + i) + f (x + i)) + (f (x + i) + f x) = 0
    rw [add_assoc x i i, htwo, add_zero]
    calc
      _ = (f x + f x) + (f (x + i) + f (x + i)) := by abel
      _ = 0 := by simp [CharTwo.add_self_eq_zero]
  have hcomm (i j : G) (f : G → ZMod 2) : diff i (diff j f) = diff j (diff i f) := by
    funext x
    change (f (x + i + j) + f (x + i)) + (f (x + j) + f x) =
      (f (x + j + i) + f (x + j)) + (f (x + i) + f x)
    rw [add_right_comm x i j]
    abel
  obtain ⟨f, hf, hn, hd⟩ := common_kernel diff S hzero hsq hcomm stable start
    (Finset.univ : Finset G).toList
  have hconst (a : G) : f a = f 0 := by
    have h := congrFun (hd a (by simp)) 0
    change f (0 + a) + f 0 = 0 at h
    rw [zero_add] at h
    exact add_right_cancel (h.trans (CharTwo.add_self_eq_zero (f 0)).symm)
  have hz : f 0 ≠ 0 := fun eq => hn (funext fun a => (hconst a).trans eq)
  have hone : f 0 = 1 := by
    generalize h : f 0 = v at hz ⊢
    fin_cases v <;> first | rfl | exact (hz rfl).elim
  simpa only [show f = (fun _ => (1 : ZMod 2)) from funext fun a => (hconst a).trans hone] using hf

end GRWTSK.TranslationSpan
