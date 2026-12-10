# Quantum Galois probability bridge

Local attribution: grwtsk contributors.

Coordinating record: [issue 1881](https://github.com/grwtsk/math/issues/1881).
Consumer: [issue 1867](https://github.com/grwtsk/math/issues/1867).
Development base: f322911e08944e62429083a0710f7da0c32aabb0.
Lean 4.34.1; Mathlib d13f23b723b8a846827a245b89c10fc7d3f11612.

## Result and exact scope

Let C be a finite valid H/T/CNOT circuit on n qubits, x a computational-basis
input, and S a set of computational-basis outputs. Let h count the individual
Hadamard gates. The maintained source constructs integers a and b and proves

\[
 p_+(C,x,S)=\frac{a+b\sqrt2}{2^h},\qquad
 p_-(C,x,S)=\frac{a-b\sqrt2}{2^h},\qquad
 0\le p_+\le1,\quad0\le p_-\le1.
\]

Here p+ is the ordinary Born probability of C. The second observation is
the Born probability of the same algebraic circuit evaluated under the
embedding that fixes i and negates sqrt(2). It is not an assumed bound on an
uninterpreted coefficient tuple.

The theorem **GRWTSK.QuantumReconstruction.GaloisBridge.quantum_galois_bridge**
in [QuantumGaloisBridge.lean](QuantumGaloisBridge.lean) retains both actual
complex observations and supplies the exact
**GRWTSK.QuantumReconstruction.ProbabilityPairBounds** structure from
[QuadraticProbability.lean](QuadraticProbability.lean).

The theorem **GRWTSK.QuantumReconstruction.GaloisBridge.Compiler.bridge**
in [QuantumCompilerGalois.lean](QuantumCompilerGalois.lean) specializes this
result to the repository's existing QuantumPathCompiler.Circuit and Valid
predicate. The adapter preserves the original input, every gate operand, gate
order, true readout event, and QuantumPathCompiler.hCount.

No coefficient-existence assumption, probability-bound assumption, abstract
unitarity assumption, or unproved circuit/numerator comparison remains in
these bridge theorems. The valid-wire hypothesis of the existing circuit
representation remains necessary and explicit.

## 1. The algebraic object and its Galois action

Put \(\omega=(1+i)/\sqrt2\). Its fourth power is -1. Use the integral basis

\[
 1,\omega,\omega^2,\omega^3.
\]

An integer quadruple z=(u,v,w,x) represents

\[
 \alpha(z)=u+v\omega+w\omega^2+x\omega^3.
\]

The module [CyclotomicCoordinates.lean](CyclotomicCoordinates.lean) defines
addition, subtraction, multiplication reduced by X^4+1, multiplication by
omega, and the two conjugations directly on these coordinates. It does not
assume a probability interpretation for a coordinate vector.

For either real root r of \(r^2=2\), evaluation is

\[
 \operatorname{ev}_r(z)
 =\left(u+\frac{(v-x)r}{2}\right)
   +i\left(w+\frac{(v+x)r}{2}\right).
\]

Its exact squared norm is

\[
 |\operatorname{ev}_r(z)|^2=A(z)+B(z)r,
\]
\[
 A(z)=u^2+v^2+w^2+x^2,\qquad
 B(z)=uv+vw+wx-ux.
\]

The proof expands the real and imaginary squares and uses \(r^2=2\).
In particular, this establishes nonnegativity for both choices of r as
actual complex squared norms.

The coordinate involution

\[
 \sigma(u,v,w,x)=(u,-v,w,-x)
\]

preserves zero, one, addition, subtraction and multiplication; it squares to
the identity, fixes A, negates B, and satisfies

\[
 \operatorname{ev}_r(\sigma z)=\operatorname{ev}_{-r}(z).
\]

Complex conjugation is

\[
 (u,v,w,x)^\dagger=(u,-x,-w,-v).
\]

The source proves its evaluation law and
\(\sigma(z^\dagger)=\sigma(z)^\dagger\). These statements concern the specified
cyclotomic arithmetic. They do not postulate a conjugation-commuting
automorphism of all complex numbers.

At the phase level,

\[
 \omega(-r)=-\omega(r)=\omega(r)^5,\qquad
 \omega(r)^2=i,\quad\omega(r)^4=-1.
\]

Thus the usual field description on \(\mathbb Q(\omega)\) gives

\[
 \sigma(H)=-H,\qquad
 \sigma(T)=\operatorname{diag}(1,-\omega)=T^5=ZT,\qquad
 \sigma(\mathrm{CNOT})=\mathrm{CNOT}.
\]

The upper-left entry of T stays one. Replacing T by -T would be incorrect.

## 2. Actual circuit semantics and exact numerator construction

[CyclotomicCircuit.lean](CyclotomicCircuit.lean) uses the basis
\( \{0,1\}^{\operatorname{Fin} n} \), including the singleton empty-string
basis when n=0. Every wire is a Fin n. The CNOT constructor also requires
distinct control and target wires.

An integral state assigns one quadruple z_y to each basis string y. The
initial state assigns (1,0,0,0) to the supplied input and zero elsewhere.
The updates are:

1. H on a wire replaces each output-zero/output-one numerator pair
   \((\alpha,\beta)\) by \((\alpha+\beta,\alpha-\beta)\).
2. T multiplies the numerator by omega exactly on strings whose target bit is
   true. Its coordinate update is \((u,v,w,x)\mapsto(-x,u,v,w)\).
3. CNOT permutes the strings by the usual controlled bit flip.

Only H increases the common denominator exponent. Gate lists execute from
left to right.

The module separately defines complex H/T/CNOT amplitude operations.
For a root r, the decoded amplitude after h Hadamards is

\[
 \psi_r(y)=\frac{\operatorname{ev}_r(z_y)}{r^h}.
\]

The theorem **GaloisBridge.decoded_step** compares each integral update with
its corresponding complex gate. **GaloisBridge.run_decoded_from_basis**
proves by induction that the decoded complete integer computation equals
the separately defined complex circuit computation.

The H comparison uses addition/subtraction followed by division by r.
The T comparison uses evaluation of the coordinate phase rotation.
The CNOT comparison uses exactly the same permutation, whose inverse is
itself. This proves correspondence of the actual source observations.

Using r^h, rather than a fixed positive denominator in both embeddings,
retains the correct Galois amplitude. At r=-sqrt(2) the denominator has an
additional sign \((-1)^h\); this sign disappears from squared norms.

## 3. Constructed normalization in both embeddings

For either integer quadratic form F=A or F=B, direct expansion gives

\[
 F(\alpha+\beta)+F(\alpha-\beta)=2(F(\alpha)+F(\beta)).
\]

The T rotation preserves A and B separately, and the CNOT permutation
preserves each complete sum. Therefore each H doubles the complete sums,
and the other gates leave them unchanged. The initial sums are one and zero.

Consequently **GaloisBridge.totals_run** proves

\[
 \sum_y A(z_y)=2^h,\qquad\sum_y B(z_y)=0.
\]

The Hadamard proof pairs each basis string with the string obtained by
flipping its target bit. This is a proved involution. Summing the pair identity
and cancelling the common factor of two yields the claimed update.

No positivity hypothesis is used to establish these integer identities.
They supply normalization at either root:

\[
 \sum_y|\psi_r(y)|^2
 =\frac{\sum_yA(z_y)+r\sum_yB(z_y)}{2^h}=1.
\]

## 4. Born readout and the return to issue 1867

For the accepting finite set S define the executable integer sums

\[
 a=\sum_{y\in S}A(z_y),\qquad b=\sum_{y\in S}B(z_y).
\]

[GaloisProbability.lean](GaloisProbability.lean) proves that the actual
Born readout is

\[
 \sum_{y\in S}|\psi_r(y)|^2=\frac{a+br}{2^h}.
\]

Each summand is nonnegative. The complete sum is one, so the sum over S lies
between zero and one. Taking both roots yields all four fields of
ProbabilityPairBounds. The circuit theorem supplies the normalization
identities proved in Section 3; users do not have to provide them.

The existing results of issue 1867 now apply to this constructed circuit
value. In particular,

\[
 0\le a\le 2^h,\qquad
 |b|\sqrt2\le\frac{2^h}{2}.
\]

With the fixed rational enclosure \(11/8\le\sqrt2\le3/2\), choose the
endpoints in increasing order according to the sign of b. Their width is

\[
 \frac{|b|}{8\cdot2^h}\le\frac1{16}.
\]

**GaloisBridge.circuit_interval_certificate** proves that the actual complex
Born probability lies in these rational endpoints.
**GaloisBridge.circuitDecision_of_low** and
**GaloisBridge.circuitDecision_of_high** prove correctness of the executable
rational comparison under the respective \(p\le1/3\) and \(p\ge2/3\) promises.
The Compiler namespace exposes the corresponding results for the original
circuit representation.

This closes the specified quantum/Galois probability obligation in #1867.

## 5. A separate analytical route and hostile checks

The field-level argument gives a useful check on the coordinate proof.
The automorphism of \(\mathbb Q(\omega)\) that maps omega to -omega commutes
with complex conjugation. Applying it entrywise to \(U^\dagger U=I\) gives

\[
 \sigma(U)^\dagger\sigma(U)=I.
\]

The computational-basis input and its accepting projector have rational
entries, so they are fixed. Hence

\[
 \sigma(p)=\sum_{y\in S}|\sigma(U)_{yx}|^2\in[0,1].
\]

This is an alternative analytic organization of the same cyclotomic
structure. The Lean development directly proves the coordinate arithmetic
and gate semantics; it does not package a general abstract field automorphism
or a theorem about all unitary matrices. Both arguments share the exact
cyclotomic gate entries and rational input/readout assumptions.

Several invalid shortcuts are excluded:

- A positive scalar does not automatically have positive Galois conjugates.
  The number sqrt(2)-1 lies in (0,1), whereas its other real conjugate is
  -sqrt(2)-1. Circuit normalization is substantive.
- Same-wire CNOT would erase a bit under the XOR rule. The distinctness
  condition prevents this nonunitary operation.
- Accepting outcomes form a set, so no repeated outcome is counted twice.
- A postselected probability includes an additional outcome-dependent
  normalization. No postselection theorem is claimed.
- Arbitrary gate coefficients or arbitrary external input states need their
  own algebraic and normalization comparison.
- The chosen h is a valid common exponent. It is not asserted to be the
  smallest possible denominator exponent.

The source includes the sign-sensitive H–T–H example, starting at zero and
accepting zero:

\[
 h=2,\quad a=2,\quad b=1,\quad
 p_+=\frac{2+\sqrt2}{4},\quad
 p_-=\frac{2-\sqrt2}{4}.
\]

The coefficients, both actual complex probabilities, and the true decision
are proved. The two probabilities differ, so this example also detects the
incorrect replacement of T by a mere global minus sign.

## 6. Computational boundary

The coefficient construction is finite and executable integer arithmetic.
It supplies the values that the old comparison theorem required as inputs.
It does not provide a uniform polynomial-time algorithm.

The maintained evaluator is function-valued and is not memoized. Literal
evaluation may repeat recursive work after Hadamard gates. No bound such as
O(m times 2^n) is attributed to this implementation. A separately materialized
state-vector algorithm could be analyzed under an explicit representation
and cost model; that algorithm and its cost theorem are not provided here.

No equality between emitted CNF solution counts and these constructed
coefficients is proved by this change. The adapter attaches the bridge to
the existing circuit syntax and its intended readout, not to the emitted
formula semantics. The outstanding exact path/counting correspondence and
any efficient contraction or reconstruction theorem remain separate work.
No P=BQP declaration or new complexity-class inclusion is asserted.

## 7. Source correspondence and attribution

These cyclotomic identities have established primary sources. The addition
is a source-bound closure of the repository's missing bridge, with an explicit
finite evaluator and consumer. No novelty of the underlying arithmetic is
claimed.

1. Brett Giles and Peter Selinger, *Exact synthesis of multiqubit Clifford+T
   circuits*, arXiv:1212.0506v3, 2 April 2013; Physical Review A 87, 032332.
   [Author-hosted primary PDF](https://www.mathstat.dal.ca/~selinger/papers/nqubit.pdf).
   The retrieved PDF identifies that edition in its header.

   - Section 3.1, equation (2): complex conjugation in the integral omega basis.
     Local definitions/theorems: **CyclotomicInt.conjugate** and
     **CyclotomicInt.eval_conjugate**.
   - Section 3.1, equation (3): squared norm A+B sqrt(2).
     Local definitions/theorem: **CyclotomicInt.rationalPart**,
     **CyclotomicInt.radicalPart**, and **CyclotomicInt.normSq_eval**.
     The paper orders coefficients from omega^3 down to one; the local
     coordinate order is the reverse. The local theorem treats both roots r.
   - Section 3.2, Definition 3: the common sqrt(2)-denominator exponent.
     This supplies terminology; **GaloisBridge.run_decoded_from_basis**
     independently proves that the actual H count is a valid exponent for
     this gate list. Minimality is not imported.

2. Peter Selinger, *Efficient Clifford+T approximation of single-qubit
   operators*, arXiv:1212.6253v2, 29 July 2014.
   [Primary PDF](https://arxiv.org/pdf/1212.6253).
   The retrieved PDF identifies that edition in its header.

   - Section 3.2, Definition 2, equations (8)–(9): square-root conjugation.
     Local definitions/theorems: **CyclotomicInt.sigma**,
     **CyclotomicInt.sigma_sigma**, **CyclotomicInt.eval_sigma**,
     **CyclotomicInt.radicalPart_sigma**, and
     **CyclotomicInt.sigma_conjugate**.
   - The local arithmetic preservation theorems **CyclotomicInt.sigma_add**,
     **CyclotomicInt.sigma_sub**, and **CyclotomicInt.sigma_mul** verify the
     coordinate formulas directly. **CyclotomicInt.eval_mul** supplies the
     concrete complex interpretation.
   - Section 9, printed page 14, explicitly uses unitarity of the conjugated
     operator. This supports the alternative analytical route in Section 5.
     No single-qubit approximation, prime-distribution, synthesis-runtime,
     or T-count theorem from that paper is asserted here.

All CyclotomicInt declaration names above have prefix
**GRWTSK.QuantumReconstruction.GaloisBridge.**
All shorter GaloisBridge names have prefix
**GRWTSK.QuantumReconstruction.**

The remaining circuit induction, accepting-set sum arguments, and adapter
are local elementary consequences with complete proofs described above.
The exact consumers from issue 1867 are
**GRWTSK.QuantumReconstruction.dyadic_interval_certificate**,
**GRWTSK.QuantumReconstruction.dyadicDecision_of_low**, and
**GRWTSK.QuantumReconstruction.dyadicDecision_of_high**.
Their unchanged source blob is 519c0d864c09952cfec5550ad9a4ada4f75f3d87.

The unchanged existing-circuit source is QuantumPathCompiler.lean,
blob 02ae187297fafbe98d42443af00f63f1f0752c64, at the development base above.
The mathematical authoring and proof debugging used AI assistance.
A separate agent reviewed the actual formulas, semantic definitions,
normalization, readout, and consumer integration. This is not independent
human mathematical review.

## 8. Verification scope

Exact source hashes and publication identities are recorded in
[issue 1881](https://github.com/grwtsk/math/issues/1881).

- Lean elaboration of all five new theorem modules: PASS.
- Targeted Lean kernel replay for each new theorem module: PASS.
- Transitive axiom inspection of every explicit new declaration: PASS;
  only propext, Classical.choice, and Quot.sound.
- No placeholder proof, added axiom, unsafe declaration, or native_decide
  occurs in the new sources.
- The unchanged local imports FunctionalCNF, CompilerBounds,
  QuadraticProbability and QuantumPathCompiler also elaborate under the
  pinned dependencies.
- Full-repository build: NOT_RUN.
- Full fresh replay of the complete imported Mathlib closure: NOT_RUN.
- Independent external proof checker: NOT_RUN.
- Independent human review: NOT_RUN.
- A novelty assessment of the exact local theorem: NOT_RUN.

Targeted replay rechecks each selected module's declarations against its
imported environment. It is distinct from a fresh replay of the whole
dependency closure and uses Lean's own kernel. Elaboration, kernel replay,
source/object comparison, runtime complexity, and novelty are separate
claims.

