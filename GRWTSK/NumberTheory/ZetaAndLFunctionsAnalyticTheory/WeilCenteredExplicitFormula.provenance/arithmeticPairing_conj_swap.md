# Hermitian symmetry before RH

Declaration `GRWTSK.NumberTheory.WeilQuadraticForm.CenteredExplicitFormula.arithmeticPairing_conj_swap`. [Canonical Lean source](../WeilCenteredExplicitFormula.lean)

Martone §1, after (1.2), gives the reality of the diagonal by reflection. This local consequence proves the conjugate-swap law for compact complex C² inputs. Its consumer is the compatibility of opposite slot conventions.

The reflection ρ↦1−conj ρ permutes the divisor, fixes multiplicities, and squares to the identity. Conjugating the swapped summand at the reflected point recovers the original summand. Reindex the entire convergent sum. The argument still applies when the orbit has two distinct points. The reality of every individual summand off-line would be a stronger and generally false assertion.

## Source and verification

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, supplied edition of December 5, 2026, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. The cited equation and domain above identify the manuscript observation. The formal dependencies include Anthropic’s `EF.paperFT_weilTest` and `WeilEF.EF_lit_zetaZeroConfig` at revision `16a5ce41304fcdaea4e0be7c132e1c361dc26da5`, with source blobs `11119489556113fd419d7b6fb45ccbaa2e493e2a` and `75a3ef8d5ea39205412e007bc80b22ba17993e04`, respectively. [Convolution identity](https://github.com/anthropics/formal-math/blob/16a5ce41304fcdaea4e0be7c132e1c361dc26da5/zeta23/Zeta23/ExplicitFormula.lean#L189) · [Concrete explicit formula](https://github.com/anthropics/formal-math/blob/16a5ce41304fcdaea4e0be7c132e1c361dc26da5/zeta23/Zeta23/WeilEF/Main.lean#L270)

Lean source SHA-256 `105320275411c85df4e9a3e561503db3d62f5cf7f41aa5f39580bcbcd7e1cc0d`. Elaboration and module-level kernel check passed. The transitive axiom query for this declaration returned `propext`, `Classical.choice` and `Quot.sound`. Independent full-dependency replay and independent analytic review are `NOT_RUN`. [Isolated build and proof-only changes](../../../../docs/adaptations/environments/anthropic-math/zeta23-centered/README.md)
