# Exact acceptance and cutoff for the modified GHZ family

Authors: grwtsk contributors

Prepending $H_0,T_0,H_0,T_0$ to the dense GHZ encoder forces the pinned analyzer's default doubling schedule to reach a cap of $2^n$ for every $n\ge2$. The probability also has a direct constant-size expression. On zero input, widths equal to 1 or 5 modulo 8 lie in the promise gap. The other six residue classes include infinitely many yes and no instances.

## Implementation and domain

The reference is scaffold Git commit `09e01feedb3146ce9c05d5e69ca5ea2e8ccd9a8a`. The Git trees for `compiler/analysis` and `compiler/selfhost` are `37c1d40dadb75a0a675fdb5dae0da73a9ddc8ab8` and `e331fadfa0722823dcbef7652628e7872be14b83`. In `compiler/tests/approximation.py`, blob `9ebf25cd3fe68d78a2a4872e14128662f3870a4a`, `ghz_via_parity` and `test_late_extensive_phase_layer_still_requires_retry` specify the circuit. The target is `--approximate`, including its explicit `--max-terms` trials.

Let $n\ge1$. Wires are numbered from zero, and wire zero is the low bit. Gates below act in chronological order. Start with the four gates above. Follow them by $H_0$, then $H$ on every wire, CNOTs $j\to0$ for $1\le j<n$, and $H$ on every wire. Finish with $T$ on every wire, $H$ on every wire, and CNOTs $i\to n-1$ for $0\le i<n-1$. Each range runs in increasing order. The queried output bit is $n-1$.

The native frontend accepts widths 1 through 64 and a maximum of 4,096 logical gates. These circuits have $6n+3$ logical gates. The encoder's adjacent $H_0,H_0$, at original zero-based positions 4 and 5, cancel. Each further possible pair of Hadamards on one wire has an intervening $T$ or a noncommuting CNOT on that wire. All phases are forward $T$ gates, and no directed CNOT repeats. These facts also cover the empty CNOT ranges at width one. Consequently `circuit.c` emits $6n+1$ operations, in the original order with positions 4 and 5 removed. For $n>64$ the unbounded family is input directly as OpenQASM in this same reduced order. This distinction matters for an asymptotic lower bound.

## Probability and promise

Write $b_0$ for the initial control bit and $s$ for the number of ones on wires $1,\ldots,n-1$. Conjugating the fan-in CNOTs by full Hadamard layers reverses their directions. Immediately before copying the control to the other wires, the control has therefore seen $HTHT$ in chronological order and one more $H$. Starting from $|0\rangle$, its Bloch vector at this point is $(1/\sqrt2,1/2,1/2)$. Here $H$ sends $(x,y,z)$ to $(z,-y,x)$, and $T$ rotates $(x,y)$ by $+\pi/4$. The input $|1\rangle$ negates all three components.

The two branches of the fanout have Hamming weights $s$ and $n-s$. The full $T$ layer rotates their relative phase by $\phi=(n-2s)\pi/4$. The terminal parity readout after the Hadamards measures $X^{\otimes n}$, which exchanges the branches. Its expectation $E$ and the probability $p$ of output one are

$$
E=(-1)^{b_0}\left(\frac{\cos\phi}{\sqrt2}-\frac{\sin\phi}{2}\right),
\qquad p=\frac{1-E}{2}.
$$

The table uses $s=b_0=0$. The promise thresholds are $p\le1/3$ and $p\ge2/3$.

| $n\bmod8$ | $4E$ | Promise decision |
|---:|---:|---|
| 0 | $2\sqrt2$ | no |
| 1 | $2-\sqrt2$ | outside promise |
| 2 | $-2$ | yes |
| 3 | $-2-\sqrt2$ | yes |
| 4 | $-2\sqrt2$ | yes |
| 5 | $-2+\sqrt2$ | outside promise |
| 6 | $2$ | no |
| 7 | $2+\sqrt2$ | no |

For other basis inputs use row $n-2s\bmod8$, negating $E$ when $b_0=1$. For example, the exact probability at width six on zero input is $1/4$.

