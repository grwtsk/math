/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Basic
import Lean.Elab.Tactic.Omega

/-!
# Constructive work bounds for finite binary channel forests

A pending record stores the number of binary decisions still required. Splitting
a positive-depth record produces two records of depth one less; closing a
zero-depth record removes it. The potential below counts all remaining split
and closure events, not just the current frontier size.

The executable scheduler and the arbitrary-context run relation have exact
finite work bounds. Separate amortized lemmas charge externally injected work
and lift a work bound to a cost bound under an explicit per-event cost premise.
No theorem here bounds circuit decomposition dimensions by a logarithm, models
the bit cost of a quantum-source compiler, or proves universal polynomial
coverage. See the adjacent `ChannelWork.md` for source scope and evidence.
-/

namespace GRWTSK.SynchronizedSignedTransfer.ChannelWork

/-- Number of split and closure events in a complete binary subtree of depth `d`. -/
def subtreeWork : ℕ → ℕ
  | 0 => 1
  | d + 1 => 2 * subtreeWork d + 1

@[simp] theorem subtreeWork_zero : subtreeWork 0 = 1 := rfl

@[simp] theorem subtreeWork_succ (d : ℕ) :
    subtreeWork (d + 1) = 2 * subtreeWork d + 1 := rfl

/-- Subtracting one from a power of two gives the complete subtree budget. -/
theorem subtreeWork_add_one (d : ℕ) :
    subtreeWork d + 1 = 2 ^ (d + 1) := by
  induction d with
  | zero => simp [subtreeWork]
  | succ d ih =>
      simp only [subtreeWork_succ, Nat.pow_succ] at *
      omega

theorem subtreeWork_eq (d : ℕ) :
    subtreeWork d = 2 ^ (d + 1) - 1 := by
  have h := subtreeWork_add_one d
  omega

theorem subtreeWork_pos (d : ℕ) : 0 < subtreeWork d := by
  cases d <;> simp [subtreeWork]

/-- Credit at prefix depth `k` of a binary conditioning tree of total depth `D`. -/
def prefixCredit (D k : ℕ) : ℕ := subtreeWork (D - k)

theorem prefixCredit_eq (D k : ℕ) :
    prefixCredit D k = 2 ^ (D - k + 1) - 1 :=
  subtreeWork_eq (D - k)

@[simp] theorem prefixCredit_leaf (D : ℕ) : prefixCredit D D = 1 := by
  simp [prefixCredit]

/-- A genuine split consumes exactly one credit. The strict depth premise matters. -/
theorem prefixCredit_split {D k : ℕ} (h : k < D) :
    prefixCredit D k = 2 * prefixCredit D (k + 1) + 1 := by
  have hd : D - k = (D - (k + 1)) + 1 := by omega
  simp only [prefixCredit, hd, subtreeWork_succ]

/-- A frontier records remaining binary depths. Zero is a numerical leaf. -/
abbrev Frontier := List ℕ

/-- Complete unresolved tree work; this can be exponentially larger than `xs.length`. -/
def frontierWork : Frontier → ℕ
  | [] => 0
  | d :: ds => subtreeWork d + frontierWork ds

/-- Number of terminal fibers represented by a frontier. -/
def frontierLeaves : Frontier → ℕ
  | [] => 0
  | d :: ds => 2 ^ d + frontierLeaves ds

@[simp] theorem frontierWork_nil : frontierWork [] = 0 := rfl

@[simp] theorem frontierWork_cons (d : ℕ) (ds : Frontier) :
    frontierWork (d :: ds) = subtreeWork d + frontierWork ds := rfl

@[simp] theorem frontierLeaves_nil : frontierLeaves [] = 0 := rfl

@[simp] theorem frontierLeaves_cons (d : ℕ) (ds : Frontier) :
    frontierLeaves (d :: ds) = 2 ^ d + frontierLeaves ds := rfl

@[simp] theorem frontierWork_append (xs ys : Frontier) :
    frontierWork (xs ++ ys) = frontierWork xs + frontierWork ys := by
  induction xs with
  | nil => simp
  | cons d ds ih => simp [ih, Nat.add_assoc]

@[simp] theorem frontierLeaves_append (xs ys : Frontier) :
    frontierLeaves (xs ++ ys) = frontierLeaves xs + frontierLeaves ys := by
  induction xs with
  | nil => simp
  | cons d ds ih => simp [ih, Nat.add_assoc]

