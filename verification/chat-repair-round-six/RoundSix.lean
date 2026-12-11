set_option autoImplicit false

example (a b : Int) : ¬ a = b ∨ a = b := by
  omega

example (x : Int) : x < 0 ∨ 0 ≤ x := by
  omega

example (a b : Bool) (h : a = b) : b = a := by
  intros
  solve_by_elim (maxDepth := 4) [Eq.trans, Nat.le_trans]

example (r : Nat → Nat → Prop) (x y z : Nat) (e : y = z) (h : r x y) : r x z := by
  cases e
  assumption

example (a b : Nat) : a = b ∨ ¬ a = b := by
  omega

example (a b c : Int) (h : a < b) : a + c < b + c := by
  omega

example (p q r : Prop) (h : p ∧ (q ∧ r)) : q ∧ r := by
  exact h.2

example (p q r : Prop) (f : p → q) (g : q → r) (h : p) : r := by
  intros
  solve_by_elim (maxDepth := 4) [Eq.trans, Nat.le_trans]

example (a b c : Int) (h : a + c = b + c) : a = b := by
  omega

example (p : Nat → Prop) (a b : Nat) (e : a = b) (h : p a) : p b := by
  cases e
  assumption

example (p q : Prop) (h : p) : q ∨ p := by
  first | exact Or.inl (by assumption) | exact Or.inr (by assumption)

example (x y : Int) (a : x < y) (b : y ≤ x) : False := by
  omega

