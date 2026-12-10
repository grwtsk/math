# What a promised circuit decider would give the compiler

Authors — grwtsk contributors

A deterministic polynomial-time decider for promised circuit acceptance would give a deterministic estimate of **every** circuit's acceptance probability, with absolute error at most $15/128<1/8$, in three calls. The input circuit itself can have any acceptance probability. This characterizes the unrestricted estimation objective in the paired-path investigation. [grwtsk/math#1877](https://github.com/grwtsk/math/issues/1877)

## Three adaptive comparisons

Fix a finite universal gate set containing Hadamard and exact reversible Boolean computation, for example Hadamard, T, CNOT, X and Toffoli. The input specifies the gates, computational basis input and output wire. Write $p$ for the probability that this wire reads one. Suppose a single deterministic algorithm $D$ returns a bit in polynomial time on all circuit descriptions and is correct on every circuit with acceptance probability at most $1/3$ or at least $2/3$. A fixed polynomial clock also suffices if time and correctness were initially guaranteed only on the promise. Run the machine to its clock and return an arbitrary bit on timeout.

Let $t$ be a dyadic threshold in $[0,1]$. Construct one trial whose probability of acceptance is

$$
q=\tfrac12 p+\tfrac12(1-t).
$$

Run the input circuit on its specified basis input. On separate registers prepare a fair selector and a uniform $d$-bit integer $r$ with Hadamards, choosing $d$ so that $2^d(1-t)$ is integral. Use reversible Boolean gates to write a fresh bit. For selector zero, copy the circuit's output bit. For selector one, use the comparison $r<2^d(1-t)$. Retain the selector and the other registers. Summing the Born probabilities on orthogonal selector and coin values gives the displayed mixture. This construction runs the original circuit unconditionally and also covers $t=0,1$.

Construct 1,025 disjoint trials and compute the majority of their output bits reversibly. Measurement of the individual trial bits would give independent Bernoulli variables of mean $q$, since their joint input and computation are products. Reversible majority followed by measurement gives the same distribution on the majority bit. If $|p-t|\ge 1/16$, then $|q-1/2|\ge 1/32$. The sample mean has variance at most $1/(4\cdot1025)$. By Chebyshev's inequality the probability of a majority on the wrong side is at most $256/1025<1/3$. Thus the description submitted to $D$ meets its promise whenever the threshold is sufficiently far from $p$.

Start with $[a,b]=[0,1]$. Query $D$ on the majority circuit at $t=(a+b)/2$. On a yes answer replace $a$ by $t-1/16$. On a no answer replace $b$ by $t+1/16$. If $p\le t-1/16$ the decider must answer no. If $p\ge t+1/16$ it must answer yes. Either allowed answer keeps $p$ inside the interval. In particular, no promise membership test is needed before making a query.

The width update is $w\mapsto w/2+1/16$, so the three widths are $9/16,11/32,15/64$. Each interval nests in its predecessor because the starting width of each update exceeds $1/8$. The final midpoint therefore has absolute error at most $15/128$. All queried thresholds have denominator dividing 64. The construction uses a constant number of copies and exact gates per input gate up to polynomial encoding overhead, and the three calls are to the same fixed machine. The classical estimator constructs descriptions and reads $D$'s bits. The quantum coins occur only in the described circuits. The argument applies with unbounded circuit width as the input size grows.