theorem frontierWork_eq_zero_iff (xs : Frontier) :
    frontierWork xs = 0 ↔ xs = [] := by
  cases xs with
  | nil => simp
  | cons d ds =>
      have h := subtreeWork_pos d
      simp only [frontierWork_cons, List.cons_ne_nil, iff_false]
      omega

/-- Every complete forest has `2 * leaves - roots` tree events. -/
theorem frontierWork_add_length (xs : Frontier) :
    frontierWork xs + xs.length = 2 * frontierLeaves xs := by
  induction xs with
  | nil => simp
  | cons d ds ih =>
      have h := subtreeWork_add_one d
      simp only [frontierWork_cons, frontierLeaves_cons, List.length_cons]
      simp only [Nat.pow_succ] at h
      omega

theorem frontierWork_eq_twice_leaves_sub_length (xs : Frontier) :
    frontierWork xs = 2 * frontierLeaves xs - xs.length := by
  have h := frontierWork_add_length xs
  omega

/--
An arbitrary-context execution with separate expansion and numerical closure
counts. The relation permits any order of processing existing frontier records.
-/
inductive Run : Frontier → Frontier → ℕ → ℕ → Prop where
  | refl (xs : Frontier) : Run xs xs 0 0
  | split (left right : Frontier) (d : ℕ)
      {last : Frontier} {splits closes : ℕ} :
      Run (left ++ (d :: d :: right)) last splits closes →
      Run (left ++ ((d + 1) :: right)) last (splits + 1) closes
  | close (left right : Frontier)
      {last : Frontier} {splits closes : ℕ} :
      Run (left ++ right) last splits closes →
      Run (left ++ (0 :: right)) last splits (closes + 1)

/-- Three conservation laws account for work, terminal fibers, and live records. -/
theorem Run.accounting {first last : Frontier} {splits closes : ℕ}
    (h : Run first last splits closes) :
    frontierWork last + splits + closes = frontierWork first ∧
    frontierLeaves last + closes = frontierLeaves first ∧
    last.length + closes = first.length + splits := by
  induction h with
  | refl xs => simp
  | split left right d h ih =>
      rcases ih with ⟨hw, hl, hr⟩
      simp only [frontierWork_append, frontierWork_cons, frontierLeaves_append,
        frontierLeaves_cons, List.length_append, List.length_cons,
        subtreeWork_succ, Nat.pow_succ] at hw hl hr ⊢
      omega
  | close left right h ih =>
      rcases ih with ⟨hw, hl, hr⟩
      simp only [frontierWork_append, frontierWork_cons, frontierLeaves_append,
        frontierLeaves_cons, List.length_append, List.length_cons,
        subtreeWork_zero, Nat.pow_zero] at hw hl hr ⊢
      omega

theorem Run.work_accounting {first last : Frontier} {splits closes : ℕ}
    (h : Run first last splits closes) :
    frontierWork last + splits + closes = frontierWork first := h.accounting.1

theorem Run.leaf_accounting {first last : Frontier} {splits closes : ℕ}
    (h : Run first last splits closes) :
    frontierLeaves last + closes = frontierLeaves first := h.accounting.2.1

theorem Run.record_accounting {first last : Frontier} {splits closes : ℕ}
    (h : Run first last splits closes) :
    last.length + closes = first.length + splits := h.accounting.2.2

theorem Run.events_le_initial_work {first last : Frontier} {splits closes : ℕ}
    (h : Run first last splits closes) :
    splits + closes ≤ frontierWork first := by
  have hw := h.work_accounting
  omega

/-- Exact exhausted counts, valid for every scheduling order represented by `Run`. -/
theorem Run.exhausted_counts {first : Frontier} {splits closes : ℕ}
    (h : Run first [] splits closes) :
    closes = frontierLeaves first ∧
    splits + first.length = frontierLeaves first ∧
    splits + closes = frontierWork first := by
  have hw := h.work_accounting
  have hl := h.leaf_accounting
  have hr := h.record_accounting
  simp only [frontierWork_nil, frontierLeaves_nil, List.length_nil, Nat.zero_add] at *
  omega

theorem Run.exhausted_splits {first : Frontier} {splits closes : ℕ}
    (h : Run first [] splits closes) :
    splits = frontierLeaves first - first.length := by
  have hc := h.exhausted_counts
  omega

/-- Roots plus all children ever created equal the initial complete work budget. -/
theorem Run.exhausted_created_records {first : Frontier} {splits closes : ℕ}
    (h : Run first [] splits closes) :
    first.length + 2 * splits = frontierWork first := by
  have hc := h.exhausted_counts
  omega

