# The native log-lag and Fourier diagonals agree

Declaration `GRWTSK.NumberTheory.WeilQuadraticForm.CenteredExplicitFormula.arithmeticPairing_self_eq_form`. [Canonical Lean source](../WeilCenteredExplicitFormula.lean)

Martone (1.2)–(2.1) identifies the complex zero sum with the complete signed arithmetic form for smooth compact tests. This formal comparison identifies the Fourier literature prescription with the repository’s physical conductor-one form as a complex equality. It does not require RH.

At conductor one the continued L-function equals Riemann zeta. The resulting bijection on open-strip zeros fixes the underlying complex point, and both natural multiplicities are its analytic order. Reindex form_hasSum under this bijection. Its summand and the centered literature summand are exactly the same reflected product. Uniqueness of an unordered sum identifies the values. A carrier that counts repeated zeros only once would fail this comparison.

## Source and verification

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, supplied edition of December 5, 2026, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. The cited equation and domain above identify the manuscript observation. The formal dependencies include Anthropic’s `EF.paperFT_weilTest` and `WeilEF.EF_lit_zetaZeroConfig` at revision `16a5ce41304fcdaea4e0be7c132e1c361dc26da5`, with source blobs `11119489556113fd419d7b6fb45ccbaa2e493e2a` and `75a3ef8d5ea39205412e007bc80b22ba17993e04`, respectively. [Convolution identity](https://github.com/anthropics/formal-math/blob/16a5ce41304fcdaea4e0be7c132e1c361dc26da5/zeta23/Zeta23/ExplicitFormula.lean#L189) · [Concrete explicit formula](https://github.com/anthropics/formal-math/blob/16a5ce41304fcdaea4e0be7c132e1c361dc26da5/zeta23/Zeta23/WeilEF/Main.lean#L270)

Lean source SHA-256 `105320275411c85df4e9a3e561503db3d62f5cf7f41aa5f39580bcbcd7e1cc0d`. Elaboration and module-level kernel check passed. The transitive axiom query for this declaration returned `propext`, `Classical.choice` and `Quot.sound`. Independent full-dependency replay and independent analytic review are `NOT_RUN`. [Isolated build and proof-only changes](../../../../docs/adaptations/environments/anthropic-math/zeta23-centered/README.md)
