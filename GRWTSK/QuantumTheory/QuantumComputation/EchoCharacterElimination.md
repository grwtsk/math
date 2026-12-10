# Reducing the precision cost of a cubic measurement gap

Let a real measurement echo on ℓ wires start and end with a full Hadamard layer. Its path polynomial F over the binary field has N = ℓ + h variables, where h counts individual internal Hadamards. Write G(F) for the sum of the signs (−1)^F over all binary inputs. The measured bit has probability p = (1 − E)/2, where

    E = G(F) / 2^(ℓ+h/2) = 2^(h/2) · mean((-1)^F).

The input to the algorithm is the explicit echo or its polynomial with this width and normalization. Polynomial coefficients can be constructed from its gate list. The factor multiplying the mean determines the precision needed. [Montanaro, Proposition 1 and the proof of Proposition 8](https://arxiv.org/pdf/1607.08473)

## Eliminating characters

Write the multilinear Boolean polynomial as F(u,w) = u A(w) + g(w), with operations over the binary field. The following steps use unnormalized integer gaps.

- If A is zero, delete the unused bit u and multiply the residual gap by two. If A is one, the gap is zero.
- If A is nonconstant affine, write A = v + a(w') for a pivot bit v distinct from u. Sum over u, which forces v = a(w'). Remove both bits, substitute a into g, and multiply the residual gap by two. Each substitution of an affine function preserves degree at most three. The factor accounts for the two agreeing values of u after the unique value of v is fixed. [Lean identity for arbitrary residual weights](EchoCharacterElimination.lean)

One can find every direction eligible for such a step without enumerating bases. From the cubic coefficients form the third additive derivative T of F. Its coordinate for three distinct indices is the coefficient of that squarefree cubic. A direction d makes F(x+d)+F(x) affine exactly when T(d,−,−) vanishes. The quadratic coefficients of that difference are precisely the coordinates of this contraction. Solve the homogeneous linear system over the binary field with one row per pair of indices. For any nonzero solution d choose a pivot index i in its support. Substitute x_i = y_i and x_j = y_j + d_j y_i for j distinct from i. In these coordinates the direction is the i-th axis. Terms containing y_i give its affine cofactor. This procedure finds an available step, with no assertion of optimality about the sequence of pivots.

At most N steps occur. At all times there are O((N+1)^3) possible monomials, including the constant. Sparse multilinear expansion, cancellation of duplicate monomials in characteristic two, and binary Gaussian elimination all take polynomial bit time. Searching for the kernel, changing coordinates and reading a supplied pivot schedule have this same bound. Each step must apply to the current polynomial.

Suppose r nonconstant-affine pivot steps and s free-bit steps give a residual cubic g on N' = N − 2r − s variables. Then

    G(F) = 2^(r+s) G(g),
    E = 2^((h−2r)/2) · mean((-1)^g).

The second identity measures the precision saved by elimination. A pivot halves the multiplier, and a free-bit deletion leaves it unchanged. If a constant-one cofactor appears the exact result is E = 0. Any residual quadratic can be summed exactly by pair elimination. More generally a logarithmic cubic hitting set in explicit coordinates gives an exact polynomial-time residual method. [Montanaro, Proposition 13](https://arxiv.org/pdf/1607.08473)

## A deterministic additive estimator for the residual cubic

Put j = max(0,h−2r). If j = O(log L), where L is the bit length of the explicit circuit input, the following algorithm estimates p in deterministic polynomial time, even when g has no known small cubic hitting set. A deterministic schedule of the reductions above is sufficient if its own r passes this check. A polynomial-time finder for a universally favorable schedule is a further requirement for a universal simulation.

1. Set δ = 2^(−4−ceil(j/2)). Construct an explicit generator for binary degree-three polynomials with sign-mean error at most δ. Enumerate all its seeds, evaluate (−1)^g, and sum their signs in an integer. Divide by the number of seeds to obtain the rational mean estimate B.
2. Use E' = 2^((h−2r)/2) B. Its distance from E is at most 1/16. Thus (1 − E')/2 has error at most 1/32. If a dyadic answer is needed, round this last number to absolute error at most 1/32 and clip to [0,1]. This gives error at most 1/16 on the supplied real circuit. A prior uniform synthesis with probability error at most 1/32 still leaves the original probability error below 1/8. To estimate the original probability, synthesize the unamplified circuit. Bounded-error decision allows separate amplification.

For explicit uniformity, use a field of size 2^k with 2^k ≥ max(1,N') (16/δ)^4. One small-bias vector has coordinates (u · v^i) for 0 ≤ i < N', where u and v are independent uniform field elements and the dot is the binary inner product of their coefficient vectors. For each nonempty parity of the output, averaging over u leaves precisely the probability that its nonzero polynomial in v vanishes. This is at most (N'−1)/2^k by the root bound. XOR three independently generated vectors. Viola's degree-three theorem bounds the sign-mean error by 16 times the fourth root of the linear bias, hence by δ. A zero-variable residual can be evaluated directly. [Viola, Definition 1 and Theorem 2](https://www.khoury.northeastern.edu/home/viola/papers/d.pdf)

Choose the least such k. A field representation can be found deterministically by enumerating monic binary polynomials of degree k and testing for irreducibility, even by trial division by all monic polynomials of degrees up to k/2. This initialization takes 2^O(k) bit time. There are 6k binary seed bits, with k = O(log(N'+2) + j). Each field operation, multilinear evaluation and seed-counter update has polynomial bit cost in L and k. The exact seed sum uses O(k) bits. The residual scaling has a signed half-integer exponent of magnitude O(N+h). Dyadic arithmetic and integer squaring or an integer square root suffice for the final rounding, including odd exponents. The total bit time is poly(L) · 2^O(j). This is a theoretical enumeration bound. It can be much slower than exact quadratic elimination.

## Precision barrier for universal seed enumeration

For a fixed sampler with M equally weighted seeds and distribution μ on R = 2^N' labels, let μ̂(a) = Σ_x μ(x)(−1)^(a·x). Character orthogonality gives Σ_a μ̂(a)^2 = R Σ_x μ(x)^2 ≥ R/M. If it fools all nonconstant linear sign tests to error δ, the same sum is at most 1 + (R−1)δ². Thus M ≥ R/(1+(R−1)δ²). Where both N' and h−2r grow linearly, uniform fooling at precision proportional to 2^(−(h−2r)/2) can require exponentially many seeds. This concerns a single distribution required to fool all linear tests. It does not constrain an estimator that exploits the particular echo, or only decides the sign on promised inputs.

For the connected cubic echo, summing each intermediate Hadamard multiplier enforces one equality between the two copies of the data register (with a flip on the output wire). Here r = ℓ and h = 2ℓ. The surviving phase is the derivative of a cubic, hence quadratic, and has an exact polynomial-time evaluation. Its raw path polynomial needs exponentially many affine pieces on which it becomes quadratic. This exemplifies the difference between restricting the domain and summing a character that cancels most of it. [Connected promised echo and affine restriction bound](CubicEchoAffineRestrictions.md)

## Quantifiers and evidence

A single deterministic polynomial-time estimator for all explicit circuit probabilities to additive 1/8 would decide every PromiseBQP problem and therefore every total BQP language. Conversely, the collapse of PromiseBQP to PromiseP yields a circuit estimator by threshold queries with a gap, allowing arbitrary answers in each query's promise gap. This converse assumes the promise-class collapse. An oracle relative to which total P equals BQP but PromiseBQP lies outside PromiseP/poly illustrates why the distinction matters. The oracle is evidence about relativizing arguments. [Three-query reduction](PromiseBisection.md) · [Result 1 and Theorem 4.6](https://arxiv.org/html/2609.07945v1#S4)

For unrestricted echoes the analysis yields neither a logarithmic j bound nor a different universal polynomial-time sign estimator. The finite fixture passed 457 checks of exact gaps and residual directions against truth tables, and 257 Hadamard-pair gap scaling checks. Lean 4.34.1 elaborated the two pivot identities with warnings as errors. Module-local kernel replay succeeded, with dependencies on propext, Classical.choice and Quot.sound. The normalized complexity bounds are mathematical arguments using the cited generator theorem. The fixture exercises the elimination stage. It does not benchmark the seed enumeration or certify the end-to-end reduction in Lean. [Verification fixture](../../../verification/echo_character_elimination.py)
