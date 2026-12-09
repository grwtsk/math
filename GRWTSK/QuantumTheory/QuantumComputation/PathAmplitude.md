# Source-path amplitudes and the exact doubled-path readout

Authors: **grwtsk contributors**.

OpenAI ChatGPT contributed mathematical derivation, Lean implementation, source comparison, and audit.

Maintained source: [PathAmplitude.lean](PathAmplitude.lean).
Namespace: `GRWTSK.QuantumComputation.PathAmplitude`.
Direct maintained dependency: [CircuitSource.lean](CircuitSource.lean), namespace `GRWTSK.QuantumComputation.CircuitSource`.

## Mathematical consumer and result

This module connects the actual finite path records of a typed, ordered, addressed circuit source to a complex amplitude and its selected Born readout. It closes the gap between source-filtered phase counts and the corresponding sum of amplitude squares. Counts remain definitions from the original source; they are not additional computational inputs.

For every `Circuit C`, let `h = hadamards C.gates`. The proved result is

\[
\operatorname{sourceProbability}(C)
=\sum_{x:\,x(C.\mathrm{output})=C.\mathrm{bit}}
\operatorname{normSq}\!\left(
\frac{1}{(\sqrt2)^h}
\sum_{p:\,\operatorname{endpoint}(p)=x}
\omega^{\operatorname{phase}(p)}
\right).
\]

Here `p` ranges over `Fin (sourcePaths C).length`, preserving distinct path records even when endpoints and phases coincide. The inner sum and its normalization are the maintained definitions `sourcePathAmplitude` and `sourceAmplitude`. The eighth-root values and their character identities are proved directly over `ℂ`.

The exact original normalization

\[
S_C=A_0-A_4+(A_1-A_3)\sqrt2,
\qquad p_C=S_C/2^h
\]

is imported from `CircuitSource` and connected to this Born sum, rather than postulated as an additional equality.

The consumer is the source-bound scalar interval and observable-comparison program. This module is independent of Weil positivity. It does not prove an efficient algorithm for evaluating the finite sums.

## Source identities and provenance

This is a local formalization of the project's source-path mathematical definitions, not an adaptation of an externally published Lean proof.

Primary project source: *Effective Weil comparison and controlled circuit profiles*, December 8, 2026 research iteration. Relevant locators are the source-derived doubled-path comparison in the main manuscript, the original scalar normalization, and the complete phase/endpoint description in the constructive checkpoint.

| Source | SHA-256 | Correspondence |
|---|---|---|
| `weil_source_comparison_manuscript.md` | `02797f680bed8ec5c56a75af3a248b91a36f59d3734c01331c3233a74bdfc3fd` | Source-derived doubled paths and original scalar contract |
| Original constructive checkpoint archive | `7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411` | Frozen mathematical source conventions; no archive execution is claimed by this Lean proof |
| Local `CircuitSource.lean` at this comparison | `f9a85fd9f6636089e5489937849efbb1416b0b06c9abff9b09546624dee66443` | Actual `runPaths`, `sourcePaths`, `phaseCount`, `sourceCount`, scalar and Hadamard-count definitions |

The primitive complex arithmetic, finite summation, and square-root properties come from pinned Mathlib. No new external historical theorem or prior-art novelty is claimed.

## Complete primary argument

### 1. The eight complex phases

Write `s = sqrt 2 / 2`. Define the real and imaginary parts by

\[
(1,s,0,-s,-1,-s,0,s),
\qquad
(0,s,1,s,0,-s,-1,-s).
\]

They define `root8 : ZMod 8 → ℂ`. The identity `(sqrt 2)^2 = 2` and the eight cyclic one-step cases prove

\[
\operatorname{root8}(a+1)=\operatorname{root8}(a)\operatorname{root8}(1).
\]

Natural-number induction gives the power formula and addition by a natural-number cast. Every residue class is the cast of its finite value, so

\[
\operatorname{root8}(a+b)=\operatorname{root8}(a)\operatorname{root8}(b).
\]

The eight norm-square calculations give `normSq(root8 j)=1`. Multiplication by the conjugate is consequently one, and cancellation via the addition identity gives

