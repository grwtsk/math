# Complete Weil expression: scoped paper correspondence

Authors: **grwtsk contributors**. OpenAI ChatGPT assisted the local definitions,
proof implementation, and source audit.

Canonical source:
[CompleteWeilCircuitComparison.lean](../../../../../GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/CompleteWeilCircuitComparison.lean).
The complete individual-declaration provenance record is
[adjacent to that source](../../../../../GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/CompleteWeilCircuitComparison.md).

Paper: Alain Connes and Caterina Consani, *Weil positivity and Trace formula,
the archimedean place*, edition dated 4 July 2021,
[equations (1)--(3)](https://alainconnes.org/wp-content/uploads/Selecta.pdf).
The independently restricted Theorem 1 is not asserted as a theorem formalized
by this addition. A separate digest of that external PDF was not recorded in
this formalization; the exact project packet digest is in the adjacent record.

The precise correspondence is to the **definitions and conditional analytic
interface** in namespace `GRWTSK.NumberTheory.CompleteWeilCircuitComparison`:
`Test`, `additiveConvolution`, `involution`, `autocorrelation`, `transform`,
`spectralTerm`, `primePowerWeight`, `primePowerTerm`, `polePair`,
`archimedeanKernel`, `explicitFormula`, `WeilAnalyticInput`, and `HWeil`.
The multiplicative conventions are expressed in additive logarithmic coordinates
with the positive exponential transform. All prime powers, poles, multiplicities,
and signed archimedean terms are retained.

This record does not claim a completed Lean proof of the paper's full explicit
formula. Summability, integrability, transform identities, and the spectral/formula
identification remain required fields of an unconstructed input record. The
proved support, short-window assembly, numerical coefficient, and finite-readout
statements are local consequences with their own project-source provenance.
The entire-completion lemmas adapt existing Mathlib results at the exact pin
given in the adjacent record; that reuse is not a new proof of the paper.

The mathematical consumer is a source-specific circuit comparison program.
No publication correspondence here supplies a polynomial circuit converter,
additional L-function positivity, or a proof of `H_Weil -> P=BQP`.

Exact-source compilation, axiom-audit, and kernel-replay evidence is recorded
beside the maintained source and in
[grwtsk/math#1866](https://github.com/grwtsk/math/issues/1866). Publication or this
source link alone is not independent analytical acceptance.
