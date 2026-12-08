# Unramified local Langlands for $\mathrm{GL}_1(\mathbb Q_p)$

Local source attribution: grwtsk contributors.

For a prime $p$, the Satake parameter of an unramified complex character
$\chi$ of $\mathbb Q_p^\times$ is the single number $z=\chi(p)$.
The same $z$ is the value of the associated unramified Weil character on
arithmetic Frobenius in the convention below. This calculation gives the
repository's finite Laurent-polynomial model an actual local field and recovers
the original Dirichlet coefficients at good primes.

## From field units to the spherical Hecke algebra

Write $F=\mathbb Q_p$, $K=\mathbb Z_p^\times$, and normalize $v(p)=1$.
For $x\ne0$, the identity $|x|_p=p^{-v(x)}$ gives $v(x)=0$ exactly when
$|x|_p=1$. This last condition puts both $x$ and $x^{-1}$ in
$\mathbb Z_p$. Thus $\ker v=K$. Each $n\in\mathbb Z$ has representative
$p^n$, and every $x\in F^\times$ factors uniquely as $p^{v(x)}u$ with
$u\in K$. A character trivial on $K$ consequently satisfies
$\chi(x)=z^{v(x)}$. Conversely this formula defines such a character for
every $z\in\mathbb C^\times$. It is locally constant because $K$ is open.

Give $F^\times$ multiplicative Haar measure $d^\times y$ with
$\operatorname{vol}(K)=1$. A compactly supported $K$-bi-invariant
function $f$ is constant on each $p^nK$. Its support meets finitely many
cosets because its image in the discrete quotient $\mathbb Z$ is compact.
Conversely a finite coefficient sequence gives such a function since $K$ is
compact and open. Put $f_n=f(p^n)$. For $x\in p^kK$ and $y\in p^nK$,
$v(y^{-1}x)=k-n$. Each coset has measure one by translation invariance, so

$$
(f*g)(x)=\int_{F^\times}f(y)g(y^{-1}x)\,d^\times y
         =\sum_n f_n g_{k-n}.
$$

