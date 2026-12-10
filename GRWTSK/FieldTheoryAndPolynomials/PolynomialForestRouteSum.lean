/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.Combinatorics.PositiveHeightRouteSumComplete
import GRWTSK.Combinatorics.FiniteHeightOrder

/-!
# Exact route sums on the original polynomial-forest network

A finite vertex equivalence reindexes the original #1875 network without losing
vertices, edges, port witnesses, or paths. The path equivalence below is proved
from the vertex equivalence; it is not an assumed encoding bridge.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.FieldTheoryAndPolynomials.PolynomialForestRouteSum

open Quiver
open GRWTSK.Combinatorics
open PositiveHeightTraversal PositiveHeightRouteSum PolynomialForestNetwork

variable {I : Type} {V : I → Type} {Kind : Type} {Boundary : Kind → Type}
variable (F : ForestData I V)
  (N : ExternalPortFibers.Interface (State V) Kind Boundary)
  (W : ExternalPortFibers.Wiring N)
  {n : Nat} (vertex : Fin n ≃ State V)

/-- FRS0. The indexed path type retains the original edge family. -/
abbrev IndexedPath (s v : Fin n) :=
  @Quiver.Path (Fin n) (forestQuiver F N W vertex) s v

/-- FRS1. Restore original states and retain each actual edge witness. -/
def restore : @Prefunctor (Fin n) (forestQuiver F N W vertex)
    (State V) (networkQuiver F N W) := by
  let _ : Quiver (Fin n) := forestQuiver F N W vertex
  let _ : Quiver (State V) := networkQuiver F N W
  exact { obj := vertex, map := fun e => e }

/-- FRS2. Restore every vertex and edge of a finite indexed path. -/
def restorePath {s v : Fin n} (p : IndexedPath F N W vertex s v) : Route F N W (vertex s) (vertex v) := by
  let _ : Quiver (Fin n) := forestQuiver F N W vertex
  let _ : Quiver (State V) := networkQuiver F N W
  exact (restore F N W vertex).mapPath p

/-- FRS2a. Restoring an empty indexed path gives the original empty route. -/
@[simp] theorem restorePath_nil (s : Fin n) :
    let _ : Quiver (Fin n) := forestQuiver F N W vertex
    let _ : Quiver (State V) := networkQuiver F N W
    restorePath F N W vertex (Quiver.Path.nil : IndexedPath F N W vertex s s) = Quiver.Path.nil := by
  let _ : Quiver (Fin n) := forestQuiver F N W vertex
  let _ : Quiver (State V) := networkQuiver F N W
  rfl

/-- FRS2b. Restoration commutes with appending the retained edge witness. -/
@[simp] theorem restorePath_cons {s i v : Fin n} (p : IndexedPath F N W vertex s i) (e : Edge F N W (vertex i) (vertex v)) :
    let _ : Quiver (Fin n) := forestQuiver F N W vertex
    let _ : Quiver (State V) := networkQuiver F N W
    restorePath F N W vertex (p.cons e) = (restorePath F N W vertex p).cons e := by
  let _ : Quiver (Fin n) := forestQuiver F N W vertex
  let _ : Quiver (State V) := networkQuiver F N W
  rfl

/-- FRS3. Restoration preserves all path distinctions, including parallel edges. -/
theorem restorePath_injective (s v : Fin n) :
    Function.Injective (restorePath F N W vertex : IndexedPath F N W vertex s v → Route F N W (vertex s) (vertex v)) := by
  let _ : Quiver (Fin n) := forestQuiver F N W vertex
  let _ : Quiver (State V) := networkQuiver F N W
  intro p
  induction p with
  | nil =>
    intro q h
    cases q with
    | nil => rfl
    | cons q e => cases h
  | @cons i j p e ih =>
    intro q h
    cases q with
    | nil => cases h
    | @cons k _ q f =>
      have hik : i = k := vertex.injective (Quiver.Path.obj_eq_of_cons_eq_cons h)
      subst k
      have hp : restorePath F N W vertex p = restorePath F N W vertex q :=
        (Quiver.Path.heq_of_cons_eq_cons h).eq
      have he : e = f := (Quiver.Path.hom_heq_of_cons_eq_cons h).eq
      rw [ih hp, he]

