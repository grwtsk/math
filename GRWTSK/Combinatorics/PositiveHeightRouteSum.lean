/- 
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.PolynomialForestNetwork

/-!
# Sparse weighted route sums on a finite height-ordered network

Continuation of #1875. Rows retain one occurrence per incoming edge witness;
parallel edges are never deduplicated by their weight or endpoints.
The exponential expansion is a specification, not the evaluation algorithm.
The table uses each predecessor entry once per edge and one append per vertex.
Arithmetic operations are counted separately from representation/bit costs.

Source provenance, the complete analytic argument, and the exact observed
verification scope are recorded in PositiveHeightRouteSum.md.
-/

set_option autoImplicit false

namespace GRWTSK.Combinatorics.PositiveHeightRouteSum

open Quiver
open GRWTSK.Combinatorics.PositiveHeightTraversal

universe u w

/-- R1. Each row contains only strictly earlier source indices. Occurrences are
distinct even if their values agree. -/
abbrev Rows (R : Type u) := (v : Nat) → List (Fin v × R)

section Algebra

variable {R : Type u} [Semiring R]

/-- R2. The empty route contributes precisely at the chosen source. -/
def seed (s v : Nat) : R := if s = v then 1 else 0

/-- R3. Exponential reference expansion, indexed by the destination.
Each last-edge occurrence appends its weight on the right. -/
def routeWeights (rows : Rows R) (s v : Nat) : List R :=
  (if s = v then [1] else []) ++
    (rows v).flatMap (fun e =>
      (routeWeights rows s e.1.val).map (fun x => x * e.2))
termination_by v
decreasing_by exact e.1.isLt

/-- R4. A sparse row applied to previously computed values. -/
def rowValue {v : Nat} (f : Nat → R) : List (Fin v × R) → R
  | [] => 0
  | e :: es => f e.1.val * e.2 + rowValue f es

/-- R5. Right multiplication distributes over the reference list sum. -/
theorem sum_map_mul (xs : List R) (w : R) :
    (xs.map (fun x => x * w)).sum = xs.sum * w := by
  induction xs with
  | nil => simp
  | cons x xs ih => simp [ih, add_mul]

/-- R6. Sum the last-edge blocks without constructing their products. -/
theorem sum_expansion {v : Nat} (es : List (Fin v × R)) (f : Nat → List R) :
    (es.flatMap (fun e => (f e.1.val).map (fun x => x * e.2))).sum =
      rowValue (fun i => (f i).sum) es := by
  induction es with
  | nil => rfl
  | cons e es ih =>
    simp only [List.flatMap_cons, List.sum_append, sum_map_mul, rowValue, ih]

/-- R7. Exact final-edge recurrence. No assumptions on signs are needed. -/
theorem routeWeights_sum_step (rows : Rows R) (s v : Nat) :
    (routeWeights rows s v).sum =
      seed s v + rowValue (fun i => (routeWeights rows s i).sum) (rows v) := by
  conv_lhs => rw [routeWeights]
  rw [List.sum_append, sum_expansion]
  by_cases h : s = v <;> simp [seed, h]

/-- R8. A row depends only on entries with smaller indices. -/
theorem rowValue_congr {v : Nat} (es : List (Fin v × R)) (f g : Nat → R)
    (h : ∀ i, i < v → f i = g i) :
    rowValue f es = rowValue g es := by
  induction es with
  | nil => rfl
  | cons e es ih => simp only [rowValue, h e.1.val e.1.isLt, ih]

/-- R9. Safe table lookup; the correctness theorem never uses its default. -/
def lookup (a : Array R) (i : Nat) : R := (a[i]?).getD 0

/-- R10. Evaluate rows once each, appending one scalar to an array. -/
def table (rows : Rows R) (s : Nat) : Nat → Array R
  | 0 => #[]
  | k + 1 =>
    let a := table rows s k
    a.push (seed s k + rowValue (fun i => lookup a i) (rows k))

/-- R11. The table contains precisely the processed prefix. -/
theorem table_size (rows : Rows R) (s k : Nat) :
    (table rows s k).size = k := by
  induction k with
  | zero => rfl
  | succ k ih => simp [table, ih]

