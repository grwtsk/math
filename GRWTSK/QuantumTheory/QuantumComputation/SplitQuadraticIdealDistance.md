# Prime-field logarithms as real quadratic ideal distances

Authors — grwtsk contributors

The least discrete logarithm in a prime field is deterministic polynomial-time Turing equivalent to recovering the principal distance of a specified family of invertible real quadratic ideals, in units of an explicitly known logarithm. Both problems return a distinct symbol $\bot$ when there is no solution. For each principal ideal in this family, its distance in these units is exactly the discrete logarithm to a squared base, reduced modulo the order of that base. Hallgren’s real quadratic principal ideal algorithm supplies the required distance with bounded error. [Hallgren, §§2.2 and 4](https://public.csusm.edu/ssharif/crypto/Hallgren-Pell.pdf#page=13)

## The split order and its ideals

Let $p$ be an odd prime and $a\in\mathbb F_p^\times$ with $a\ne\pm1$. For $B$ take the least even integer at least $\max(64,p)$ congruent to $(a+a^{-1})/2$ modulo $p$. Put

$$
C=(a-a^{-1})/2\bmod p,\quad d=B^2-1,\quad
\alpha=B+\sqrt d,\quad \beta=\log\alpha,\quad
O=\mathbb Z[\sqrt d],\quad A=\mathbb Z+pO .
$$

Use the positive real square root and the least nonnegative representative of $C$. Then $0<C<p$, $C^2=d\bmod p$, $\beta>4$, and $B<\max(64,p)+2p$. Compute the least admissible $B$ by the Chinese remainder theorem modulo $2p$ and one ceiling division. The order $A=\mathbb Z[p\sqrt d]$ has discriminant $\Delta=4p^2d$. Evaluation at $C$ and $-C$ identifies $O/pO$ with $\mathbb F_p^2$ and $A/pO$ with the diagonal. The two images of $\alpha$ are $a,a^{-1}$. Since $d\equiv3\bmod4$, a norm $-1$ unit is impossible modulo four. A norm-one unit $x+y\sqrt d>1$ has $x,y>0$ and increases with $y$. The value at $y=1$ is $\alpha$, so $O^\times=\{\pm\alpha^j:j\in\mathbb Z\}$. Write $m=\operatorname{ord}_p(a^2)$. The units in $A$ are precisely $\pm\alpha^{m j}$, and its regulator is $R=m\beta$. [Exact modular order from a quadratic-order regulator](ModularOrderViaPell.md)

For $b\in\mathbb F_p^\times$ define the fractional $A$-ideal $I_b$ as the preimage in $O$ of the line $\mathbb F_p(b,1)$. The diagonal acts on that line. In the coordinate basis $(1,\sqrt d)$ the column Hermite bases are

$$
I_1=\langle 1,p\sqrt d\rangle_{\mathbb Z}=A,\qquad
I_b=\langle p,z+\sqrt d\rangle_{\mathbb Z},\quad
z=C(b+1)/(b-1)\bmod p,\quad 0\le z<p\quad(b\ne1).
$$

Indeed the equation on $x+y\sqrt d$ is $(b-1)x=(b+1)Cy$ modulo $p$. For $b\ne1$, the integral ideal $pI_b$ has basis $p^2,pz+p\sqrt d$. In Hallgren’s representation (1) take the first basis coefficient $p^2$ and the middle coefficient $2pz$, reduced modulo $2p^2$ by his normalization. For $b=1$ one can submit the unit ideal or handle the zero distance directly. All coefficients use $O(\log p)$ bits. [Hallgren, ideal representation and distance](https://public.csusm.edu/ssharif/crypto/Hallgren-Pell.pdf#page=5)

Lift $(b,1)$ to $u_b\in I_b$ and its multiplicative inverse modulo $pO$ to $v\in O$. Then $u_bv\equiv1\bmod pO$, and $pO\subseteq I_b$, so $I_bO=O$. Hence $I_bI_c$ contains $I_b(pO)=pO$. Its residue is exactly the line through $(bc,1)$, since products land on that line and $u_bu_c$ maps to its named generator. Thus $I_bI_c=I_{bc}$, and $I_{b^{-1}}$ is the fractional inverse. This realizes the split residue quotient in the conductor exact sequence for change of order. [Kopp and Lagarias, Theorem 6.5](https://gskopp.com/wp-content/uploads/2024/12/rayclassgroupsrayclassfields_kopplagarias.pdf#page=33)

If $I_b=\gamma A$, extension gives $\gamma O=O$, so $\gamma=\pm\alpha^j$. Its component ratio is $a^{2j}=b$. Conversely $\alpha^j A$ contains $pO$ and has residue line $\mathbb F_p(a^{2j},1)$, hence equals $I_{a^{2j}}$. For a principal input let $j_0$ be the least nonnegative solution of $(a^2)^{j_0}=b$. Hallgren’s oriented distance is therefore

$$
\delta(I_b)=\tfrac12\log|\gamma/\bar\gamma|
          =j_0\beta\pmod{R},\qquad 0\le j_0<m.
$$

Multiplication by $p$ preserves this distance because its two real embeddings coincide. For the actual ideal $pI_b$, a generator is $p\gamma$. Reducing that ideal to a reduced ideal $J=\eta(pI_b)$ adds $\tfrac12\log|\eta/\bar\eta|$. Record the reduction multipliers and subtract this signed correction from the distance of $J$. Section 2.2 gives polynomially many reduction steps and allows their distance changes to be recomputed at higher precision. [Hallgren, reduction and signed distance](https://public.csusm.edu/ssharif/crypto/Hallgren-Pell.pdf#page=6)

## Decoding a circular approximation

Algorithm 4.1 reports nonprincipality or a distance accurate to one on the regulator circle in a successful run. Theorem 3 guarantees polynomial-time amplification for $R$ above an absolute constant. Here $R\ge\beta>\log p$, so the finitely many remaining primes can be handled by enumeration. The computation of $R$ in Theorem 2 is unconditional. [Hallgren, Theorems 2 and 3](https://public.csusm.edu/ssharif/crypto/Hallgren-Pell.pdf#page=14)

Compute the reduction correction to absolute error at most $1/4$. Use polynomial-bit dyadic approximations. A corrected rational answer $w$ then satisfies $|w-n\beta|\le5/4$ for some integer $n\equiv j_0\bmod m$, including when the answer wraps around zero. Obtain a rational $s$ with $|s-\beta|\le1/(16(2+|w|))$. The logarithm of this explicit quadratic number can be approximated in time polynomial in $\log p$ and the bit length of $w$. Since $|n|\le |w|+2$ and $s>3$, we have

$$
|w/s-n|\le (5/4+1/16)/s<1/2 .
$$

Round and reduce modulo $m$ to recover $j_0$. Recover $m$ on the same order by rounding a $1/8$-accurate regulator divided by a $\beta$ approximation of error at most $1/(16p)$, using $m\le p-1$. This works for every allowed numerical answer. Conversely, from $j_0$ one obtains a $1/8$-accurate representative of the principal distance by computing $\beta$ to error at most $1/(8p)$ and multiplying. This numerical output is an approximation relation. The uniquely determined integer $j_0$ supplies the following total comparison language. [Regulator precision and rounding](ModularOrderViaPell.md)

## Two canonical encodings

For the field problem use a tuple $(p,a,w)$ of canonical binary integers. For prime $p$ and $1\le a,w<p$, return the least $x\ge0$ with $a^x=w\bmod p$, or $\bot$ if absent. For the ideal problem use $(p,B,C,H)$, where $H$ records the two Hermite basis columns above in the specified order. Require an odd prime $p$, recover $a=B+C\bmod p$, require $a\ne0,\pm1$, and recompute $B,C$ from $a$. The diagonal basis encodes $b=1$. From the other basis recover $b=(z+C)/(z-C)\bmod p$, rejecting a zero denominator, a zero numerator, or a matrix differing from the basis regenerated from $b$. Return the least distance index $j_0$, or $\bot$ for a nonprincipal ideal. Thus membership in this restricted input family is decidable in polynomial time without testing principality.

Use length-delimited integers and return $\bot$ on malformed search inputs. Each comparison language appends a canonical $0\le k<p$ and accepts exactly when a solution exists and its least index is at most $k$. Reject malformed comparison inputs. Testing $k=p-1$ distinguishes absence, and binary search recovers any solution index in $O(\log p)$ comparisons. Structural validation uses deterministic polynomial-time primality testing. [Canonical binary fields](PrimeOrderLogBit.md) · [Agrawal, Kayal and Saxena](https://annals.math.princeton.edu/2004/160-2/p12)

- **Ideal to field.** On a validated ideal input use the single field query $(p,a^2\bmod p,b)$. The distance formula proves equality of the two tagged answers.
- **Field to ideal.** Handle $a=1$ and $a=-1$ directly, which also covers $p=2,3$. Otherwise query the generated ideal at $b=w^2$. Absence implies there is no field solution. A returned $j_0$ gives every possible solution of $a^x=w$ in the interval $[0,2m)$ among $j_0,j_0+m$. Test both by modular powering and return the least successful candidate or $\bot$. Indeed $\operatorname{ord}_p(a)$ equals $m$ or $2m$, and every solution reduces to $j_0$ modulo $m$. With a numerical oracle obtain $m$ from the regulator as above. With the canonical ideal-index oracle alone, an additional query with $b=a^{-2}$ returns $m-1$, including when $m=1$.

Principality alone supplies only the test $b\in\langle a^2\rangle$. All members give the same affirmative response to that test. The reduction uses their distinct principal distances to recover their exponents. The reverse reduction applies to the explicitly recognized orders and ideals encoded above. These total languages are in BQP, and either belongs to P exactly when this prime-field discrete logarithm function is in FP. A classical lower bound for it remains open. The argument here is analytic.

The exact-arithmetic fixture checks 66,448 ideal lattice products by inclusion and index for all primes from 5 through 31. It simulates both error signs and three period lifts for 2,136 soluble squared-target ideals, checks 12,816 decodings, and verifies recovered logarithms against enumerated subgroups. It tests the arithmetic around the distance oracle. Hallgren’s quantum algorithm enters through the cited theorem. [Verification fixture](../../../verification/split_quadratic_ideal_distance.py)
