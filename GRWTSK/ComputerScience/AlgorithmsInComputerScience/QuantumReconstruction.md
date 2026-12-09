# Finite reconstruction: source correspondence and scope

Local attribution: grwtsk contributors.

This record accompanies the local consequences formalized from the project
conversation. The entry point is [QuantumReconstruction.lean](QuantumReconstruction.lean).
The coordinating record is [issue 1867](https://github.com/grwtsk/math/issues/1867).
The source was developed against repository revision
`fee3cf9fe6867a99118549e114f5a0938c092404`, Lean **4.34.1**, and Mathlib
**`d13f23b723b8a846827a245b89c10fc7d3f11612`**.

These are local finite results and explicit conditional implications. This
change does not admit an external paper as a completed paper-to-Lean
formalization. In particular, the provider-associated geometric, operator,
counting, and Diophantine claims discussed in the conversation have not been
introduced as axioms. Mathematical novelty and independent human review are
`NOT_RUN`.

## 1. A functional Boolean compiler with exact counting

[FunctionalCNF.lean](QuantumReconstruction/FunctionalCNF.lean) defines literals,
clauses, finite Boolean programs, actual Tseitin clauses for AND, OR and XOR,
and execution by fresh-variable updates. A program beginning with `n` free
variables allocates one new variable per gate. Its well-formedness condition
requires every gate input to lie in the previously allocated prefix.

The proof checks all Boolean inputs for each gate. Induction over the program
then proves both existence and uniqueness of the entire auxiliary assignment.
Later writes preserve earlier values. Consequently execution and restriction
to the free input prefix are inverse operations on satisfying assignments.
This constructs the actual correspondence rather than assuming a compiler
correctness interface.

[CompilerBounds.lean](QuantumReconstruction/CompilerBounds.lean) turns that
correspondence into an equivalence and proves

\[
\#\operatorname{Solutions}(P,n)=2^n.
\]

It also constructs the equivalence after appending an actual CNF filter:
the count is exactly the number of inputs whose unique execution satisfies
that filter. Distinct inputs remain distinct even if their gate outputs agree.
The consumer is a subsequent counting reduction with no auxiliary-witness
multiplicity.

The formal assignment domain is **all declared variables**
`Fin (n + program.length)`. Three export obligations remain explicit:

- A filter must use only declared variables, or the export must reproduce the
  formal padding by `false` outside this range.
- A solver must count the declared universe, including unused inputs. An
  occurrence-only representation must retain omitted variables, for example
  using the proved `retainVariable` tautologies. With one free input and an
  empty program the formal count is two, whereas an occurrence-only empty
  formula can be counted as one.
- The compiled program clauses have width at most three; an appended filter
  needs its own width bound before calling the combined formula a 3-CNF.

The resource section proves arithmetic bounds for the specified budgets

\[
V=6h+10t+2c+11,\qquad M=16h+36t+8c+2q+41.
\]

For `m = h + t + c` and `q ≤ 2m + 1`, these imply
`V ≤ 10m + 11` and `M ≤ 40m + 43 ≤ 50m + 50`.
These formulas are an accounting specification. The source does not yet
construct the complete H/T/CNOT paired-path translator or identify its actual
emitted resources with these formulas. Nor does it import an external fast
counting algorithm or establish a running-time theorem for such an algorithm.

## 2. An executable comparison from quadratic probability data

[QuadraticProbability.lean](QuantumReconstruction/QuadraticProbability.lean)
assumes `D > 0` and the four explicit bounds saying that

\[
p=(a+b\sqrt2)/D,\qquad p^-=(a-b\sqrt2)/D
\]

both belong to `[0,1]`. Adding and subtracting the cleared numerator
inequalities gives

\[
0\le a\le D,\qquad |b|\sqrt2\le D/2,
\qquad |b|\le D/(2\sqrt2)\le D/2.
\]

The fixed rational enclosure `11/8 ≤ √2 ≤ 3/2`, with its endpoints reversed
when `b < 0`, gives a numerator interval of exact width `|b|/8`, hence a
normalized interval of width at most `1/16`.

For integer coefficients and `D = 2^h`, `dyadicLower`, `dyadicUpper` and
`dyadicDecision` are computable rational/Boolean definitions. The proofs
connect those definitions to the real interval and show that the decision
returns false for `p ≤ 1/3` and true for `p ≥ 2/3`.

The mathematical consumer is a promise decision **once the exact coefficients
and both embedding bounds have been obtained**. The source does not compute
the coefficients from a circuit, prove the circuit/Galois-unitarity comparison,
or charge the cost of obtaining them. A constant-width final enclosure does
not make the preceding reconstruction efficient.

## 3. Finite residual propagation and contraction accounting

[ResidualReconstruction.lean](QuantumReconstruction/ResidualReconstruction.lean)
proves, in a pseudometric space, that nonexpansive updates give

\[
d(\widetilde x_m,x_m)
\le d(\widetilde x_0,x_0)+\sum_{i<m}\varepsilon_i.
\]

The proof applies the triangle inequality at each update and then uses
nonexpansiveness to propagate the preceding error. It also specializes to
isometries and equal initial states. For `δ > 0`, an identity update with
reconstruction `mδ` has accumulated error `mδ`, so the finite-horizon result alone cannot
give an unbounded-time error bound.

For a nonexpansive measurement map `M`, both final states in the unit ball
about `o`, and observation `d(Mx,Mo)^2`, reverse triangle inequality and
`|a²-b²|=|a-b|(a+b)` give observation error at most twice state error. The
unit-ball hypotheses are supplied explicitly. They do not follow from a
small residual: for `δ > 0` on the real line, the observations at `1` and `1+δ` differ
by `2δ+δ²`, which exceeds `2δ`.

With equal initial states and residual sum at most `1/64`, the resulting
observation error is at most `1/32`. A radius-`1/32` interval has width
`1/16`, and a threshold at `1/2` separates the usual `1/3` and `2/3`
promises. A separate theorem retains final numerical evaluation error; it
must be included in the total error budget. The global Lipschitz-observation
variant has a stronger hypothesis than the bounded-state measurement result.

For supplied natural counts `a+b=r+2c` and `a,b,r ≤ w`, the source proves

\[
2(a+b-c)\le3w,\qquad
4^{a+b-c}\le2^{3w},\qquad
\sum_{i<s}4^{a_i+b_i-c_i}\le s\,2^{3w}.
\]

These are numerical assignment bounds for a supplied schedule. The source
does not construct index sets, a tensor network, or a schedule satisfying
those equations. It does not bound coefficient precision. Polynomial-time
consequences additionally need polynomial schedule length, logarithmic width,
and controlled arithmetic costs.

## 4. Explicit finite inversion and acyclic transfer

[FiniteNilpotentTransfer.lean](../../LinearAndMultilinearAlgebraMatrixTheory/BasicLinearAlgebra/FiniteNilpotentTransfer.lean)
works in a possibly noncommutative unital ring. It defines

\[
Q_N(k)=\sum_{j=0}^{N-1}(-k)^j
\]

and proves both exact remainders

\[
(1+k)Q_N(k)=Q_N(k)(1+k)=1-(-k)^N.
\]

Thus `k^N=0` supplies a two-sided finite inverse; any two valid truncation
bounds give the same inverse. The underlying telescoping identities are
Mathlib's `mul_neg_geom_sum` and `geom_sum_mul_neg` in
[Algebra/Ring/GeomSum.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Ring/GeomSum.lean).
Upstream authorship and licensing remain with Mathlib.

Given `d²=0`, `(d+δ)²=0`, `dh+hd=1`, and `(δh)^N=0`, put
`D=d+δ`, `S=1+δh`, and `Q=Q_N(δh)`. The calculation

\[
DS=Sd,\qquad QD=dQ
\]

implies

\[
D(hQ)+(hQ)D=(Dh+hd)Q=SQ=1.
\]

No assumption `h²=0` is used or claimed. The source proves a contraction,
not a normalized square-zero homotopy. The nilpotence bound `N` is an input
with a proof; it is not inferred from geometry, finite arity or encoding size.

[SplitContraction.lean](../../LinearAndMultilinearAlgebraMatrixTheory/BasicLinearAlgebra/SplitContraction.lean)
handles genuinely different modules `C` and `E`. With typed maps
`I : C → E`, `P : E → C`, the identities

\[
eI=Id,\qquad dP=Pe,\qquad IP=\mathrm{id}_E
\]

transport the supplied source contraction to `IhP`. The source separately
proves the target differential squares to zero and explicitly fills every
target cycle `x` by `IhP(x)`. The split identity is on the target; replacing
it by `PI=id_C` would not justify this direction of transfer.

These results apply to an explicitly contracted acyclic piece. The ordinary
chain complex of a homotopy four-sphere has surviving degree-zero and
degree-four homology. A transfer onto that nonzero model requires the larger
perturbation theorem with `dh+hd=1-ip`, together with the transferred small
differential and comparison maps. This change does not supply that theorem,
finite geometric bases, an actual seed, smooth-sensitive data, or coverage.

## 5. Prime-characteristic periods with supplied nilpotence

[UnipotentPeriod.lean](../../LinearAndMultilinearAlgebraMatrixTheory/BasicLinearAlgebra/UnipotentPeriod.lean)
proves in a ring of prime characteristic `p` that

\[
(u-1)^N=0,\quad N\le p^r
\quad\Longrightarrow\quad u^{p^r}=1.
\]

The proof first raises the nilpotence exponent and then uses the commuting
binomial identity for `u` and `1`; the ring itself need not be commutative.
The precise upstream identity is `sub_pow_char_pow_of_commute` in
[Algebra/CharP/Lemmas.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/CharP/Lemmas.lean).
Replacing `u` by `u^q` yields exponent `q*p^r`. That equality also allows
`q=0`; a strictly positive period requires `q>0`.

The characteristic-two specialization gives exponent `1024` from supplied
nilpotence exponent `1022`. This is an annihilating period, not a claimed
minimal period. Products retain a common period only under the stated
commutation hypothesis. Two transvections over the field with two elements
can each have order two while their product has order three.

The result does not extend unchanged to integers or higher prime-power
characteristic `p^s` with `s > 1`. An integral upper triangular unipotent matrix can have
infinite order. No geometric faithfulness or geometric seed relation is
deduced from a modular period.

## 6. A precise obstruction to full linear compression

[FiniteResponseRank.lean](../../LinearAndMultilinearAlgebraMatrixTheory/BasicLinearAlgebra/FiniteResponseRank.lean)
constructs synthesis and readout maps

\[
F(a)=\sum_i a_i v_i,\qquad G(v)=(\ell_j(v))_j.
\]

Under exact Kronecker-delta responses `ℓ_j(v_i)=δ_ij`, it proves `GF=id`.
Therefore `F` is injective and, for a finite-dimensional common space,
`card ι ≤ finrank V`. Taking `ι = Fin (2^n)` gives `2^n ≤ finrank V`.
The dimension step uses `LinearMap.finrank_le_finrank_of_injective` at the
pinned Mathlib revision.

The consumer is an exact representation preserving the entire specified
linear response family. This gives no lower bound for nonlinear encodings,
adaptive computations, approximate responses, or unrestricted algorithms.
In particular, it is not a separation of complexity classes.

## 7. An explicit conditional Mordell bound

[ConditionalMordellBound.lean](../../NumberTheory/ArithmeticAlgebraicGeometryDiophantineGeometry/ConditionalMordellBound.lean)
uses real coordinates `x,y`, a nonzero integer `k`, and `K ≥ 1`. In addition
to `y²=x³+k`, its exact arithmetic hypothesis is

\[
x^3>2|k|\quad\Longrightarrow\quad
x^{33}\le K^{11}x^{12}y^{12}|k|^{12}.
\]

This is the proposition `ClearedABCBound`; it is not an axiom or an asserted
abc theorem. A derivation from a primitive abc estimate, its radical bounds,
and a uniform effective choice of `K` remain separate obligations.

On the large branch, `x>0` and

\[
y^{12}\le(3/2)^6x^{18}=(729/64)x^{18}\le12x^{18}.
\]

Multiplication and cancellation of the strictly positive `x^30` gives
`x³ ≤ 12K^11|k|^12`. The small branch follows directly from its definition.
Integrality gives `|k|≥1`; the Mordell equation also bounds the negative
cubic tail. An elementary signed-real argument then yields

\[
x^2\le12K^{11}|k|^{12},\qquad
y^2\le13K^{11}|k|^{12},
\]

and the common bound with factor `25`. This treats all signs of `x` without
fractional real powers. It bounds coordinate sizes under the supplied
inequality; it does not find points, prove a polynomial-time search bound,
or connect those points to quantum acceptance probabilities.

## 8. Status of the wider conversation

| Requested connection | Status in this change |
| --- | --- |
| Actual finite Boolean reconstruction | Constructed and proved for well-formed straight-line programs |
| Complete H/T/CNOT circuit-to-counting reduction | Path semantics, translation, filter export and actual resource correspondence remain to be proved |
| Uniform efficient reconstruction of arbitrary BQP instances | Not established by the finite bounds; no `P = BQP` declaration |
| Geometric seed, finite chain coverage and global size bound | Not constructed; supplied algebraic hypotheses retain this obligation |
| Common torus-surgery presentations of smooth homotopy four-spheres | No new geometric existence theorem or presentation construction is asserted |
| Smooth-sensitive certificates and sampled cryptographic hardness | No smooth invariant, sampling theorem or hardness reduction is supplied |
| Smooth Schoenflies, homotopy-ball embeddings and surgery-monoid units | No classification or embedding theorem is asserted |
| Fractal/Mandelbrot limits or chip-order effects | No precise geometric/computational correspondence has been defined and proved |
| External abc, Mordell or bounded-operator results | Not imported as new axioms; only the displayed conditional arithmetic consequence is formalized |

Ordinary chain data, modular periods, a bounded coordinate string, and a
hardware evaluation order do not by themselves provide the missing smooth
invariant, geometric coverage, or average-case hardness reduction. Those are
separate mathematical constructions rather than consequences of successful
Lean elaboration.

## Verification scope

Exact source hashes, target-module elaboration, transitive axiom inspection,
and the observed kernel replay outcome are recorded in issue 1867. The
published sources contain complete proofs of their stated results and no
new axioms or placeholder proofs. The imported Mathlib results retain their
upstream provenance.

The whole repository was not built. The geometric and circuit bridges in the
table were not verified. A fresh replay uses the same Lean kernel and is not
an external proof checker; independent human mathematical review remains
`NOT_RUN`. Compilation, kernel replay, source correspondence, geometric
interpretation, computational cost and novelty are distinct claims.
