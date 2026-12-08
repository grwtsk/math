# A divisor sum for Zagier-reduced forms of discriminant n² + 4

For every integer \(n\ge 1\), let \(a(n)\) count the integer triples \((A,B,C)\) with \(A,C>0\), \(B>A+C\), and \(B^2-4AC=n^2+4\). Count each reduced form once, including imprimitive forms. Write \(\tau(r)\) for the number of positive divisors of \(r\). Then
\[
  2a(n)=\sum_{k=0}^{n}\tau\!\left(k(n-k)+1\right).
\]
This is the formula proposed by Ridouane Oudra on December 3, 2026, in revision 32 of OEIS A257008. Barry R. Smith's work gives the reduction convention and its relation to continued fractions. The argument below starts directly from the coefficients of the forms. [Versioned conjecture](https://github.com/oeis/oeisdata/blob/b5f459a426058137534dafd7641a5a414e40e758/seq/A257/A257008.seq) · [Smith, *Reducing Quadratic Forms by Kneading Sequences*](https://cs.uwaterloo.ca/journals/JIS/VOL17/Smith/smith5.html)

## Proof

Fix \(n\). Consider all triples \((k,h,j)\) with \(0\le k\le n\), \(h,j\ge1\), and \(hj=k(n-k)+1\). At each \(k\), choosing the positive divisor \(h\) uniquely determines \(j\). Thus the sum in the statement counts these triples.

Exactly one of \(h>n-k\) and \(j>k\) holds. If both fail then \(hj\le k(n-k)\). If both hold, integrality gives
\[
 hj\ge(n-k+1)(k+1)=k(n-k)+n+1>k(n-k)+1.
\]
The involution \((k,h,j)\mapsto(n-k,j,h)\) exchanges the two alternatives. Precisely half of the triples therefore satisfy \(h>n-k\), including at the endpoints.

It remains to identify this half with the forms being counted. Put \(t=2k-n\) and set
\[
 A=h,\qquad B=2h+t,\qquad C=h+t-j.
\]
For a selected triple, \(C=(h-(n-k))+(k-j)>0\), and \(B-A-C=j>0\). Its discriminant is \(t^2+4hj=n^2+4\).

Conversely, given a reduced form set \(h=A\), \(j=B-A-C\), and \(t=B-2A\). Both factors are positive and \(t^2+4hj=n^2+4\). In particular \(t\equiv n\pmod{2}\) and \(t^2<n^2+4<(n+2)^2\), so \(-n\le t\le n\). Take \(k=(n+t)/2\). This gives \(0\le k\le n\) and \(hj=k(n-k)+1\). If \(h\le n-k\) the other alternative forces \(j>k\), contradicting \(C=(h-(n-k))+(k-j)>0\). These formulas invert the construction and finish the count.

For example, \(n=4\) gives the divisor counts \(1,3,2,3,1\), hence five forms, including \((2,6,2)\). The hypothesis \(n\ge1\) matters. At \(n=0\) the triple \((0,1,1)\) would be fixed and the right side would be odd.

## A shorter proof using conjugate thresholds

The pair characterization recorded with the conjecture counts positive divisors \(h\) of \(q_t=(D-t^2)/4\) above \(r_t=(\sqrt D-t)/2\), where \(|t|<\sqrt D\) and \(t\equiv n\pmod 2\). One can also derive the threshold from the coefficient formulas above. Since \(j=q_t/h\), the inequality \(C=h+t-j>0\) is equivalent to \(h^2+th-q_t>0\), whose positive root is \(r_t\).

For \(n=1\) the discriminant is 5. For \(n\ge2\) it lies strictly between \(n^2\) and \((n+1)^2\). Hence every \(r_t\) is irrational, so a divisor cannot tie the threshold. Since \(r_t r_{-t}=q_t=q_{-t}\), the map \((t,h)\mapsto(-t,q_t/h)\) exchanges divisors above and below their respective thresholds. It is its own inverse, including when \(t=0\). Exactly half the divisors across all \(t\) are therefore counted. The allowed values of \(t\) are \(-n,-n+2,\ldots,n\), since \(n<\sqrt D<n+2\). Substitution of \(t=2k-n\) gives \(q_t=k(n-k)+1\) and the claimed formula. This uses the same complementary divisors as the coefficient proof, with a different comparison.

## Verification and scope

The companion finite check counts forms by writing \(s=B-A-C\), \(x=A-C\), and \(y=A+C\). It uses \(D=x^2+2sy+s^2\) to recover \(y\) for each \((s,x)\), then tests positivity and parity. This provides a numerical check from the original definition, independent of divisor pairing. The bijection above proves the statement for every positive \(n\). Priority and independent peer review remain open. [Exact finite check](../../verification/a257008_divisor_sum.py)

The accompanying Lean source covers the integer comparisons, the involution and cardinal doubling under an explicit finiteness assumption. The coefficient bijection and divisor enumeration are given in the mathematical proof above. Lean elaboration, fresh kernel checking and transitive axiom auditing of the candidate are all **NOT_RUN**. [Lean source candidate](A257008FactorPairInvolution.lean)

The coefficient proof was derived in this work with Codex. The native scaffold byte decoder produced no proof on the same conjecture before or after compiler-source training. A separate local Qwen3-4B-Instruct-2507 model was queried through scaffold. Its unaided attempt and early attempts with hints were incomplete or incorrect. In a focused subproblem it obtained the two product bounds. Once given the conjugate factorization and the involution, it derived the reversed strict inequality and the final divisor sum. Its response used the word “counted” inconsistently in one sentence. The mathematical text above gives the corrected argument, including the endpoint and the coefficient correspondence. The two derivations share the divisor pairing. [Provider weights used for the guided calculation](https://huggingface.co/mlx-community/Qwen3-4B-Instruct-2507-4bit/tree/50d427756c6b1b2fe0c0a10f67fbda1fc8e82c1b)