/-- One executable depth-first event; the empty frontier remains empty. -/
def advance : Frontier → Frontier
  | [] => []
  | 0 :: ds => ds
  | (d + 1) :: ds => d :: d :: ds

/-- Execute at most `fuel` tree events. Extra fuel after exhaustion creates no tree events. -/
def execute : ℕ → Frontier → Frontier
  | 0, xs => xs
  | fuel + 1, xs => execute fuel (advance xs)

@[simp] theorem execute_nil (fuel : ℕ) : execute fuel [] = [] := by
  induction fuel with
  | zero => rfl
  | succ fuel ih => simpa [execute, advance] using ih

theorem frontierWork_advance (xs : Frontier) :
    frontierWork (advance xs) = frontierWork xs - 1 := by
  cases xs with
  | nil => simp [advance]
  | cons d ds =>
      cases d with
      | zero => simp [advance]
      | succ d =>
          simp only [advance, frontierWork_cons, subtreeWork_succ]
          omega

/-- Exact unresolved work after any fuel amount, including fuel beyond exhaustion. -/
theorem frontierWork_execute (fuel : ℕ) (xs : Frontier) :
    frontierWork (execute fuel xs) = frontierWork xs - fuel := by
  induction fuel generalizing xs with
  | zero => simp [execute]
  | succ fuel ih =>
      simp only [execute, ih, frontierWork_advance]
      omega

/-- The scheduler exhausts precisely when its fuel covers the source-derived credit. -/
theorem execute_eq_nil_iff (fuel : ℕ) (xs : Frontier) :
    execute fuel xs = [] ↔ frontierWork xs ≤ fuel := by
  rw [← frontierWork_eq_zero_iff, frontierWork_execute]
  omega

@[simp] theorem execute_initial_work (xs : Frontier) :
    execute (frontierWork xs) xs = [] :=
  (execute_eq_nil_iff _ _).2 (Nat.le_refl _)

/-- Every scheduler prefix before exhaustion has an actual counted run. -/
theorem execute_has_run (fuel : ℕ) (xs : Frontier)
    (hbudget : fuel ≤ frontierWork xs) :
    ∃ splits closes, Run xs (execute fuel xs) splits closes ∧ splits + closes = fuel := by
  induction fuel generalizing xs with
  | zero => exact ⟨0, 0, Run.refl xs, rfl⟩
  | succ fuel ih =>
      cases xs with
      | nil => simp at hbudget
      | cons d ds =>
          cases d with
          | zero =>
              have hb : fuel ≤ frontierWork ds := by
                simp only [frontierWork_cons, subtreeWork_zero] at hbudget
                omega
              obtain ⟨splits, closes, hrun, hcount⟩ := ih ds hb
              refine ⟨splits, closes + 1, ?_, ?_⟩
              · simpa [execute, advance] using (Run.close [] ds hrun)
              · omega
          | succ d =>
              have hb : fuel ≤ frontierWork (d :: d :: ds) := by
                simp only [frontierWork_cons, subtreeWork_succ] at hbudget ⊢
                omega
              obtain ⟨splits, closes, hrun, hcount⟩ := ih (d :: d :: ds) hb
              refine ⟨splits + 1, closes, ?_, ?_⟩
              · simpa [execute, advance] using (Run.split [] ds d hrun)
              · omega

/-- The explicit scheduler supplies an exhaustive run with the claimed exact counts. -/
theorem exists_exhaustive_run (xs : Frontier) :
    ∃ splits closes, Run xs [] splits closes ∧
      closes = frontierLeaves xs ∧
      splits + xs.length = frontierLeaves xs ∧
      splits + closes = frontierWork xs := by
  obtain ⟨splits, closes, hrun, hcount⟩ :=
    execute_has_run (frontierWork xs) xs (Nat.le_refl _)
  have hexhausted : Run xs [] splits closes := by simpa using hrun
  exact ⟨splits, closes, hexhausted, hexhausted.exhausted_counts⟩

/-- New pending roots contribute their complete future work, not merely their count. -/
theorem injected_frontier_work (left fresh right : Frontier) :
    frontierWork (left ++ fresh ++ right) =
      frontierWork (left ++ right) + frontierWork fresh := by
  simp only [frontierWork_append]
  omega

/-- Executable finite sum over indices `0, ..., n - 1`. -/
def prefixSum (f : ℕ → ℕ) : ℕ → ℕ
  | 0 => 0
  | n + 1 => prefixSum f n + f n

