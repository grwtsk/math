# Verifying an elementary answer

Natalia sold 48 clips in April and half as many in May. In everyday English, *half* means one of two equal shares. In Lean the exact relationship for whole clips is `h + h = n`. With 48 clips, `Int.tdiv 48 2` gives 24, and `24 + 24 = 48`. With 49 clips, integer division still gives 24, but the two shares add to 48. A proof about exact halves needs the equality, or a premise that the original count is even. Find the same relationship when a problem speaks of two equal bundles of fiber, or doubles the smaller quantity instead of halving the larger one. [Cambridge Learner’s Dictionary](https://dictionary.cambridge.org/us/dictionary/learner-english/half?q=half_1)

| Familiar word | Meaning in Lean | Example | Just outside |
| --- | --- | --- | --- |
| Return | `GRWTSK.GradeSchool.evalIR ir = some n` | The last instruction returns register 5, which holds 72. | A return that names an undefined register yields `none`. |
| Measure | `GRWTSK.GradeSchool.readout qasm = some bits` | Starting at zero, flipping wires 3 and 6 gives 8 + 64 = 72. | Removing the flip at wire 3 gives 64. |
| Agree | `GRWTSK.GradeSchool.certified source key ir qasm = true` | The key, integer expression, LLVM return and encoded readout all give 72. | Changing the division instruction to multiplication changes the LLVM return to 144. |

The arithmetic profile checks signed 32-bit intermediates and rejects division by zero. The readout profile interprets X gates followed by a whole-register measurement on the zero basis state. For a negative answer it checks the residue modulo 2³². The per-program theorem covers the emitted strings under these definitions. The front end supplies the source expression, and the dataset supplies the reference answer. The output circuit prepares the numeric result. A proof of universal compiler correctness would need formal source semantics and a theorem for every supported input. [LLVM signed division](https://llvm.org/docs/LangRef.html#sdiv-instruction) · [Open Quantum Assembly Language](https://arxiv.org/abs/1707.03429)

The proofs use kernel reduction with the pinned Lean toolchain. They import the elementary checker and Lean's standard library. The negative fixtures each change one input of the same certificate. [Lean fixtures](CertifiedAnswers.lean) · [Frozen withheld programs](withheld.json)

The local Gemma model supplied the expressions for the two withheld stories. For the fabric story, its first proposal lacked a left operand. Gemma received that parser diagnostic and proposed the expression used by both checkpoints. The trainer's report measures the Rust proof policy conditional on those fixed expressions. Round eight proved the egg revenue in three attempts and reached Lean's heartbeat limit on the fabric proof. Round nine proved both on its first attempt. The baseline and updated policy had the same available tactics. [Gemma proposals](proposals.json) · [Proof attempts](attempts.json) · [Accepted held-out proofs](Withheld.lean)

The accepted elementary candidates used the standard Lean axioms `propext`, `Quot.sound`, and `Classical.choice`. Fresh kernel replay also checked the two named fixture modules. These elementary results leave the universal deterministic polynomial-time decider for bounded-error quantum languages open.

A separate live run sent only the egg-sales question to Gemma. It proposed `16 3 - 4 - 2 *`. The Rust trainer returned the exact Lean source accepted by the kernel. A further live run on the house-profit question (test/3) exhausted its three requests. One response was truncated, one expression subtracted the sale price from the total cost, and one lacked an operand. This question was outside the two frozen proof-policy probes. [Live egg-sales proof](LiveEggSales.lean)
