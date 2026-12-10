/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.Combinatorics.PositiveHeightRouteSum
import Mathlib.Data.List.Nodup
import Mathlib.Data.Fintype.Basic

/-!
# Complete typed route sums without repeated paths

Complete, duplicate-free lists of incoming typed witnesses make the reference
enumeration a list of every actual path exactly once. The sparse evaluation
therefore computes the sum over the entire finite path type. Equal weights and
parallel endpoints do not identify distinct edges. Completeness and absence of
duplicates are explicit input certificates; neither follows merely from height.
-/

set_option autoImplicit false

namespace GRWTSK.Combinatorics.PositiveHeightRouteSum

open Quiver
open GRWTSK.Combinatorics.PositiveHeightTraversal

universe w
variable {n : Nat} [Quiver.{w} (Fin n)]

/-- C1. Appending a fixed last edge is injective on prefix paths. -/
theorem cons_path_injective {s u v : Fin n} (e : u ⟶ v) :
    Function.Injective (fun p : Quiver.Path s u => p.cons e) := by
  intro p q h
  exact eq_of_heq (Quiver.Path.heq_of_cons_eq_cons h)

/-- C2. Equal nonempty paths have the same actual incoming witness. -/
theorem incoming_eq_of_cons_eq {s v : Fin n} (e f : Σ i : Fin n, i ⟶ v)
    (p : Quiver.Path s e.1) (q : Quiver.Path s f.1)
    (h : p.cons e.2 = q.cons f.2) : e = f :=
  Sigma.ext (Quiver.Path.obj_eq_of_cons_eq_cons h)
    (Quiver.Path.hom_heq_of_cons_eq_cons h)

/-- C3. The identity-path seed has no repeated elements. -/
theorem pathSeed_nodup (s v : Fin n) : (pathSeed s v).Nodup := by
  by_cases h : s = v
  · subst v
    simp [pathSeed]
  · simp [pathSeed, h]

/-- C4. Every seed element is an empty path. -/
theorem pathSeed_length_zero {s v : Fin n} (p : Quiver.Path s v)
    (hp : p ∈ pathSeed s v) : p.length = 0 := by
  by_cases h : s = v
  · subst v
    have he : p = Quiver.Path.nil := by simpa [pathSeed] using hp
    simp [he]
  · simp [pathSeed, h] at hp

/-- C5. Duplicate-free incoming witness lists enumerate each path at most once. -/
theorem typedPaths_nodup (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) (incoming : Incoming n)
    (hn : ∀ v, (incoming v).Nodup) (s v : Fin n) :
    (typedPaths H hH ho incoming s v).Nodup := by
  have aux : ∀ k : Nat, ∀ j : Fin n, j.val = k →
      (typedPaths H hH ho incoming s j).Nodup := by
    intro k
    induction k using Nat.strong_induction_on with
    | h k ih =>
      intro j hj
      rw [typedPaths]
      apply List.Nodup.append (pathSeed_nodup s j)
      · apply List.nodup_flatMap.mpr
        constructor
        · intro e _
          apply List.Nodup.map (cons_path_injective e.2)
          apply ih e.1.val
          · rw [← hj]
            exact rank_lt H hH ho e.2
          · rfl
        · apply (hn j).imp
          intro e f hef
          apply List.disjoint_left.mpr
          intro p hp hq
          obtain ⟨p', _, hp'⟩ := List.mem_map.mp hp
          obtain ⟨q', _, hq'⟩ := List.mem_map.mp hq
          exact hef (incoming_eq_of_cons_eq e f p' q' (hp'.trans hq'.symm))
      · apply List.disjoint_left.mpr
        intro p hp hq
        have hz := pathSeed_length_zero p hp
        obtain ⟨e, _, he⟩ := List.mem_flatMap.mp hq
        obtain ⟨q, _, rfl⟩ := List.mem_map.mp he
        simp at hz
  exact aux v.val v rfl

