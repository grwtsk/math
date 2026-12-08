# Zero estimates for finite-order automorphic characters of GL₁ over ℚ

Let $\chi$ be a primitive Dirichlet character of conductor $q>1$. The same
meromorphic function occurs in two of the repository's imported results.
OpenAI gives a zero-free region for $L(s,\chi)$. Claude's paper at Anthropic
gives a lower bound for its simple zeros on the critical line. Both statements
transfer to the automorphic character $\pi_\chi$ of $\mathrm{GL}_1(\mathbb A_\mathbb Q)$
with the Euler factors below. The comparison uses the actual character and
conductor carried by the repository's [primitive Dirichlet source](PrimitiveDirichletCompletedSource.lean).

## The function and its zeros

Write an idèle uniquely as $a(r,u)$ with $a\in\mathbb Q^\times$,
$r\in\mathbb R_{>0}$ and $u\in\widehat{\mathbb Z}^{\times}$. The finite
valuations determine $|a|$, and the real component determines its sign.
Set $\pi_\chi(a(r,u))=\chi(u\bmod q)^{-1}$. This character is trivial on
diagonal rationals. For $p\nmid q$, the idèle with component $p$ at $p$
and $1$ elsewhere has $a=p$ and $u\equiv p^{-1}\pmod q$. Its character
value is $\chi(p)$. For $p\mid q$, primitivity makes the local character
ramified and its standard local factor is $1$. Thus the finite standard
$L$-function agrees with the Dirichlet Euler product on $\Re s>1$.
Uniqueness of meromorphic continuation gives equality everywhere. In the
open critical strip the conductor power and the archimedean gamma factor
are holomorphic and nonzero, so completion preserves every zero and its
multiplicity. The repository records this last comparison in
[PrimitiveDirichletSource.analyticOrderAt_completed_eq](PrimitiveDirichletCompletedSource.lean#L208).

* **Location.** Taking OpenAI's September 30, 2026 zero-free theorem as
  input gives $L(s,\pi_\chi)\ne0$ for $\Re s>7/8$. The upstream statement
  allows every positive modulus and excludes the principal pole at $s=1$.
  If $\rho$ is a zero in the open critical strip, the functional equation
  gives a zero at $1-\rho$ for the dual character. Applying the same bound
  to $\chi^{-1}$ gives $1/8\le\Re\rho\le7/8$. Both endpoints are included.
  [OpenAI, Theorem 1.1, p. 4](https://github.com/openai/math/blob/7ef5c0cc5ca4b0e072b7a050fca09ab24bc6fa3a/preprints/The-Quasi-Riemann-Hypothesis-September-30-2026/paper.pdf)
  · [Pinned Lean statement](https://github.com/openai/math/blob/7ef5c0cc5ca4b0e072b7a050fca09ab24bc6fa3a/lean/OAI/NumberTheory/DirichletL/Nonvanishing.lean#L13-L22)
  · [Local theorem provenance](../DirichletSevenEighths.provenance/LFunction_ne_zero_of_seven_eighths_lt_re.md)
* **Multiplicity and height.** Fix $\chi$. For every $\varepsilon>0$ there
  exists $T_0(\chi,\varepsilon)$ such that for all real $T\ge T_0$,
  $(2/3-\varepsilon)N(T,2T)\le N_0^{\rm simple}(T,2T)$. The first count
  uses multiplicity for zeros in $0<\Re\rho<1$ with $T<\Im\rho\le2T$.
  The second counts simple zeros there with $\Re\rho=1/2$. This is Theorem B
  applied after the identification above. At conductor one the finite
  function is $\zeta(s)$ and its corresponding estimate is Theorem A.
  [Claude, August 11, 2026, Theorems A–B](https://assets.claude.com/95c246936988e43127bc6b2ceb7077c1dad2d68e.pdf)
  · [Local theorem provenance](../ZetaValueIrrationality.provenance/dirichlet_two_thirds_simple_on_critical_line.md)

## The quadratic character of conductor three

Take $K=\mathbb Q(\zeta_3)=\mathbb Q(\sqrt{-3})$ and the nontrivial character
$\chi_{-3}$ of $(\mathbb Z/3)^\times$. It is primitive because its only
possible smaller conductor is $1$. Arithmetic Frobenius at $p\ne3$ sends
$\zeta_3$ to $\zeta_3^p$, so its eigenvalue on the nontrivial character
line is $1$ at $p\equiv1\pmod3$ and $-1$ at $p\equiv2\pmod3$.
At $3$ the polynomial of $\zeta_3-1$ is $t^2+3t+3$, Eisenstein at $3$.
The quadratic extension is totally ramified, so inertia fixes only zero on
the nontrivial line. The finite Artin and automorphic factors therefore agree
at every prime, including the ramified one. The native character in the
checkout takes $2$ to $-1$ and has conductor $3$.
[Native quadratic character](DirichletModThreeCharacter.lean)
· [Conductor and parity](DirichletModThreeCharacterProperties.lean)

| Prime | Finite factor at $X=p^{-s}$ | Reason |
| --- | --- | --- |
| $2$ | $(1+X)^{-1}$ | Frobenius sends $\zeta_3$ to $\zeta_3^{-1}$. |
| $3$ | $1$ | The determinant on inertia invariants is the empty product. |
| $7$ | $(1-X)^{-1}$ | Frobenius fixes $\zeta_3$. |

Consequently both zero estimates above apply to this specific quadratic
Artin $L$-function and its automorphic counterpart. One can detect a wrong
choice of representation at $2$ alone. On the full permutation space of
the two units modulo three the transposition has trace zero, whereas its
trace on the nontrivial line is $-1$. Inflating $\chi_{-3}$ to modulus six
also changes the finite function, multiplying it by $1+2^{-s}$ because
the Euler factor at $2$ is removed. This multiplier is nonzero throughout
the open critical strip but has zeros on $\Re s=0$.
[Repository trace comparison](TotientFrobeniusTraceWeilBoundary.lean)

The same substitution works for **every positive modulus** once the omitted
Euler factors are retained. If a character of modulus $N$ is induced by
$\chi_*$ of conductor $d$, then

$$
L(s,\chi)=L_f(s,\pi_{\chi_*})
\prod_{\substack{p\mid N\\p\nmid d}}(1-\chi_*(p)p^{-s}).
$$

Indeed, the two Euler products agree prime by prime outside this finite set.
At each listed prime the Dirichlet character vanishes on $p$, so the displayed
multiplier cancels the primitive local factor. Absolute convergence proves
the identity on $\Re s>1$, and continuation gives equality of meromorphic
germs. Every multiplier is nonzero on $\Re s>0$ since $|\chi_*(p)|=1$.
Thus the zero orders in the open critical strip agree at *every point*
with those of the primitive function, including for a principal character
induced from conductor one. This gives a substitution for positive-modulus
Dirichlet $L$-functions in source statements about those zeros. At a pole,
a Lean expression with a specified totalized value requires its own value
comparison. [Application to the three-factor product on Harada's surface](../../AlgebraicGeometry/HaradaAutomorphicFactors.md)

## Ideal counts in an abelian number field

There is also a return to the repository's count of integral ideals of norm
$n$. Let $K/\mathbb Q$ be a finite abelian extension with group $G$. Global
class field theory gives a primitive Dirichlet character to each character
$\psi$ of $G$. For every rational prime $p$, write $I\subset D\subset G$
for its inertia and decomposition groups and $f=|D/I|$ for its residue
degree. In the regular representation $\mathbb C[G]$, the sums over the
cosets of $I$ form a basis of the inertia invariants. Frobenius on that
basis has $[G:D]$ cycles of length $f$. Consequently its reciprocal Euler
polynomial is $(1-X^f)^{[G:D]}$. The $[G:D]$ prime ideals above $p$ each
have norm $p^f$, giving the same local polynomial for the ideal-counting
series. This argument includes ramified
primes. Decomposing the regular representation into its character lines
now gives

$$
\zeta_K(s)=\prod_{\psi\in\widehat G}L_f(s,\pi_\psi).
$$

Equality in $\Re s>1$ recovers every original Dirichlet coefficient by
unique factorization of ideals. The product also gives the meromorphic
continuation. Applying the cited OpenAI estimate factor by factor rules
out zeros in $\Re s>7/8$ away from the pole at $1$. A zero shared by two
factors has multiplicity at least two in the product, so the simple-zero
proportion needs information about common zeros. For $K=\mathbb Q(\zeta_3)$
the three prime examples above give reciprocal ideal-counting polynomials
$1-X^2$ at $2$, $1-X$ at $3$ and $(1-X)^2$ at $7$. The source defines
its Lean function by the ideal Dirichlet series. Identifying its values
outside convergence with the analytic continuation is a separate formal
obligation.
[Repository definition of the ideal-counting series](../AlgebraicNumberTheoryGlobalFields/DedekindZeta.lean)
· [M. Emerton, *Langlands reciprocity*, abelian class field theory](https://math.uchicago.edu/~emerton/pdffiles/reciprocity.pdf#page=22)

## A comparison with shtuka eigenweights

Tony Feng's paper with Google DeepMind's Aletheia computes eigenweights
of an operator on indecomposable invariant polynomials. For a minuscule
coweight $\mu$ it integrates $\eta\,\partial_\mu f$ over $G/P_\mu$.
Its eigenvalues weight derivatives in the formula for arithmetic volumes
of shtukas. In the $\mathrm{PSO}_8$ spinor example the two-dimensional block
is $\left(\begin{smallmatrix}5/2&-1/8\\-6&7/2\end{smallmatrix}\right)$.
Its trace is $6$ and its determinant is $8$. Interpreting
$1-6X+8X^2$ as an elliptic Frobenius polynomial would force $q=8$ and
$a_q=6$, contradicting Hasse's inequality $a_q^2\le4q$ since $36>32$.
A second check gives $\deg([3]-\mathrm{Frob}_q)=3^2-6\cdot3+8=-1$,
impossible for an elliptic endomorphism.
The computation identifies precisely where substituting these eigenweights
for local Euler parameters fails. The repository's syntactic shtuka supplies
a semantics-preserving rewrite of compressed strings. To use Feng's formula
there one would first have to construct the geometric objects and identify
their characteristic-class operator.
[Feng, Definition 1, equations (1)–(2), Example 2](https://doi.org/10.1093/pnasnexus/pgag143)
· [Repository syntactic shtuka](../../MathematicalLogicAndFoundations/GeneralLogic/SyntacticShtuka.lean)

A separate AI-assisted review checked the character normalization, the
ramification at 3 and the elliptic obstruction. The analytic transfer uses
the cited external estimates. An independent reproof of them is outstanding. Lean elaboration, fresh kernel checking and
transitive axiom auditing of the transfer are `NOT_RUN`.
