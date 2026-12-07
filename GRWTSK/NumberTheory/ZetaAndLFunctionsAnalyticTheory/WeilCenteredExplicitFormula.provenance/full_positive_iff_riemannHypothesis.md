# The full compact C² criterion

Declaration `GRWTSK.NumberTheory.WeilQuadraticForm.CenteredExplicitFormula.full_positive_iff_riemannHypothesis`. [Canonical Lean source](../WeilCenteredExplicitFormula.lean)

Martone §11, (11.1), uses external RH to infer global positivity. This formalization supplies the implication with RH as a hypothesis and adds the converse through the native compact smooth criterion. The output is the original Mathlib statement. No inference uses a finite matrix certificate as a universal bound.

Under RH the reflected zero equals the original point, so each real summand is a nonnegative analytic multiplicity times a squared norm. Sum the real parts using absolute convergence. Conversely compact C² positivity includes every smooth compact test. The diagonal comparison transfers this to the native form. Its proved criterion detects any off-line zero by a smooth compact real odd witness. Both directions concern the same zeta divisor. Applying the equivalence alone supplies no all-test positivity proof.

## Source and verification

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, supplied edition of December 5, 2026, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. The cited equation and domain above identify the manuscript observation. The formal dependencies include Anthropic’s `EF.paperFT_weilTest` and `WeilEF.EF_lit_zetaZeroConfig` at revision `16a5ce41304fcdaea4e0be7c132e1c361dc26da5`, with source blobs `11119489556113fd419d7b6fb45ccbaa2e493e2a` and `75a3ef8d5ea39205412e007bc80b22ba17993e04`, respectively. [Convolution identity](https://github.com/anthropics/formal-math/blob/16a5ce41304fcdaea4e0be7c132e1c361dc26da5/zeta23/Zeta23/ExplicitFormula.lean#L189) · [Concrete explicit formula](https://github.com/anthropics/formal-math/blob/16a5ce41304fcdaea4e0be7c132e1c361dc26da5/zeta23/Zeta23/WeilEF/Main.lean#L270)

Lean source SHA-256 `105320275411c85df4e9a3e561503db3d62f5cf7f41aa5f39580bcbcd7e1cc0d`. Elaboration and module-level kernel check passed. The transitive axiom query for this declaration returned `propext`, `Classical.choice` and `Quot.sound`. Independent full-dependency replay and independent analytic review are `NOT_RUN`. [Isolated build and proof-only changes](../../../../docs/adaptations/environments/anthropic-math/zeta23-centered/README.md)
