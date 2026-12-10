# Actual root-height profiles and radial ordering

Local authorship: grwtsk contributors. License: MIT.

Maintained source: [PolynomialRootHeight.lean](PolynomialRootHeight.lean).
Namespace: `GRWTSK.FieldTheoryAndPolynomials.PolynomialRootHeight`.

## Mathematical consumer and interpretation

The conversation proposes separate polynomial forests ordered by root height,
with externally specified typed ports binding them into a network. The user
confirmed that the network must have both positive edge weights and strict
increase of root height, and that root height means the greatest root distance
from the forest's fulcrum.

This module supplies that actual root-height potential. It reads the roots of
the retained complex polynomial rather than accepting an arbitrary ranking as
its height. The polynomial, its full root multiset, and its leading coefficient
remain available; the scalar height is only an ordering observable. A complete
sorted root-height profile is also supplied so that repeated root-height
occurrences are retained independently of taking their maximum.

For a chosen complex fulcrum `c`, the principal definition is

\[
H_c(f)=\max\bigl(\{0\}\cup\{|z-c|:z\in\operatorname{roots}(f)\}\bigr).
\]

The Lean construction takes the finite supremum of the nonnegative root norms
and then coerces it to the reals. An empty supremum in the nonnegative reals is
zero. For a positive-degree complex polynomial, the maximum is proved to occur
at an actual root. For zero and constants the finite root multiset is empty and
the explicit convention gives height zero.

The forest/network consumer uses `height (fulcrum i) (polynomial v)` as the real
potential of vertex `v` in forest `i`. Strict inequalities between these actual
potentials can then orient the selected parent edges and external passages.
This module does not infer a forest graph from an order, or infer connectivity
from positivity. The separate graph and port constructions supply those data.

## Exact source identities

- Repository baseline: `7cbe136591a0d703f260800a0816bcefba852fd2`.
- Lean: `leanprover/lean4:v4.34.1`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Local algebraic consumer dependency:
  [TypedPolynomialDecomposition.lean](TypedPolynomialDecomposition.lean) at that
  repository baseline. H10 uses `typedEquiv_roots` to connect the profile to the
  preceding exact typed polynomial representation.
- Chris Hughes, Junyan Xu, and Yury Kudryashov, with Mathlib contributors,
  [Analysis/Complex/Polynomial/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Polynomial/Basic.lean):
  the proved fundamental theorem of algebra and actual complex `IsAlgClosed`
  instance. This supplies the complex specialization used by root count.
- Mathlib contributors,
  [FieldTheory/IsAlgClosed/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/FieldTheory/IsAlgClosed/Basic.lean):
  `IsAlgClosed.card_roots_eq_natDegree`.
- Chris Hughes, Johannes Hölzl, Kim Morrison, Jens Wagemaker, and Johan Commelin,
  with Mathlib contributors,
  [Algebra/Polynomial/Roots.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Polynomial/Roots.lean):
  the actual finite root multiset and `roots_zero`, `roots_C`, `roots_X_sub_C`,
  `roots_C_mul`, and `roots_mul`. The nonzero hypotheses of the product and
  nonzero-scalar identities are retained.
- Mario Carneiro, with Mathlib contributors,
  [Data/Multiset/Sort.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Multiset/Sort.lean):
  `Multiset.sort`, `sort_eq`, `pairwise_sort`, `length_sort`, and `mem_sort`.
- Mario Carneiro, with Mathlib contributors,
  [Data/Finset/Lattice/Fold.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Finset/Lattice/Fold.lean):
  finite supremum, `Finset.le_sup`, `sup_le`, `sup_union`, and
  `exists_mem_eq_sup`. The latter proves attainment on a nonempty finite set.
- Mathlib contributors,
  [Order/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Order/Basic.lean):
  `Preorder.lift`, which transfers the real preorder through the actual height
  function without imposing injectivity or antisymmetry on polynomial values.

These are local definitions and consequences of the identified upstream
mathematics. No new root-existence or maximum theorem is claimed. The upstream
modules are imported; their original bylines and Apache licenses remain intact.

## Complete ordinary argument

### A1. The full sorted height profile

Let `h : Complex → Real` be any height observation and let `f` be a complex
polynomial. Map `h` over Mathlib's actual root multiset, then sort that multiset
into a nondecreasing list. The underlying multiset of the sorted list is exactly
the input multiset. Therefore sorting neither drops roots nor loses repetitions
of a height, even when distinct roots have the same height.