## Why the pinned schedule exhausts the cap

Take an explicit integer cap $K=2^m$ with $0\le m<n$. The first Hadamard after the first $T$ is at emitted index 2. The suffix beyond that cut has $n+1$ phase gates, so the internal cap minimum in `approximate` leaves $K$ unchanged.

After the prepended four gates both control amplitudes are nonzero because the control's $Z$ expectation is then $(-1)^{b_0}/\sqrt2$. The reduced encoder applies $H$ to wires $1,\ldots,n-1$, each still in a single basis state. Each Hadamard doubles support without cancellation, up to $2^n$, before any late $T$. The forward loop stops at index 0 for $m=0$, or at index $m+3$ for $m\ge1$. These are the zero-based indices of the first gates whose candidates exceed the cap. The result holds for all basis inputs.

From the opposite end, the parity CNOTs send the queried $Z$ to $Z^{\otimes n}$, and the final Hadamards send it to $X^{\otimes n}$. Backwards through $r$ distinct late $T$'s, the observable has precisely $2^r$ distinct Pauli strings because each processed $X$ becomes $(X-Y)/\sqrt2$. All coefficients have absolute value $2^{-r/2}$. No keys collide. At $r=m+1$ the first overflow has $2K$ candidates. Removing the $K$ excess terms costs

$$
D=K\,2^{-(m+1)/2}=\sqrt{K/2}\ge1/\sqrt2.
$$

This is a lower bound on the implementation's charge, irrespective of ties. In `approximate.py`, `_floor_scaled` computes an exact floor on the dyadic grid. For a negative radical coefficient it uses $-1-\lfloor\sqrt{2b^2-1}\rfloor$. For a positive scaled coefficient `_charge` takes the negative floor of its negation, and for a negative one it negates its floor. Both give the ceiling of the absolute value. Upward rounding only increases $D$. The remaining budget at this first overflow is $1/4-2^{-B}$, with $B=12+\operatorname{bitlength}(\#\mathrm{gates}+1)+\operatorname{bitlength}(K)$. Hence `_backward` returns inconclusive before discarding a term.

In the reduced program the late $T$ layer occupies indices $3n+2,\ldots,4n+1$. The overflow occurs at $4n+1-m$, above both the forward stop and the affine-phase prefix boundary 2. The fallback requires `overflow_gate < prefix`, so it cannot rescue this trial. At cap $2^n$ the forward state fits at every step, the sparse cut reaches the end, and the result is certified. The default schedule starts at 4. Its first certified cap is $2^{\max(2,n)}$, with $\max(1,n-1)$ attempts. Width one is the exception to “first certified default cap equals $2^n$.”

This lower bound concerns the scheduled powers of two. A non-power cap can succeed below $2^n$. At width six, the trial at $K=63$ discards one of 64 terms with charge $1/8$ and certifies an interval containing $1/4$. A bounded trial returning inconclusive gives no decision about the underlying instance. On the unbounded QASM family the successful forward trial stores $2^n$ amplitudes on this schedule. The closed form above evaluates the same family directly. The obstruction is specific to the pinned representation, budget, and fallback.

## Finite replay and evidence

[The verifier](verify_modified_ghz_cap.py) reads the named Git objects from a local scaffold repository, runs the pinned bootstrap in a temporary directory, and uses the resulting stage 2 compiler to emit each native program. From the directory containing this note, run `python3 verify_modified_ghz_cap.py /path/to/scaffold` with the compiler's C, Clang, and Rust toolchains available.

The replay checked the exact emitted gate list at all 64 native widths, 286 bounded failure probes with the predicted forward cut and overflow index, the adaptive endpoints at widths 1 through 12, the successful $K=63$ control, and the pinned exact Pauli evaluator's probabilities on all 510 basis inputs at widths 1 through 8. The finite calculation uses Pauli expansion independently of the Bloch-vector evaluation. The identities above supply the all-width argument. This companion extends [the affine phase derivative analysis](AffinePhaseDerivative.md). Its own Lean elaboration, kernel replay, and axiom audit are **NOT_RUN**.
