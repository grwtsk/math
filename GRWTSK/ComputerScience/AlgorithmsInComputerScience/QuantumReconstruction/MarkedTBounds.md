# Marked T occurrences and source-channel normalization

Local attribution is grwtsk contributors. OpenAI ChatGPT assisted the Lean formalization and exact checks.

For a finite `CircuitSource.Circuit` with basis input, number the positive T gates in source order. A selector assigns each occurrence an optional binary coordinate. The default `allOccurrences` assigns distinct coordinates. Given a mask $t$, replace each active T on wire $w$ by five T gates on $w$. Retain the original choice of output wire and accepted bit. The Fourier transform of the original signed channels at $t$ equals the acceptance probability of this explicit circuit. Import [MarkedTBounds.lean](MarkedTBounds.lean) for the general result and [MarkedTExamples.lean](MarkedTExamples.lean) for exact controls.

## Path identity

Record the target bit immediately before each marked T. Add the bits modulo two within each coordinate to obtain the signature $s(p)$ of a source path $p$. The compiler increases the gate count by exactly four times the number of active occurrences. It preserves the original Hadamard count $h$.

At each source gate, project an augmented record consisting of the basis state, the original phase and the signature accumulated so far. The masked projection adds $4\langle t,s\rangle$ to the phase in $\mathbb Z/8$. H emits its false and true children in the original order. A marked T emits one child, and its four additional copies add four times the pre-gate target bit. The projection therefore commutes with each ordered list update and hence with the entire word. The zero mask recovers the source list. The induced index equivalence preserves the numerical index, so paths with equal endpoint and phase retain their multiplicity.

For $\omega=e^{\pi i/4}$ this proves, at each corresponding index,
$$
x_t(p)=x(p),\qquad j_t(p)=j(p)+4\langle t,s(p)\rangle \pmod 8,\qquad
\frac{\omega^{j_t(p)}}{(\sqrt2)^h}
=(-1)^{\langle t,s(p)\rangle}\frac{\omega^{j(p)}}{(\sqrt2)^h}.
$$
Summing the last identity at a fixed endpoint identifies the signed amplitude with the compiled source amplitude. [MarkedTOccurrences.lean](MarkedTOccurrences.lean)

## Circuit correspondence

The source grammar contains gates beyond the H/T/CNOT grammar of #1881. Embed $x$ as $(1,x)$, with the extra wire $c$ fixed at one. The words below run left to right.

| Source gate | Lowered word |
|---|---|
| H, T, CNOT | The corresponding primitive on the shifted wires |
| X on $w$ | $\mathrm{CX}(c,w)$ |
| Y on $w$ | $T_c^2,\ T_w^4,\ \mathrm{CX}(c,w)$ |
| Z, S, S†, T† on $w$ | $T_w^4,\ T_w^2,\ T_w^6,\ T_w^7$, respectively |
| CZ on $u,v$ | $T_u^2,\ T_v^2,\ \mathrm{CX}(u,v),\ T_v^6,\ \mathrm{CX}(u,v)$ |
| SWAP on $u,v$ | $\mathrm{CX}(u,v),\ \mathrm{CX}(v,u),\ \mathrm{CX}(u,v)$ |

Y receives the factor $i(-1)^b$ before flipping the target bit $b$. For CZ the exponent is $2u+2v-2(u\mathbin{\oplus} v)=4uv$. Every gate column is checked on every input basis state and phase. Lowering follows source marking, preserves every H, and leaves the auxiliary wire at one. A separate induction compares complex primitive propagation with the list sum, including its Hadamard normalization. The total mass off the embedded slice vanishes. Restricting #1881’s normalized mass to the slice gives total source mass one. Restricting further to the accepting source basis states gives the selected readout, with the actual integer coefficients of the lowered evaluator. [SourceGaloisAdapter.lean](SourceGaloisAdapter.lean)

## Contraction and its limit

For the signed channel $W(e)$ indexed by the sum of a pair of path signatures,
$$
\widehat W(t)=\Pr[C_t\ {\rm accepts}]=(A_t+B_t\sqrt2)/2^h,\qquad
0\le\widehat W(t)\le1,\qquad \sum_e W(e)^2\le W(0).
$$
Here $A_t,B_t$ are constructed by the #1881 evaluator on the lowered compiled circuit. A partial source mask generally differs from the global field involution on the original circuit.