The sorted list is pairwise nondecreasing. Its length equals the cardinality of
the mapped multiset, which equals the cardinality of the original root multiset.
For complex polynomials, algebraic closure gives that this cardinality is the
natural degree. Thus the profile length is the exact degree. The formal identity
also holds at zero under Mathlib's finite-root and natural-degree conventions,
both of which have value zero there.

A real number occurs in the profile exactly when it is `h(z)` for a root `z` in
the actual multiset: membership in the sorted list is membership in its source
multiset, and membership in a mapped multiset gives that exact witness. A
constant polynomial has no finite roots, so its profile is empty. A linear
factor `X-C(z)` has the singleton profile `[h(z)]`.

Multiplication by a nonzero constant does not change the root multiset, hence
does not change any entry or multiplicity in the sorted profile. The same
profile can be read directly from the previous typed polynomial decoder: its
root multiset is exactly the decoded typed root multiset. Mapping the height
over that list of roots is the same as first decoding each root label and then
applying the height observation. H10 states this equality explicitly.

The full radial profile specializes `h(z)` to `|z-c|`. This specialization retains
all radial height occurrences. It is distinct from the maximum scalar in A2.

### A2. The actual maximum radial root height

Each norm `|z-c|` is nonnegative, so regard it as an element of the nonnegative
real numbers. Remove repeated root values only for the purpose of taking the
maximum, then take the finite supremum. A repeated value cannot change a
maximum, and the original multiset and the profile from A1 remain available.
Coerce the result to a real number to obtain `H_c(f)`.

This height is nonnegative. The finite set of roots is empty for zero and
constant polynomials, so its supremum is zero. More generally, if the natural
degree is zero then algebraic closure makes the root count zero, proving that
the root multiset is empty and the same convention applies. A linear factor
has just one root, so its height is exactly `|z-c|`.

Every root radius is bounded above by the finite supremum. Conversely, if
`R≥0` bounds every root radius, it is an upper bound for every element of the
finite set, so the finite supremum is at most `R`. Consequently,

\[
H_c(f)\le R
\quad\Longleftrightarrow\quad
\forall z\in\operatorname{roots}(f),\ |z-c|\le R
\qquad(R\ge0).
\]

The condition `R≥0` is necessary for this formulation on empty root sets:
the universal statement would otherwise be vacuous while `0≤R` could fail.
That condition is retained explicitly in H20.

If `f` has positive degree, the root-cardinality theorem makes its root multiset
nonempty. A maximum of a nonempty finite set in a linear order is one of its
elements. Applying the finite-supremum attainment theorem therefore gives an
actual root `z` with `|z-c|=H_c(f)`. This is H21. The maximum is consequently a
genuine root height whenever the polynomial has positive degree, rather than a
freely assigned vertex rank.

Multiplication by a nonzero scalar leaves the root multiset unchanged, so the
maximum is unchanged. For nonzero polynomials `f` and `g`, the root multiset of
`fg` is the multiset sum of their roots. Its set of distinct roots is the union
of the two finite root sets. The supremum over a union is the larger of the two
suprema, proving

\[
H_c(fg)=\max\{H_c(f),H_c(g)\}\qquad(f\ne0,\ g\ne0).
\]

Both nonzero hypotheses are needed in this statement. If one factor were zero,
the product would have the designated empty-profile height zero, which need
not equal the other factor's positive height.

### A3. The height order is a preorder

Define `f ≼_c g` when `H_c(f)≤H_c(g)`, and `f ≺_c g` when the inequality is
strict. Reflexivity, transitivity, and total comparability follow from the
corresponding real-order facts. Pullback through the height function gives the
formal `heightPreorder`.

If `f≼_c g` and `g≼_c f`, antisymmetry of the reals proves equality of their
heights. It does not prove equality of their polynomial values. This limit is
formalized by H30 and H34: the distinct constants `C(1)` and `C(2)` both have
height zero. The map is therefore not injective, so no antisymmetric order on
the actual polynomial values is asserted.

Strict comparison is irreflexive and transitive. A strict step cannot be
immediately reversed, because `H_c(f)<H_c(g)` excludes `H_c(g)<H_c(f)`.
The network consumer may apply these inequalities to paths using the actual
height of each vertex, but this module does not itself define those paths or
claim a global traversal exists.

