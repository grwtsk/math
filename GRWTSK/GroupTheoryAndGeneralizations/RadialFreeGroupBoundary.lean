import GRWTSK.GroupTheoryAndGeneralizations.RadialBoundaryScale
import Mathlib.Topology.Perfect
import Mathlib.Topology.Connected.TotallyDisconnected
import Mathlib.Data.Fintype.Card
import Mathlib.Tactic

/-!
# Reduced-word boundary for a finite free-group alphabet

Authors: grwtsk contributors

The concrete alphabet in Section 8 of
`radial_differentiation_across_dimensions.pdf` (7 December 2026) is modeled by
`Fin q × Bool`; inversion changes the sign bit. The boundary consists of actual
infinite words with no adjacent inverse pair. Its topological and finite
branching properties are proved from this model. No identification with a
separately defined abstract Gromov boundary or free-group action is assumed.
-/

namespace GRWTSK.Radial.FreeGroupBoundary

noncomputable section

open GRWTSK.RadialDifferentiation.BoundaryScale
open Set Filter
open scoped Topology

abbrev Letter (q : ℕ) := Fin q × Bool

def inverseLetter {q : ℕ} (a : Letter q) : Letter q := (a.1, !a.2)

def boundary (q : ℕ) : Set (ℕ → Letter q) := reducedWords inverseLetter

theorem inverseLetter_involutive {q : ℕ} (a : Letter q) :
    inverseLetter (inverseLetter a) = a := by
  rcases a with ⟨a, b⟩
  cases b <;> rfl

theorem inverseLetter_ne_self {q : ℕ} (a : Letter q) : inverseLetter a ≠ a := by
  intro h
  exact Bool.not_ne_self a.2 (congrArg Prod.snd h)

theorem card_letter (q : ℕ) : Fintype.card (Letter q) = 2 * q := by
  simp [Letter, Nat.mul_comm]