/-- R12. Sparse dynamic evaluation agrees with the explicit expansion. -/
theorem table_correct (rows : Rows R) (s k : Nat) :
    ∀ v, v < k → lookup (table rows s k) v = (routeWeights rows s v).sum := by
  induction k with
  | zero => intro v hv; omega
  | succ k ih =>
    intro v hv
    have hs : (table rows s k).size = k := table_size rows s k
    by_cases h : v = k
    · subst v
      have hnew : lookup (table rows s (k + 1)) k =
          seed s k + rowValue (fun i => lookup (table rows s k) i) (rows k) := by
        simp only [table, lookup, Array.getElem?_push, hs, ↓reduceIte, Option.getD_some]
      rw [hnew, routeWeights_sum_step]
      rw [rowValue_congr (rows k) _ _ ih]
    · have hlt : v < k := by omega
      calc
        lookup (table rows s (k + 1)) v = lookup (table rows s k) v := by
          simp [table, lookup, Array.getElem?_push, hs, h]
        _ = (routeWeights rows s v).sum := ih v hlt

end Algebra

section Work

variable {R : Type u}

/-- R13. Number of incoming edge occurrences in the processed prefix. -/
def edgeCount (rows : Rows R) : Nat → Nat
  | 0 => 0
  | k + 1 => edgeCount rows k + (rows k).length

/-- R14. Arithmetic work: one seed addition per vertex, and one
multiplication and addition per edge occurrence. -/
def arithmeticWork (rows : Rows R) : Nat → Nat
  | 0 => 0
  | k + 1 => arithmeticWork rows k + (1 + 2 * (rows k).length)

/-- R15. Exact symbolic arithmetic count; not a machine-runtime theorem. -/
theorem arithmeticWork_eq (rows : Rows R) (k : Nat) :
    arithmeticWork rows k = k + 2 * edgeCount rows k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    simp only [arithmeticWork, edgeCount, ih]
    omega

end Work

section Positive

/-- R16. Every enumerated route occurrence has positive weight. -/
theorem routeWeights_pos (rows : Rows ℝ) (s : Nat)
    (hpos : ∀ v e, e ∈ rows v → 0 < e.2) :
    ∀ v x, x ∈ routeWeights rows s v → 0 < x := by
  intro v
  induction v using Nat.strong_induction_on with
  | h v ih =>
    intro x hx
    rw [routeWeights] at hx
    rcases List.mem_append.mp hx with hb | he
    · by_cases h : s = v
      · have hx1 : x = 1 := by simpa [h] using hb
        rw [hx1]
        exact zero_lt_one
      · simp [h] at hb
    · obtain ⟨e, hem, hm⟩ := List.mem_flatMap.mp he
      obtain ⟨y, hy, rfl⟩ := List.mem_map.mp hm
      exact mul_pos (ih e.1.val e.1.isLt y hy) (hpos v e hem)

/-- R17. A finite sum of nonnegative reals is nonnegative. -/
theorem list_sum_nonneg (xs : List ℝ) (h : ∀ x ∈ xs, 0 ≤ x) : 0 ≤ xs.sum := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    rw [List.sum_cons]
    exact add_nonneg (h x (by simp)) (ih (fun y hy => h y (by simp [hy])))

/-- R18. With positive summands the sum is positive exactly when nonempty. -/
theorem positive_sum_iff (xs : List ℝ) (h : ∀ x ∈ xs, 0 < x) :
    0 < xs.sum ↔ xs ≠ [] := by
  cases xs with
  | nil => simp
  | cons x xs =>
    have hx : 0 < x := h x (by simp)
    have ht : 0 ≤ xs.sum := list_sum_nonneg xs (fun y hy => (h y (by simp [hy])).le)
    constructor
    · intro _ hnil
      cases hnil
    · intro _
      exact add_pos_of_pos_of_nonneg hx ht

