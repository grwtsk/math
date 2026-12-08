# The automorphic factors of Harada's third affine character surface

Local source attribution: grwtsk contributors.

Let $X$ be Harada's affine surface $f_2=0$ for the two-bridge link
$L_2=(12/5)$. The repository's character twist has three degree-one
automorphic factors at primes away from $2N$, where $N>0$ is the
modulus. At $2$, the integral model contributes one fewer constant
term to the point count. This determines exactly which factor to remove.
[Harada, arXiv:1207.6177v2, introduction and §2.2](https://arxiv.org/pdf/1207.6177v2)

Write $\chi$ for any complex Dirichlet character modulo $N$, extended
by zero off the units, and $\chi_*$ for its inducing primitive character
of conductor $d\mid N$. In the repository's count,
$\#X(\mathbb F_{p^r})=p^{2r}+m_p$, where $m_2=1$ and $m_p=2$ for
odd $p$. Summing $(p^{2r}+m_p)T^r/r$ and exponentiating gives the
local zeta function. Substituting $T=\chi(p)p^{-s}$ gives the actual
source factor

$$
H_p(s)=(1-p^2\chi(p)p^{-s})^{-1}(1-\chi(p)p^{-s})^{-m_p}.
$$

This twist is defined by substitution in the point-count series. Its
coefficients in the logarithmic derivative $T\,d\log H_p/dT$, with
$T=p^{-s}$, are $\chi(p)^r\#X(\mathbb F_{p^r})$.
[Local count](HaradaLocalZeta.lean) · [Twisted product and its theorem record](HaradaTwistedEulerProduct.provenance/hasProd_primeFactor.md)

## The three Hecke characters and the exceptional primes

Take the idèle class character $\omega$ associated to $\chi_*$,
normalized by $\omega_p(p)=\chi_*(p)$ for $p\nmid d$.
Use the idèle norm with $|p|_p=p^{-1}$. The isobaric sum

$$
\Pi=\omega\boxplus\omega\boxplus\bigl(\omega|\cdot|_{\mathbb A}^{-2}\bigr)
\quad\text{on }\mathrm{GL}_3(\mathbb A_\mathbb Q)
$$

has finite standard function $L_f(s,\Pi)=L(s,\chi_*)^2L(s-2,\chi_*)$.
The last summand is a nonunitary norm twist. At $p\nmid d$ the three
Satake eigenvalues are $\alpha,\alpha,p^2\alpha$, where
$\alpha=\chi_*(p)$. Their $r$-th power trace is
$\alpha^r(2+p^{2r})$, giving back the twisted point count at every
$p\nmid 2N$. The standard factor of an isobaric sum multiplies the
standard factors of its constituents. [Sug Woo Shin and Nicolas Templier, §4.3, Isobaric sums](https://doi.org/10.1007/s00222-015-0583-y)
· [Idèle character normalization](../NumberTheory/ZetaAndLFunctionsAnalyticTheory/RankOneAutomorphicZeroEstimates.md)

| Condition | Harada factor relative to $L_p(s,\Pi)$ |
| --- | --- |
| $p\nmid 2N$ | All three eigenvalues contribute with their original multiplicities. |
| $p=2,\ 2\nmid N$ | Multiply $L_2(s,\Pi)$ by $1-\chi_*(2)2^{-s}$. One of the two equal eigenvalues disappears. The local representation $\Pi_2$ itself is unramified and still has degree three. |
| $p\mid d$ | The inertia-invariant subspace of each of the three lines is zero. Hence $L_p(s,\Pi)=H_p(s)=1$, including when $p=2$. |
| $p\mid N,\ p\nmid d$ | The source value $\chi(p)=0$ gives $H_p(s)=1$. The primitive local character is unramified, so all three Euler factors of $\Pi_p$ must be removed, including when $p=2$. |

Explicitly put $S=\{p:p\mid N,\ p\nmid d\}$ and $u_p=\chi_*(p)p^{-s}$
for $p\in S$. On $\Re s>3$,

$$
\prod_p H_p(s)
=L_f(s,\Pi)\,(1-\chi(2)2^{-s})
   \prod_{p\in S}(1-u_p)^2(1-p^2u_p).
$$

The half-plane ensures absolute convergence because both $\Re s$ and
$\Re(s-2)$ exceed one. The finite corrections also give the equality of
meromorphic continuations, with values at poles interpreted as germs.
The source's `hasProd_primeFactor` gives the expression in terms of
$L(s,\chi)$ at the displayed modulus. Expanding the Euler factors of the
inducing primitive character supplies exactly the product over $S$.
The repository's `analyticOrderAt_continuedValue` doubles a Dirichlet
zero's multiplicity where the shifted function times the $2$-correction
is analytic and nonzero.
[Exact source](HaradaTwistedEulerProduct.lean) · [Order hypotheses](HaradaTwistedEulerProduct.provenance/analyticOrderAt_continuedValue.md)

For $N=1$, direct enumeration of the defining polynomial at
$p=2,3,5$ gives $5,11,27$ affine points. At $2$ the three
unmodified eigenvalues $1,1,4$ would predict six points. The exceptional
factor changes the logarithmic first coefficient from six to five and
changes the global value at $s=4$ by the ratio $15/16$. This check
uses the actual affine point set. The extension-field formula uses Harada's
argument for every extension degree. [Affine polynomial](HaradaCharacterSurface.lean)

The comparison is analytical. It relies on Harada's count and the standard
isobaric factorization, and establishes an identity of finite-place
$L$-functions with the displayed corrections. A compatible sheaf
realizing the twisted count on the link surface is a separate construction.
The existing twisted-product source at
`5d448d1fca2c4c2678071e8c8b9fddea40dab597` has SHA-256
`b07704776e1c71c7666d1c420e7b527f106590ca961d8d4ac37120a1cf8160a4`.
A separate AI-assisted review checked the norm normalization and both
corrections when 2 divides an imprimitive modulus. Lean elaboration, fresh
kernel checking, transitive axiom auditing of this automorphic comparison
and independent human review are `NOT_RUN`.