These facts do not require inventing transformations between separate forests.
They supply an observable by which externally allowed passages can be filtered.
Internal parent relationships and any condition making them literal rooted
forests remain separate mathematical structure.

## Declaration-level correspondence

Every name below is fully qualified by the namespace given at the beginning.
H-labels match source docstrings. Domain data and additional hypotheses are
listed explicitly; the complete arguments are A1–A3 above.

| ID | Declaration | Actual domain or hypotheses | Source and proof role |
| --- | --- | --- | --- |
| H1 | `profile` | Any `h : Complex → Real`, polynomial `f` | A1; map actual roots and apply `Multiset.sort`. |
| H2 | `profile_multiset` | Any `h,f` | A1; `Multiset.sort_eq`, preserving the complete mapped multiset. |
| H3 | `profile_sorted` | Any `h,f` | A1; `Multiset.pairwise_sort`. |
| H4 | `profile_length` | Any `h,f` | A1; `length_sort`, `card_map`, and complex `IsAlgClosed.card_roots_eq_natDegree`. |
| H5 | `mem_profile` | Any `h,f`, real `y` | A1; `mem_sort` and `Multiset.mem_map` with an actual root witness. |
| H6 | `profile_zero` | Any `h` | A1; zero root multiset and sorting the empty multiset. |
| H7 | `profile_constant` | Any `h`, complex constant `a` | A1; `roots_C` and empty-profile simplification. |
| H8 | `profile_linear` | Any `h`, complex root `z` | A1; `roots_X_sub_C` and sorting a singleton. |
| H9 | `profile_C_mul` | Any `h,f`, complex scalar `a≠0` | A1; `roots_C_mul` with its actual nonzero hypothesis. |
| H10 | `profile_typed` | Exact root equivalence `e : A ≃ Complex`, nonzero scalar, finite typed roots | A1; local `typedEquiv_roots` and `Multiset.map_map`. |
| H11 | `radialProfile` | Any complex fulcrum `c`, polynomial `f` | A1; specialize H1 to the actual radius `|z-c|`. |
| H12 | `heightNN` | Any `c,f` | A2; finite supremum of actual nonnegative root norms. |
| H13 | `height` | Any `c,f` | A2; real coercion of H12, the traversal potential. |
| H14 | `height_nonneg` | Any `c,f` | A2; the stored nonnegativity proof in the nonnegative real supremum. |
| H15 | `height_zero` | Any `c` | A2; explicit empty finite-supremum convention at the zero polynomial. |
| H16 | `height_constant` | Any `c`, complex scalar `a` | A2; `roots_C` and empty finite supremum. |
| H17 | `height_natDegree_zero` | Any `c,f` with `natDegree f=0` | A2; complex root count, `Multiset.card_eq_zero`, and the empty maximum. |
| H18 | `height_linear` | Any `c,z` | A2; singleton root set and singleton supremum. |
| H19 | `root_le_height` | Actual membership `z∈roots f` | A2; `Multiset.mem_toFinset` and `Finset.le_sup`, then exact real coercion. |
| H20 | `height_le_iff` | Any `c,f`, proposed real bound `R≥0` | A2; H19 in the forward direction; `Finset.sup_le` in the reverse direction. |
| H21 | `exists_root_at_height` | Any `c,f` with positive natural degree | A2; root count implies nonempty finite root set; `Finset.exists_mem_eq_sup` supplies a maximizing actual root. |
| H22 | `height_C_mul` | Complex scalar `a≠0`, any `c,f` | A2; exact nonzero-scalar invariance of roots. |
| H23 | `height_mul` | Any `c`, polynomials `f≠0`, `g≠0` | A2; `roots_mul`, union of finite root sets, and `Finset.sup_union`. |
| H24 | `HeightLE` | Two retained complex polynomials and one fulcrum | A3; compare their actual real heights. |
| H25 | `HeightLT` | Two retained complex polynomials and one fulcrum | A3; strict comparison of their actual real heights. |
| H26 | `heightPreorder` | Any fulcrum `c` | A3; `Preorder.lift (height c)`; no injectivity premise. |
| H27 | `heightLE_refl` | Any `c,f` | A3; real reflexivity. |
| H28 | `heightLE_trans` | Two consecutive weak height comparisons | A3; real transitivity. |
| H29 | `heightLE_total` | Any `c,f,g` | A3; totality of the real order. |
| H30 | `heightLE_antisymm_iff` | Any `c,f,g` | A3; real antisymmetry identifies heights, not polynomials. |
| H31 | `heightLT_irrefl` | Any `c,f` | A3; real strict-order irreflexivity. |
| H32 | `heightLT_trans` | Two consecutive strict height comparisons | A3; real strict-order transitivity. |
| H33 | `heightLT_not_reverse` | One strict height comparison | A3; the reverse strict inequality contradicts the first. |
| H34 | `distinct_polynomials_same_height` | Any fulcrum `c` | A3; distinct constants `C(1),C(2)`, injectivity of `Polynomial.C`, and H16. |

