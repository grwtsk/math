/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.DynamicalSystemsAndErgodicTheory.AxialQuadratic
import GRWTSK.DynamicalSystemsAndErgodicTheory.RadialBoundaryDynamics
import GRWTSK.DynamicalSystemsAndErgodicTheory.RadialCantorJulia
import GRWTSK.DynamicalSystemsAndErgodicTheory.RadialCantorTopology
import GRWTSK.DynamicalSystemsAndErgodicTheory.RadialOrbitJets
import GRWTSK.FunctionalAnalysis.RadialCalculus
import GRWTSK.FunctionalAnalysis.RadialHigherJets
import GRWTSK.FunctionalAnalysis.RadialLimits
import GRWTSK.FunctionalAnalysis.RadialWeightedTrace
import GRWTSK.FunctionsOfAComplexVariable.RadialCantorMeasure
import GRWTSK.FunctionsOfAComplexVariable.RadialExteriorCertificate
import GRWTSK.FunctionsOfAComplexVariable.RadialHerglotz
import GRWTSK.GeneralTopology.RadialBoundaryLifting
import GRWTSK.GeneralTopology.RadialBoundaryTransport
import GRWTSK.GeneralTopology.RadialHilbertSphere
import GRWTSK.GeneralTopology.RadialMandelbrotBoundary
import GRWTSK.GroupTheoryAndGeneralizations.RadialBoundaryScale
import GRWTSK.GroupTheoryAndGeneralizations.RadialFreeGroupBoundary
import GRWTSK.GroupTheoryAndGeneralizations.RadialFreeGroupBoundaryMeasure
import GRWTSK.MeasureAndIntegration.RadialDistanceAtDensityOne
import GRWTSK.MeasureAndIntegration.RadialEssentialBoundary
import GRWTSK.MeasureAndIntegration.RadialFatCantorEndpoints
import GRWTSK.MeasureAndIntegration.RadialFatCantorRadialization
import GRWTSK.MeasureAndIntegration.RadialFatCantorStages
import GRWTSK.MeasureAndIntegration.RadialFatCantorVolume
import GRWTSK.MeasureAndIntegration.RadialSmithVolterraCantor
import GRWTSK.RealFunctions.RadialDirectionalCounterexample
import GRWTSK.RealFunctions.RadialFlatJets

/-!
# Radial differentiation across dimensions

Optional mathematical entry point for the 7 December 2026 report
*Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*.

The imported subject modules contain the actual universal axial Mandelbrot
boundary host, recoverable data transport, all-order squared-radius calculus,
finite and Hilbert-space trace results, and the four concrete boundary
applications. Each theorem has an individual source-correspondence record.

The adjacent Markdown file distinguishes proved statements, changed
representations, and report/literature claims outside the current proof scope.
This module adds no axioms, root import, dependency change or proof-admission
claim. Importing a cited theorem is not an independent proof of its source.
-/