/-- FRS4. Every original path lifts, with equality allowing arbitrary endpoint names. -/
theorem restorePath_lift {a b : State V} (p : Route F N W a b) :
    ∀ (s v : Fin n), vertex s = a → vertex v = b →
      ∃ q : IndexedPath F N W vertex s v, HEq (restorePath F N W vertex q) p := by
  let _ : Quiver (Fin n) := forestQuiver F N W vertex
  let _ : Quiver (State V) := networkQuiver F N W
  induction p with
  | nil =>
    intro s v hs hv
    have hsv : s = v := vertex.injective (hs.trans hv.symm)
    subst v
    cases hs
    exact ⟨Quiver.Path.nil, HEq.rfl⟩
  | @cons b c p e ih =>
    intro s v hs hv
    obtain ⟨i, hi⟩ := vertex.surjective b
    obtain ⟨q, hq⟩ := ih s i hs hi
    cases hs
    cases hi
    cases hv
    have hq' : restorePath F N W vertex q = p := hq.eq
    exact ⟨q.cons e, by rw [restorePath_cons, hq']⟩

/-- FRS5. The inverse path map is derived from exhaustive vertex coverage. -/
theorem restorePath_surjective (s v : Fin n) :
    Function.Surjective (restorePath F N W vertex : IndexedPath F N W vertex s v → Route F N W (vertex s) (vertex v)) := by
  let _ : Quiver (Fin n) := forestQuiver F N W vertex
  let _ : Quiver (State V) := networkQuiver F N W
  intro p
  obtain ⟨q, hq⟩ := restorePath_lift F N W vertex p s v rfl rfl
  exact ⟨q, hq.eq⟩

/-- FRS6. Reindexing is a proved equivalence of the actual typed route spaces. -/
def routeEquiv (s v : Fin n) : IndexedPath F N W vertex s v ≃ Route F N W (vertex s) (vertex v) :=
  Equiv.ofBijective (restorePath F N W vertex)
    ⟨restorePath_injective F N W vertex s v, restorePath_surjective F N W vertex s v⟩

/-- FRS7. Pull an original score back along the vertex inventory. -/
def indexedScore (score : ∀ ⦃s t⦄, Edge F N W s t → ℝ) : @EdgeScore (Fin n) (forestQuiver F N W vertex) :=
  fun _ _ e => score e

/-- FRS8. Restoring original states preserves the complete additive route score. -/
theorem restorePath_score (score : ∀ ⦃s t⦄, Edge F N W s t → ℝ)
    {s v : Fin n} (p : IndexedPath F N W vertex s v) :
    @pathScore (State V) (networkQuiver F N W) score _ _ (restorePath F N W vertex p) =
      @pathScore (Fin n) (forestQuiver F N W vertex) (indexedScore F N W vertex score) _ _ p := by
  let _ : Quiver (Fin n) := forestQuiver F N W vertex
  let _ : Quiver (State V) := networkQuiver F N W
  induction p with
  | nil => rfl
  | cons p e ih => simp only [restorePath_cons, pathScore_cons, ih, indexedScore]

/-- FRS9. Restoring original states preserves the exact positive #1875 weight. -/
theorem restorePath_weight (score : ∀ ⦃s t⦄, Edge F N W s t → ℝ)
    {s v : Fin n} (p : IndexedPath F N W vertex s v) :
    routeWeight F N W score (restorePath F N W vertex p) =
      @pathWeight (Fin n) (forestQuiver F N W vertex) (indexedScore F N W vertex score) _ _ p := by
  let _ : Quiver (Fin n) := forestQuiver F N W vertex
  let _ : Quiver (State V) := networkQuiver F N W
  unfold routeWeight pathWeight
  rw [restorePath_score]


/-- FRS10. Reindexing preserves the number of actual traversed edges. -/
theorem restorePath_length {s v : Fin n} (p : IndexedPath F N W vertex s v) :
    @Quiver.Path.length (State V) (networkQuiver F N W) _ _
      (restorePath F N W vertex p) =
    @Quiver.Path.length (Fin n) (forestQuiver F N W vertex) _ _ p := by
  let _ : Quiver (Fin n) := forestQuiver F N W vertex
  let _ : Quiver (State V) := networkQuiver F N W
  induction p with
  | nil => rfl
  | cons p e ih => simp only [restorePath_cons, Quiver.Path.length_cons, ih]

/-- FRS11. Incoming lists enumerate original typed edge witnesses at indexed vertices. -/
abbrev ForestIncoming := @Incoming n (forestQuiver F N W vertex)

/-- FRS12. Sparse rows are induced from actual root heights and original scores. -/
def forestRows (ordered : Monotone (fun i => height F (vertex i)))
    (score : ∀ ⦃s t⦄, Edge F N W s t → ℝ)
    (incoming : ForestIncoming F N W vertex) : Rows ℝ :=
  @encodeRows n (forestQuiver F N W vertex) (fun i => height F (vertex i))
    (forestHeightIncreasing F N W vertex) ordered (indexedScore F N W vertex score) incoming

/-- FRS13. Complete finite incoming lists yield finiteness of the entire
original route type. The path equivalence is proved above, not supplied. -/
@[instance_reducible]
def routeFintype (ordered : Monotone (fun i => height F (vertex i)))
    (incoming : ForestIncoming F N W vertex)
    (covers : ∀ (v : Fin n) (e : Σ i : Fin n, Edge F N W (vertex i) (vertex v)),
      e ∈ incoming v)
    (nodup : ∀ v, (incoming v).Nodup) (s v : Fin n) :
    Fintype (Route F N W (vertex s) (vertex v)) := by
  letI : Quiver (Fin n) := forestQuiver F N W vertex
  letI := pathFintype (fun i => height F (vertex i))
    (forestHeightIncreasing F N W vertex) ordered incoming covers nodup s v
  exact Fintype.ofEquiv (IndexedPath F N W vertex s v) (routeEquiv F N W vertex s v)

/-- FRS14. The sparse dynamic program computes the full #1875 route sum on
original tagged forest states, counting each typed route exactly once. -/
theorem forest_table_correct (ordered : Monotone (fun i => height F (vertex i)))
    (score : ∀ ⦃s t⦄, Edge F N W s t → ℝ)
    (incoming : ForestIncoming F N W vertex)
    (covers : ∀ (v : Fin n) (e : Σ i : Fin n, Edge F N W (vertex i) (vertex v)),
      e ∈ incoming v)
    (nodup : ∀ v, (incoming v).Nodup) (s v : Fin n)
    [Fintype (Route F N W (vertex s) (vertex v))] :
    lookup (table (forestRows F N W vertex ordered score incoming) s.val n) v.val =
      ∑ p : Route F N W (vertex s) (vertex v), routeWeight F N W score p := by
  let _ : Quiver (Fin n) := forestQuiver F N W vertex
  let _ := pathFintype (fun i => height F (vertex i))
    (forestHeightIncreasing F N W vertex) ordered incoming covers nodup s v
  unfold forestRows
  rw [table_eq_sum_paths _ _ _ _ _ covers nodup]
  exact Fintype.sum_equiv (routeEquiv F N W vertex s v) _ _
    (fun p => (restorePath_weight F N W vertex score p).symm)

/-- FRS15. A self-contained full-route sum theorem supplies its own finite
enumeration from the complete incoming-edge inventory. -/
theorem complete_forest_table_correct
    (ordered : Monotone (fun i => height F (vertex i)))
    (score : ∀ ⦃s t⦄, Edge F N W s t → ℝ)
    (incoming : ForestIncoming F N W vertex)
    (covers : ∀ (v : Fin n) (e : Σ i : Fin n, Edge F N W (vertex i) (vertex v)),
      e ∈ incoming v)
    (nodup : ∀ v, (incoming v).Nodup) (s v : Fin n) :
    let _ := routeFintype F N W vertex ordered incoming covers nodup s v
    lookup (table (forestRows F N W vertex ordered score incoming) s.val n) v.val =
      ∑ p : Route F N W (vertex s) (vertex v), routeWeight F N W score p := by
  let _ := routeFintype F N W vertex ordered incoming covers nodup s v
  exact forest_table_correct F N W vertex ordered score incoming covers nodup s v

/-- FRS16. Strict positivity characterizes existence of an actual original route.
Completeness is needed; duplicate rows do not affect this existence test. -/
theorem forest_table_pos_iff_route
    (ordered : Monotone (fun i => height F (vertex i)))
    (score : ∀ ⦃s t⦄, Edge F N W s t → ℝ)
    (incoming : ForestIncoming F N W vertex)
    (covers : ∀ (v : Fin n) (e : Σ i : Fin n, Edge F N W (vertex i) (vertex v)),
      e ∈ incoming v) (s v : Fin n) :
    0 < lookup (table (forestRows F N W vertex ordered score incoming) s.val n) v.val ↔
      Nonempty (Route F N W (vertex s) (vertex v)) := by
  let _ : Quiver (Fin n) := forestQuiver F N W vertex
  unfold forestRows
  rw [typed_table_pos_iff_route _ _ _ _ _ covers]
  constructor
  · rintro ⟨p⟩
    exact ⟨restorePath F N W vertex p⟩
  · rintro ⟨p⟩
    exact ⟨(routeEquiv F N W vertex s v).symm p⟩

/-- FRS17. Exhaustive finite reindexing bounds every original route length
by its endpoint rank difference, without a uniform real height gap. -/
theorem forest_route_length_le
    (ordered : Monotone (fun i => height F (vertex i)))
    {s v : Fin n} (p : Route F N W (vertex s) (vertex v)) :
    s.val + @Quiver.Path.length (State V) (networkQuiver F N W) _ _ p ≤ v.val := by
  let _ : Quiver (Fin n) := forestQuiver F N W vertex
  obtain ⟨q, rfl⟩ := restorePath_surjective F N W vertex s v p
  rw [restorePath_length]
  exact path_length_le_rank (fun i => height F (vertex i))
    (forestHeightIncreasing F N W vertex) ordered q

/-- FRS18. Finite original states always admit a complete height-ordered
inventory; tied heights retain distinct states. This is mathematical existence,
not a bit-complexity claim for comparisons of arbitrary real root heights. -/
theorem forest_sorted_vertex_exists [Fintype (State V)] :
    ∃ enumeration : Fin (Fintype.card (State V)) ≃ State V,
      Monotone (fun i => height F (enumeration i)) :=
  FiniteHeightOrder.exists_monotone_enumeration (height F)

/-- FRS19. Every original route uses fewer edges than the finite state count. -/
theorem forest_route_length_lt
    (ordered : Monotone (fun i => height F (vertex i)))
    {s v : Fin n} (p : Route F N W (vertex s) (vertex v)) :
    @Quiver.Path.length (State V) (networkQuiver F N W) _ _ p < n := by
  have h := forest_route_length_le F N W vertex ordered p
  have hv := v.isLt
  omega

/-- FRS20. One sparse counted evaluation returns the exact full original-route
sum and performs precisely n + 2m scalar additions/multiplications, where m is
the number of actual incoming edge witnesses. This is an arithmetic-operation
count on supplied rows, not a bit-runtime or real-exponentiation cost bound. -/
theorem complete_forest_counted_correct
    (ordered : Monotone (fun i => height F (vertex i)))
    (score : ∀ ⦃s t⦄, Edge F N W s t → ℝ)
    (incoming : ForestIncoming F N W vertex)
    (covers : ∀ (v : Fin n) (e : Σ i : Fin n, Edge F N W (vertex i) (vertex v)),
      e ∈ incoming v)
    (nodup : ∀ v, (incoming v).Nodup) (s v : Fin n) :
    let _ := routeFintype F N W vertex ordered incoming covers nodup s v
    lookup (tableWithWork (forestRows F N W vertex ordered score incoming) s.val n).1 v.val =
        ∑ p : Route F N W (vertex s) (vertex v), routeWeight F N W score p ∧
      (tableWithWork (forestRows F N W vertex ordered score incoming) s.val n).2 =
        n + 2 * edgeCount (forestRows F N W vertex ordered score incoming) n := by
  let _ := routeFintype F N W vertex ordered incoming covers nodup s v
  rw [tableWithWork_eq]
  exact ⟨complete_forest_table_correct F N W vertex ordered score incoming covers nodup s v,
    arithmeticWork_eq _ _⟩

end GRWTSK.FieldTheoryAndPolynomials.PolynomialForestRouteSum