@[simp] theorem prefixSum_zero (f : ℕ → ℕ) : prefixSum f 0 = 0 := rfl

@[simp] theorem prefixSum_succ (f : ℕ → ℕ) (n : ℕ) :
    prefixSum f (n + 1) = prefixSum f n + f n := rfl

/--
Amortized accounting with explicit injected credit. The premise must cover every
charged event; the theorem does not infer such a premise from physical analogies.
-/
theorem amortized_ledger
    (potential work injection : ℕ → ℕ)
    (hstep : ∀ t, potential (t + 1) + work t ≤ potential t + injection t)
    (n : ℕ) :
    potential n + prefixSum work n ≤ potential 0 + prefixSum injection n := by
  induction n with
  | zero => simp
  | succ n ih =>
      have h := hstep n
      simp only [prefixSum_succ]
      omega

theorem total_work_le_initial_add_injections
    (potential work injection : ℕ → ℕ)
    (hstep : ∀ t, potential (t + 1) + work t ≤ potential t + injection t)
    (n : ℕ) :
    prefixSum work n ≤ potential 0 + prefixSum injection n := by
  have h := amortized_ledger potential work injection hstep n
  omega

/-- An iteration bound needs positive charged work at every iteration. -/
theorem iterations_le_work (work : ℕ → ℕ) (n : ℕ)
    (hprogress : ∀ t, t < n → 1 ≤ work t) :
    n ≤ prefixSum work n := by
  induction n with
  | zero => simp
  | succ n ih =>
      have hp : ∀ t, t < n → 1 ≤ work t := by
        intro t ht
        exact hprogress t (by omega)
      have hi := ih hp
      have hn := hprogress n (by omega)
      simp only [prefixSum_succ]
      omega

theorem iterations_le_initial_add_injections
    (potential work injection : ℕ → ℕ)
    (hstep : ∀ t, potential (t + 1) + work t ≤ potential t + injection t)
    (n : ℕ) (hprogress : ∀ t, t < n → 1 ≤ work t) :
    n ≤ potential 0 + prefixSum injection n :=
  Nat.le_trans (iterations_le_work work n hprogress)
    (total_work_le_initial_add_injections potential work injection hstep n)

/-- Cost lifting requires an explicit bound on every event's complete cost. -/
theorem prefix_cost_le (cost work : ℕ → ℕ) (unitCost n : ℕ)
    (hcost : ∀ t, t < n → cost t ≤ unitCost * work t) :
    prefixSum cost n ≤ unitCost * prefixSum work n := by
  induction n with
  | zero => simp
  | succ n ih =>
      have hp : ∀ t, t < n → cost t ≤ unitCost * work t := by
        intro t ht
        exact hcost t (by omega)
      have hi := ih hp
      have hn := hcost n (by omega)
      simp only [prefixSum_succ, Nat.mul_add]
      omega

theorem total_cost_le_initial_add_injections
    (potential work injection cost : ℕ → ℕ) (unitCost n : ℕ)
    (hstep : ∀ t, potential (t + 1) + work t ≤ potential t + injection t)
    (hcost : ∀ t, t < n → cost t ≤ unitCost * work t) :
    prefixSum cost n ≤ unitCost * (potential 0 + prefixSum injection n) :=
  Nat.le_trans (prefix_cost_le cost work unitCost n hcost)
    (Nat.mul_le_mul_left unitCost
      (total_work_le_initial_add_injections potential work injection hstep n))

/--
A polynomial numerical envelope follows only from separately supplied polynomial
work and per-event cost bounds. This supplies no universal circuit coverage premise.
-/
theorem polynomial_cost_from_explicit_bounds
    (potential work injection cost : ℕ → ℕ) (unitCost n base a b : ℕ)
    (hstep : ∀ t, potential (t + 1) + work t ≤ potential t + injection t)
    (hcost : ∀ t, t < n → cost t ≤ unitCost * work t)
    (hbudget : potential 0 + prefixSum injection n ≤ base ^ a)
    (hunit : unitCost ≤ base ^ b) :
    prefixSum cost n ≤ base ^ (b + a) := by
  calc
    prefixSum cost n ≤ unitCost * (potential 0 + prefixSum injection n) :=
      total_cost_le_initial_add_injections potential work injection cost unitCost n hstep hcost
    _ ≤ base ^ b * base ^ a := Nat.mul_le_mul hunit hbudget
    _ = base ^ (b + a) := (Nat.pow_add _ _ _).symm

end GRWTSK.SynchronizedSignedTransfer.ChannelWork
