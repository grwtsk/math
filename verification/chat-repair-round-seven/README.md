# Round seven

Given a proof `h : p` and a rule `f : p → q`, applying the rule gives `f h : q`. Lean's right disjunction constructor turns that into `Or.inr (f h) : r ∨ q`. The same proof works for any proposition `r`. If the rule is absent, knowing `p` alone does not suffice: take `p` true and both `q` and `r` false.

The LM Studio update example used `False` as the other alternative. The original target used an arbitrary proposition. The fresh two-step probe required first applying one implication and then another. Its fixture was pinned before the update. Both checkpoints used the expanded tactic vocabulary during the fresh-family comparison.

The native self-hosted circuit compiler separately emitted the reversible one-bit equality circuit. Measuring wire 2 with a zero ancilla accepts precisely the inputs 00 and 11. This finite compiler check is independent of the Lean disjunction proof.
