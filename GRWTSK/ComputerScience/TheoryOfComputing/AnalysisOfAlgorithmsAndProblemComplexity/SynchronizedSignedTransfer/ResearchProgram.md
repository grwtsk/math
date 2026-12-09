# Synchronized signed transfers: formal results and the remaining coverage theorem

**Author:** grwtsk contributors.
**Provenance:** the project-g mathematical discussion, formalized as local derivations with OpenAI ChatGPT assistance.
**Mathematical consumer:** source-specific classical evaluation of a selected quantum acceptance probability, and the proposed complete Weil/Frobenius comparison.

This document states the research problem represented by the accompanying Lean sources. It preserves the distinction between proved algebraic implications, concrete algorithmic families described in the prior packet, and the universal theorem still to be constructed. The executable functions in the new sources compute binary schedules and rational threshold decisions. The circuit compiler, certified scalar evaluator, and its full bit-cost proof are additional obligations.

## 1. Fix the observable before changing its representation

The prior calculator uses source identifier `explicit-clifford-t-selected-qubit-v1`: an explicit ordered, addressed circuit, a computational-basis input, and a selected output-qubit value. Its primitive gates are H, T, T-dagger, S, S-dagger, X, Y, Z, CNOT, CZ, and SWAP. Qubit zero is the least significant input bit. Let `N` be the canonical source length in bits and `h` the **original** number of Hadamard gates. Representation changes must preserve this source and this normalization.

The proposed exact doubled-path encoding is

\[
p_C=2^{-h}S_C,\qquad
S_C=A_0-A_4+(A_1-A_3)\sqrt2.
\]

The integers `A_j` are source-constrained phase-class counts, including the original endpoints and acceptance constraint. They are not supplied for free. The circuit-to-count identity is described in the preceding research packet and has not been translated into a checked theorem by the present modules.

The required output is rational `L_C,U_C` and a source-bound certificate with

\[
L_C\le S_C\le U_C,\qquad U_C-L_C\le 2^h/16.
\]

The divisor notation matters: `2^(h-4)` with truncated natural-number subtraction would give the wrong requirement for `h=0,1,2,3`. `Acceptance.lean` treats the scalar as real and the endpoints as rational, then proves that normalization by the positive `2^h` preserves the enclosure and gives width at most `1/16`. It does not force an irrational scalar into the rational type.

On the bounded-error promise, every yes instance has normalized lower endpoint at least `29/48 > 1/2`, and every no instance has upper endpoint at most `19/48 < 1/2`. The source contains an executable rational threshold decision and proves its correctness **given** that enclosure. Producing the enclosure remains the principal algorithmic task.

## 2. The constructive bound on unresolved channel work

For a component whose selected conditioning dimension is `D`, a prefix at depth `k<=D` has exactly

\[
w_D(k)=2^{D-k+1}-1
\]

remaining split-or-close events in the exhaustive binary schedule. Splitting a nonterminal prefix replaces its credit by two child credits and spends exactly one. Closing a leaf spends its final unit. Thus, for a frontier of remaining depths,

\[
\Phi_{t+1}+1=\Phi_t.
\]

For component dimensions `D_J`, put `B=sum_J 2^D_J` and let `c` count components. Complete exhaustion has `B` closures, `B-c` splits, and `2B-c` total events and created prefix records. `ChannelWork.lean` proves these identities for arbitrary-context legal runs and supplies a deterministic head-first schedule with an exact fuel threshold.

These quantities bound all records ever created, not just the live frontier. A depth-first schedule can retain few pending records while still doing exponentially many events. Likewise, compactly writing the integer `Phi` does not cheaply perform the work it encodes. Surplus fuel in the supplied fuelled interpreter still costs recursive iterations after exhaustion; use the proved exact fuel threshold or an implementation that exits on an empty frontier.

The same module proves the finite amortized rule

\[
\Phi_{t+1}+w_t\le\Phi_t+I_t
\quad\Longrightarrow\quad
\sum_{t<T}w_t\le\Phi_0+\sum_{t<T}I_t.
\]

It separately requires positive work for every charged loop iteration and a per-event cost supplier. Thus unsuccessful searches, conversion, verification, serialization, and readout cannot disappear from the cost model. With input-size base `M=N+b+2`, a proved initial/injected budget bounded by `M^a` and per-work cost bounded by `M^c` give the conditional exponent `a+c`. This base is distinct from the possibly exponential leaf count `B`. This is an arithmetic implication about supplied ledgers; the file does not claim those ledgers describe an arbitrary circuit implementation.

The prior coset/Gauss algorithm has the proposed complete cost `O((N+b+2)^8 W_C)` with `W_C=1+sum_J 2^D_J`. For each independently fixed `q`, its admitted family `W_C <= (N+2)^q` has the proposed exponent `q+8`. The selection procedure, its `O(N^3)` candidate-trial count, Gaussian arithmetic, coefficient bit lengths, and end-to-end implementation cost are not yet represented in this Lean source. A refusal outside a fixed family is not successful universal coverage.

## 3. Conserved residue and the scope of retirement

