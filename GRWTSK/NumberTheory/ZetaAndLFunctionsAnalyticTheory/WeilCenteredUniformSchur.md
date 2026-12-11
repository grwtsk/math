# A fixed negative allowance in the centered Weil form

grwtsk contributors

The arithmetic question is whether a single finite constant bounds the loss in a cofinal sequence of corrected Schur matrices. For a test supported on a given interval, the retained coefficients have squared physical mass bounded by the mass of the test. Thus a certificate of the form
\[
J-\eta G-\delta^{-1}D+MG\succeq0
\]
bounds the signed arithmetic form below by \(-M\|f\|_2^2\). Here \(G\) is the Gram matrix for physical mass, \(D\) bounds the squared residual, \(\delta>0\) is the complementary floor and \(\eta\) pays for the observed matrix error. The same coefficient vector must be used in all comparisons. A positive finite compression on its own gives no control of the off-diagonal block. For instance the matrix with diagonal entries zero and one and both off-diagonal entries one has Schur complement minus one.

## Arithmetic and Fourier return

The native conclusion called `WeilCenteredArithmetic.Positive` means \(Q(f)\ge0\) on smooth compact complex tests. For the theta argument, the exponential sum \(\Phi\) is formed from \(p(y)=(4\pi^2y^4-6\pi y^2)e^{-\pi y^2}\) by \(\Phi(x)=e^{x/2}\sum_{n\ge1}p(ne^x)\). Poisson summation gives the reflection law. The mixed radical identity for the arithmetic theta map is the external result that lets finite sums of translates be subtracted without changing the exact form. A cutoff of one such finite sum is taken before the limit in the approximating sums. For \(b>1/2\) the gamma part is continuous in the derivative and mass norms and the two poles are continuous in the exponentially weighted mass norm. The bound \(|h_f(u)|\le e^{-b|u|}\|e^{b|x|}f\|_2^2\) makes the prime series continuous in that norm as well. These estimates explain which cutoff limits are needed.

The physical \(L^2\) span of translates of a Schwartz function with almost everywhere nonzero Fourier transform is dense. Orthogonality to all translates makes the Fourier transform of the integrable product of the two Fourier factors vanish identically. Testing its inverse transform against smooth compact functions gives uniqueness. A real-analytic transform nonzero at one point has only a null set of real zeros. None of these implications uses the location of a zeta zero. A compactly supported vector and all its sufficiently small translates are available on a strictly larger interval. If they realize the same lowest eigenvalue there, their linear independence contradicts finite multiplicity. Strict nesting and convergence of the lower spectral bottoms then give a strict local floor at a finite stage. Identification of the exact closed interval operator and its compact resolvent is an analytic step distinct from the finite-dimensional contradiction.

## Moment loss and finite band

Writing \(u_j=\alpha_j^{-2}\), \(w_j=\alpha_j^{-3}\), \(x=t^2\) and \(v=\sum w_ju_j/\sum w_j\), the Jensen defect of the one-node tail is the sum of
\[
2w_j(u_j-v)^2\frac{x}{1+xu_j}\left(\frac{x}{1+xv}\right)^2.
\]
The two index blocks \([J,2J)\) and \([3J,4J)\) are separated by \(5/(144J^2)\) in the node variable. At least one entire block is far from the mean. This supplies a positive loss in every sufficiently high frequency; time support bounds the mass that can fit in the remaining low band. The prolate trial-vector upper bound, if applied in the same physical normalization, therefore imposes \(\liminf e^{-L}\log J_L\ge2\pi/3\) on any eventually nonnegative one-tail construction. This is a necessity; larger choices of \(J\) still require an arithmetic sign estimate.

The length-\(8/5\) transfer uses cutoff 200 in the even sector and 150 in the odd sector. The finite comb uses the powers 2, 3 and 4, with \(\Lambda(4)=\log2\). Its total mass gives a high-frequency upper bound on the comb, while monotonicity of the lower gamma symbol gives a high-frequency lower bound on the gamma contribution. The transfer uses a floor for Zhu's *reduced band operator*. A floor for the exact form alone cannot be used to infer a floor for a specified smaller operator. The preprint's numerical enclosures are literature inputs.

