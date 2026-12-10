# A constant-gap determinant for two nearby permutation endpoints

Use the endpoint promise for a unitary gate word F on a d-dimensional space. The two centers are I and a fixed permutation Π with exactly two disjoint transpositions, rank(F−I)≤2, rank(F−Π)≤2, and the operator distance to one center is at most 1/4. Define the scalar

    D(F) = det((I+F)/2).

This has a constant modulus gap for **every** promised word. Near I, at most two eigenvalues λ differ from one, by unitarity and the rank condition. Each satisfies |(1+λ)/2|²=1−|1−λ|²/4≥63/64. Since the remaining factors equal one, |D(F)|≥63/64. Near Π take the two-dimensional negative eigenspace of Π. On that space (I+F)/2 has operator norm at most 1/8. By the singular-value min-max principle its two smallest singular values are ≤1/8. All singular values are at most one by unitarity, so |D(F)|≤1/64. This direction does not require a rank bound. The absolute determinant of F itself is one in both cases. [Endpoint promise and reduction](TwoPointReflection.md) · [Checked scalar identities](EndpointDeterminant.lean)

A deterministic estimate of |D(F)| with additive error 1/8 suffices to select the endpoint, by thresholding at 1/2 with small values identifying Π. Conversely a correct selector gives such an estimate by returning one for I and zero for Π. Applied **separately to each fixed uniform all-input endpoint family**, a polynomial-time method is equivalent to total P=BQP. A single polynomial-time method for arbitrary gate words satisfying the promise has the corresponding PromiseBQP-complete decision consequence. Computing a determinant from d² explicit entries in polynomial time in d would still be exponential time in the number of qubits. The issue is computing the invariant from the short gate word.

## Fidelity and exterior powers on the reduction

On the specific reflection product of the reduction, the spectrum consists of d−2 ones and a reciprocal pair λ, λ⁻¹, counting trivial eigenvalues when necessary. The product of the two rank-one reflections has determinant one. With p the underlying output-one probability, their trace identity gives λ+λ⁻¹=4(1−p)²−2. Thus

    D(F) = (2+λ+λ⁻¹)/4 = (1−p)².

This equals the fidelity of the clean no-output reference with the compute-copy-uncompute state. It uses the *squared* pure-state overlap. Theorem 12 of Rethinasamy, Agarwal, Sharma and Wilde explicitly concerns a promise problem, gives membership for inverse-polynomial gap and hardness even with exponentially close fidelity endpoints. Its application here is consistent with both the fixed-family quantifier and the separate raw promise problem. [Theorem 12 and equations (150)–(156)](https://arxiv.org/pdf/2108.08406#page=28)

For 0≤k≤d and normalized trace on the kth exterior power, expanding (1+t)^(d−2)(1+λt)(1+λ⁻¹t) gives

    Tr(∧ᵏF) / binom(d,k)
      = 1 − 4[1−(1−p)²] k(d−k)/(d(d−1)).

Indeed the correction before normalization is (λ+λ⁻¹−2)binom(d−2,k−1), using zero binomials outside their range. Fixed k, or k polynomial in the wire count, suppresses the gap by O(k/d). At k=d/2 the normalized trace *does* have a constant gap. Its encoded dimension is binom(d,d/2) and its scalar is an affine function of the original fidelity. No bit-time bound for computing that value from an arbitrary short description follows from the exterior identity. For ordinary positive powers of F, all normalized traces stay within 4/d of one since only two eigenvalues can differ from one.

A positive restricted criterion is an explicit factorization F−I=UV* of inner dimension at most two with deterministically computable entries of the small Gram matrix V*U. Sylvester's determinant identity gives D(F)=det(I₂+V*U/2), padding a missing column by zero. Given a uniformly found representation with polynomial bit lengths, exact Gram contraction, or sufficiently accurate contractions with polynomially bounded entry magnitudes, this gives a polynomial-time endpoint selector. Existence of rank-two factors alone gives no algorithm for finding them or contracting their columns. On the reflection construction their relevant overlap is the clean-state fidelity above.

## Exact modular traces can conceal a counting problem even near the identity

There is one uniform family for which every input is an identity-endpoint instance, yet two evaluations of its exact unnormalized trace modulo an odd integer M recover the number of satisfying assignments of an arbitrary formula modulo M. This makes an exact modular trace a substantially different target from the coarse endpoint determinant on that family.

Let a Boolean formula with m explicitly counted variables have s satisfying assignments. For c∈{1,2} put N=m+10 and Q=2ᴺ. Make a reversible circuit on N fair bits that accepts the s strings consisting of a designated ten-bit prefix and a satisfying m-bit assignment, together with c specified strings outside that prefix. There are at least two available dummy strings even at m=0. Choose them independently of the assignment count. Take p_c=(s+c)/Q. This circuit and its inverse have polynomial size. Parse malformed inputs into a fixed valid identity-side preparation. Padding N by any polynomial amount permits stronger endpoint precision. Uniform generation, including reversible Boolean evaluation and the two-reflection transformation, takes polynomial time. With the displayed N, 0<p_c≤3/1024, so 2 sqrt(1−(1−p_c)²)<1/4, proving the identity-side promise on every input. Both rank differences can be exactly two because 0<p_c<1.

Let d_c be the readily known power-of-two dimension for this circuit and T_c its unnormalized trace. In the modular computations the rational dyadic T_c=d_c−4+4(1−p_c)² is reduced by inverting its power-of-two denominator. Subtracting the two traces after their dimension adjustments gives

    Δ = (T₂−d₂) − (T₁−d₁) = 4(2s+3−2Q)/Q².

It follows that 8s=Q²Δ−12+8Q modulo M. Eight is invertible for every odd modulus, including composite M. Thus the two residues determine s mod M. A bit-time algorithm accepting binary M could use one M>2^m with O(m+1) bits to recover s exactly in two evaluations. Even if limited to small prime moduli, enough primes to give product >2^m can be found and used in polynomial time (e.g., enumerate the first m+1 odd primes by a sieve, using the standard bound on the nth prime); CRT then recovers s. For one fixed odd prime the conclusion is recovery of the count modulo that prime. This is a counting reduction, not a hardness assumption. An algorithm that outputs just the correct endpoint on this family returns the same answer on every input. [Valiant, counting satisfying assignments](https://epubs.siam.org/doi/10.1137/0208032)

The endpoint inequalities on full matrices, equivalences of decision problems and counting reduction are analytic. The Lean companion checks eight scalar, combinatorial and finite-difference results, with warnings as errors and independent kernel replay. Its axiom audit uses only subsets of propext, Classical.choice and Quot.sound. Finite exact tests cover 614 exterior traces, 18 phase pairs and 134 modular count reconstructions. [Exact fixture](../../../verification/endpoint_determinant.py)
