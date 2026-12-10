# A 2-adic lower bound on conditioning depth for exact echo sums

A signed path sum can force a long sequence of affine binary restrictions even when the evaluator may change coordinates and eliminate nonlinear two-bit characters exactly between restrictions. We give bounded-error measurement circuits with a linear gate list for which some branch must use linearly many restrictions. The bound concerns exact trees terminating in quadratic sums. The circuits have elementary acceptance formulas, so approximate decision remains easy on this family.

## An exact-tree invariant

For any Boolean function $f$ on an $N$-dimensional binary affine space put $G(f)=\sum_x(-1)^{f(x)}$. For $G\ne0$ write $\nu_2(G)$ for the exponent of two in $|G|$, and set
$$
 D(N,G)=N-2\nu_2(G).
$$
Consider a finite exact evaluation tree with the following operations, in any order.

- Invertible affine coordinate changes preserve dimension and signed gap. Adding a constant may record an overall sign.
- A restriction branches on a nonconstant affine linear bit, producing two $(N-1)$-dimensional restricted gap sums that add to $G$.
- A free direction, one in which the function is constant along every orbit, deletes one coordinate and extracts a factor of two. A direction of constant first difference one certifies a zero gap.
- A two-bit character pivot uses independent translation directions $u,v$ with $\Delta_u\Delta_v f\equiv1$. In coordinates $s,t$ in these directions and the remaining coordinates $x$, write $f=st+sA(x)+tB(x)+C(x)$. The coefficient of $st$ is one by the difference hypothesis. Summing over $s$ forces $t=A(x)$ and gives
  $$G(f)=2G(C+AB).$$
  This removes two coordinates. Arbitrarily large degrees of $A,B,C$ and the residual are allowed. Any direction with nonconstant affine first difference admits such a partner by choosing a direction that flips that affine function.
- A leaf may certify zero or evaluate a polynomial of degree at most two on its remaining coordinates.

**Depth theorem.** For $G(f)\ne0$, every such tree has a root-to-leaf path containing at least $\max(0,D(N,G(f)))$ restriction steps.

Follow a nonzero gap along the tree. A two-bit pivot sends $(N,G)$ to $(N-2,G/2)$, preserving $D$. Deleting a free bit increases $D$ by one. At a branch, at least one nonzero child has valuation at most the parent's valuation. Otherwise both child sums would be divisible by $2^{\nu_2(G)+1}$, and their sum would be divisible too. Follow that child. Its $D$ is at least $D_{\rm parent}-1$. More generally, a block step may delete $b$ variables and extract any nonzero signed integer $c$ when $G_{\rm parent}=cG_{\rm child}$ and $2\nu_2(c)\ge b$. It increases $D$ by $2\nu_2(c)-b$. This includes discarding a separated quadratic block with nonzero gap, by the divisibility calculation below. All these relations survive arbitrary affine changes between steps.

For any quadratic $q$ on $k$ variables,
$$
 G(q)^2=\sum_{u}\sum_x(-1)^{\Delta_u q(x)}.
