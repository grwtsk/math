/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.RetainedRootField
import GRWTSK.FieldTheoryAndPolynomials.RetainedRootReduction
import GRWTSK.FieldTheoryAndPolynomials.RetainedRootFulcrum
import GRWTSK.FieldTheoryAndPolynomials.RetainedRootStabilizer
import GRWTSK.FieldTheoryAndPolynomials.CenteredQuintic
import GRWTSK.FieldTheoryAndPolynomials.CenteredComposition
import GRWTSK.MathematicalLogicAndFoundations.GeneralLogic.ObservationFiberError

/-!
# Formalization of the retained unknown root conversation

The authoritative clarification is "one unkown root": retain an unknown root as
an exact generator rather than assume it is rational, numerically evaluated, or
transcendental. This entry point imports the following checked developments:

* `RetainedRootField`: quotient-field construction, five exact rational
  coordinates, integer/natural encodings, and algebraicity.
* `RetainedRootReduction`: transports the rational coefficients into the
  constructed root algebra and derives the quartic reduction there.
* `RetainedRootFulcrum`: realizes the quotient root in the complex plane and
  evaluates the original quintic along a needle pivoting at that root.
* `FixedFulcrumNeedle`: the exact disk swept by all oriented unit needles
  sharing a fixed fulcrum, with its position along the needle explicit.
* `RetainedRootStabilizer`: actual field automorphisms, the faithful four-root
  representation, solvability after changing the base field, and the original
  full-quintic radical obstruction under explicit hypotheses.
* `CenteredQuintic`: synthetic division, centered translation, exact coefficient
  recovery and explicit information-loss counterexamples.
* `CenteredComposition`: composition of maps fixing the retained center, with
  exact composition and exponent-growth identities.
* `ObservationFiberError`: a quantitative limit on recovery from observations,
  using the repository's existing exact factorization-through-fibers theorem.

This file adds no axioms or theorem premises. It is a subject-level entry point;
the repository root import surface is unchanged. `RetainedRoot.md` records the
source correspondence, independent analytic argument, retained hypotheses,
verification evidence and limits of the formalization. The speaker subsequently
clarified that "w" means "with" and that smoothness refers to a Kakeya result.
That analytic reference is recorded in the companion; no Kakeya estimate is
assumed by these algebraic declarations. The term "interstitium" is not
introduced as a new mathematical type.
-/
