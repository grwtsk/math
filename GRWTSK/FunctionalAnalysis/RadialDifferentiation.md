# Radial differentiation across dimensions: formalization scope

Authors: grwtsk contributors.

## Entry point and source identity

```lean
import GRWTSK.FunctionalAnalysis.RadialDifferentiation
```

The [optional entry point](RadialDifferentiation.lean) imports 28 mathematical
subject modules. Its source SHA-256 is
`c921ccbd3a96afafe6314db91c87ddcd3e4377a6848a65a3c8ef3e04932983c4`.
No root import or dependency pin is changed. The environment is Lean 4.34.1
with Mathlib revision `d13f23b723b8a846827a245b89c10fc7d3f11612`.

The local source is *Radial differentiation across dimensions: Mandelbrot
lifts and four boundary theories*, edition 7 December 2026. The supplied
PDF has SHA-256
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`.
It is a private local manuscript; no public manuscript URL, external
publication, independent proof, or novelty assessment is asserted. Each
proved declaration has an individual source-correspondence record beside
its canonical Lean file. Those records retain its exact statement, source
locator, dependencies, representation changes, analytical argument, consumer,
and verification scope.

## The universal boundary construction

The axial quadratic map is the actual function

\[
Q_H(x,v)=(x^2-\|v\|^2,\,2xv),\qquad
X_0(c)=0,\quad X_{n+1}(c)=Q_H(X_n(c))+c.
\]

The body is defined by boundedness of this critical orbit, using the explicit
energy \(x^2+\|v\|^2\). The exact orbit-plane identity relates it to the
ordinary complex Mandelbrot boundedness set under
\((a,b)\mapsto a+i\|b\|\). The energy is written explicitly: the maximum
norm on Lean's ordinary product type is not equated with a Hilbert product norm.

The concrete universal host uses the genuine Hilbert space
`WithLp 2 (ℝ × lp (fun _ : ℕ => ℝ) 2)`. A norm-summable weighted Hilbert
cube is placed in a unit sphere by an explicit square-root cap. A positive
imaginary-axis Mandelbrot boundary radius is obtained from the exact
certificates \(i\in M\) and \(12i/13\notin M\), closedness, and connectedness.
A local radial section transfers this boundary point to its entire Hilbert
sphere slice. Consequently the actual axial frontier contains a topological
copy of every separable metric space, with continuous recovery on that copy.

This proves the universal carrier conclusion by a different analytic route
from the manuscript's named cardioid point. It does not assert a recovery map
on the whole ambient Hilbert space, include nonseparable sources in a
separable universal host, or turn every transported operator into an ambient
radial derivative. The operator and its domain must be transported explicitly.

## Report-to-source correspondence

| Report part | Canonical sources and proved return |
|---|---|
| Sections 2.1–2.3, finite recoverable lifts | [RadialBoundaryLifting](../GeneralTopology/RadialBoundaryLifting.lean): continuous left inverses, product boundary pins, compositional recovery, and the intrinsic zero-dimensional frontier. |
| Sections 2.4–2.5, actual universal host | [RadialHilbertSphere](../GeneralTopology/RadialHilbertSphere.lean) and [RadialMandelbrotBoundary](../GeneralTopology/RadialMandelbrotBoundary.lean): actual weighted cube, actual Hilbert norm, closedness and escape-radius characterization, positive-radius boundary slice, and universal frontier embedding. |
| Sections 3.1–3.4, complete radial calculus | [RadialCalculus](RadialCalculus.lean) and [RadialHigherJets](RadialHigherJets.lean): local/global smoothness, explicit full first/second derivatives, every-order singleton/pair partition formula, higher quadratic cutoff, exact even-axis pairing coefficient, odd-axis vanishing, and isometric derivative transport. |
| Section 3.5 and derivative counterchecks | [RadialDirectionalCounterexample](../RealFunctions/RadialDirectionalCounterexample.lean) proves all ray derivatives may vanish without a Fréchet derivative. [RadialFlatJets](../RealFunctions/RadialFlatJets.lean) proves a complete zero jet need not reconstruct a smooth function and treats intrinsic dimension zero. |
| Sections 4.1–4.4, exact quadratic dynamics | [AxialQuadratic](../DynamicalSystemsAndErgodicTheory/AxialQuadratic.lean) and [RadialOrbitJets](../DynamicalSystemsAndErgodicTheory/RadialOrbitJets.lean): energy identities/bounds, exact scalar-profile orbit recurrence retaining the vector factor, actual axis sensitivity, complex boundedness equivalence, analyticity of every finite iterate, and naturality of every mixed derivative. |
| Section 5, finite-to-Hilbert limits | [RadialLimits](RadialLimits.lean) and [RadialWeightedTrace](RadialWeightedTrace.lean): actual finite and summable weighted Hessian diagonals, exact trace formulae, divergent unweighted example, strong projection convergence with operator error exactly one, nonextendable linear coordinate data, and quantitative weighted truncation/Hessian perturbation bounds. |
| Section 6.1, multiple radial transitions | [RadialBoundaryDynamics](../DynamicalSystemsAndErgodicTheory/RadialBoundaryDynamics.lean): exact bounded orbit at \(i\), exact rational seventh-iterate escape at \(12i/13\), and general escape estimates. |
| Section 6.3, exterior derivative certificate | [RadialExteriorCertificate](../FunctionsOfAComplexVariable/RadialExteriorCertificate.lean): actual logarithmic series, holomorphy and boundary continuity from uniform disk escape, finite remainder, and Cauchy error bounds at every derivative order. |
| Section 7, complex analytic Cantor boundary | [RadialHerglotz](../FunctionsOfAComplexVariable/RadialHerglotz.lean) and [RadialCantorMeasure](../FunctionsOfAComplexVariable/RadialCantorMeasure.lean): actual fair ternary Cantor probability, exact support and nonatomicity, lower cap-mass law with exponent \(\log2/\log3\), dominated integral differentiation, radial blow-up at every support point, bounded nonvanishing analytic exponential with zero radial limits there, and analytic continuation/modulus-one boundary values off the arc. |
| Section 8, free-group boundary scale calculus | [RadialBoundaryScale](../GroupTheoryAndGeneralizations/RadialBoundaryScale.lean), [RadialFreeGroupBoundary](../GroupTheoryAndGeneralizations/RadialFreeGroupBoundary.lean), and [RadialFreeGroupBoundaryMeasure](../GroupTheoryAndGeneralizations/RadialFreeGroupBoundaryMeasure.lean): actual signed letters and reduced words, Cantor-space properties, ultrametric cylinders, exact branching and probability law, finite telescoping, Hölder reconstruction, finite-prefix exactness, and almost-everywhere/\(L^1\) conditional-expectation reconstruction. |
| Sections 9.1–9.3, essential fat Cantor boundary | [RadialEssentialBoundary](../MeasureAndIntegration/RadialEssentialBoundary.lean), [RadialFatCantorStages](../MeasureAndIntegration/RadialFatCantorStages.lean), [RadialSmithVolterraCantor](../MeasureAndIntegration/RadialSmithVolterraCantor.lean), and [RadialFatCantorEndpoints](../MeasureAndIntegration/RadialFatCantorEndpoints.lean): actual interval construction, exact measure \(1/2\), closed nowhere-dense set equal to its frontier, null essential boundary, density one almost everywhere, and actual density \(1/2\) at every deleted-gap endpoint and at 0 and 1. |
| Sections 9.4–9.5, distance and radialization | [RadialDistanceAtDensityOne](../MeasureAndIntegration/RadialDistanceAtDensityOne.lean), [RadialFatCantorRadialization](../MeasureAndIntegration/RadialFatCantorRadialization.lean), and [RadialFatCantorVolume](../MeasureAndIntegration/RadialFatCantorVolume.lean): missing-ball proof of the actual zero Fréchet distance derivative at density-one points, closed nowhere-dense radial sets and exact distance identity, finite-dimensional Haar polar formula, positive finite volume, and pole missing-volume ratio at most \(8dr\). |
| Section 10.1, fractal escape boundary | [RadialCantorJulia](../DynamicalSystemsAndErgodicTheory/RadialCantorJulia.lean) and [RadialCantorTopology](../DynamicalSystemsAndErgodicTheory/RadialCantorTopology.lean): complete complex boundedness classification for \(z^2-3\), escape to infinity outside the real survivor set, actual escape-basin frontier equality, compactness, perfectness and total disconnectedness. |
| Section 10.3, Newton basin certificates | [RadialBoundaryDynamics](../DynamicalSystemsAndErgodicTheory/RadialBoundaryDynamics.lean): exact Newton error identity, \(14/27\) contraction, geometric convergence, rotation covariance and convergence to each cube root. |
| Section 11, preserved analysis on the copy | [RadialBoundaryTransport](../GeneralTopology/RadialBoundaryTransport.lean): actual homeomorphic copy, exact observable recovery, total and proper-domain operator conjugation, preservation of composition/iteration, actual measure pushforward, integrability equivalence and equality of integrals. |

## What “all dimensions” means in these statements

The calculus quantifies over arbitrary real inner-product spaces and arbitrary
finite derivative orders. The squared-radius representation
\(U(a,b)=F(a,\|b\|^2)\) retains the regularity hypothesis on \(F\), and
every tuple of axial and transverse directions appears in the derivative.
The exact partition formula therefore includes mixed and tangential
components and is valid on the axis. Smoothness of a merely formal radial
profile or existence of ray derivatives is not silently substituted for this
hypothesis.

Dimension zero is a subsingleton source, where every function is constant
and every positive-order multilinear derivative is zero. In infinite
dimension, actual ℓ² vectors and bounded operators replace a formal dimension
symbol. Weighted second-order readouts require explicit summable weights.
Finite-dimensional volume/density results retain their Haar and dimension
hypotheses; topology and exact radial distance have wider normed-space scope.

The universal host theorem is topological and applies to every separable
metric source. Its continuous inverse is on the encoded range. A metric,
measure, filtration, action, operator domain or differential structure is
additional source data; the explicit transport theorems preserve the data
that are actually supplied. An encoding alone does not make a fractal boundary
a smooth hypersurface.

## Claims outside the current proof scope

The manuscript also cites substantial background results and contains some
further displays that are not proved by these modules. They are not axioms or
hidden conclusions in the Lean source:

- The named cardioid parameter and its explicit clipped recovery formula are
  replaced by the proved positive imaginary-axis boundary radius for the
  universal-host result. The planar Mandelbrot boundary dimension theorem,
  local connectivity questions, and general invariant-function classification
  are not formalized here.
- The exterior logarithmic tail and its full derivative estimate are proved.
  Its identification with a normalized Green function/Böttcher coordinate,
  global potential regularity, and nonvanishing-gradient equipotential theory
  are not included.
- The concrete Cantor measure's lower power law, exact support and radial
  behavior are proved. An upper mass law, exact Hausdorff dimension, separate
  arc-length-null theorem, and the displayed general factorial integral formula
  for every Herglotz derivative are not included. Analyticity does prove that
  every interior derivative exists.
- The free-group reduced-word model, actual non-backtracking measure and
  reconstruction are proved. Identification with a separately defined
  Cayley-graph end/Gromov boundary, arbitrary visual scale, exact Hausdorff
  dimension, group action, and the displayed \(L^2\) Parseval energy identity
  are not included. The source proves almost-everywhere and \(L^1\)
  reconstruction and the stated Hölder bound.
- The one-dimensional fat Cantor endpoint densities are proved. Density
  \(1/2\) on the corresponding positive-radius endpoint spheres requires a
  further local ambient-volume argument and is explicitly unformalized.
  The pole density-one theorem is proved separately.
- The \(z^2-3\) escape frontier is proved nonempty, compact, perfect and totally
  disconnected. An explicit binary itinerary homeomorphism and shift conjugacy
  are not included. The general rational-map theorem identifying the common
  frontier of all three full Newton basins with a Julia set is not included;
  the finite Newton basin certificates are proved.
- Arbitrary trace-class operator spectral theory, the displayed all-order
  bilinear sensitivity recurrence as a separate normalized formula, and an
  implementation-level complexity proof are not supplied. The actual all-order
  orbit/profile derivative identities and explicit weighted diagonal estimates
  are proved.

These distinctions preserve the report's mathematical objects and hypotheses.
They prevent a cited literature theorem, conditional interface, finite orbit
calculation, or transported observable from being reported as a stronger
formalized conclusion.

## Verification and review

The combined optional entry-point build is **PASS**. The exact-source
`#check @` and `#print axioms` audit is **PASS** for all **548 declarations**:
**5 are axiom-free** and **543 use only standard axioms** drawn from
`propext`, `Classical.choice`, and `Quot.sound`. Individual records preserve
their exact observed lists and complete elaborated statement output.

