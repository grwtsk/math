# `eventually_log_cutoff`

grwtsk contributors

**Declaration** — [`GRWTSK.NumberTheory.WeilSchurCutoffGrowth.eventually_log_cutoff`](../WeilSchurCutoffGrowth.lean)

**Source** — [Alain Connes and Dimitris Kastoris, *On eigenvalues of the Weil quadratic form*, v1](https://arxiv.org/html/2612.11934v1), §2.4 and Theorem 9.2.

Local necessary condition for an eventually nonnegative one-node lower operator. The analytic upper bound is for a normalized trial vector with logarithmic support length L = 2 log λ. The theorem takes the upper bound and a lower bound for the moment defect on the same vector as scalar premises. It proves that every exponent κ < 2π/3 eventually satisfies log J ≥ κ exp L. The paper’s prolate construction and its asymptotic estimates are external inputs. The conclusion gives no sufficient cutoff for positivity.

Compared against grwtsk/math revision `c8a1c26c693c241d6ffa872a814f434e0a83dd9a` and the local research note with SHA-256 `35776eb3d781e685dee5a1e349e7ab131a947c5cc3dd54f767d0c7cf4c92e7b4`. The paper is identified by its arXiv version. Verification of the local declaration at the publication revision is recorded in [issue 1864](https://github.com/grwtsk/math/issues/1864).
