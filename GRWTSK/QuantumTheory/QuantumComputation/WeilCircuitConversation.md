# Weil positivity, controlled circuits, and geometric profiles

Authors: **grwtsk contributors**. Project direction and the originating human
research program: **R.A. Jacob Martone**. OpenAI ChatGPT assisted mathematical
derivation, implementation, source inspection, and audit. This attribution
separates project provenance from the independently published references below.

## Actual claim of this formalization

The checked finite results preserve the circuit source, its signed scalar,
whole-residual transport, exact product and block contractions, prospective
work accounting, and the fixed-width promised-decision argument. They also
formalize the complete Weil expression and the hypotheses needed to apply it.
They do **not** prove that Weil positivity supplies an efficient representation
and selector for every quantum circuit, or that arbitrary gates are smooth
transitions between exotic four-spheres.

The intended endpoint remains

\[
H_{\mathrm{Weil}}\Longrightarrow P=BQP.
\]

The missing implication is the effective, source-specific, universally
polynomial conversion. A statement assuming that conversion is not a proof
that positivity implies it. This record covers the mathematical content of the
research conversation, including unsuccessful proposals, rather than treating
every sentence or motivating analogy as a theorem.

The static checking entry point is
[WeilCircuitFormalization.lean](WeilCircuitFormalization.lean). Individual
declaration correspondence and verification scope are adjacent to each source.

## 1. Original source and sufficient scalar target

[CircuitSource.lean](CircuitSource.lean) fixes the identifier
`explicit-clifford-t-selected-qubit-v1`. A typed source includes the actual
computational-basis input, complete ordered addressed gate list, output qubit,
and selected bit. The grammar has `H,X,Y,Z,S,Sdg,T,Tdg,CNOT,CZ,SWAP`, accepting
both `Sdg/SDG` and `Tdg/TDG`. Distinct addresses for two-qubit gates are part of
validity. The original number of Hadamards is retained throughout.

The exact path interpreter branches only at Hadamards, with eighth-root phase
labels and the correct input-dependent signs. The doubled pairs are generated
from this source list, with endpoint equality and acceptance imposed before
counting. Counts are not supplied as computational inputs. The formal scalar is

\[
S_C=A_0-A_4+(A_1-A_3)\sqrt2=u_C+v_C\sqrt2,
\qquad p_C=S_C/2^h.
\]

Swap symmetry proves the required paired phase counts. The sector identity
`(zeta32^4)^j = zeta32^(4j)` preserves the oriented 32-sector convention; five
index bits do not bound the number of coefficient or boundary records.

[PathAmplitude.lean](PathAmplitude.lean) relates these source counts to complex
path amplitudes and finite Born pairing. Its scope remains distinct from a
separate matrix interpreter's unitary semantics and normalization proof.
[CircuitRegression.lean](CircuitRegression.lean) proves twenty concrete source
coefficient triples, including interference, returning bodies, inverse words,
nonzero inputs, selected-bit changes, and reversed CNOT addresses. The unchanged
Python dense reference agrees on all twenty inputs and certificate replays.

The sufficient universal target asks for one deterministic classical construction
and one sound verifier, exact rational endpoints and a bit certificate, with

\[
L_C\le S_C\le U_C,\quad U_C-L_C\le 2^h/16,\quad
T_{\mathcal A}+T_{\mathcal V}+|\pi_C|\le a(N+2)^K
\]

for fixed `a,K` and every complete source of bit length `N`. The width is always
`1/16` in probability units. Arbitrary precision is a stronger optional problem;
an exponentially fine counting-grid approximation cannot be substituted for
the fixed-width target.

[ScalarInterval.lean](ScalarInterval.lean) separates universal verifier
soundness, successful production, and a supplied polynomial cost inequality.
Its original function-and-cost interface is only semantic: arbitrary assigned
costs do not establish runtime.
[MachineIntervalContract.lean](MachineIntervalContract.lean) instead uses two
fixed finite Turing machines, actual bounded executions, a literal syntactic
source encoding, exact rational serialization, and bit-certificate length.
The producer writes the complete verifier envelope; the verifier produces both
acceptance and the decision bit within its actual run. Soundness covers all
accepting executions, including arbitrary purported certificates, and excludes
malformed envelopes. Decoder round-trip witnesses, a composed-machine transfer,
and the JSON/source-presentation refinement remain explicit obligations. No
arbitrary Lean function or user-assigned zero cost is treated as an algorithm.

## 2. The full arithmetic hypothesis

[CompleteWeilCircuitComparison.lean](../../NumberTheory/ZetaAndLFunctionsAnalyticTheory/CompleteWeilCircuitComparison.lean)
uses the precise space