/-- C6. Complete duplicate-free incoming lists provide an explicit finite
enumeration of the actual path type; no scalar-weight deduplication occurs. -/
@[instance_reducible]
def pathFintype (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) (incoming : Incoming n)
    (covers : ∀ (v : Fin n) (e : Σ i : Fin n, i ⟶ v), e ∈ incoming v)
    (hn : ∀ v, (incoming v).Nodup) (s v : Fin n) : Fintype (Quiver.Path s v) :=
  ⟨⟨typedPaths H hH ho incoming s v, typedPaths_nodup H hH ho incoming hn s v⟩,
    fun p => typedPaths_complete H hH ho incoming covers p⟩

/-- C7. Sparse evaluation is the sum over all actual paths with the explicit
finite path enumeration supplied by C6. -/
theorem complete_table_correct (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) (score : EdgeScore (V := Fin n)) (incoming : Incoming n)
    (covers : ∀ (v : Fin n) (e : Σ i : Fin n, i ⟶ v), e ∈ incoming v)
    (hn : ∀ v, (incoming v).Nodup) (s v : Fin n) :
    letI := pathFintype H hH ho incoming covers hn s v
    lookup (table (encodeRows H hH ho score incoming) s.val n) v.val =
      ∑ p : Quiver.Path s v, pathWeight score p := by
  rw [typed_table_correct]
  rfl

/-- C8. The exact full-path sum is independent of the chosen Fintype instance. -/
theorem table_eq_sum_paths (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) (score : EdgeScore (V := Fin n)) (incoming : Incoming n)
    (covers : ∀ (v : Fin n) (e : Σ i : Fin n, i ⟶ v), e ∈ incoming v)
    (hn : ∀ v, (incoming v).Nodup) (s v : Fin n) [Fintype (Quiver.Path s v)] :
    lookup (table (encodeRows H hH ho score incoming) s.val n) v.val =
      ∑ p : Quiver.Path s v, pathWeight score p := by
  classical
  rw [typed_table_correct]
  have hu : (typedPaths H hH ho incoming s v).toFinset = Finset.univ := by
    ext p
    simp [typedPaths_complete H hH ho incoming covers p]
  rw [← hu, List.sum_toFinset _ (typedPaths_nodup H hH ho incoming hn s v)]

/-- C9. With complete rows, positive table mass is equivalent to existence
of an actual typed path. Duplicate-free rows are unnecessary for this fact. -/
theorem typed_table_pos_iff_route (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) (score : EdgeScore (V := Fin n)) (incoming : Incoming n)
    (covers : ∀ (v : Fin n) (e : Σ i : Fin n, i ⟶ v), e ∈ incoming v)
    (s v : Fin n) :
    0 < lookup (table (encodeRows H hH ho score incoming) s.val n) v.val ↔
      Nonempty (Quiver.Path s v) := by
  rw [typed_table_correct]
  have hpos : ∀ x ∈ (typedPaths H hH ho incoming s v).map (pathWeight score),
      0 < x := by
    intro x hx
    obtain ⟨p, _, rfl⟩ := List.mem_map.mp hx
    exact pathWeight_pos score p
  rw [positive_sum_iff _ hpos, ne_eq, List.map_eq_nil_iff]
  constructor
  · intro h
    obtain ⟨p, _⟩ := List.exists_mem_of_ne_nil _ h
    exact ⟨p⟩
  · rintro ⟨p⟩ h
    have hp := typedPaths_complete H hH ho incoming covers p
    simp [h] at hp

section ParallelExample

/-- C10. Two genuinely distinct typed channels from vertex zero to vertex one. -/
inductive ParallelEdge : Fin 2 → Fin 2 → Type
  | channel (b : Bool) : ParallelEdge 0 1

/-- C11. The example quiver retains the channel bit as edge identity. -/
@[instance_reducible]
def parallelQuiver : Quiver (Fin 2) where
  Hom := ParallelEdge

attribute [local instance] parallelQuiver