Hence $f\mapsto\sum_n f_nT^n$ is the spherical algebra isomorphism onto
$\mathbb C[T,T^{-1}]$. With integrated action $\chi(f)=\int f(y)\chi(y)\,d^\times y$,
its character is evaluation at $T=z$. In particular
$\mathbf1_{p^nK}$ acts by $\chi(p^n)=z^n$. The coefficient of $T^k$
in a product gives a second check on the index $k-n$. Both calculations use
the same valuation. For $n=-1$ the eigenvalue is $z^{-1}$, providing a
test of the direction that a computation using only the unit coset would miss.
This is the split torus case of Ichiro Satake, *Theory of spherical functions
on reductive algebraic groups over $\mathfrak p$-adic fields* (1963), §6,
Theorem 3, and §8.3, Theorem 6 with $n=1$ and division algebra $F$.
[Original paper](https://doi.org/10.1007/BF02684781)

## Weil parameter and return to Dirichlet coefficients

The quotient $W_F/I_F$ is infinite cyclic. Choose its generator $\Phi$
acting on the residue algebraic closure by $a\mapsto a^p$. Milne's
local reciprocity convention sends $p$ to arithmetic Frobenius on every
finite unramified extension. In fact the same holds for $pu$ for every
$u\in K$, so $u$ acts trivially on the unramified quotient. The
corresponding Weil character is therefore trivial on inertia and sends
$\Phi^n$ to $z^n$. This quotient of the **Weil group** has the discrete
topology. For instance $z=2$ defines a Weil character, while a continuous
character of the profinite Galois group has compact image and cannot take
the value 2. The normalization is from J. S. Milne, *Class Field Theory*,
v4.03, August 6, 2020, Chapter I, §1, Theorem 1.1(a) and the paragraph
defining Frobenius immediately before it, printed p. 20. The supplied
`papers/CFT.pdf` has SHA-256
`50d79af78250a9f1117ad9d337e0b231704a533fc707966ed1bfa52e13d498f5`.
[Milne's text](https://www.jmilne.org/math/CourseNotes/CFT.pdf#page=29)

For a Dirichlet character $\psi$ modulo $d$ and $p\nmid d$, the class
of $p$ is a unit and $z=\psi(p)\ne0$. For $m\ge0$, the spherical
eigenvalue $z^m$ equals $\psi(p^m)$. The resulting generating series is
$(1-\psi(p)X)^{-1}$ in $\mathbb C[[X]]$. Substituting $X=p^{-s}$
recovers the ordinary local factor wherever the geometric series converges.
For the primitive character $\chi_4$, this gives $(1-p^{-s})^{-1}$
at $p\equiv1\bmod4$ and $(1+p^{-s})^{-1}$ at $p\equiv3\bmod4$.
At $p=2$, the Dirichlet Euler factor is $1$ and $\chi_4(2)=0$ cannot
be a Satake parameter. This calculation returns the prime-power coefficients
in §1 of *Phase-Modulated Dyadic Mellin Filters for the Dirichlet Beta
Function* (supplied Markdown SHA-256
`7598fc517ab7745db04819c01f8f0279c4e50e7d59ec3971e3d47fe0f5d9d900`).
Zero estimates for the global function require further arguments.
[Repository beta-function specification](DirichletBetaHodgeFilter.md)

## Formal statements and evidence

The declarations below belong to
`GRWTSK.NumberTheory.PadicUnramifiedCharacter`. They are local deductions
from the repository's discrete convolution theory and the pinned mathlib
p-adic and character definitions. The Haar integral and the invocation of
local reciprocity above are ordinary mathematical arguments.
[Lean source](PadicUnramifiedCharacter.lean) · [Prior discrete Satake model](DiscreteSatake.md)

| Declaration | Exact content |
| --- | --- |
| `valuation_uniformizer` | The normalized valuation of $p$ is one. |
| `ker_valuation_eq_integralUnits`, `valuationClassEquiv` | The valuation kernel is the image of the actual ring-of-integers units, and its quotient is $\mathbb Z$. |
| `character_eq_uniformizer_zpow`, `parameterEquiv` | Evaluation at $p$ is a bijection for characters trivial on integral units, with values in $R^\times$ for any commutative semiring $R$. |
| `characterEvaluation_delta_eq` | Discrete spherical evaluation at the class $n$ returns the original character at $p^n$. |
| `ofDirichlet`, `dirichlet_prime_power` | For $p$ coprime to $d$, the spherical value at class $m\ge0$ recovers $\psi(p^m)$ in the coefficient semiring. |

The discrete source at base commit
`5d448d1fca2c4c2678071e8c8b9fddea40dab597` has SHA-256
`c7c28f60ad5bb1b82d851bd98e18fbf7241a3c8ca9bc5eddc15c3e24ad265e54`.
At mathlib revision `d13f23b723b8a846827a245b89c10fc7d3f11612`, the
p-adic norm and valuation identities come from Robert Y. Lewis. The
integral-unit constructors come from Robert Y. Lewis, Mario Carneiro and
Johan Commelin. The Dirichlet API is by Ashvni Narayanan, Moritz Firsching
and Michael Stoll.
[PadicNumbers](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/NumberTheory/Padics/PadicNumbers.lean) · [PadicIntegers](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/NumberTheory/Padics/PadicIntegers.lean) · [Dirichlet characters](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/NumberTheory/DirichletCharacter/Basic.lean)

The new source at SHA-256
`ef168ccfcdf9b510e5b6efbd83b297399cb843c140446c5c868f61ee95a61ca5`
compiled under Lean 4.34.1, using the pinned dependencies and a fresh
compilation of `DiscreteSatake.lean`. The transitive `#print axioms` check
on all twelve new declarations gave `propext`, `Classical.choice` and
`Quot.sound`. A separate `leanchecker --fresh GRWTSK.NumberTheory.PadicUnramifiedCharacter`
replayed the module and its imported constants in an empty Lean kernel
environment and exited zero. A checker implemented independently of Lean,
independent analytical review and the whole-repository build are `NOT_RUN`.