/-- R19. Positive traversal makes a positive evaluated residue equivalent
to existence of a route occurrence in the reference expansion. -/
theorem table_pos_iff (rows : Rows ℝ) (s k v : Nat) (hv : v < k)
    (hpos : ∀ v e, e ∈ rows v → 0 < e.2) :
    0 < lookup (table rows s k) v ↔ routeWeights rows s v ≠ [] := by
  rw [table_correct rows s k v hv]
  exact positive_sum_iff _ (routeWeights_pos rows s hpos v)

end Positive

section Typed

variable {n : Nat} [Quiver.{w} (Fin n)]

/-- R20. Sorting by height forces every admitted edge to advance in index. -/
theorem rank_lt (H : Fin n → ℝ) (hH : HeightIncreasing H) (ho : Monotone H)
    {i j : Fin n} (e : i ⟶ j) : i < j :=
  lt_of_not_ge (fun h => (not_lt_of_ge (ho h)) (hH e))

/-- R21. Incoming rows contain actual typed edge witnesses, not endpoint pairs. -/
abbrev Incoming (n : Nat) [Quiver.{w} (Fin n)] :=
  (v : Fin n) → List (Σ i : Fin n, i ⟶ v)

/-- R22. Encode each actual incoming witness separately. -/
noncomputable def encodeEdge (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) (score : EdgeScore (V := Fin n)) (v : Fin n)
    (e : Σ i : Fin n, i ⟶ v) : Fin v.val × ℝ :=
  (⟨e.1.val, rank_lt H hH ho e.2⟩, Real.exp (score e.2))

/-- R23. The finite network supplies the first n rows; all later rows are empty. -/
noncomputable def encodeRows (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) (score : EdgeScore (V := Fin n)) (incoming : Incoming n) :
    Rows ℝ := fun v =>
  if hv : v < n then (incoming ⟨v, hv⟩).map (encodeEdge H hH ho score ⟨v, hv⟩)
  else []

/-- R24. Encoding preserves the number of incoming witness occurrences. -/
theorem encodeRows_length (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) (score : EdgeScore (V := Fin n)) (incoming : Incoming n)
    (v : Fin n) :
    (encodeRows H hH ho score incoming v.val).length = (incoming v).length := by
  simp [encodeRows, v.isLt]

/-- R25. Every encoded edge has a strictly positive weight. -/
theorem encodeRows_pos (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) (score : EdgeScore (V := Fin n)) (incoming : Incoming n) :
    ∀ v e, e ∈ encodeRows H hH ho score incoming v → 0 < e.2 := by
  intro v e he
  by_cases hv : v < n
  · rw [encodeRows, dite_eq_left hv] at he
    obtain ⟨d, _, rfl⟩ := List.mem_map.mp he
    exact Real.exp_pos _
  · simp [encodeRows, hv] at he

/-- R26. The empty typed route exists precisely at the source. -/
def pathSeed (s v : Fin n) : List (Quiver.Path s v) :=
  if h : s = v then by subst v; exact [Quiver.Path.nil] else []

/-- R27. Reference enumeration of actual typed paths by their last edge. -/
def typedPaths (H : Fin n → ℝ) (hH : HeightIncreasing H) (ho : Monotone H)
    (incoming : Incoming n) (s v : Fin n) : List (Quiver.Path s v) :=
  pathSeed s v ++ (incoming v).flatMap (fun e =>
    (typedPaths H hH ho incoming s e.1).map (fun p => p.cons e.2))
termination_by v.val
decreasing_by exact rank_lt H hH ho e.2

/-- R28. Every actual typed path is enumerated if the incoming lists cover
every admitted typed edge. Completeness is an explicit input obligation. -/
theorem typedPaths_complete (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) (incoming : Incoming n)
    (covers : ∀ (v : Fin n) (e : Σ i : Fin n, i ⟶ v), e ∈ incoming v)
    {s v : Fin n} (p : Quiver.Path s v) :
    p ∈ typedPaths H hH ho incoming s v := by
  induction p with
  | nil =>
    rw [typedPaths]
    exact List.mem_append.mpr (Or.inl (by simp [pathSeed]))
  | @cons i j p e ih =>
    rw [typedPaths]
    apply List.mem_append.mpr
    right
    exact List.mem_flatMap.mpr
      ⟨⟨i, e⟩, covers j ⟨i, e⟩, List.mem_map.mpr ⟨p, ih, rfl⟩⟩