\[
\mathcal T=C_c^\infty(\mathbb R;\mathbb C),\quad
f^*(t)=\overline{f(-t)},\quad
g=f*f^*,\quad G(z)=\int_{\mathbb R}g(t)e^{zt}\,dt.
\]

There is no common support bound in the standing hypothesis. Individual tests
have compact support. In these additive coordinates, the complete signed form is

\[
\begin{aligned}
Q_W(f)={}&G(1/2)+G(-1/2)\\
&-\sum_{p\ {\mathrm{prime}}}\sum_{m\ge1}
 (\log p)p^{-m/2}\,[g(m\log p)+g(-m\log p)]\\
&-(\log(4\pi)+\gamma)g(0)\\
&-\int_0^\infty
 \frac{[g(t)+g(-t)]e^{t/2}-2g(0)}{e^t-e^{-t}}\,dt.
\end{aligned}
\]

It is compared with the complete multiplicity-weighted sum
`sum_rho G(rho-1/2)` over the actual zeros of the entire completed zeta function.
The Lean definition uses the regularized completion and proves
`xi(0)=xi(1)=1/2`, so totalized pole expressions do not create false zeros.
Integrability, summability, transform identities, and the equality of the
spectral and signed formulas are fields of the **unconstructed**
`WeilAnalyticInput`. No default value of a nonsummable sum certifies positivity.

The standing hypothesis is exactly `HWeil A := forall f : Test, 0 <= A.value f`.
It is never a unit-cost oracle. The formalization assumes no additional
Dirichlet, automorphic, Selmer, or Frobenius-family positivity. Any use of such
a family would require its own identified theorem or additional assumption.

Actual proved analytic steps include autocorrelation support, the full prime
sum's vanishing below the `log 2` window, assembly of the short-window lower
bound under explicit integral estimates, and its numerical coefficient at
window `1/128`. Finite real-coordinate comparison and the dimension lower
bound for the sum functional are also proved. The remaining integral estimates,
complex bump construction, and all-dimensional logarithmic upper bound are
project analytic arguments whose full Lean formalizations remain open.

## 3. What the comparison does and does not compute

The recovered manuscript constructs a short-window map with informal bound

\[
\|z\|^2\le Q_W(J_Dz)\le
(25+4\lceil\log_2D\rceil)\|z\|^2.
\]

The finite-coordinate lemmas confirm the critical distinction: a lower energy
bound gives Cauchy--Schwarz control, but a sum readout with an upper energy
constant `Theta` still requires a constant at least `D/Theta`. The full doubled
path encoding can have `D=4^h`. Even an easy inverse word can therefore defeat
a claimed polynomial bound for that representation. This is not a running-time
lower bound for all algorithms.

A rank-one quotient whose only coordinate is the unknown answer has small
dimension but conceals the coefficient evaluator. A short symbolic expression
does not prove fast evaluation. Positivity of a Gram matrix also does not give
a uniform smallest-eigenvalue bound, polynomial stopping precision, controlled
fill-in, or cheap arithmetic.

Under full positivity, the manuscript's finite-span search argument uses strict
definiteness to obtain eventual success. Its analytic dependencies include the
Weil criterion, simple-zero density, and entire-transform uniqueness. Those
dependencies and the finite-search implementation are **not formalized here**.
Accepted lower-Gram certificates would be sound from their explicit inequalities;
eventual termination and polynomial coverage are separate claims.

## 4. Residue, returning bodies, and explicit repair

[ObservableResidue.lean](ObservableResidue.lean) proves the exact update

\[
\widehat x'=A\widehat x+d,\qquad r'=Ar-d,
\]

and distinguishes genuinely new defects from the transported whole residual.
Continuation-kernel lemmas make the readout family explicit; discarded data
must lie in the declared future kernel or carry a certified total readout tail.

The exact Hadamard echo is a hostile example: discarding off-diagonal coherence
from `|+><+|` produces residual `X/2`, which the known Hadamard suffix maps to
`Z/2`. Selected measurement error is `1/2`. A diagonal-derived energy is zero,
so a squared comparison requires tail at least `1/4`. This failure persists
under positivity of any form applied only to the retained diagonal data.
Retaining the coherence parameter repairs the family `(I+aX)/2` exactly.

[ProductObservable.lean](ProductObservable.lean) gives an executable complete
minor test at a specified nonzero pivot. Successful admission reconstructs all
entries. Complete product-of-sums identities preserve every signed coefficient
and the actual computational-basis readout. Generic replay preserves ordered
updates when each local semantic equality is supplied.

The block `ZI+YX` fails the one-site product test. For `m` independent copies,
the actual expanded support has exactly `2^m` nonzero entries. Keeping each
two-site block gives `16m` local table slots and an exact scalar contraction,
including arbitrary real global normalization. This is a proved representation
repair for that family, not a uniform bound on interacting boundary size.