/-- C12. A complete explicit inventory of the two incoming witnesses. -/
def parallelIncoming : Incoming 2 := fun v =>
  if h : v = 1 then by
    subst v
    exact [⟨0, ParallelEdge.channel false⟩, ⟨0, ParallelEdge.channel true⟩]
  else []

/-- C13. The example lists cover every actual edge witness. -/
theorem parallelIncoming_complete (v : Fin 2) (e : Σ i : Fin 2, i ⟶ v) :
    e ∈ parallelIncoming v := by
  rcases e with ⟨i, e⟩
  cases e with
  | channel b => cases b <;> simp [parallelIncoming]

/-- C14. The channel bit keeps the equal-weight edge witnesses distinct. -/
theorem parallelIncoming_nodup (v : Fin 2) : (parallelIncoming v).Nodup := by
  by_cases h : v = 1
  · subst v
    simp [parallelIncoming]
    intro he
    cases he
  · simp [parallelIncoming, h]

/-- C15. Every example channel increases the numerical vertex height. -/
theorem parallel_height_increasing :
    HeightIncreasing (fun i : Fin 2 => (i.val : ℝ)) := by
  intro i j e
  cases e
  norm_num

/-- C16. The example numbering is nondecreasing in actual assigned height. -/
theorem parallel_height_monotone :
    Monotone (fun i : Fin 2 => (i.val : ℝ)) := by
  intro i j h
  exact Nat.cast_le.mpr h

/-- C17. Both zero-score channels have weight one and must contribute: the
exact sparse result is two, even though their scalar encodings coincide. -/
theorem parallel_table_sum :
    lookup (table (encodeRows (fun i : Fin 2 => (i.val : ℝ))
      parallel_height_increasing parallel_height_monotone (fun _ => 0)
      parallelIncoming) 0 2) 1 = 2 := by
  norm_num [lookup, table, seed, rowValue, encodeRows, encodeEdge, parallelIncoming]

end ParallelExample

/-- C18. Complete positive-weight rows give zero precisely when no actual
route exists. Missing routes cannot be concealed by cancellation. -/
theorem typed_table_zero_iff_no_route (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) (score : EdgeScore (V := Fin n)) (incoming : Incoming n)
    (covers : ∀ (v : Fin n) (e : Σ i : Fin n, i ⟶ v), e ∈ incoming v)
    (s v : Fin n) :
    lookup (table (encodeRows H hH ho score incoming) s.val n) v.val = 0 ↔
      ¬ Nonempty (Quiver.Path s v) := by
  have hnonneg : 0 ≤ lookup (table (encodeRows H hH ho score incoming) s.val n) v.val := by
    rw [typed_table_correct]
    apply list_sum_nonneg
    intro x hx
    obtain ⟨p, _, rfl⟩ := List.mem_map.mp hx
    exact (pathWeight_pos score p).le
  have hpos := typed_table_pos_iff_route H hH ho score incoming covers s v
  constructor
  · intro hz hp
    exact (ne_of_gt (hpos.mpr hp)) hz
  · intro hp
    exact le_antisymm (le_of_not_gt (fun h => hp (hpos.mp h))) hnonneg

/-- C19. The source-to-itself sum is exactly the identity route's weight one.
Strict height excludes every other closed route. -/
theorem typed_table_diagonal (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) (score : EdgeScore (V := Fin n)) (incoming : Incoming n)
    (covers : ∀ (v : Fin n) (e : Σ i : Fin n, i ⟶ v), e ∈ incoming v)
    (hn : ∀ v, (incoming v).Nodup) (s : Fin n) :
    lookup (table (encodeRows H hH ho score incoming) s.val n) s.val = 1 := by
  let _ := pathFintype H hH ho incoming covers hn s s
  rw [table_eq_sum_paths H hH ho score incoming covers hn s s]
  classical
  rw [Finset.sum_eq_single (Quiver.Path.nil : Quiver.Path s s)]
  · exact pathWeight_nil score s
  · intro p _ hp
    exact False.elim (hp (closedPath_eq_nil H hH p))
  · simp

end GRWTSK.Combinatorics.PositiveHeightRouteSum
