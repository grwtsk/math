# Certifying the modified GHZ family with two retained amplitudes

The extensive late phase layer in the modified GHZ encoder admits an all-width deterministic certificate under a constant cap. The essential step is a semantics-preserving gate rewrite that the analyzer can compute in polynomial bit time on arbitrary descriptions. The rewrite exposes a basis with at most two occupied labels up to the late phase layer. A backward Pauli calculation handles the remaining Hadamards and parity measurement. The resulting center has error at most the requested 1/8 on every computational basis input, including widths whose probability is inside the decision promise gap. [Circuit definition, exact probability and prior cap bound](ModifiedGHZCapAudit.md)

## Local rewrite

Within a stretch of Hadamard, CNOT and SWAP gates scan from right to left. Keep a set of wires with pending Hadamards. Seeing H toggles that flag. A CNOT whose two wires both have pending H gates can be crossed by reversing its control and target. With one pending H on those endpoints, emit the H on the side where it occurred and clear that endpoint before crossing the gate. A SWAP exchanges the flags of the two wires as it crosses. Remaining pending gates on distinct wires commute. Emit the remaining tensor of H gates at the start of the stretch. Other operations, including X, T and its inverse, end the stretch.

For a chronological list denoted by a product (earliest gate at the right), the essential operator identity is
$$
 (H_c H_t)\, \mathrm{CX}_{c,t}
   = \mathrm{CX}_{t,c}\, (H_c H_t).
$$
The single-bit Hadamard numerator at output j and input a is (−1)^(ja). For two input bits a,b and output bits j,k, the exponents on the two sides are ja+k(a+b) and (j+k)a+kb over the binary field. The normalization factor is 1/2 on both sides. The other local identities use H²=I and permutation of tensor factors. Induction on the remaining gate sequence proves preservation of the full unitary. Emitting a pending H consumes the corresponding previously seen gate, so the number of output gates does not exceed the number of input gates. [Lean proofs of local matrix identities](GHZHadamardSweep.lean)

## Exact contraction through the phase layer

Let F be the chronological CNOT sequence j→0 for 1≤j<n and let H_all be one H on every wire. In the middle of this family the sequence H₀, H_all, F, H_all is equivalent to H₀ followed by the fanout 0→j for 1≤j<n. The scan performs this rewrite even if an emitting compiler canceled the first pair of adjacent H₀ gates. In that representation all the wires except zero have a leading H, so crossing the later all-wire H through F leaves just H₀ at the start of the stretch. The X-free single-wire preparation and T gates may reorder the listing of disjoint H but preserve this layout. After this rewrite the chronological circuit consists of an initial single-wire preparation, fanout, the full T layer, then Hadamards and directed CNOTs computing the output parity.

For any basis input the single-wire preparation has support on at most two labels. A fanout permutes labels, and diagonal T gates only multiply their amplitudes by phases. Hence a sparse forward pass capped at two states reaches at least the end of the full T layer. Extending the cut as far as the cap allows is harmless since every remaining gate is Clifford. Conjugating the measured Z through any suffix of this final stretch gives a single signed Pauli at every step. Even if the sparse pass stops at the first Hadamard of readout, the backward pass reaches the cut under the same cap. Contracting that Pauli with the retained state gives the exact expectation. The existing dyadic enclosure only has to round the final probability, and charges zero discarded terms. The retained state and Pauli counts are bounded by two and one respectively. Testing the next sparse Hadamard may temporarily produce up to four candidates. This argument also covers n=1 and all initial control and target bits.

With two retained labels and one Pauli, the number of gate updates is linear in the rewritten circuit length. Basis labels, Pauli masks, and the exact cyclotomic integer coefficients require polynomially many bits in n and the number of gates. An explicit native or QASM description of this family has length at least n. The original bounded trial and a single additional rewrite and bounded trial therefore have polynomial total bit cost on this family. The analyzer can keep its usual escalation for descriptions whose bounded trials fail. Unrestricted BQP would require an all-circuit guarantee on the resources of a suitable simulation.

The all-width support proof and bit-cost analysis are analytical. The Lean companion verifies the local identities in integer numerators. The compiler regression exercises the public analyzer entry points and compares small cases with independent calculations.

A standalone OpenQASM replay with cap two on the all-zero input returned the following certified centers. These large widths exercise the analyzer directly, beyond the 64-wire native source frontend. Each run retained two states and one Pauli and discarded zero terms.

| Wires | Center | Radius | Promise classification |
| ---: | ---: | ---: | --- |
| 4095 | 78622925 / 2³⁰ | 1 / 2³⁰ | no |
| 4096 | 157245849 / 2³⁰ | 1 / 2³⁰ | no |
| 4097 | 458247987 / 2³⁰ | 1 / 2³⁰ | outside promise |
| 4098 | 3 / 4 | 0 | yes |

Lean elaboration with warnings as errors and independent kernel replay passed for all three local identities. The axiom audit reported no axioms for any of them.
