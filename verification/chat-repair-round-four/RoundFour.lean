set_option autoImplicit false

example (p q r : Prop) (f : p → q) (g : q → r) : p → r := by
  intros
  solve_by_elim (maxDepth := 4) [Eq.trans, Nat.le_trans]

example (x y : Int) (a : x < y) (b : y ≤ x) : False := by
  omega

example (p q r : Prop) (h : p ∧ (q ∧ r)) : q ∧ r := by
  exact h.2

example (p q r : Prop) (f : p → q) (g : q → r) (h : p) : r := by
  intros
  solve_by_elim (maxDepth := 4) [Eq.trans, Nat.le_trans]

example (a b c : Int) (h : a + c = b + c) : a = b := by
  omega