## Lean entry points

| File | What the declarations establish |
| --- | --- |
| [WeilCenteredUniformSchur](WeilCenteredUniformSchur.lean) | `ofResidual` charges the observed error and the residual in one coordinate vector. `semibounded_of_cofinal` gives the lower bound for the native centered form. |
| [WeilThetaTranslateDensity](WeilThetaTranslateDensity.lean) | Finite sums of physical translates approximate arbitrary elements of complex Lebesgue L² whenever the Schwartz packet’s Fourier transform is nonzero almost everywhere. |
| [WeilCenteredThetaReturn](WeilCenteredThetaReturn.lean) | `positive_of_cofinal_on_schwartz_translates` gives native nonnegativity under the arithmetic and theta hypotheses. `exists_strict_window_stages` obtains positive bounded-operator floors from additional spectral data, including strict nesting, core near-minimizers and convergence of the lower bottoms. |
| [WeilLpTranslates](WeilLpTranslates.lean) and [WeilRadicalSemiboundedness](WeilRadicalSemiboundedness.lean) | Distinct translates of a bounded-supported nonzero L² class are linearly independent. Finite ground multiplicity and translated minimizers imply strict nesting. The alternative for the sequence of spectral bottoms records its required hypotheses. |
| [WeilThetaJumpForm](WeilThetaJumpForm.lean) | The polarized theta identity uses the signed continuous kernel, both shift orientations and every prime power. The statement connecting the diagonal to the native form exposes the integrability and pole change-of-variables inputs. |
| [WeilStieltjesWindowDefect](WeilStieltjesWindowDefect.lean) and [WeilStieltjesFourierWindow](WeilStieltjesFourierWindow.lean) | The exact tail variance and separated-block floor apply to the actual gamma nodes and weights. The Fourier statement integrates the defect for a supported Schwartz test. |
| [WeilSchurCutoffGrowth](WeilSchurCutoffGrowth.lean) | The necessary cutoff bound is a deduction from the trial energy upper estimate and the defect lower estimate on the same test. |
| [WeilMomentBandTransfer](WeilMomentBandTransfer.lean) | `support_eight_fifths_sector_floor` transfers the reduced-sector estimates at a specified cutoff. The physical parity/Fourier identification and the source enclosures are separate inputs. |

## Sources and scope

The local argument is the 10 December 2026 research note *Strict Weil positivity from a uniform lower bound on corrected Schur matrices*, SHA-256 `35776eb3d781e685dee5a1e349e7ab131a947c5cc3dd54f767d0c7cf4c92e7b4`. The source definitions used for the arithmetic observable are [WeilCenteredArithmetic](WeilCenteredArithmetic.lean) and [WeilCenteredWindowCriteria](WeilCenteredWindowCriteria.lean). The base for source comparison was `c8a1c26c693c241d6ffa872a814f434e0a83dd9a`. For exact source verification and remaining hypotheses see [issue 1864](https://github.com/grwtsk/math/issues/1864).

- Connes and Kastoris, *On eigenvalues of the Weil quadratic form*, v1, equations (4), (10)–(13), §2.4 and Theorem 9.2. The radical identity and prolate upper estimate are distinct inputs. [Paper](https://arxiv.org/html/2612.11934v1)
- Zhu, *Weil positivity in compact windows*, v2, Lemma 3.1, §§5.3–5.4 and §6.2. The transfer uses the two reported reduced-sector floors and the signed odd pole. [Paper](https://arxiv.org/html/2608.24827v2)
- Davidson, *The irrationality of ζ(5) and finite windows of odd zeta values*, v1, §2.1. The point of contact is the positive-moment method. The weights and nodes above come from the gamma multiplier of this Weil form. [Paper](https://arxiv.org/html/2612.06858v1)

No declaration provides the uniform negative allowance from ordinary-prime estimates. The formal results preserve that hypothesis. Verification of a conditional declaration checks its implication, without supplying its analytic or numerical premises.
