# A fanout family with a three-term probability certificate

For every width $n\ge2$, retaining three Pauli coefficients suffices to enclose the output-one probability on this family. The total charge for all omitted coefficients, including upward rounding, is less than $0.083$. In the explicit lossless state/Pauli model described below, even the best cut needs $2^n$ intermediate records. Width counts qubits, and every input wire starts in $|0\rangle$.

## Circuit and orientation

Wire 0 supplies the measured output. Execute the following gates in chronological order.

1. Apply $H,T,H,T$ to wire 0.
2. Apply $H$ to each wire $1,\ldots,n-1$, then $T$ to each of these wires.
3. Apply $\mathrm{CX}(0,j)$ for $j=1,\ldots,n-1$.
4. On wire 0 execute `hdhthdhdhththdhdhththth`, where `h` means $H$, `t` means $T$ and `d` means $T^\dagger$. Measure $Z_0$.

There are $m=3n+24$ gates. The closing word is visited in reverse order, `hthththdhdhththdhdhthdh`, when computing the pullback $O\mapsto U^\dagger O U$. Let $q=1/\sqrt2$. Starting from $(x,y,z)=(0,0,1)$ for $xX+yY+zZ$, each letter acts by the following recurrence.

| Letter | New coefficient triple |
| --- | --- |
| `h` | $(z,-y,x)$ |
| `t` | $(q(x+y),q(y-x),z)$ |
| `d` | $(q(x-y),q(x+y),z)$ |

The result, in the order $X,Y,Z$, is
$$\frac{1}{64}\bigl(-18+12\sqrt2,\;-6+5\sqrt2,\;6+41\sqrt2\bigr).$$
Both tail magnitudes are below $c=17/1000$, and the $Z$ coefficient exceeds $0.99$. Squaring the rational endpoints verifies $1.414213<\sqrt2<1.414214$, which suffices for all three comparisons.

## Cut and discarded mass

Choose the longest forward prefix whose state has at most three nonzero basis amplitudes at every step. The four preparation gates leave exactly two nonzero amplitudes on wire 0, of magnitudes $|1+e^{i\pi/4}|/2$ and $|1-e^{i\pi/4}|/2$. The first ancilla Hadamard produces four nonzero amplitudes. Thus the cut follows the preparation. At width one there is no ancilla or lossy step, and the entire circuit fits the exact forward calculation.

Starting from the end, the closing word always has at most three Pauli terms. Fanout preserves $Z_0$ and appends an $X$ on every ancilla to each of the two tails. At the $j$th backward ancilla $T$, every retained tail has $X$ on this fresh wire. The two children replace it with $X$ and $Y$, each with $q$ times the parent's magnitude. Different parents have distinct labels away from this fresh wire, so their children cannot coalesce. All tail labels still have $X$ or $Y$ at wire 0, distinguishing them from $Z_0$.

Use $S$ dyadic ticks per unit with $S\ge4096(m+1)\cdot3$. Score each term of weight $w$ by $\lceil S|w|\rceil$. Keep the three highest scores. The dominant $Z_0$ never branches and its gap from every tail exceeds $1/S$. Any two of the four children may therefore survive, including ties after rounding. Independently of this choice, the retained tail magnitudes are at most $cq^j$. No later ancilla Hadamard branches. Exactly two terms are discarded at each of the $r=n-1$ splits.

The total raw discarded mass is at most $2c\sum_{j=1}^r q^j\le 2c/(\sqrt2-1)$. Upward rounding adds at most $2r/S$. Their sum is below $0.083$ since $r\le m$ and $1/(\sqrt2-1)=1+\sqrt2$. This fits the charge budget $1/4-1/S$ at every step. The exact output probability differs from the retained estimate by less than $0.0415$. Rounding the interval endpoints outward to enclose the retained center adds at most another $1/S$ on each side. [Truncation theorem](ObservableTruncation.lean)

The prepared state's $Z_0$ expectation is $1/\sqrt2$. The two retained tails can reduce the expectation by at most $0.034$, so the retained expectation exceeds $0.665$. The probability enclosure lies strictly below $1/3$ even after the discarded-mass and grid allowances.

## Support and cost

The capped traversal makes $O(n)$ gate updates on at most three retained terms, with at most six raw Pauli candidates per gate. These counts refer to records and arithmetic operations. Wire masks and exact algebraic integers may require $O(n)$ bits. Arithmetic and mask operations have polynomial bit cost for this family.

Consider an exact cut algorithm that explicitly stores every nonzero basis amplitude on the forward side and every coalesced nonzero Pauli string on the backward side. If the cut follows the last ancilla Hadamard or occurs later, the forward traversal has reached all $2^n$ basis states. If the cut is earlier, the backward traversal has crossed every ancilla $T$. Each split then doubles the number of distinct tail strings, giving $1+2\cdot2^{n-1}$ nonzero Pauli terms. The all-forward cut attains a peak of $2^n$, so the minimum over exact cuts is $2^n$.

The product structure also gives a short exact calculation. The two control branches leave the ancillas in product states with overlap $\langle T+|X|T+\rangle^{n-1}=q^{n-1}$. Hence the output density matrix before the closing word retains its diagonal and multiplies its two off-diagonal entries by $q^{n-1}$. The support comparison concerns the two explicit representations and their cuts. It gives no general lower bound for classical computation.

## Verification scope

The companion Lean theorem bounds the finite geometric sum plus upward rounding for every split count and sufficiently fine grid. The gate recurrence, support induction, cut optimality and bit-cost discussion above are mathematical arguments outside that Lean theorem. The operator-norm error conversion has its own checked statement with hypotheses on the exact conjugation and discarded decomposition. [Finite budget theorem](SparseRotationFamily.lean) · [Operator-norm theorem](ObservableTruncation.lean)

Lean 4.34.1 elaborated the finite budget theorem with warnings as errors against Mathlib revision `d13f23b723b8a846827a245b89c10fc7d3f11612`. Module-local kernel replay passed. The theorem's axiom dependencies are `propext`, `Classical.choice` and `Quot.sound`. A separate exact rational-pair calculation checked the closing-word coefficients. Fresh replay of the full imported environment and independent mathematical review remain open.