$$
Each inner sum is zero or $\pm2^k$ since its exponent is affine. Hence $2^k$ divides $G(q)^2$. On the followed path $G(q)\ne0$, so $2\nu_2(G(q))\ge k$ and $D_{\rm leaf}\le0$. This proves the theorem. The quadratic orthogonality calculation also gives the familiar Walsh spectrum of a quadratic Boolean function. [Carlet, *Boolean Functions for Cryptography and Coding Theory*, §5.2, eq. (5.10)](https://www.math.univ-paris13.fr/~carlet/book-fcts-Bool-vect-crypt-codes.pdf)

For comparison, $\sum_{i=1}^r a_i b_i c_i$ on disjoint triples has gap $6^r$. The bound gives depth at least $r$, attained by querying the $r$ coordinates $a_i$ and stopping at quadratic leaves. Thus adding two-bit character pivots, even with arbitrary nonlinear substitutions, preserves this particular worst-path lower bound. The invariant also tolerates inserting a reverse two-bit pivot that adds two coordinates and divides the residual's outside scalar by two.

## Actual measurement echoes of linear gate count

Fix $n\ge3$ and $m=n^2$. Prepare $m$ independent fair data bits on $m$ wires by Hadamards on zero inputs. Use $n$ clean flag wires, $n-2$ reusable scratch wires and a clean measured target $t$. To toggle a flag by the AND of $n$ controls, compute their first $n-1$ prefix AND into a chain of $n-2$ scratch wires. Use one Toffoli with the last control and the final scratch to toggle the flag. Reverse the first $n-2$ Toffolis to clear scratch. This costs $2n-3$ Toffolis and preserves the control values.

Divide the data into $n$ blocks of $n$ wires. Apply this gadget once per block to its own flag, always reusing the same scratch. Apply it once more with the $n$ flags as controls to toggle $t$. On every data basis state, $t$ now holds its $m$-fold AND. The flags may remain correlated with the input. Reversible gates preserve the basis labels of the original data, so the probability of any target event is its fraction of uniform data strings.

For both a nontrivial baseline and its complement, prepare two more independent fair bits $b,c$. Apply a Toffoli with controls $b,c$ and target $t$, then optionally apply $X_t$ according to $\epsilon\in\{0,1\}$. The final sample is
$$
 t=\operatorname{AND}_m(x)\oplus(bc)\oplus\epsilon .
$$
The physical width is $\ell=m+2n+1$. Before the optional complement there are $(n+1)(2n-3)+1$ Toffolis and $m+2$ single-wire Hadamards for the fair bits. Replace each Toffoli by $H_t\,CCZ\,H_t$ on its own target and write $X=HZH$. Two initial full Hadamard layers can expose the outer boundary required by the path convention while acting as identity. This is a uniform family of $\Theta(m)$ individual gates over $H,Z,CCZ$, including the added boundary layers.

Let $E_\epsilon=\langle0|U_\epsilon^\dagger Z_t U_\epsilon|0\rangle$. Independence gives
$$
 E_\epsilon=(-1)^\epsilon(1-2^{1-m})/2
             =(-1)^\epsilon(2^{m-1}-1)/2^m.
$$
Thus the probability of measuring one is $1/4+2^{-m-1}$ for $\epsilon=0$ and $3/4-2^{-m-1}$ for $\epsilon=1$. Both satisfy the $1/3,2/3$ decision promise.

Form the raw cubic echo polynomial $F$ with $\ell$ physical wires and $h$ internal Hadamards, keeping its entire declared domain $N=\ell+h$. Its normalization is $G(F)=2^{\ell+h/2}E_\epsilon$. Here $h$ is even because each Hadamard in $U_\epsilon$ occurs twice in the echo and the two symmetric boundary layers have been excluded. Extending $\nu_2$ to nonzero dyadic rationals by subtracting the denominator exponent yields
$$
 D(N,G(F))=-\ell-2\nu_2(E_\epsilon)
           =2m-\ell=m-2\sqrt m-1.
$$
The numerator $2^{m-1}-1$ is odd, so cancellations in the raw sum leave exactly this valuation. Inserting symmetric $HH$ pads does not affect the formula. A subtree reached by any prefix of legal pair pivots and free-bit deletions inherits at least this depth requirement. [Montanaro, *Quantum circuits and low-degree polynomials over* $\mathbb F_2$, Propositions 1 and 8](https://arxiv.org/pdf/1607.08473v1)

Omitting $b,c$ and their Toffoli gives probabilities $2^{-m}$ and $1-2^{-m}$. It saves two wires and increases $\nu_2(E_\epsilon)$ by one, leaving the same depth bound. In both versions a constant-accuracy estimate already distinguishes the two displayed probabilities for a given complement convention. Exact valuation can change under a tiny additive perturbation. A tree with a long path can also have few leaves. The theorem establishes worst-path depth for the specified exact reductions, without a running-time lower bound for general bounded-error decision.

The finite fixture checks the branch and pivot arithmetic on arbitrary four-bit Boolean truth tables. It verifies the clean-scratch AND circuit on all fair inputs through nine data bits and uses independent integer Hadamard/diagonal matrices to recover the signed raw gaps of small echoes. A separate four-wire construction gives a family on a fixed number of wires and a concrete tree with signed-power-of-two quadratic leaves. [Four-wire dyadic construction](DyadicBranchDepth.md)

The accompanying Lean module proves common divisibility and the depth bound by structural induction. Its arithmetic tree permits arbitrary block scalars satisfying the valuation condition above and arbitrary leaf values satisfying the quadratic divisibility contract. Lean 4.34.1 checked the module with warnings as errors and module-local kernel replay succeeded. Both theorems use only `propext` and `Quot.sound` in the transitive axiom audit. The leaf contract for Boolean quadratics, its application to the mixed reductions, and the circuit construction are justified analytically above. Their end-to-end Lean formalization is NOT_RUN. [Arithmetic tree theorems](EchoConditioningDepth.lean) · [Verification fixture](../../../verification/echo_conditioning_depth.py)