The recovered product-observable implementation has a separate informal
`O((N+b+2)^8)` bit-cost argument and exact finite evidence. The Lean algebra
does not yet refine its parser, all local transfers, coefficient heights,
serialization, and runtime. The portfolio's recorded failure remains a genuine
coverage failure; finite tests do not remove it.

## 5. Preserve the constructive checkpoint

The supplied original checkpoint has been recovered and its digest verified.
Its existing certifiers and frozen exact reference were not edited. The current
Lean modules add comparisons alongside that source evidence.

| Checkpoint item | Formal coverage and remaining boundary |
|---|---|
| Parity/coset work `W=1+sum 2^D`, `V=sum(2^(D+1)-1)` | `WeilCircuitWork` proves exact split/closure credit and `V + numberOfComponents + 2 = 2W`. The source selector and `O((N+b+2)^8 W)` implementation refinement remain separate. |
| Fresh-body propagation | `CheckpointBounds` implements and proves the complete-future no-use test, rejects a returning or selected body, and preserves it under suffix advance. Reduced-density propagation and its all-length `O((N+b+2)^4)` theorem are not re-proved in Lean here. |
| Transported star defect | The exact scalar envelope `(1/sqrt 2)^k/2`, its value `1/32` at eight, and all-later upper bound are proved. Identifying this envelope with the actual density residue is still a source-comparison obligation. |
| 164 exact prefix and 66 boundary-residue checks | Preserved checkpoint evidence, not a new universal theorem. Recovery/hash verification does not assert a fresh rerun of every historical check. |

The packet's current reproduction runner was rerun successfully. Numerical
Gram diagnostics remain numerical consistency checks; exact circuit and
certificate checks are identified separately. Neither supplies universal
coverage or an independent proof of the arithmetic hypothesis.

## 6. Prospective work, selection, and the remaining lemma

[WeilCircuitWork.lean](../../ComputerScience/TheoryOfComputing/WeilCircuitWork.lean)
proves finite telescoping and the precise exponent:

\[
\Phi_{t+1}+\kappa_t w_t\le\Phi_t+I_t,\quad
\Phi_0+\sum I_t\le (N+2)^a,\quad
\kappa_t\ge(N+2)^{-r},\quad
T\le (\sum w_t)(N+2)^c
\quad\Longrightarrow\quad T\le(N+2)^{a+r+c}.
\]

Terminal nonnegativity, every injection, and the complete cost inequality are
explicit. A state-only potential cannot pay positive work on a closed reversible
cycle without injected credit. Scheduling, failed probes, conversions, precision,
and replay must be covered by the actual cost premise; zero-work loops are not
bounded by telescoping alone.

[WeilSimulationContract.lean](WeilSimulationContract.lean) uses actual full-Weil
energies. Under `HWeil`, the explicit quadratic/correlation estimates and
selection threshold give at most `8192 A B^2` successful refinements. The
hypothesis is used for terminal nonnegativity. It does not create the atoms,
find a correlated one, certify the full dictionary supremum, or supply the
initial `A B^2` bound.

The single next substantive lemma remains an **effective observable quotient
and selector for every original source**. It must produce computable test data,
retain every correlation relevant to the actual suffix, bound all complete-form
and representation tails in probability units, prove a polynomial initial
budget and progress rate, and pay actual machine costs for every attempted
selection and conversion. Small channel weights must enter an aggregate tail
certificate or pay a minimum decrement. This lemma is not presently proved.

## 7. Geometric and physical meaning

[SphereCircuitRelations.lean](../../ManifoldsAndCellComplexes/SphereCircuitRelations.lean)
formalizes finite profile cardinalities, decoder-fiber requirements, and gate
relations. It proves that an injectively labelled connected-sum sequence cannot
be advanced by a map obeying `T^8=I`. The injectivity premise is substantive;
a constant-family example shows why it cannot be omitted.

The recovered December 2026 four-sphere sources provide geometric inputs at
their stated scope. Their profile vector spaces permit an externally defined
circuit algebra; that is not a proof that each gate is a geometric transition.
A proper regular smooth family has diffeomorphic fibers, so a model connecting
nondiffeomorphic smooth structures must specify critical levels or another
allowed operation class. The smooth-family theorem and the exotic-sphere
constructions are not re-proved by these finite algebraic Lean statements.
An obstruction to a defined transition model becomes a complexity obstruction
only after a faithful quantitative reduction.

The conversation's historical mechanics, relativity, quantum-field, and
Yang--Mills narrative motivates the search for a precise model. No classical
orbit calculation, Einstein-field solution, Yang--Mills mass-gap result, or
physics-to-complexity reduction is claimed as a new theorem here. Terms such
as height, flux, heat, angular sector, and information flow require explicit
coordinates, operators, norms, and bit costs in any future argument. The exact
echo and circuit checks test the specified mathematical model; they are not
physical experiments validating the universal implication.

