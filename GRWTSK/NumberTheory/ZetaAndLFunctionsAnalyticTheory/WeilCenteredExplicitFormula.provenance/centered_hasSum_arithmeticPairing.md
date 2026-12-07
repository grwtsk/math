# The centered mixed explicit formula

Declaration `GRWTSK.NumberTheory.WeilQuadraticForm.CenteredExplicitFormula.centered_hasSum_arithmeticPairing`. [Canonical Lean source](../WeilCenteredExplicitFormula.lean)

Martone §1, (1.1)–(1.3) gives the diagonal. This local polarized version uses two different compact complex C² tests and outputs a complex unordered sum with the true multiplicities. The Zeta23 arithmetic term uses both poles, all weighted prime powers, and the gamma bracket.

Apply the explicit formula to the convolution of the first test with the reflected conjugate of the second. Its angular transform factors as the transform of the first test at z times the conjugate of the second transform at the conjugate of z. Substituting z=(ρ−1/2)/i gives the centered exponent. The conjugate angular parameter corresponds to 1−conj ρ. The upstream summability statement gives the unordered sum. Off-line the two evaluation points differ. Replacing their product by a norm square changes the expression.

## Source and verification

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, supplied edition of December 5, 2026, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. The cited equation and domain above identify the manuscript observation. The formal dependencies include Anthropic’s `EF.paperFT_weilTest` and `WeilEF.EF_lit_zetaZeroConfig` at revision `16a5ce41304fcdaea4e0be7c132e1c361dc26da5`, with source blobs `11119489556113fd419d7b6fb45ccbaa2e493e2a` and `75a3ef8d5ea39205412e007bc80b22ba17993e04`, respectively. [Convolution identity](https://github.com/anthropics/formal-math/blob/16a5ce41304fcdaea4e0be7c132e1c361dc26da5/zeta23/Zeta23/ExplicitFormula.lean#L189) · [Concrete explicit formula](https://github.com/anthropics/formal-math/blob/16a5ce41304fcdaea4e0be7c132e1c361dc26da5/zeta23/Zeta23/WeilEF/Main.lean#L270)

Lean source SHA-256 `105320275411c85df4e9a3e561503db3d62f5cf7f41aa5f39580bcbcd7e1cc0d`. Elaboration and module-level kernel check passed. The transitive axiom query for this declaration returned `propext`, `Classical.choice` and `Quot.sound`. Independent full-dependency replay and independent analytic review are `NOT_RUN`. [Isolated build and proof-only changes](../../../../docs/adaptations/environments/anthropic-math/zeta23-centered/README.md)