## Boundaries and hostile checks

- Root height is explicitly radial distance, as confirmed by the user. It is
  not an arithmetic Weil height, a signed imaginary part, or an arbitrary
  numerical label. The generic profile accepts other observations, but the
  strict traversal potential is specifically `height`.
- A complete profile preserves multiplicities of observed heights. It still
  need not identify the complex roots, since distinct complex points can have
  the same observed height. The exact polynomial is retained separately.
- Taking the maximum further forgets how many roots lie at each radius. That
  loss is appropriate for an ordering observable and is not used as a polynomial
  decoder. The preceding typed polynomial data remains the exact representation.
- The zero polynomial has every complex point as an algebraic zero, while
  Mathlib's finite `roots` convention returns the empty multiset at zero. The
  height assigned here to zero is an explicitly stated finite-profile convention,
  not a bound on its full algebraic zero set.
- Height zero does not imply degree zero. The linear polynomial `X-C(c)` also
  has height zero by H18. Strict traversal consequently cannot move between
  equal-height vertices merely because their polynomials or degrees differ.
- Multiplying a polynomial by a nonzero scalar, or repeating a root already at
  the maximum radius, does not create strict radial ascent. Positivity of an
  edge weight by itself does not imply height ascent; the network must check
  both conditions separately.
- A strict real-valued potential excludes return to the same vertex along
  strictly increasing steps. It does not by itself give a finite root-to-leaf
  forest, a uniform positive gap, or termination of all infinite paths. The
  selected parent/grading construction and any further traversal bounds require
  their own proofs in the consuming network source.
- A1–A3 are complete direct analytical arguments using the pinned upstream
  results. No independent proof of the fundamental theorem of algebra is
  supplied, and internal source review is distinct from external peer review.

## Actual verification status

Source SHA256:
`16037bea0a76625ec39daa81a7c035c52d5ae045d7ac92561bff640bca73b717`.

The source has **34 declarations, including 27 theorems**. All proof statements
are ordinary proved results, with no added axiom or `sorry` term.

- Pinned API/source inspection: **PERFORMED**.
- Direct warning-as-error elaboration: **PASS**, exit 0 with no diagnostics,
  using `lake env lean -E warning
  GRWTSK/FieldTheoryAndPolynomials/PolynomialRootHeight.lean`.
- Warning-as-error module build: **PASS**, exit 0, 2950 jobs,
  using `lake build --wfail
  GRWTSK.FieldTheoryAndPolynomials.PolynomialRootHeight`.
- Ordinary analytical argument A1–A3 and declaration correspondence:
  **DOCUMENTED**.
- Combined forest/network integration: **PASS**, final consumer build with
  warnings as errors, exit 0, 3011 jobs.
- Fresh kernel replay of the integrated imported closure: **PASS**, exit 0,
  using `lake env leanchecker --fresh -v
  GRWTSK.FieldTheoryAndPolynomials.PolynomialForestNetwork`.
- Transitive axiom audit: **PASS** for all 34 named declarations at this source,
  within the complete 142-declaration audit; only `propext`, `Classical.choice`,
  and `Quot.sound` were permitted, and the checker exited 0.
- Separate-agent analytical/source review: **PASS**, no corrective findings;
  all declarations, A1–A3, actual hypotheses and source locators reviewed.
- External peer review and an independent external kernel implementation:
  **NOT_PERFORMED**.

These observations bind to the exact source SHA256 above and the integrated
consumer source identified in its adjacent record. Compilation is not substituted for fresh imported-closure
replay or transitive axiom inspection. Operational logs and programs remain outside
the maintained mathematical source.