\[
\operatorname{root8}(a-b)
=\operatorname{root8}(a)\overline{\operatorname{root8}(b)}.
\]

The finite phase cases are kernel-checked proofs of an exhaustive finite algebraic statement. They are not empirical tests extrapolated to an unbounded circuit family. No native evaluation axiom is used.

### 2. Matching endpoints in the Born expansion

For arbitrary finite path and endpoint types, an endpoint map `e` and arbitrary complex weights `w`, set

\[
A(x)=\sum_p\mathbf1[e(p)=x]w(p).
\]

Distribute multiplication over both finite sums and distribute conjugation over addition. This proves

\[
A(x)\overline{A(x)}
=\sum_{p,q}\mathbf1[e(p)=x\land e(q)=x]\,
w(p)\overline{w(q)}.
\]

For a specified acceptance predicate on endpoints, finite summation can then be reordered. The endpoint sum has one possible nonzero location, namely `x=e(p)`. It contributes exactly when `e(p)=e(q)` and `e(p)` is accepted. Hence

\[
\sum_{x\text{ accepted}}|A(x)|^2
=\Re\sum_{p,q}
\mathbf1[e(p)=e(q)\land e(p)\text{ accepted}]
w(p)\overline{w(q)}.
\]

There is no retirement of off-diagonal path pairs: every pair with the required common endpoint is included. This specifically avoids the earlier diagonal-pinching failure, which discards correlations before the known suffix has been evaluated.

### 3. Regrouping the actual phase counts

The accepted pair set is partitioned by the map `(p,q) ↦ phase(p)-phase(q)` into `ZMod 8`. Finite fiber summation gives, for any complex weight function `F`,

\[
\sum_{j\in\mathbb Z/8\mathbb Z}A_j F(j)
=\sum_{p,q\text{ accepted pair}}F(\operatorname{phase}(p)-\operatorname{phase}(q)).
\]

Here `A_j` is exactly `phaseCount`, including endpoint equality and selected-output acceptance. Substituting `F=root8` and using the proved conjugation identity yields the finite Born sum. Taking the real part reproduces `phaseReal` and thus `sourceScalar` for the original `Circuit C`.

Finally,

\[
\operatorname{normSq}\big((\sqrt2)^h\big)=2^h,
\]

so dividing the amplitude by `(sqrt 2)^h` divides its norm square by `2^h`. This is the original Hadamard normalization. The resulting finite sum of nonnegative norm squares proves `sourceProbability C ≥ 0` without any arithmetic positivity assumption.

## Declaration correspondence

Every name in this table is fully qualified by `GRWTSK.QuantumComputation.PathAmplitude`.

| Declaration | Kind | Statement or mathematical consumer |
|---|---|---|
| `phaseImag` | Noncomputable definition | Imaginary components of the exact phase table |
| `root8` | Noncomputable definition | Complex eighth-root phase values |
| `endpointAmplitude` | Noncomputable definition | Finite sum of weights with one declared endpoint |
| `sourceEndpoint` | Definition | Endpoint of a source-generated path record |
| `sourcePhase` | Definition | Phase of a source-generated path record |
| `sourcePathAmplitude` | Noncomputable definition | Unnormalized complex amplitude from the actual source list |
| `sourceAmplitude` | Noncomputable definition | Original-Hadamard-count normalization |
| `root8_zero` | Theorem | The zero phase is the complex unit |
| `root8_re` | Theorem | Exact link to the imported real phase table |
| `root8_add_one` | Theorem | The eight one-step rotation identities |
| `root8_natCast` | Theorem | Residue phases agree with powers of `root8 1` |
| `root8_add_natCast` | Theorem | Addition by any natural-number exponent |
| `root8_add` | Theorem | Full additive-to-multiplicative character law |
| `root8_normSq` | Theorem | Every exact phase has unit norm square |
| `root8_mul_star` | Theorem | Multiplication by its conjugate gives one |
| `root8_sub` | Theorem | Difference of phases gives the ket/bra conjugate product |
| `endpointAmplitude_pairing` | Theorem | Exact endpoint-specific double-sum expansion |
| `endpoint_indicator_partition` | Theorem | Complete endpoint matching and acceptance indicator |
| `accepted_amplitude_pairing` | Theorem | Complex accepted pairing equals the matched doubled sum |
| `accepted_normSq_pairing` | Theorem | Real norm-square form of the accepted pairing |
| `phaseCount_weighted_sum` | Theorem | Actual finite phase fibers preserve any weighted sum |
| `phaseCount_eq_normSq_sum` | Theorem | Exact phase-count real part equals the finite Born sum |
| `sourceScalar_eq_phase_sum_re` | Theorem | Imported scalar equals the real part of its complex phase sum |
| `sourceScalar_eq_normSq_sum` | Theorem | Original source scalar equals the unnormalized Born sum |
| `sourceAmplitude_normSq` | Theorem | Exact factor `2^h` in the norm-square normalization |
| `sourceProbability_eq_born_readout` | Theorem | Selected Born readout for every typed circuit source |
| `sourceProbability_nonneg` | Theorem | Nonnegativity follows from the actual source-derived sum |