/-- R29. Each typed empty path maps to the same scalar seed occurrence. -/
theorem pathSeed_weights (score : EdgeScore (V := Fin n)) (s v : Fin n) :
    (pathSeed s v).map (pathWeight score) =
      (if s.val = v.val then [1] else []) := by
  by_cases h : s = v
  · subst v
    simp [pathSeed]
  · have hn : s.val ≠ v.val := fun h' => h (Fin.ext h')
    simp [pathSeed, h, hn]

/-- R30. The reference scalar list equals the list of exact #1875 weights
of the actual typed paths, including order and multiplicity. -/
theorem typedPaths_weights (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) (score : EdgeScore (V := Fin n)) (incoming : Incoming n)
    (s v : Fin n) :
    (typedPaths H hH ho incoming s v).map (pathWeight score) =
      routeWeights (encodeRows H hH ho score incoming) s.val v.val := by
  have aux : ∀ k : Nat, ∀ j : Fin n, j.val = k →
      (typedPaths H hH ho incoming s j).map (pathWeight score) =
        routeWeights (encodeRows H hH ho score incoming) s.val j.val := by
    intro k
    induction k using Nat.strong_induction_on with
    | h k ih =>
      intro j hj
      rw [typedPaths, routeWeights, List.map_append, pathSeed_weights]
      congr 1
      rw [List.map_flatMap, encodeRows, dite_eq_left j.isLt, List.flatMap_map]
      apply congrArg (fun f : (Σ i : Fin n, i ⟶ j) → List ℝ => (incoming j).flatMap f)
      funext e
      have hlt : e.1.val < k := by
        rw [← hj]
        exact rank_lt H hH ho e.2
      simp only [encodeEdge]
      rw [List.map_map, ← ih e.1.val hlt e.1 rfl, List.map_map]
      apply List.map_congr_left
      intro p _
      exact pathWeight_cons score p e.2
  exact aux v.val v rfl

/-- R31. The sparse table computes the exact weighted typed-path sum.
If each incoming witness occurs exactly once, the last-edge partition
counts each admitted path once. No such claim is made for duplicated input. -/
theorem typed_table_correct (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) (score : EdgeScore (V := Fin n)) (incoming : Incoming n)
    (s v : Fin n) :
    lookup (table (encodeRows H hH ho score incoming) s.val n) v.val =
      ((typedPaths H hH ho incoming s v).map (pathWeight score)).sum := by
  rw [table_correct _ _ _ _ v.isLt, typedPaths_weights]

/-- R32. Every route has length at most its endpoint index difference. -/
theorem path_length_le_rank (H : Fin n → ℝ) (hH : HeightIncreasing H)
    (ho : Monotone H) {s v : Fin n} (p : Quiver.Path s v) :
    s.val + p.length ≤ v.val := by
  induction p with
  | nil => simp
  | @cons i j p e ih =>
    have hlt : i.val < j.val := rank_lt H hH ho e
    simp only [Path.length_cons]
    omega

end Typed

section Forest

open GRWTSK.FieldTheoryAndPolynomials.PolynomialForestNetwork

variable {I : Type} {V : I → Type} {Kind : Type} {Boundary : Kind → Type}

/-- R33. Reindex a supplied finite inventory of polynomial-forest states
without discarding the actual edge/bridge witness type. -/
@[instance_reducible]
def forestQuiver (F : ForestData I V)
    (N : ExternalPortFibers.Interface (State V) Kind Boundary) (W : ExternalPortFibers.Wiring N)
    {n : Nat} (vertex : Fin n → State V) : Quiver (Fin n) where
  Hom i j := Edge F N W (vertex i) (vertex j)

/-- R34. The reindexed network inherits actual root-height increase. -/
theorem forestHeightIncreasing (F : ForestData I V)
    (N : ExternalPortFibers.Interface (State V) Kind Boundary) (W : ExternalPortFibers.Wiring N)
    {n : Nat} (vertex : Fin n → State V) :
    @HeightIncreasing (Fin n) (forestQuiver F N W vertex) (fun i => height F (vertex i)) :=
  fun _ _ e => edge_height F N W e