Keep the represented value as an exact decomposition `x=xhat+r`. For an additive transfer `A` and a resolved contribution `d`,

\[
\widehat x' = A\widehat x+d,\qquad r'=Ar-d.
\]

`Residue.lean` proves the exact equality of the decoded values. Signed contributions remain signed; interference is not converted into independent positive mass. Across factored components the complete value is a product of `(a_J+R_J)`. Replacing it by a product of the accumulators and a sum of residues would lose mixed terms.

Let `F_t` be the specified additive future readouts. The continuation kernel is

\[
K_t=\bigcap_{\ell\in F_t}\ker\ell.
\]

The source proves that replacing `x` by `y` preserves every required readout exactly if and only if `x-y` belongs to this kernel. For compatible transfers, pulling a next-stage readout back through `A` must give a permitted current readout. This proves transport of the equivalence and of a current residue bound.

A known suffix, a restricted family of futures, and arbitrary future addressed operations define different readout families. No kernel computation or representation-selection oracle is provided. Increasing the allowed continuations can invalidate a previously valid retirement. In particular a body that returns to interact cannot be treated as permanently absent merely because it was traced out at an earlier boundary.

For fresh defects and certified amplification factors the source proves the recursive bound

\[
E_{t+1}=\kappa_t E_t+\eta_t.
\]

For compatible nonamplifying transfers this becomes `E_0+sum eta_t`. Previously retained residue and previously displayed interval widths are not repeatedly injected as fresh defects. None of these estimates assumes statistical independence. Exact preservation of the decoded complete representation gives zero representation error; ignoring its unevaluated residue requires a separate small-readout certificate.

## 4. The all-length star and broader interacting families

The prior packet describes a fresh-body interaction family: the selected output is a persistent hub, each body has one contiguous interaction block, and a retired body never returns. Ordered gates inside a block can be noncommuting. Maintaining the hub and active body, then tracing the body, is the proposed exact finite interface. Its claimed polynomial classical cost includes preparation, coefficient growth, serialization, and replay; two active qubits does not mean constant total memory. This circuit-to-reduced-state theorem and its bit-cost proof remain outside the present formalization.

For the explicit star circuit with `m` fresh leaves, the prior derivation gives

\[
p_m=\frac{1+q^m}{2},\qquad q=1/\sqrt2.
\]

`StarTail.lean` proves the scalar consequences of the stated hypothesis `q^2=1/2`: contraction in absolute value, `q^8/2=1/32`, and the complete tail bound after the eighth leaf. It formalizes a single residue injection at that boundary followed by contraction, rather than adding the same residual anew at every level. The stronger sign-free hypothesis also allows negative `q`; the absolute bounds remain correct.

The identification of that scalar with a density-matrix trace distance, the original star circuit acceptance, all primitive prefixes, and arbitrary later CPTP operations is not asserted by the scalar theorem. The previous packet's finite source comparisons are implementation evidence, not formal proof of those bridges. Arbitrary later operations on the retained system may preserve a trace-distance upper bound when the requisite channel theorem applies, but the specific repeated factor `q` requires its own block contraction hypothesis each time.

## 5. The complete Weil comparison

The proposed Weil program needs the same target form throughout: an explicit admissible test class, source normalization, zero multiplicities, full archimedean/gamma terms, poles, and signed prime-power contributions. A Frobenius encoding that merely imports those weights from an explicit formula does not yet identify them by an intrinsic Selmer/Frobenius spectral theorem.

`Comparison.lean` proves the following conditional bridge. Suppose each test eventually belongs to every later support window, and on those windows

\[
|W(f)-M_n(f)|\le e_n(f),\qquad M_n(f)\ge-d_n(f),
\qquad e_n(f)+d_n(f)\longrightarrow0.
\]

Then `W(f)>=0` for every required test. The negative Schur correction is included in the vanishing total. Pointwise convergence is not advertised as uniform convergence on an unbounded test class. The theorem requires the actual complete comparison, not positivity of an unrelated finite matrix.

For computational use one additionally needs an effective readout inequality such as

\[
|\ell(r)|^2\le K\,\mathcal E_W(r)+\tau,
\]

with computable source-bound terms, complete tails, and controlled conditioning. The source proves conversion of such a **supplied** squared certificate into an absolute scalar bound. It does not construct `ell`, `K`, the embedding, or the finite evaluator. Assuming Weil positivity alone supplies none of those runtime guarantees; a statement for the completed Riemann zeta function also cannot silently become a statement for every L-function.

## 6. What the geometrical and physical descriptions must preserve

The chat's horizontal words, vertical height slices, heat surfaces, flux, and circular phase organization motivate representations. Their mathematical role here is an ordered finite state description, a specified transfer, a conserved signed observable, and an explicit residual/work ledger. A positivity metric or zero-temperature limiting description has to be connected to that finite interface before it can certify a computation.

The Clifford+T phase alphabet embeds exactly in 32 circle divisions: `exp(i*pi*k/4)=exp(2*pi*i*(4k)/32)`. This exact relabeling introduces no phase rounding error. It does not bound the number of addressed histories, intermediate coefficients, independent boundary directions, or source-specific readout cost. General angle quantization would need a separate accumulation and approximation analysis.

