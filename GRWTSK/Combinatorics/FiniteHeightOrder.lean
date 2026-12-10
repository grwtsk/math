/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sort
import Mathlib.Data.Prod.Lex
import Mathlib.Basic.Real.Basic

/-!
# Height-compatible enumeration of a finite state space

Any real height on a finite type admits a bijective enumeration in nondecreasing
height order. The proof breaks ties by an existing finite enumeration, then uses
the finite linear-order enumeration. It is an existence theorem, not a bound on
the computation of exact real comparisons or the discovery of the finite input.
-/

set_option autoImplicit false

namespace GRWTSK.Combinatorics.FiniteHeightOrder

universe u

/-- O1. Every real height on a finite state space has a height-monotone bijective
enumeration. Equal-height states are retained, with ties broken by finite index. -/
theorem exists_monotone_enumeration_of_card_eq {V : Type u} [Fintype V]
    {n : ℕ} (hn : Fintype.card V = n) (H : V → ℝ) :
    ∃ e : Fin n ≃ V, Monotone (H ∘ e) := by
  classical
  let index := Fintype.equivFin V
  let key : V → ℝ ×ₗ Fin (Fintype.card V) := fun v => toLex (H v, index v)
  have hkey : Function.Injective key := by
    intro a b h
    exact index.injective (congrArg (fun x => (ofLex x).2) h)
  let : LinearOrder V := LinearOrder.lift' key hkey
  let e : Fin n ≃o V := monoEquivOfFin V hn
  refine ⟨e.toEquiv, ?_⟩
  intro i j hij
  exact Prod.Lex.monotone_fst _ _ (show key (e i) ≤ key (e j) from e.monotone hij)

/-- O2. A canonical-cardinality form of the finite height ordering theorem. -/
theorem exists_monotone_enumeration {V : Type u} [Fintype V] (H : V → ℝ) :
    ∃ e : Fin (Fintype.card V) ≃ V, Monotone (H ∘ e) :=
  exists_monotone_enumeration_of_card_eq rfl H

/-- O3. A finite indexed input can be permuted into nondecreasing height order. -/
theorem exists_monotone_permutation {n : ℕ} (H : Fin n → ℝ) :
    ∃ e : Fin n ≃ Fin n, Monotone (H ∘ e) :=
  exists_monotone_enumeration_of_card_eq (Fintype.card_fin n) H

end GRWTSK.Combinatorics.FiniteHeightOrder
