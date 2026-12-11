# Round eight

A pair contains both parts. In Lean, given `h : p`, `f : p → q` and `g : p → r`, the constructor `And.intro (f h) (g h)` proves `q ∧ r`. Dropping either rule can make the conclusion false: for example, let `p` and `q` be true and `r` false when the second rule is absent.

The LM Studio episode presented the premise as an implication in the goal. The trainer introduced the premise, split the conjunction and searched for a proof of each part. The original target instead supplies the premise as a named hypothesis. A fresh transfer probe supplied two different premises. These fixtures were fixed before evaluating the updated checkpoint.

The native circuit compiler and exact acceptance analyzer independently checked the one-bit equality circuit, with wire 2 initialized to zero. It accepts the equal pairs 00 and 11.
