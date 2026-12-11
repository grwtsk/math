set_option autoImplicit false

example (p q r : Prop) (f : p → q) (g : p → r) : p → q ∧ r := by
  intros
  apply And.intro <;> solve_by_elim

example (a b c d : Prop) (h : a) (k : b) (f : a → c) (g : b → d) : c ∧ d := by
  intros
  apply And.intro <;> solve_by_elim

example (a b : Int) (h : a ≤ b) (k : b ≤ a) : a = b := by
  omega

example (a b c d : Prop) (f : a → b) (g : b → c) (h : a) : d ∨ c := by
  first | exact Or.inl (by solve_by_elim) | exact Or.inr (by solve_by_elim)

example (a b c : Prop) (f : a → b) (g : a → c) (h : a) : b ∧ c := by
  intros
  apply And.intro <;> solve_by_elim

example (a b c : Int) (h : a ≤ b) (k : b < c) : ¬ a = c := by
  omega

example (x : Int) : x < 0 ∨ 0 ≤ x := by
  omega

example (a b : Bool) (h : a = b) : b = a := by
  intros
  solve_by_elim (maxDepth := 4) [Eq.trans, Nat.le_trans]

example (p q r : Prop) (f : p → q) (h : p) : r ∨ q := by
  first | exact Or.inl (by solve_by_elim) | exact Or.inr (by solve_by_elim)

example (r : Nat → Nat → Prop) (x y z : Nat) (e : y = z) (h : r x y) : r x z := by
  cases e
  assumption

example (a b : Nat) : a = b ∨ ¬ a = b := by
  omega

example (a b c : Int) (h : a < b) : a + c < b + c := by
  omega

example (p : Nat → Prop) (a b : Nat) (e : a = b) (h : p a) : p b := by
  cases e
  assumption

example (p q : Prop) (h : p) : q ∨ p := by
  first | exact Or.inl (by assumption) | exact Or.inr (by assumption)

example (x y : Int) (a : x < y) (b : y ≤ x) : False := by
  omega

example (p q r : Prop) (h : p ∧ (q ∧ r)) : q ∧ r := by
  exact h.2

example (p q r : Prop) (f : p → q) (g : q → r) (h : p) : r := by
  intros
  solve_by_elim (maxDepth := 4) [Eq.trans, Nat.le_trans]

example (a b c : Int) (h : a + c = b + c) : a = b := by
  omega