For any binary matrix $L$, including a rank-deficient one, set $S(a)=\sum_{Le=a}W(e)$. Then $|S(a)|\le S(0)\le1$. For disjoint exhaustive sets of evaluated cells $K$ and unresolved cells $R$,
$$
\left|\sum_{a\in R}S(a)\right|^2
\le |R|\left(S(0)-\sum_{a\in K}S(a)^2\right).
$$
The evaluated sum and the square root of this bound give a center and radius for $\widehat W(0)$.

A physical family realizes the dense extreme. On each of $n\ge1$ zero input wires perform H, marked T, unmarked T†, H. Wire $i$ now contains the mask bit $t_i$, because the middle gates implement $Z^{t_i}$. Complement each wire and reversibly AND the complements into the selected output using an unmarked Toffoli ladder and zero-initialized work wires. For $n=1$ select the complemented wire itself. The resulting spectrum is the indicator of mask zero. Fourier inversion gives $W(e)=2^{-n}$ everywhere. For singleton cells the actual squared residual and its upper bound both equal $(|R|/2^n)^2$. A radius of $1/32$ from this bound alone requires $|R|\le 2^n/32$. The structural argument for the family is separate from the Lean implication from a delta spectrum. Efficient coefficient extraction and a universal polynomial-cost residual schedule remain open.

## Source and declaration correspondence

Names in the table have prefix `GRWTSK.QuantumReconstruction.MarkedT`. The arguments here are local consequences of the source evaluation in #1881 and the Fourier interface in #1877. No external theorem adaptation or novelty assessment is claimed.

| Local declarations | Source object and use |
|---|---|
| `annotate_original`, `compile_length`, `compile_h` | Ordered `CircuitSource.Gate` words, positive T occurrences, gate count and the original `hadamards` denominator. |
| `children_project`, `trace_project`, `erase_paths`, `project_paths` | `stepPath` and `runPaths` on lists including multiplicities. These identities construct `indexEquiv`. |
| `index_value`, `index_data`, `twistedAmplitude` | `sourceEndpoint`, `sourcePhase` and `root8_binary_twist` identify the signed weight and endpoint-amplitude sum on the original indices. |
| `Adapter.lower_column`, `Adapter.lower_word`, `Adapter.lower_h_word` | Actual source gates and ordered paths versus words in `GaloisBridge.Gate`. |
| `Adapter.primitive_column`, `Adapter.primitive_run`, `Adapter.source_compare` | `GaloisBridge.complexStep` and `complexRun` at the positive real root versus the source path sum. |
| `Adapter.source_norm`, `Adapter.readout_compare` | `totals_run`, `bornProbability_univ` and `circuit_probability_eq_born` applied to the embedded input and accepting event. |
| `norm_one`, `occurrenceNormBound`, `fourier_eq_probability`, `fourier_coefficients` | Supply `TwistedNormBound` for the actual occurrence signatures and identify the Fourier observation with normalized Born readout. |
| `occurrenceSpectrum`, `occurrenceEnergy`, `occurrenceCell`, `occurrenceResidual` | Apply the source spectrum, Parseval energy and affine-cell estimates with the proved norm supplier. |
| `flat_channels_of_delta`, `residual_eq_of_delta` | Invert the zero-mask indicator and prove equality in the residual bound for an exhaustive partition of singleton cells. |
| `Examples.hth_ordinals`, `Examples.hth_probabilities` | Preserve the four ordered endpoints and compute the two exact zero-output probabilities $(2\pm\sqrt2)/4$ on the source representation. |
| `Examples.arbitrary_label_mass`, `Examples.arbitrary_label_fails` | Flip only the final path of H–H. The total squared norm becomes two, disproving the unrestricted path-label bound. |

The original normalization source is [#1881 at 2d932398](https://github.com/grwtsk/math/commit/2d9323980232b79c435ca62c346cead0cd87f744). The generic norm premise, local four-T law and binary inversion are from [the #1877 continuation at f322911e](https://github.com/grwtsk/math/issues/1877#issuecomment-7573711455). The open scheduling question and the all-circuit resource quantifiers remain in [#1877](https://github.com/grwtsk/math/issues/1877).

The independent [exact diagnostic](simulate_marked_t.py) compares ordered path records, a dense integer H/T/CNOT update and the pair-channel Fourier sum. It covers 3,431 circuit/input cases, 4,746 circuit/input/mask combinations and 6,502 indexed paths. A separate control checks the Toffoli word on all eight basis columns, including its phases, and every mask of the dense family for widths one through four. These are finite exact checks. The population counts do not express the scope of the general Lean theorems.

The scoped verification record is on the coordinating issue. The trusted dependencies include the pinned Lean kernel and compiled Mathlib imports. Whole-repository compilation, a fresh replay of the entire Mathlib closure, external human review and novelty review were not run.