## Hostile checks, analytical completion, and remaining bridge

The proof retains the accepted endpoint condition before grouping phases. Arbitrary weights and arbitrary finite endpoint maps are allowed in the pairing theorem, so its correctness does not depend on a selected small test circuit or favorable cancellation. The full character law is obtained from a cyclic one-step proof and induction, rather than being an unproved assumption about an angular label. The real scalar is related to all contributing pairs, not to freely supplied counts.

These arguments share the source-path definitions and ordinary complex arithmetic. They are not an independent proof that an external implementation has the same semantics. The following remain explicitly outside this module:

- Agreement of each `stepPath` update with an independently specified gate-matrix model, and resulting unitary norm preservation. In particular, this file proves nonnegativity but does not by itself prove `sourceProbability C ≤ 1`.
- Refinement from complete external JSON bytes to the typed Lean `Circuit`, including parser rejection behavior and complete source length.
- Verified execution or bit complexity of the Python source evaluator and certificate decoder.
- A polynomial procedure for evaluating these potentially exponential path and endpoint sums.
- Any identification of gate matrices with geometric transitions among smooth four-spheres.
- Any effective source-comparison theorem derived from full Weil positivity.

The noncomputable annotations express mathematical use of real and complex fields; they are not supplied evaluators. The sums remain finite definitions, and the imported path-length theorem keeps the original potential exponential path count visible.

## Verification status

Lean source SHA-256: `616cabbb4a9dda5bcd814511808ffa75dbb538d9154ff5fff6740c7474ab838a`.

Environment: Lean `v4.34.1`; Mathlib revision `d13f23b723b8a846827a245b89c10fc7d3f11612`, with no dependency changes.

| Check | Observed status |
|---|---|
| Elaboration/typechecking of the maintained source | **PASS**, exit 0, no warnings |
| Transitive axiom audit of all 20 theorems | **PASS**, exit 0; every theorem depends only on `propext`, `Classical.choice`, and `Quot.sound` |
| Separate fresh `leanchecker` replay | **NOT_RUN** at initial record creation; coordinated final replay is separate |
| New `sorry`, custom axioms, `native_decide`, or unsafe declarations | None in the maintained source |
| Independent analytical review | **NOT_RUN**; source comparison and self-audit are described above |
| Independent gate-matrix/JSON refinement | **UNPROVED** in this module |
| Universal polynomial simulation | **UNPROVED** |

The formal result concerns the exact stated source-path mathematical model. Publishing it does not promote the separate analytical, implementation, or universal-complexity obligations to proved results.

## Combined verification scope

The final aggregate build and the complete audit of all 216 named theorems
**passed** at the exact source set recorded in
[the aggregate verification record](WeilCircuitFormalization.md). The broader
empty-environment replay was started and had **not completed** at publication
preparation; it is not counted as a successful fresh replay. Per-module
`NOT_RUN` entries above describe the earlier individual scope, not a claim that
the combined run was never attempted. No independent external review is implied.
