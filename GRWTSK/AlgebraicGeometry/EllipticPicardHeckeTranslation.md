# Rank-one Hecke eigensheaves on an elliptic curve

Local attribution: grwtsk contributors.

Let $X=\mathbb C/\Lambda$, where $\Lambda=\mathbb Z+\tau\mathbb Z$ and
$\operatorname{Im}\tau>0$. Write $o$ for the origin of this smooth proper
complex elliptic curve. A character $\rho:\Lambda\to\mathbb C^\times$
specifies a rank-one complex Betti local system $\mathcal E_\rho$ on $X$.
For $G=\check G=\mathbb G_m$ we construct its automorphic eigen-local system,
recover the parameter from it, and identify the three-label translation in the
repository as a restriction of a degree-zero modification.

## The Hecke equation on every degree

Use the positive modification
$h_d(x,L)=L\otimes\mathcal O_X([x])$ on
$X\times\operatorname{Pic}^d(X)$, with target $\operatorname{Pic}^{d+1}(X)$.
Here $\operatorname{Pic}^d$ denotes the Picard variety. For every integer
$d$, including negative $d$, put

$$
\phi_d(y)=\mathcal O_X\big([y]+(d-1)[o]\big).
$$

The genus-one Abel–Jacobi isomorphism sends $y$ to
$\mathcal O_X([y]-[o])$ in $\operatorname{Pic}^0(X)$.
Tensoring with $\mathcal O_X(d[o])$ gives $\phi_d$. The elliptic group law
gives $[x]+[y]\sim[x+y]+[o]$, hence
$h_d(x,\phi_d(y))=\phi_{d+1}(x+y)$. This identifies the **map on the two
variables**, including variation of the point of modification. Milne gives
the divisor description in Chapter I, §4, Proposition 4.10, equation (7),
and the complex uniformization in Chapter III, §3. The supplied copy is
`papers/EC2.pdf`, SHA-256 `646c0c4f193cdaa35f32c7d60fbd46a75e2f5187db4301810e8613726e3ebbee`.
[J. S. Milne, *Elliptic Curves*, second edition](https://jmilne.org/math/Books/EC2.pdf)

Set $\mathcal A_{\rho,d}=(\phi_d^{-1})^*\mathcal E_\rho$. Choose the
fiber of $\mathcal E_\rho$ at $o$ to be $\mathbb C$ with vector $1$.
With the ordinary local-system pullback convention the Hecke equation is

$$
h_d^*\mathcal A_{\rho,d+1}
\ \simeq\ \mathcal E_\rho\boxtimes\mathcal A_{\rho,d}.
$$

Indeed, in the $\phi_d$ coordinates the map on fundamental groups is
$(\lambda,\mu)\mapsto\lambda+\mu$. The monodromy on the left is
$\rho(\lambda+\mu)$ and the right has monodromy
$\rho(\lambda)\rho(\mu)$. These are equal, so the identification at
$(o,o)$ taking $1$ to $1\otimes1$ extends uniquely to the product.
Two successive modifications yield the same isomorphism for either
parenthesization, since both maps on the connected space $X^3$ are
determined by the same identification over its origin. Exchanging the two
modified points exchanges the two eigenvalue factors. This supplies the
compatibility for iterated modifications.

The positive-direction result matches the rank-one Hecke equation in
Frenkel §4.1, equation (4.1). His account of Deligne's proof uses symmetric
powers. In genus one and degree $d>0$ the fibers of the Abel map are the
simply connected complete linear systems $\mathbb P^{d-1}$, along which
the symmetric-power local system descends. This gives a second comparison
using the same Abel map. To recover the parameter in the explicit
construction, use $\phi_1(x)=\mathcal O_X([x])$ and
$\phi_1^*\mathcal A_{\rho,1}=\mathcal E_\rho$ up to the canonical
pullback isomorphism. Its parallel transport around $1,\tau$ returns
$\rho(1),\rho(\tau)$.
[E. Frenkel, *Lectures on the Langlands Program and Conformal Field Theory*, December 2005, §4.1](https://arxiv.org/abs/hep-th/0512172v1)

## The Picard stack and the direction of the construction

The moduli stack $\mathrm{Bun}_{\mathbb G_m}^d$ remembers the scalar
automorphisms of every line bundle. Write $q_d$ for its projection to
$\operatorname{Pic}^d(X)$. A frame at $o$ kills these automorphisms
and gives the usual rigidified moduli description of the Picard variety.
For a family on $X\times S$, tensoring by the inverse of its restriction
to $o\times S$, pulled back from $S$, supplies the normalized family.
The unframed stack modification $\widetilde h_d$ commutes with $q_d$
and $q_{d+1}$. Pulling the displayed Hecke isomorphism back along
$\mathrm{id}_X\times q_d$ therefore gives it for $q_d^*\mathcal A_{\rho,d}$
on the stack, with trivial action of the scalar stabilizers on the fibers.

This calculation constructs an eigenobject from a given Betti parameter.
Gaitsgory and Raskin's September 2024 Part I, Corollary 1.6.5, constructs a
functor in the automorphic-to-spectral direction in the de Rham formulation.
Its domain consists of half-twisted D-modules on $\mathrm{Bun}_G$ and its
target is $\operatorname{IndCoh}_{\mathrm{Nilp}}(\mathrm{LS}_{\check G})$.
Extending the single eigenobject above to a comparison of derived categories
would require a functor on objects and morphisms and inverse equivalence data. The supplied
`functor.pdf` has SHA-256
`20286b6fdc1ac92d7810d13000ada47b255409fdef68431531e051fe44f3703c`.
The companion `langlands_source_audit.md`, §2, discusses this functor
and the additional effective readout needed for circuits (SHA-256
`4ed6302f371c00659510cd7753b08356da17b0fad842240b526ad88898a49755`).
[D. Gaitsgory and S. Raskin, *Proof of the geometric Langlands conjecture I*, Corollary 1.6.5](https://arxiv.org/abs/2405.03599v2)

## A return to the repository's three labels

Choose $p=1/3\bmod\Lambda$, of exact order three, and let
$L_j=\mathcal O_X([jp]-[o])$ for $j\in\mathbb Z/3$.
The modification $T(L)=L\otimes\mathcal O_X([p]-[o])$ is a positive
modification at $p$ followed by a negative modification at $o$.
On $\operatorname{Pic}^0$, the preceding divisor identity implies
$T(L_j)=L_{j+1}$ as line-bundle classes. The three classes are distinct
by Abel–Jacobi. On the local system the twist at $p$ contributes
$\mathcal E_{\rho,p}$ and undoing the positive twist at $o$ contributes
$\mathcal E_{\rho,o}^\vee$, by the Hecke equation. The map $j\mapsto L_j$ is
a bijection from the three labels to this orbit. It intertwines their forward maps, and sends subtraction of one (or
addition of two) to the inverse modification. In the **discrete categories
on the two sets** these object equations also determine the functors and
the inverse identities. In particular, $L_0\mapsto L_1$ returns exactly
the observation `QGLAudit.threeLabelAssembly_zero`. The Lean source assembles
an equivalence from independently typed inverse witnesses and specializes
it to three labels. The calculation here supplies the corresponding
geometric orbit. A single positive modification would raise degree and
could never close this three-step orbit.
[CategoricalAssembly.lean, `QGLAudit.threeLabelForward` through `threeLabelAssembly_zero`](../CategoryTheoryHomologicalAlgebra/GeneralTheoryOfCategoriesAndFunctors/CategoricalAssembly.lean)

The discrete permutation loses the local system. Join successive points
by the paths with lifts given by the straight segments $0\to1/3\to2/3\to1$ in
$\mathbb C$. On the torus their composite has holonomy $\rho(1)$.
The trivial character and the character with $\rho(1)=-1,\rho(\tau)=1$
give the same three-cycle and different holonomies. Lifting the finite observation to include this holonomy requires the paths
and parallel transport on their fibers. For a second test, the supplied
`algebra_obstruction.md`, Proposition 1 (SHA-256
`f7c93f36c848868539c32f1b866908bb71cbdd1c7f0c7aed860d7082b81ab172`),
uses the Pauli matrices $X$ and $Z$.
Both have eigenvalues $1,-1$. Their squared return amplitudes on the
first basis vector are $0$ and $1$. A decoder for that framed observation
cannot factor through this common eigenvalue list. Likewise, the repository
exhibits the zero matrix and $E_{01}$ with identical traces of every power
and different off-diagonal entries. These examples rule out the specified
lossy maps. A wider circuit correspondence would require its own map
preserving the input, effect and ordered operations.
[FiniteTraceObservationObstruction.lean, `exists_trace_indistinguishable_distinct`](../LinearAndMultilinearAlgebraMatrixTheory/BasicLinearAlgebra/FiniteTraceObservationObstruction.lean)

The mathematical evidence here is an analytic argument relying on elliptic
uniformization, Abel–Jacobi, and the monodromy classification of local
systems. The repository comparisons refer to source revision
`5d448d1fca2c4c2678071e8c8b9fddea40dab597`. Lean formalization of this
geometric instance remains open. Lean parsing, compilation, fresh kernel
checking and transitive axiom auditing for the instance are `NOT_RUN`.