/-- Exactly one letter is excluded after a given letter. -/
theorem card_allowed_successors {q : ℕ} (a : Letter q) :
    Fintype.card {b : Letter q // b ≠ inverseLetter a} = 2 * q - 1 := by
  simp [Fintype.card_subtype_compl, Nat.mul_comm]

theorem exists_letter_avoiding_two {q : ℕ} (hq : 2 ≤ q) (a b : Letter q) :
    ∃ c : Letter q, c ≠ a ∧ c ≠ b := by
  have hpair : ({a, b} : Finset (Letter q)).card ≤ 2 := by
    by_cases hab : a = b <;> simp [hab]
  have hcard : ({a, b} : Finset (Letter q)).card < (Finset.univ : Finset (Letter q)).card := by
    rw [Finset.card_univ, card_letter]
    omega
  obtain ⟨c, _, hc⟩ := Finset.exists_mem_notMem_of_card_lt_card hcard
  refine ⟨c, ?_⟩
  simpa using hc

theorem constant_mem_boundary {q : ℕ} (a : Letter q) :
    (fun _ : ℕ => a) ∈ boundary q := by
  intro n
  exact Ne.symm (inverseLetter_ne_self a)

theorem boundary_nonempty {q : ℕ} (hq : 1 ≤ q) : (boundary q).Nonempty := by
  exact ⟨fun _ => (⟨0, by omega⟩, false), constant_mem_boundary _⟩

theorem isClosed_boundary (q : ℕ) : IsClosed (boundary q) :=
  isClosed_reducedWords inverseLetter

theorem isCompact_boundary (q : ℕ) : IsCompact (boundary q) :=
  (isClosed_boundary q).isCompact

theorem isTotallyDisconnected_boundary (q : ℕ) : IsTotallyDisconnected (boundary q) :=
  isTotallyDisconnected_of_totallyDisconnectedSpace _

/-- Keep the first `N+1` letters and then repeat an allowed new letter forever. -/
def replaceTail {q : ℕ} (x : ℕ → Letter q) (N : ℕ) (b : Letter q) (n : ℕ) : Letter q :=
  if n ≤ N then x n else b

theorem replaceTail_mem_boundary {q : ℕ} {x : ℕ → Letter q} (hx : x ∈ boundary q)
    (N : ℕ) (b : Letter q) (hb : b ≠ inverseLetter (x N)) :
    replaceTail x N b ∈ boundary q := by
  intro n
  rcases lt_trichotomy n N with hn | rfl | hn
  · simpa [replaceTail, show n ≤ N by omega, show n + 1 ≤ N by omega] using hx n
  · simpa [replaceTail] using hb
  · simpa [replaceTail, show ¬n ≤ N by omega, show ¬n + 1 ≤ N by omega]
      using Ne.symm (inverseLetter_ne_self b)

theorem replaceTail_mem_cylinder {q : ℕ} (x : ℕ → Letter q) (N : ℕ) (b : Letter q) :
    replaceTail x N b ∈ PiNat.cylinder x N := by
  intro n hn
  simp [replaceTail, show n ≤ N by omega]

theorem exists_distinct_boundary_in_cylinder {q : ℕ} (hq : 2 ≤ q)
    {x : ℕ → Letter q} (hx : x ∈ boundary q) (N : ℕ) :
    ∃ y ∈ boundary q, y ∈ PiNat.cylinder x N ∧ y ≠ x := by
  obtain ⟨b, hb, hdiff⟩ := exists_letter_avoiding_two hq (inverseLetter (x N)) (x (N + 1))
  refine ⟨replaceTail x N b, replaceTail_mem_boundary hx N b hb,
    replaceTail_mem_cylinder x N b, ?_⟩
  intro heq
  apply hdiff
  have h := congrFun heq (N + 1)
  simpa [replaceTail] using h

theorem perfect_boundary {q : ℕ} (hq : 2 ≤ q) : Perfect (boundary q) := by
  refine ⟨isClosed_boundary q, ?_⟩
  rw [preperfect_iff_nhds]
  intro x hx U hU
  obtain ⟨V, ⟨a, N, rfl⟩, hxV, hVU⟩ :=
    (PiNat.isTopologicalBasis_cylinders (fun _ : ℕ => Letter q)).mem_nhds_iff.mp hU
  obtain ⟨y, hy, hyc, hne⟩ := exists_distinct_boundary_in_cylinder hq hx N
  have hya : y ∈ PiNat.cylinder a N := by
    intro n hn
    exact (hyc n hn).trans (hxV n hn)
  exact ⟨y, ⟨hVU hya, hy⟩, hne⟩

theorem boundary_cantor_properties {q : ℕ} (hq : 2 ≤ q) :
    (boundary q).Nonempty ∧ IsCompact (boundary q) ∧ Perfect (boundary q) ∧
      IsTotallyDisconnected (boundary q) :=
  ⟨boundary_nonempty (by omega), isCompact_boundary q, perfect_boundary hq,
    isTotallyDisconnected_boundary q⟩

/-- A finite list of legal successive choices after a specified letter. -/
def Continuation (q : ℕ) : Letter q → ℕ → Type
  | _, 0 => PUnit
  | a, n + 1 => Σ b : {b : Letter q // b ≠ inverseLetter a}, Continuation q b.1 n

instance continuationFintype (q : ℕ) (a : Letter q) (n : ℕ) :
    Fintype (Continuation q a n) := by
  induction n generalizing a with
  | zero => dsimp [Continuation]; infer_instance
  | succ n ih =>
    dsimp [Continuation]
    letI (b : {b : Letter q // b ≠ inverseLetter a}) : Fintype (Continuation q b.1 n) := ih b.1
    infer_instance

theorem card_continuation (q : ℕ) (a : Letter q) (n : ℕ) :
    Fintype.card (Continuation q a n) = (2 * q - 1) ^ n := by
  induction n generalizing a with
  | zero => simp [Continuation]
  | succ n ih =>
    change Fintype.card (Σ b : {b : Letter q // b ≠ inverseLetter a},
      Continuation q b.1 n) = _
    rw [Fintype.card_sigma]
    simp_rw [ih]
    simp [pow_succ, Nat.mul_comm]

/-- Empty prefix, or an initial letter followed by actual legal continuation data. -/
def Prefix (q : ℕ) : ℕ → Type
  | 0 => PUnit
  | n + 1 => Σ a : Letter q, Continuation q a n

instance prefixFintype (q n : ℕ) : Fintype (Prefix q n) := by
  cases n <;> dsimp [Prefix] <;> infer_instance

theorem card_prefix_zero (q : ℕ) : Fintype.card (Prefix q 0) = 1 := by
  simp [Prefix]

theorem card_prefix_succ (q n : ℕ) :
    Fintype.card (Prefix q (n + 1)) = 2 * q * (2 * q - 1) ^ n := by
  change Fintype.card (Σ a : Letter q, Continuation q a n) = _
  rw [Fintype.card_sigma]
  simp [card_continuation, Nat.mul_comm]

end

end GRWTSK.Radial.FreeGroupBoundary
