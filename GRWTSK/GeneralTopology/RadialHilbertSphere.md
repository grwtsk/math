# Universal Hilbert-energy sphere: source and theorem correspondence

Authors: grwtsk contributors.

## Source identity and mathematical consumer

The maintained source is [RadialHilbertSphere.lean](RadialHilbertSphere.lean),
namespace `GRWTSK.Topology.RadialHilbertSphere`. Its consumer is the universal
spherical slice in the axial Hilbert-space construction. It supplies an actual
infinite-dimensional sphere containing a topological copy of every separable
metric space, rather than a conditional interface assuming such a host.

The local source is *Radial differentiation across dimensions*, edition dated
7 December 2026, Section 2.5, equation (2.12), page 6. The supplied PDF has
SHA-256
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`.
This report is a local source, not an external publication or a novelty
certificate. The exact Lean source checked on 9 December 2026 has SHA-256
`58d979c9f480d1bf352bb758dd9cbb43bace03272012a9430e1fe5b771ab79ba`.

## Primary analytical argument

Write `Q = [0,1]^ℕ`, `H = lp (fun _ : ℕ => ℝ) 2`, and
`w_n = (1/2)^(n+3)`. Their sum is `1/4`. For `q ∈ Q`, the series
`v(q) = Σ_n single_n (w_n q_n)` is absolutely norm summable in the complete
Hilbert space `H`. Every summand has norm at most `w_n`, so the sum is
continuous in the product topology by the uniform series criterion, and
`‖v(q)‖ ≤ 1/4`.

Continuous coordinate evaluation commutes with the convergent series and
recovers `v(q)_n = w_n q_n`. All weights are positive, so the map is
injective. The product cube is compact and `H` is Hausdorff; hence this
continuous injection is a topological embedding. This compactness argument
also establishes continuity of the inverse on the image without presuming
that unrestricted coordinatewise convergence equals norm convergence.

The cap map is
`q ↦ (sqrt (1 - ‖v(q)‖²), v(q))`.
The norm bound makes the square-root argument nonnegative, so the sum of
the squared first coordinate and the squared norm of the second is exactly
one. The cap is continuous and remains injective because its second
coordinate is `v`. Compactness gives a second topological embedding, this
time into the specified energy sphere. Mathlib's existing embedding of every
separable metric space into `Q` is then composed with the cap embedding.

## Exact retained hypotheses and changes of representation

The final statement assumes a metric space and `SeparableSpace`; it requires
neither compactness, completeness, nonemptiness, nor finite dimension of the
source. Compactness is used only for the Hilbert cube. The upstream theorem
constructs suitable bounded distance coordinates for the source.

The report's particular distance-coordinate coefficients are replaced by the
explicit positive geometric weights above, with a weaker but sufficient norm
bound `1/4`. The construction is therefore a formalization of the method and
universal-embedding assertion, not literal identity of its coordinate formula.

Lean's ordinary product `ℝ × H` has its maximum norm. Accordingly,
`energySphere` is defined by the explicit equation `s² + ‖v‖² = 1`.
This is the unit sphere for the Hilbert direct-sum energy. No theorem equates
this sphere to the maximum-norm sphere. No differentiability, bi-Lipschitz
estimate, canonical choice of embedding, or smooth structure on the source
is claimed.

The linkage to a particular Mandelbrot boundary parameter and the proof that
its fixed-radius slice lies in the axial boundary are separate consumers.
The final theorem here is the actual universal sphere host; it does not
identify arbitrary topology with radial variation.

## Individual declaration correspondence

Every declaration in this table has the prefix
`GRWTSK.Topology.RadialHilbertSphere.`. The definitions `RealL2`, `HilbertCube`,
`cubeWeight`, `cubeTerm`, `cubeVector`, `energySphere`, `cubeCap`, and
`cubeSphereEmbedding` expose the actual spaces, convergent series, and maps.

| Declaration | Exact source/method and statement |
|---|---|
| `cubeWeight_pos` | Local construction lemma for the positive geometric coordinates used in report Section 2.5. |
| `hasSum_cubeWeight` | Local geometric-series calculation; Mathlib `hasSum_geometric_of_norm_lt_one`, with sum `1/4`. |
| `norm_cubeTerm_le` | Report Section 2.5, summable coordinate bound; Mathlib `lp.norm_single` and the cube coordinate bounds. |
| `summable_cubeTerm` | Completeness and the norm comparison test, using the preceding explicit summable bound. |
| `continuous_cubeTerm` | Continuity of a coordinate projection, scalar multiplication, and Mathlib `lp.singleContinuousLinearMap`. |
| `continuous_cubeVector` | Report Section 2.5, convergence of weighted coordinates in Hilbert norm; Mathlib `continuous_tsum` with a uniform summable bound. |
| `norm_cubeVector_le` | Direct series norm estimate `‖v(q)‖ ≤ 1/4`, via Mathlib `tsum_of_norm_bounded`. |
| `cubeVector_apply` | Exact coordinate recovery using `lp.evalCLM.map_tsum` and the one-point support of each summand. |
| `injective_cubeVector` | Report Section 2.5, coordinate separation; cancellation of each strictly positive weight. |
| `isEmbedding_cubeVector` | Report Section 2.5, topology recovery; compact-to-Hausdorff embedding theorem applied to the actual weighted cube map. |
| `continuous_cubeCap` | Report equation (2.12), continuous norm, square root, and product. |
| `cubeCap_mem_energySphere` | Report equation (2.12), exact energy identity, with the square-root nonnegativity premise proved from the series norm bound. |
| `injective_cubeCap` | Report equation (2.12), recovery of the injective weighted vector by the second projection. |
| `isEmbedding_cubeCap` | Actual topological embedding of the cube into the Hilbert direct-sum product. |
| `continuous_cubeSphereEmbedding` | Codomain restricted to the explicitly proved energy sphere. |
| `injective_cubeSphereEmbedding` | Injectivity after codomain restriction. |
| `isEmbedding_cubeSphereEmbedding` | Actual topological embedding into the energy-sphere subtype. |
| `exists_embedding_to_energySphere` | Report Section 2.5, universality for every separable metric space; explicit cap composed with the pinned Mathlib `Metric.PiNatEmbed.exists_embedding_to_hilbert_cube`. |

## Pinned upstream correspondence

All upstream declarations are from mathlib4 revision
`d13f23b723b8a846827a245b89c10fc7d3f11612`, used with Lean 4.34.1.
They are imported dependencies; this file does not claim new proofs of the
upstream Hilbert-cube embedding or the completeness of `ℓ²`.

- Sébastien Gouëzel, `Mathlib/Topology/MetricSpace/PiNat.lean`,
  `Metric.PiNatEmbed.exists_embedding_to_hilbert_cube`:
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/MetricSpace/PiNat.lean>.
- Sébastien Gouëzel, `Mathlib/Analysis/Normed/Group/FunctionSeries.lean`,
  `continuous_tsum`:
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Group/FunctionSeries.lean>.
- Heather Macbeth and Jireh Loreaux,
  `Mathlib/Analysis/Normed/Lp/lpSpace.lean`, `lp.single`, `lp.norm_single`,
  `lp.singleContinuousLinearMap`, and `lp.evalCLM`:
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Lp/lpSpace.lean>.
- Mathlib contributors, `Continuous.isClosedEmbedding`,
  `Mathlib/Topology/Separation/Hausdorff.lean`:
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Separation/Hausdorff.lean>.

## Comparison, counterexamples, and exact verification

The primary analytical argument is the convergent series plus continuous
coordinate recovery given above. A separate way to check the topology is to
estimate the uniformly small tail and use coordinatewise convergence on the
finite initial part. The maintained proof instead uses compactness of the
cube. These are distinct analytical descriptions of the same construction;
they are not claimed as independently reviewed proofs. Independent review and
an exact-statement novelty assessment are `NOT_RUN`.

The summable weights are essential to the construction. The unweighted map
`q ↦ (q_n)` does not take the whole cube into `ℓ²`: the constant-one cube point
already fails square summability. Likewise, coordinatewise convergence alone
does not imply Hilbert norm convergence on an unrestricted family of vectors;
the unit coordinate vectors provide a counterexample. The maintained proof
uses the explicit bound for precisely this reason.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `58d979c9f480d1bf352bb758dd9cbb43bace03272012a9430e1fe5b771ab79ba`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 18 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.GeneralTopology.RadialHilbertSphere`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