Physical realizations must supply preparation, timing, cooling/energy, precision, measurement, and calibration costs at the chosen source size. A manufacture bias or heatflow is not an exact signed arithmetic channel without such a readout contract. The present integer potential counts computational events; it is not asserted to be stored thermodynamic energy.

Likewise radial logarithmic differentiation is exact for the model's own dynamical zeta function. A detector that proposes regions for Riemann zeros still requires the fixed target-source identifier, exact rational boundaries and unique region identifiers, an actual source-specific argument-principle count, certified boundary nonvanishing and winding error, isolation, and exhaustion of the prescribed total count. Aliasing, poles, and measurement uncertainty must remain in that certifier's contract. No zero-isolation or dynamical-zeta-to-Riemann-zeta identification theorem is supplied by these modules.

## 7. The universal theorem that remains to be constructed

The research target is one deterministic algorithm `A` and sound source certifier `V`, with constants `a,k` fixed **before** the input circuit is chosen, such that for every required circuit `C`,

\[
A(C)=(L_C,U_C,\pi_C),\quad V(C,L_C,U_C,\pi_C)=\mathrm{accept},
\]

\[
L_C\le S_C\le U_C,\qquad U_C-L_C\le 2^h/16,
\]

\[
T_A(C)+T_V(C,L_C,U_C,\pi_C)+|\pi_C|
\le a(N+2)^k.
\]

Verifier soundness must cover every accepted candidate, not only the candidates an experiment happened to generate. The deterministic machine model must charge actual bit operations or admit a proved polynomial-overhead translation to them. An arbitrary natural-valued function named `cost` is not such a semantics. Existence of short certificates is also insufficient: constructing them and evaluating the scalar must obey the same uniform bound.

The theorem must cover arbitrary addressed operations and every continuation included by the stated source family. Each representation change must preserve the selected matrix coefficient or maintain a complete certified error allowance, while all failed searches and conversions fit the same fixed polynomial. A decomposition with a circuit-dependent exponent does not meet these quantifiers.

For the standard uniform bounded-error quantum circuit model, that successful classical evaluator and its actual machine-cost theorem would give the inclusion `BQP ⊆ P` by the proved margin test. Together with the standard reverse inclusion this would give `P=BQP`. The new sources prove the margin implication and the accounting/residue lemmas; they do not supply that evaluator or prove the complexity equality. A proposed conditional route from Weil positivity must construct the effective comparison, selection, scalar-evaluation, and complete resource bounds rather than place them inside the assumed conclusion.

Langlands, Selmer, effective Diophantine methods, and decomposition techniques can supply particular lemmas only after their exact objects, hypotheses, effective constants, and target source are specified. None is used here as an unnamed universal compression principle.

## 8. Formalization and provenance map

| Source | Maintained result | Remaining source bridge |
| --- | --- | --- |
| [ChannelWork.lean](ChannelWork.lean) | Exact finite branching, executable exhaustion, conditional complete ledger bounds | Circuit-to-conditioning compiler and bit-cost suppliers |
| [Residue.lean](Residue.lean) | Signed transfer, continuation kernels, compatible readout and fresh-defect propagation | Efficient representation construction and concrete channel/readout realization |
| [StarTail.lean](StarTail.lean) | All-length scalar contraction and one injection at the eighth boundary | Star circuit/density-matrix identity and primitive-prefix semantics |
| [Acceptance.lean](Acceptance.lean) | Rational normalization and exact promised-decision margins | Uniform source-bound interval construction and verification |
| [Comparison.lean](Comparison.lean) | Positivity under an exhausting complete signed comparison | Actual Weil/Frobenius comparison, Schur estimates and effective conditioning |

The adjacent same-name Markdown records provide exact declaration inventories, source digests, analytical proofs, and evidence limits. The source packet has SHA-256 `7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411`; all 1,034 payload sizes and digests were checked before extracting this mathematical scope. That integrity check establishes artifact identity only. Exact publication and verification status are tracked in [issue #1868](https://github.com/grwtsk/math/issues/1868). No current result is asserted to establish universal polynomial coverage or full Weil positivity without the explicitly retained hypotheses.


## 9. Checked formal scope

All five Lean modules compiled under the unchanged repository pins with no final diagnostics. Together they contain 83 explicitly written theorem/lemma declarations. A separate aggregate process imported all five with Lean `--trust=0` and passed; the axiom audit covered all 226 namespace declarations, including generated auxiliaries, and found only `propext`, `Classical.choice`, and `Quot.sound`. No `sorry`, admitted proof, custom axiom, native decision oracle, or unsafe proof code is present in the maintained sources.

Separate agents reviewed the analytical arguments and source boundaries. These reviews and checks do not establish the omitted circuit, physical, or Weil comparison hypotheses. The final source-local records distinguish checked formal implications from unformalized source identifications. Initial candidate and audit-harness errors were resolved before publication and remain described at their actual scope in the adjacent records and coordinating issue.
