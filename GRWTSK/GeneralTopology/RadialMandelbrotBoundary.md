# Concrete universal axial Mandelbrot boundary: provenance

Authors: grwtsk contributors.

## Source identity and mathematical consumer

The maintained source is
[RadialMandelbrotBoundary.lean](RadialMandelbrotBoundary.lean), namespace
`GRWTSK.Topology.RadialMandelbrotBoundary`. It closes the concrete boundary-host
obligation from the report's universal boundary slice. The final codomain is
the frontier of the actual bounded-orbit axial Mandelbrot body in one fixed
infinite-dimensional real Hilbert space. No boundary-host premise is supplied
to the final theorem.

The local report is *Radial differentiation across dimensions*, edition dated
7 December 2026, Sections 2.4--2.5 and 6.1, particularly equation (2.12).
Its supplied PDF has SHA-256
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`.
The exact maintained Lean source checked on 9 December 2026 has SHA-256
`681b171ec8d78168416f6f31497e70960fc279ee2a35399bb407a6f3f8ca5065`.
The report is a local source, not an external publication or a novelty
certificate.

## Primary analytical argument

For the actual critical orbit `z_0=0`, `z_(n+1)=z_n²+c`, the reverse triangle
inequality gives `‖z²+c‖ ≥ ‖z‖²-‖c‖`. If `‖c‖>2`, the source proves
`‖z_(k+1)‖ ≥ ‖c‖+k(‖c‖-2)`, so the orbit is unbounded. For `‖c‖≤2`, the
imported exact escape theorem makes any iterate of norm greater than two
incompatible with boundedness. Thus membership in the ordinary Mandelbrot
set is equivalent to every iterate having norm at most two. Each iterate
depends continuously on its parameter, so this infinite intersection of
closed sublevel sets is closed. The quantifier over all iterates is retained;
no finite-survival criterion is substituted for membership.

The imported orbit certificates prove `i` is in the set and `(12/13)i` is
outside it. The interval `[12/13,1]` is connected. Its imaginary-axis map
therefore has a nontrivial inverse image of the Mandelbrot set, which has a
nonempty relative frontier. A continuous map takes the frontier of an inverse
image into the inverse image of the frontier. Consequently some
`r ∈ [12/13,1]` satisfies `ir ∈ frontier M`. In particular, `r>0`.

For an arbitrary real Hilbert space `H`, the imported orbit-plane identity
identifies its bounded-orbit axial body with the inverse image of `M` under
`(a,v) ↦ a+i‖v‖`. The latter map is continuous. If `a+ir` is a complex
frontier point with `r>0` and `‖v‖=r`, the local section
`z ↦ (Re z,(Im z/r) v)` recovers every nearby complex point whose imaginary
part is positive. If `(a,v)` were interior to the axial body, this section
would make `a+ir` interior to `M`, a contradiction. Closedness supplies
membership of the slice. Conversely, continuity gives the reverse frontier
inclusion. The source therefore proves the exact frontier inverse-image
identity away from the transverse axis.

The concrete transverse Hilbert space is
`BoundaryHilbert = WithLp 2 (ℝ × lp (fun _ : ℕ => ℝ) 2)`.
Its actual norm square is the sum of its two component norm squares. The
earlier explicit Hilbert-cube cap therefore has norm exactly one in this
space. Multiplication by the positive radius `r` and pinning the real axial
coordinate to zero produces a continuous injective cube host lying entirely
in the actual axial frontier. Compactness of the cube makes this a
topological embedding. Composition with Mathlib's Hilbert-cube embedding
gives the final statement for every separable metric space.

## Representation changes and exact scope

The report selects the explicit cardioid parameter
`3/8 + i*sqrt(3)/8`. This module does **not** formalize the cardioid-boundary
classification. It proves the required positive-radius boundary parameter
exists on the imaginary axis, with radius in `[12/13,1]`, from two finite
orbit certificates and connectedness. This is a distinct analytic route to
the universal boundary-host conclusion, not a proof of the report's named
parameter formula.

The transverse space uses a genuine `WithLp 2` Hilbert product. The outer
state type `ℝ × BoundaryHilbert` retains Lean's ordinary product topology;
its squared Hilbert energy is the explicit `Axial.energy` used in the
bounded-orbit definition. No maximum product norm is equated to an L² norm.

The final source assumes only `MetricSpace X` and `SeparableSpace X` for the
embedded space. It requires neither compactness nor completeness of `X`.
The theorem is topological: it does not make arbitrary sources smooth,
establish boundary normals, supply a continuous recovery map on the whole
ambient Hilbert space, or identify angular source variation with radial
differentiation. The local frontier equivalence explicitly excludes radius
zero; no division by a zero radius is hidden.

## Individual declaration correspondence

All names below have prefix
`GRWTSK.Topology.RadialMandelbrotBoundary.`. Definitions `mandelbrot`,
`axialMandelbrot`, `BoundaryHilbert`, `hilbertCubeCap`, `cubeBoundaryHost`, and
`cubeFrontierEmbedding` expose actual sets and maps, rather than proposition
wrappers with unproved mathematical certificate fields.

| Declaration | Exact source or method and formalized statement |
|---|---|
| `continuous_complexOrbit` | Report Sections 4.1 and 6.1; induction using continuity of the quadratic recurrence. |
| `continuous_ofRealPair` | Local coordinate-continuity lemma for the report's real/imaginary representation. |
| `parameter_escape_growth` | Report Section 6.1 escape argument, extended explicitly to parameters of norm greater than two; proves a linear lower bound on every later iterate. |
| `norm_le_two_of_mem_mandelbrot` | Consequence of the preceding exact growth bound and boundedness definition. |
| `mem_mandelbrot_iff_orbit_norm_le_two` | Exact all-iterates radius-two membership characterization, using `BoundaryDynamics.not_complexBounded_of_escape`. |
| `isClosed_mandelbrot` | Infinite intersection of continuous closed sublevel sets; supplies report Section 2.4's closedness premise. |
| `exists_positive_imaginary_frontier` | Local replacement for report Section 2.5's named cardioid point; connectedness of `[12/13,1]` and the exact two parameter certificates. |
| `axialMandelbrot_eq_preimage` | Report Section 2.4, equation (2.10); imported `Axial.energyBounded_iff_complexBounded`. |
| `continuous_axialParameter` | Continuity of the real coordinate and transverse norm; no finite-dimensionality assumption. |
| `isClosed_axialMandelbrot` | Report Section 2.4; actual axial body is the continuous inverse image of closed `M`. |
| `sphere_slice_mem_frontier` | Report Section 2.5's fixed-radius boundary-slice assertion, proved by a local continuous section with explicit positive radius. |
| `mem_frontier_axial_iff_of_pos` | Local strengthening: exact equivalence with the ordinary complex frontier whenever the transverse norm is positive. |
| `continuous_hilbertCubeCap` | Report equation (2.12), weighted cube cap transported through the `WithLp` product homeomorphism. |
| `isEmbedding_hilbertCubeCap` | Actual topological embedding into the genuine transverse Hilbert space. |
| `norm_hilbertCubeCap` | Exact unit norm, derived from the explicit cap energy and `WithLp.prod_norm_sq_eq_of_L2`. |
| `continuous_cubeBoundaryHost` | Continuous positive-radius scaling and axial pinning of the explicit cap. |
| `injective_cubeBoundaryHost` | Nonzero scalar multiplication preserves injectivity of the cap. |
| `isEmbedding_cubeBoundaryHost` | Compact-to-Hausdorff embedding theorem applied to the actual host. |
| `cubeBoundaryHost_mem_frontier` | Actual host image lies in the axial Mandelbrot frontier, via the proved sphere-slice theorem. |
| `continuous_cubeFrontierEmbedding` | Continuous host restricted to its proved frontier codomain. |
| `isEmbedding_cubeFrontierEmbedding` | Topological embedding into the actual frontier subtype. |
| `exists_embedding_to_axialMandelbrot_frontier` | Report Section 2.5's concrete universal boundary-host conclusion, by the proved positive radius and Mathlib Hilbert-cube embedding, with no remaining host premise. |

## Source-bound dependencies

The following local sources are used at the exact digests shown:

- [AxialQuadratic.lean](../DynamicalSystemsAndErgodicTheory/AxialQuadratic.lean),
  `GRWTSK.Radial.Axial.energyBounded_iff_complexBounded` and the actual orbit
  definitions; SHA-256
  `c8617be372599b4367bd48a45dcee99fb460c8268e440ea0b372e9aa94164b03`.
- [RadialBoundaryDynamics.lean](../DynamicalSystemsAndErgodicTheory/RadialBoundaryDynamics.lean),
  `imaginary_unit_bounded`, `rational_imaginary_not_bounded`,
  `quadratic_norm_lower`, and `not_complexBounded_of_escape`; SHA-256
  `08a834ea1fb67e89806e478bc2cf3212a904db6f470bbc10511d3b0720ec1c60`.
- [RadialHilbertSphere.lean](RadialHilbertSphere.lean), explicit weighted cube
  and spherical cap, SHA-256
  `58d979c9f480d1bf352bb758dd9cbb43bace03272012a9430e1fe5b771ab79ba`.

All upstream declarations are imported from mathlib4 revision
`d13f23b723b8a846827a245b89c10fc7d3f11612`, used with Lean 4.34.1:

- Johannes Hölzl, Mario Carneiro, and Yury Kudryashov,
  `nonempty_frontier_iff`,
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Connected/Clopen.lean>.
- Yury Kudryashov, Alistair Tucker, and Wen Yang, `isPreconnected_Icc`,
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Order/IntermediateValue.lean>.
- Johannes Hölzl, Mario Carneiro, and Jeremy Avigad,
  `Continuous.frontier_preimage_subset`,
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Continuous.lean>.
- Moritz Doll, `WithLp.instProdInnerProductSpace`,
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/InnerProductSpace/ProdL2.lean>.
- Moritz Doll, Sébastien Gouëzel, and Jireh Loreaux,
  `WithLp.homeomorphProd` and `WithLp.prod_norm_sq_eq_of_L2`,
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Lp/ProdLp.lean>.
- Sébastien Gouëzel, `Metric.PiNatEmbed.exists_embedding_to_hilbert_cube`,
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/MetricSpace/PiNat.lean>.

## Comparison, counterexamples, and verification

The positive-radius route is analytically independent of an explicit cardioid
parametrization: it only uses the two certified endpoints and interval
connectedness. Both arguments would share the actual Mandelbrot-set
definition and the radial slice construction. No independent human review
or novelty determination is claimed; these are `NOT_RUN`.

The proof addresses two relevant failure cases. Finite survival alone does
not prove boundedness; the membership characterization keeps its universal
iterate quantifier. Also, a continuous inverse image does not generally
preserve all frontier points in the reverse direction; the source proves the
missing reverse inclusion through the explicit local section at positive
radius. At zero radius this section is unavailable, and the theorem does not
claim the result there.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `681b171ec8d78168416f6f31497e70960fc279ee2a35399bb407a6f3f8ca5065`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 22 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.GeneralTopology.RadialMandelbrotBoundary`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