Blanc, Docter, Strassle and Tan give the randomized promise-class version of this threshold-estimation argument as folklore. Their Claim 10.2 treats variable accuracy and confidence. The calculation here fixes the accuracy, supplies an exact circuit wrapper and accounts for every possible answer in the indifference band. [Blanc et al., arXiv:2608.19158v1, Claim 10.2](https://arxiv.org/pdf/2608.19158v1#page=41)

## Two queries in the threshold model

Suppose the only information about an unknown real $p\in[0,1]$ comes from binary threshold queries. At each node the deterministic algorithm fixes $t$ and some $\delta>0$. An answer must be no at $p\le t-\delta$ and yes at $p\ge t+\delta$. Either answer is available in between. Each consistent transcript is possible on a relatively open subset of $[0,1]$, the intersection of the strict inequalities $p>t-\delta$ for its yes answers and $p<t+\delta$ for its no answers. If identical queries must receive the same reply, discard inconsistent transcripts.

Consider the five points $0,1/4,1/2,3/4,1$. A leaf with fixed output and error at most $1/8$ cannot contain two points farther apart than $1/4$. If it contained adjacent points, its output would have to be their midpoint. At least one of the two points is interior to $[0,1]$. Relative openness supplies another possible input just beyond that endpoint where the error exceeds $1/8$. Each leaf thus covers at most one of the five points. A depth-two tree has only four leaves. Three queries are necessary in this threshold model. A circuit algorithm can also inspect its input description.

## Total languages and promises

Conversely, a deterministic $1/8$ estimator decides promised circuit acceptance by thresholding its estimate at $1/2$. The largest possible no estimate is $11/24$, and the smallest possible yes estimate is $13/24$. Promised circuit acceptance is complete for PromiseBQP. For each input, generate the deciding circuit in polynomial time, hardwire the input and select its decision bit. In the other direction the quantum machine executes the supplied circuit. Finite gate sets can be fixed throughout. Hence the universal estimator is equivalent to **PromiseP = PromiseBQP** and suffices for **P = BQP** on total languages. [Watrous, sections III–IV](https://arxiv.org/html/0804.3401#S4) · [Janzing and Wocjan, section 2](https://theoryofcomputing.org/articles/v003a004/v003a004.pdf#page=4)

The total-language target has different quantifiers. For each polynomial-time uniform quantum family that gives a bounded-error answer on **every** input, there must be a deterministic polynomial-time decider for its language. The decider can depend on the family. In Anthropic's pinned Lean definitions this is the missing inclusion `Crypto.Complexity.TM2.BQP ⊆ Crypto.Complexity.TM2.P`. The reverse inclusion follows by deterministic and coin-toss simulations. [Circuit and uniformity definitions](https://github.com/anthropics/formal-math/blob/44431b0b294e191241f480adc840c811fda1f44e/lattices/ConsistencyDefs/Circuits.lean#L83-L92) · [Deterministic bit-machine definition](https://github.com/anthropics/formal-math/blob/44431b0b294e191241f480adc840c811fda1f44e/lattices/ConsistencyDefs/Turing.lean#L20-L35) · [Machine equivalences and inclusions](https://github.com/anthropics/formal-math/blob/44431b0b294e191241f480adc840c811fda1f44e/lattices/proof/CryptoConsistency/Theorems/Classes.lean#L34-L94)

Miloschewsky, Podder and Rudolph construct an oracle relative to which P and BQP agree on total languages but there is a PromiseBQP problem outside even PromiseP with polynomial advice. Their theorem rules out a relativizing argument that language equality alone supplies the general promised decider. A separation of ordinary P and BQP still requires a language with quantum bounded-error success on every input and a lower bound against all deterministic polynomial-time machines. [arXiv:2609.07945v1, Theorem 4.6](https://arxiv.org/html/2609.07945v1#S4)

## Lean statement and evidence

The companion source defines the executable rational midpoint algorithm and proves `GRWTSK.QuantumComputation.PromiseBisection.estimateThree_error`. It takes a real probability in the unit interval and a rational-threshold decision function satisfying the two one-sided error implications. The proof checks all three adaptive thresholds stay in the unit interval. The constant yes function at $p=1$ and the constant no function at $p=0$ attain the stated error for this estimator. [Lean source](PromiseBisection.lean)

The Lean hypothesis ranges over all rational thresholds in $[0,1]$. To implement that interface, use $t'=\lfloor256t\rfloor/256$ for the selector comparison. If $|p-t|\ge1/16$, then $|q-1/2|\ge15/512$ in the required direction, giving error at most $65536/(1025\cdot225)<1/3$. All seven thresholds reachable in the three calls already lie on this grid. This extension therefore gives the same calls while supplying the full threshold interface.

Lean 4.34.1 checked the interval theorem with warnings as errors against Mathlib revision `d13f23b723b8a846827a245b89c10fc7d3f11612`. A fresh replay of the module and its imports with the native Lean kernel passed. The Lean source SHA-256 is `ba9b0d99ef18d81ad2de3fdce718cf851c1b713218de3c5c83b6ea6045a20528`. The theorem's transitive axioms are `propext`, `Classical.choice` and `Quot.sound`. The circuit construction, amplification, complexity-class implications and decision-tree lower bound are mathematical arguments in this note. The existence of the postulated deterministic polynomial-time detector remains open. Independent external review is pending.