## 8. Conditional language-class endpoint

The interval arithmetic is proved: a valid probability interval of width
`1/16` has lower endpoint at least `29/48` on a `p>=2/3` yes instance, and upper
endpoint at most `19/48` on a `p<=1/3` no instance. Rational comparison with
`1/2` separates them. A proved polynomial generator and all-source machine
contract would therefore give a polynomial classical language decider.

The remaining standard bridges include effective finite-gate compilation with
its construction and accumulated error, coherent measurement deferral,
classical control and ancilla costs, faithful machine/source encoding, and
formal definitions of P and BQP. These are not silently supplied by a semantic
function. The conversation's conditional mathematical conclusion retains both
`H_Weil` and the effective conversion premise. The all-circuit fixed-width
contract is a sufficient target, not a definition of every formulation of P=BQP.

At the level of the manuscript's mathematical argument, once those effective
requirements are proved, this gives `BQP` contained in `P`. Reversible classical
computation gives the standard reverse inclusion, hence

\[
H_{\mathrm{Weil}}\ \wedge\ \mathsf{SC}_{\mathrm{atom}}^{\mathrm{poly}}
\quad\Longrightarrow\quad P=BQP.
\]

Here the extra source-comparison premise includes real construction and
evaluation costs, not merely assigned semantic costs. The class-level statement
is not a new Lean theorem in this addition. Eliminating that extra premise by
deriving it from full Weil positivity is the central unproved research problem.

## 9. Evidence and provenance

| Category | Status |
|---|---|
| Full completed-zeta Weil positivity | Standing assumption; no proof provided. |
| Analytic identification of the complete form | Exact definitions and explicit input obligations; full Lean construction remains open. |
| Finite source, residue, product/block, work and interval lemmas | Proved in the listed Lean sources at their exact hypotheses; see aggregate verification record. |
| Original/recovered executable checks | Finite evidence, with preserved source digests and explicit replay scope. |
| General Python-to-Lean refinement and full bit-cost proof | Not proved. |
| Universal Weil-derived conversion and geometric gate realization | Not proved. |
| `H_Weil -> P=BQP` | Intended endpoint, not established by this formalization. |

Source packet SHA-256:
`bcf4bfd836b304527b7384fa20b5d8b618a9c43b63939cd9913a0a626d5fee8c`.
Original checkpoint SHA-256:
`7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411`.
Frozen exact reference SHA-256:
`5c5729fc24782fe859894f292dacf3b46e68551b78ad66e57552f405310cfcc0`.
These are source identities, not substitutes for mathematical comparison.

Independent primary references, with their actual roles:

- Alain Connes and Caterina Consani, *Weil positivity and Trace formula, the
  archimedean place*, 4 July 2021, equations (1)--(3) and restricted Theorem 1:
  <https://alainconnes.org/wp-content/uploads/Selecta.pdf>.
- J. B. Conrey, *More than two fifths of the zeros of the Riemann zeta function
  are on the critical line*, 1989, Theorem 1; manuscript strict-definiteness
  dependency, not formalized here:
  <https://www.maths.dur.ac.uk/users/herbert.gangl/morethan2_5.PDF>.
- Christopher M. Dawson and Michael A. Nielsen, *The Solovay--Kitaev algorithm*,
  arXiv quant-ph/0505030; finite-gate compilation dependency:
  <https://arxiv.org/abs/quant-ph/0505030>.
- Igor L. Markov and Yaoyun Shi, *Simulating quantum computation by contracting
  tensor networks*, arXiv quant-ph/0511069; width-controlled simulation context,
  not an all-source width bound:
  <https://arxiv.org/abs/quant-ph/0511069>.
- John Watrous, *The Theory of Quantum Information*, Chapter 3; trace-distance
  and readout context, not a formalized density-channel proof in this addition:
  <https://cs.uwaterloo.ca/~watrous/TQI/TQI.3.pdf>.
- OpenAI, *Exotic four-spheres detected by Khovanov homology*, 4 December 2026,
  Theorems 1.1 and 15.2; external geometric input:
  <https://github.com/openai/math/blob/main/preprints/Exotic-four-spheres-detected-by-Khovanov-homology-December-4-2026/paper.pdf>.
- OpenAI, *Polynomial monopole degrees and infinitely many exotic four-spheres*,
  4 December 2026, Theorem 4.1, Proposition 12.2 and section 12.4; fixed-tuple
  polynomiality with no supplied uniform circuit-coefficient evaluator:
  <https://github.com/openai/math/blob/main/preprints/Polynomial-monopole-degrees-and-infinitely-many-exotic-four-spheres-December-4-2026/paper.pdf>.

Coordination and exact publication evidence:
[grwtsk/math#1866](https://github.com/grwtsk/math/issues/1866).