**Module-local kernel replay is PASS for all 28 mathematical modules**, each
with exit code `0` and a matching source SHA-256, using sequential
`lake env leanchecker --verbose <module>` invocations. This mode replays each
module's declarations against imported dependency environments. It does not
freshly replay the complete transitive import closure.

The separate full-import-closure `--fresh` attempt is **INCOMPLETE**: it was
explicitly interrupted with exit code `130` after producing no verdict. An
earlier seven-module parallel probe terminated with exit code `137`; its
cause is unconfirmed. The successful sequential module-local run is the
replacement verification mode. Neither interrupted attempt is recorded as a
pass, a theorem counterexample, or an independent verification result. Exact
source identities and operational outcomes are coordinated in
[issue #1869](https://github.com/grwtsk/math/issues/1869); execution logs remain
outside the mathematical repository.

A separate automated read-only review of the root-owned calculus applications
and transport modules found no false statement or missing premise for the
stated conclusions. Its two presentation/domain observations were addressed
by tightening Herglotz definition comments and adding explicit proper-domain
operator transport and integrability preservation. This review is not an
independent analytic proof or independent human review.

An additional automated read-only source/statement comparison covered the
concrete quadratic Cantor-set modules, the reduced-word boundary and its
probability law, and the exterior-tail certificate. It found no defect in the
stated main Lean theorems. Documentation corrections now give all 548 audited
declarations their complete elaborated types, including section parameters,
and align the radial fat Cantor locators with Section 9.5, page 20, equation
(9.8), and the following pole discussion. This comparison is not an independent
analytic proof or human review and adds no new verification claim.

Two interpretation qualifications remain explicit. The general polar-volume
identity uses totalized real measure and Bochner integration; its ordinary
finite-volume reading requires the finiteness and integrability available in
the concrete applications. The exterior ratio-only lemmas permit totalized
zero denominators, so their classical logarithmic-tail interpretation requires
nonzero iterates. The uniform disk hypotheses used for holomorphy and every-order
Cauchy bounds prove those iterates are nonzero. None of these documentation
corrections changes a Lean source, a source digest, or a theorem's proof scope.

Whole-repository build, independent human mathematical review and
exact-statement novelty assessment are **NOT_RUN**. The successful module-local replays check formal derivations using the same
Lean kernel; they are not an external verifier or mathematical acceptance of
every source correspondence. Fresh full-closure replay remains **INCOMPLETE**.
