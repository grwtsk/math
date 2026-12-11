# The cubic finite-precision angular decoder

Local source attribution: grwtsk contributors.

The program executes both rounded orbits on the integer backend, installs the refined center using two signed fraction additions, and emits both rational coordinates of the direction. Its execution certificate identifies the output with the named-root decoder and bounds the padded cost including both additions. The theorem certified combines angular correctness and the cubic bound for the same output. A fixed quintic expression tree gives a constant number of quadratic schoolbook word operations per iteration. The dyadic grid bounds each register width, and both iteration counts are linear.

The exponent is the bit length of the supplied conditioning integer. The runtime theorem concerns a bit-serial circuit schedule with fixed port wiring. It assumes a named root and the stated chart and observation promises. The angular test E < |t| is essential. The arc bound is a mathematical postcondition on the returned ray.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `68454b6d76bc75dad30d16a9e2b46b4ffa0bb357d707af9335593c18c504d417`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`bit_gates`, `State`, `executeLoop`, `loop_gates`, `orbit`, `finishFit`, `installWidth`, `Complete`, `calculate`, `execute`, `execute_spec`, `constant`, `execute_bound`, `certifiedAtExponent`, `certified`.

## The returned value and the cost model

The full theorem is `GRWTSK.FieldTheoryAndPolynomials.QuinticBitDecoder.certified`. It constructs a Gaussian-rational direction from a monic real-rational quintic, a rational seed and naming radius, a displacement radius, one Gaussian-rational observation, a nonzero signed probe, and the requested precision. The root equation and membership select the intended branch. Acquisition noise is bounded by ε. The true displacement fits the disk and both charts contract by at most one half.

Let e be the bit length of the dense conditioning integer. The radius bounds and a polynomial Lipschitz bound on the evaluation ball are at most 2^e. At the computed center c the inverse margin m = |P′(c)| − L is at least 2^(−e). The first pass uses p+2e+2 bits to refine the named root. The second pass uses p+1 bits. The rational direction is calibrated by the sign of t. For E = 2^(−p)+ε/m and E < |t| the wrapped angular distance to the physical unit orientation is at most arcsin(E/|t|). The result itself consists of two fractions. The arcsine describes its guarantee and need not be evaluated by the machine.

The dense height H is `Hdata d S t + conditioning.size`. It counts actual numerator and denominator lengths, including the seed, reading, radius and probe, and the bits of the conditioning integer. The bound is `constant * (H+p+1)^3`, where `constant` depends only on the fixed quintic kernel and normalization expressions. At a step with B-bit inputs the fixed expression tree uses O(B²) gates. Projection and inward snapping reset both coordinate denominators. The loop therefore needs O(H+p+1) bits in every register even before reduction to lowest terms. Both loops together use O(H+p+1) steps.

The cost model charges an elementary Boolean gate as one bit operation and uses fixed wiring for register views and shifts. It includes the two center-coordinate installations and rational normalization. Widths and iteration counts specify the bit-serial circuits. The claim covers their padded evaluation on the theorem’s input domain. The naming disk and the physical observation are supplied as inputs.

The concrete signed-probe regression has P(z)=z⁵+z, root zero, t=−1/4, u=i, Y=−257i/1024, R=1/4 and p=8. The exact rational reference returns (0,512/513), which represents the required positive imaginary ray. The low-level smoke check separately compares all pairs of five-bit operands against Euclidean arithmetic, with nonzero divisors for division. These finite examples supplement the universal theorem.

The transitive axiom audit for the main `QuinticBitDecoder.certified` theorem returned `propext`, `Classical.choice` and `Quot.sound`. The [quintic source issue](https://github.com/grwtsk/math/issues/1883) records the publication and verification receipts.