end Forest

section Diagnostic

/-- R35. Two parallel 0→1 witnesses of weights 2 and 3, a 1→2 witness
of weight 4 and a direct 0→2 witness of weight 7. -/
def exampleRows : Rows Nat
  | 0 => []
  | 1 => [(⟨0, by decide⟩, 2), (⟨0, by decide⟩, 3)]
  | 2 => [(⟨0, by decide⟩, 7), (⟨1, by decide⟩, 4)]
  | _ => []

/-- R36. The correct route sum is 7 + 2*4 + 3*4 = 27. -/
theorem example_sum : lookup (table exampleRows 0 3) 2 = 27 := by decide

/-- R37. Four incoming edge occurrences and three vertex seed additions. -/
theorem example_work : arithmeticWork exampleRows 3 = 11 := by decide

end Diagnostic

section CountedEvaluation

variable {R : Type u} [Semiring R]

/-- R38. Instrument the actual row evaluator with one multiplication and one
addition for each incoming occurrence. Counter arithmetic is outside this model. -/
def rowWithWork {v : Nat} (f : Nat → R) : List (Fin v × R) → R × Nat
  | [] => (0, 0)
  | e :: es =>
    let tail := rowWithWork f es
    (f e.1.val * e.2 + tail.1, tail.2 + 2)

/-- R39. Instrumentation preserves the row value and counts its scalar operations. -/
theorem rowWithWork_eq {v : Nat} (f : Nat → R) (es : List (Fin v × R)) :
    rowWithWork f es = (rowValue f es, 2 * es.length) := by
  induction es with
  | nil => rfl
  | cons e es ih =>
    simp only [rowWithWork, ih, rowValue, List.length_cons]
    congr 1

/-- R40. The sparse table with a scalar-operation counter attached to each row.
It calls neither reference route enumeration. -/
def tableWithWork (rows : Rows R) (s : Nat) : Nat → Array R × Nat
  | 0 => (#[], 0)
  | k + 1 =>
    let prior := tableWithWork rows s k
    let next := rowWithWork (fun i => lookup prior.1 i) (rows k)
    (prior.1.push (seed s k + next.1), prior.2 + next.2 + 1)

/-- R41. The counted implementation has the same output as the uninstrumented
algorithm and exactly the declared arithmetic cost. -/
theorem tableWithWork_eq (rows : Rows R) (s k : Nat) :
    tableWithWork rows s k = (table rows s k, arithmeticWork rows k) := by
  induction k with
  | zero => rfl
  | succ k ih =>
    simp only [tableWithWork, ih, rowWithWork_eq, table, arithmeticWork]
    congr 1
    omega

/-- R42. A single run computes every requested prefix entry and counts exactly
one scalar addition per vertex and two scalar operations per edge occurrence. -/
theorem tableWithWork_correct (rows : Rows R) (s k : Nat) :
    (∀ v, v < k → lookup (tableWithWork rows s k).1 v =
      (routeWeights rows s v).sum) ∧
    (tableWithWork rows s k).2 = k + 2 * edgeCount rows k := by
  rw [tableWithWork_eq]
  exact ⟨table_correct rows s k, arithmeticWork_eq rows k⟩

end CountedEvaluation

section EqualWeightDiagnostic

/-- R43. Equal encoded pairs remain two different incoming occurrences. -/
def equalWeightRows : Rows Nat
  | 0 => []
  | 1 => [(⟨0, by decide⟩, 2), (⟨0, by decide⟩, 2)]
  | _ => []

/-- R44. Both equal-weight occurrences contribute, and both are charged. -/
theorem equalWeight_sum_and_work :
    lookup (tableWithWork equalWeightRows 0 2).1 1 = 4 ∧
      (tableWithWork equalWeightRows 0 2).2 = 6 := by decide

end EqualWeightDiagnostic

end GRWTSK.Combinatorics.PositiveHeightRouteSum
