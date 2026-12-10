# Weighted phase certificates for the original shift-two source

Local attribution: grwtsk contributors.

## Scope, sources and mathematical consumer

The consumer is the original arithmetic obligation

\[
\mathcal R(X;M,N)\ll X^2/(\log X)^{10}
\]

with the actual truncated Mangoldt weights, divisor-one centering, growing coefficients, CRT restrictions, and clipped radial window retained. The adjacent Lean file proves finite normalization and cancellation-transfer lemmas. It does **not** assert the arithmetic estimate, a circuit encoding of that source, a certificate producer, or a uniform contraction schedule.

The arithmetic definitions are those of `ShiftTwoRadialSource.lean` and `ShiftTwoCofactorCollisions.lean` at [da153571426c6e32a82964da26bcdc0a5cf515c6](https://github.com/grwtsk/math/commit/da153571426c6e32a82964da26bcdc0a5cf515c6). The quantum comparison is to `QuantumPathCompiler.lean`, `PhaseChannels.lean`, `PhaseChannelCertificates.lean`, and `PhaseChannelContraction.md` at [bc32977584864b4fe12d752b08459fd77169331d](https://github.com/grwtsk/math/commit/bc32977584864b4fe12d752b08459fd77169331d), coordinated in [issue 1877](https://github.com/grwtsk/math/issues/1877). Its original four blobs are respectively `02ae187297fafbe98d42443af00f63f1f0752c64`, `f4fb3d4a83a764f35164f8fb37952716ed78908b`, `a71fbe848416f77d093f1ada1737c67b24b3daeb`, and `6c4695e89c0f554318ea40eea132cab417ac6cfa`.

This is a local mathematical continuation and comparison, not an adaptation of an external paper. The finite arguments below are complete. The missing uniform arithmetic input is stated explicitly. The adjacent module imports Mathlib only; checking it does not check the quantum compiler or supply circuit semantics. No independent human review, novelty claim, or proof of the twin prime conjecture is asserted.

## 1. The exact source, total variation and normalization

For every actual port \(p=(m,n,d,u)\), put

\[
f_p=b_{m,n}a_h(d)\mu(u),\qquad
b_{m,n}=\beta_V(n)w_X(mn),\qquad
a_h(d)=q_h(d)-W_h1_{d=1}.
\]

The port set contains the original arithmetic mask, \(du=mn+2\), the divisor cutoff, squarefreeness and coprimality restrictions. Let \(\mathcal P_m\) be its row fibers, and retain the ordered pairs satisfying \(n_p\ne n_q\) and \(u_p\ne u_q\). Write

\[
\mathcal R=M\sum_m\sum_{p,q\in\mathcal P_m}
1_{n_p\ne n_q,\ u_p\ne u_q}f_pf_q,
\]

\[
T=M\sum_m\sum_{p,q\in\mathcal P_m}
1_{n_p\ne n_q,\ u_p\ne u_q}|f_pf_q|,
\quad A_m=\sum_{p\in\mathcal P_m}|f_p|,
\quad B=M\sum_m A_m^2.
\]

For \(M\ge0\), the triangle inequality and expansion of the square give

\[
|\mathcal R|\le T\le B.
\]

These are `signedPairs_abs_le_variation` and `variation_le_rowEnvelope`. Their arbitrary Boolean `keep` parameter can be the literal distinct-column/distinct-cofactor test. The weights include **all** signs, including any sign of the exceptional centered coefficient \(a_h(1)\). A zero Möbius value contributes zero; it is not replaced by a unit phase.

If \(T=0\), then \(\mathcal R=0\), as proved by `zero_variation_forces_zero`. When a normalizer is positive, either the exact variation \(T\), the row envelope \(B\), or a certified positive upper bound can be used. They are different objects from \(H_{44}\), which already contains the cancellation being sought.

### The available coarse bound

Under the original coefficient and divisor-moment estimates, \(B\ll X^2L^{11}\), where \(L=\log X\). Here is an explicit proof of the exponent. Suppose uniformly that

\[
|b_{m,n}|\le C_bL,\quad |a_h(d)|\le C_aL\ (d>1),
\quad |a_h(1)|\le C_0L^2.
\]

For each original column, its absolute port mass is at most

\[
\sum_{p:\,(m_p,n_p)=(m,n)}|f_p|
\le C_bL\bigl(C_aL\tau(mn+2)+C_0L^2\bigr).
\]

There are \(O(N)\) columns in a row. Row Cauchy–Schwarz, followed by \((a+b)^2\le2a^2+2b^2\), gives

\[
B\ll MN\left(L^4\sum_{(m,n)\in\mathcal I^+}\tau(mn+2)^2
                   +L^6|\mathcal I^+|\right).
\]

Using \(MN\asymp X\), \(\sum\tau(mn+2)^2\ll XL^7\), \(|\mathcal I^+|\ll X\), and \(L\ge1\), the result is \(B\ll X^2L^{11}\). This is a positive majorant using the same uniform source bounds as the collision reduction. It contains no assumed cancellation. Its complete specialization to every intended progression family is still subject to those original source-bound suppliers.

## 2. A concrete quantum readout, and what it does not prove

Set \(S_m=\sum_{p\in\mathcal P_m}f_p\) and \(E=M\sum_m S_m^2=H_{44}\). For \(B>0\), discard rows with \(A_m=0\). On each remaining row, a finite unitary state preparation can satisfy

\[
U_m|0\rangle=\sum_{p\in\mathcal P_m}
\sqrt{|f_p|/A_m}\,|p\rangle.
\]

Let the diagonal sign operator be \(D_m|p\rangle=\operatorname{sgn}(f_p)|p\rangle\), choosing either unit sign for a zero-weight port. Then

\[
\langle0|U_m^*D_mU_m|0\rangle=S_m/A_m.
\]

Prepare a row register with probabilities \(A_m^2/\sum_jA_j^2\), apply these three operations controlled by the row, and accept when the port register returns to zero. Orthogonality of the retained row labels yields exactly

\[
\boxed{p_E=\frac{\sum_mS_m^2}{\sum_mA_m^2}=\frac{H_{44}}B.}
\]

The state preparation uses absolute weights; it does not presuppose the signed row sums. This is a valid ideal finite-dimensional readout construction. A simulated real matrix can implement it, for example using a Householder completion of each prepared state. It is not yet a translation to the repository's finite H/T/CNOT emitter. That translation needs certified approximation of the actual real amplitudes, reversible arithmetic and masks, controlled preparation/unpreparation, endpoint correspondence, and resource and precision bounds. Logarithms and exponentials in the source have no exact representation supplied by the current finite cyclotomic gate language.

An alternative signed readout chooses a retained ordered pair with probability proportional to \(|f_pf_q|\) and accepts exactly positive pair signs. Its probability is

\[
p_R=\tfrac12(1+\mathcal R/T).
\]

More generally \(\tfrac12(1+\mathcal R/B)\in[0,1]\) for any positive \(B\ge|\mathcal R|\), as `signedProbability_unit` proves. A positive energy readout must be near **zero**; this signed-bias readout must be near **one half**. They are not interchangeable acceptance thresholds.

## 3. The exact precision and value obligations

Suppose a certificate for a positive normalizer gives

\[
|\mathcal R/B-c|\le\varepsilon.
\]

Then

\[
|\mathcal R|\le B(|c|+\varepsilon).
\]

With \(B\le C X^2L^{11}\), the sufficient uniform condition

\[
\boxed{|c|+\varepsilon\le K L^{-21}}
\]

implies \(|\mathcal R|\le CKX^2/L^{10}\). This is `log_precision_transfer`, including the exact subtraction of logarithmic exponents. Both the center and its radius need control. An exact certificate with radius zero and a large center does not establish cancellation.

For the positive energy readout, if \(|p_E-\widehat p|\le\delta\), the sufficient condition is instead

\[
\boxed{\widehat p+\delta\le K L^{-21}.}
\]

Then \(H_{44}\le CKX^2/L^{10}\), by `energy_log_precision_transfer`. A smaller actual normalizer gives the sharper instance-dependent required scale \(X^2/(BL^{10})\); \(L^{-21}\) is sufficient using the coarse uniform bound, not an assertion that every instance needs exactly that precision.

Write the actual collision sum as \(C_{\mathrm{col}}=\mathcal D_{\mathrm{cof}}+\mathcal D_n\), so \(\mathcal R=H_{44}-C_{\mathrm{col}}\). The same readout certificate gives

\[
\boxed{|\mathcal R-(B\widehat p-C_{\mathrm{col}})|\le B\delta.}
\]

This is `energy_readout_remainder_error`. Approximation of the collision term adds its own absolute error. If the encoded source differs from the original source by at most \(\Delta\), then the original remainder is bounded by

\[
|\mathcal R|\le\Delta+B(|c|+\varepsilon),
\]

as `certificate_with_encoding_error` states. One sufficient way to establish \(\Delta\) is to sum the absolute discrepancies of the actual signed pair weights, including discrepancies at mask boundaries. Rounded weights cannot silently replace exact logarithmic, exponential or centered weights.

More concretely, keep the original ports and pair mask fixed, replace \(f_p\) by certified approximations \(\widetilde f_p\), and write

\[
e_m=\sum_{p\in\mathcal P_m}|f_p-\widetilde f_p|,
\qquad A_m=\sum_{p\in\mathcal P_m}|f_p|.
\]

Expanding \(\widetilde f_p\widetilde f_q=(f_p+\eta_p)(f_q+\eta_q)\) and taking absolute values, with the retained mask bounded by one, proves

\[
\boxed{|\mathcal R(f)-\mathcal R(\widetilde f)|
\le M\sum_m(2A_me_m+e_m^2).}
\]

The same bound applies to \(|H_{44}(f)-H_{44}(\widetilde f)|\). If \(\eta^2=M\sum_me_m^2\), row Cauchy–Schwarz gives the convenient upper bound \(2\sqrt B\,\eta+\eta^2\). Under \(B\ll X^2L^{11}\), the sufficient condition \(\eta\ll X L^{-31/2}\) puts this error within \(O(X^2/L^{10})\). Alternatively, a uniform relative error \(|f_p-\widetilde f_p|\le\delta|f_p|\) gives \((2\delta+\delta^2)B\). These are concrete precision suppliers; the statements do not assume they hold for a particular circuit or floating-point implementation. A common ambient zero extension also accommodates changed supports, provided the resulting missing or extra weights are included in the discrepancy.

For the signed-bias readout, \(|p_R-\widehat p|\le\delta\) gives

\[
|\mathcal R|\le B\bigl(|2\widehat p-1|+2\delta\bigr),
\]

as `probability_certificate_transfer` proves. In contrast, the compiler companion's normalized radius \(1/32\) serves a fixed \(1/3\) versus \(2/3\) promise. Multiplying that radius by a possible \(X^2L^{11}\) arithmetic normalizer does not yield an \(X^2/L^{10}\) error. Improving precision may be a reasonable algorithmic goal; it does not itself prove that the computed center is small.

## 4. A valid route from weighted near-symmetry to cancellation

Let \(\Omega\) be a finite ambient carrier containing every original ordered pair and any padding. Define \(F(\omega)\) to be the original signed summand, with value zero outside the exact arithmetic mask. Every original progression, coprimality condition, radial cutoff and the distinctness tests are retained in this zero extension. For any permutation \(\sigma\) of \(\Omega\), reindexing gives

\[
2\sum_{\omega}F(\omega)
=\sum_{\omega}\bigl(F(\omega)+F(\sigma\omega)\bigr).
\]

Consequently,

\[
\boxed{\left|\sum_\omega F(\omega)\right|
\le\frac12\sum_\omega|F(\omega)+F(\sigma\omega)|.}
\]

These are `permutation_defect_identity` and `permutation_defect_bound`. The map need not be an involution. In particular a genuinely constructed arithmetic permutation whose total defect is \(O(X^2/L^{10})\) would prove the target. This is a sufficient source-preserving route, not a claim that such a permutation has been constructed.

If \(F=a s\), \(|s|\le1\), and \(s(\sigma\omega)=-s(\omega)\), then the stronger exact identity and bound are

\[
2\sum a s=\sum\bigl(a-a\circ\sigma\bigr)s,
\qquad
\left|\sum a s\right|\le\frac12\sum|a-a\circ\sigma|.
\]

These are `weighted_phase_reversal_identity` and `weighted_phase_reversal_bound`. The amplitude can include the mask. Exact amplitude invariance proves zero by `weighted_phase_cancellation`. When \(a\) is the actual nonnegative magnitude, this condition means both preservation of nonzero support and equality of the actual magnitudes. Reversing an abstract Möbius phase does not supply either condition.

Two hostile controls are formally computed. The phases \((1,-1)\) sum to zero, but amplitudes \((2,1)\) give weighted sum one. A mask retaining only the first of the same two phases also gives sum one. The controls demonstrate invalid phase-only inference; they are not counterexamples to the intended asymptotic arithmetic conjecture.

The obvious port exchange \((p,q)\mapsto(q,p)\) is not sign-reversing: \(f_pf_q=f_qf_p\). Conjugating a real paired-path weight likewise does not cancel it. Any usable permutation must do more than exchange the ordered witnesses.

## 5. Why the current quadratic radical rules do not automatically apply

The compiler's `gauss_energy_on_radical` consumes the source-linked polarization equation

\[
f(x+z)\overline{f(x)}=f(z)\overline{f(0)}\chi(x,z).
\]

Assume \(\chi(x,0)=1\), as for the intended polarization bicharacter. Setting \(z=0\) forces \(|f(x)|^2=|f(0)|^2\) for every \(x\). This consequence is `polarization_forces_constant_amplitude`. Thus the interface is appropriate to a unit-modulus quadratic phase, while an actual nonuniform weighted or zero-padded arithmetic source needs an additional decomposition or encoding theorem. Merely naming its signs a phase does not verify the polarization premise.

Even the unweighted Möbius phase is not automatically a quadratic function of natural binary coordinates. In one actual factorization pattern, take \(m=3\), \(d=1\), and \(n=17+2j\), \(0\le j<8\). The cofactors \(u=53+6j\) are

| \(u\) | 53 | 59 | 65 | 71 | 77 | 83 | 89 | 95 |
|---|---|---|---|---|---|---|---|---|
| \(\mu(u)\) | -1 | -1 | +1 | -1 | +1 | -1 | -1 | +1 |

The composites are \(65=5\cdot13\), \(77=7\cdot11\), and \(95=5\cdot19\); the other five numbers are prime. With \(j=4x+2y+z\), the lifted sign phase \(q=0\) for \(+1\), \(q=2\) for \(-1\), has third mixed difference \(-6=2\pmod4\). Every polynomial of total degree at most two has zero third mixed difference. So the direct binary sign table is not quadratic modulo four. This does not rule out a larger H/T encoding with ancillas and additional channels. It identifies a missing transformation and its width and channel-count costs.

The support is also not automatically a binary affine space. CRT divisibility, integer intervals, squarefreeness and the radial window are predicates on the original integers. Padding their index set to a power of two preserves the sum only with zero weights outside it; it does not establish translation invariance or the quadratic character laws.

## 6. Exact comparison to the compiler and remaining quantifiers

At the pinned compiler revision:

- `count_from_functional_execution` assumes `WellFormed`; the whole-circuit freshness and amplitude semantics are separate obligations.
- `paired_sum_difference` and `sum_channels` preserve the original finite weighted sum exactly. Neither assertion bounds it.
- `sum_sign_cancel` and `common_witness_zero` require a sign-reversing identity for the entire source function.
- `gauss_energy_on_radical` takes actual phase/character correspondence hypotheses. The needed arithmetic suppliers are not in the file.
- `Certificate w s` stores an interval around the actual sum. `unresolvedCell` requires the bound; `refineCell` requires every discarded original weight to be zero; `mergeCells` requires disjoint cells.
- `normalized_to_raw` multiplies the normalized radius by the actual normalizer. `promise_separation` applies to fixed decision promises.
- The source companion leaves concrete elimination, circuit correspondence, resource bounds, and a uniform efficient contraction schedule open. Its hostile family has exponentially many nonzero channels, so eliminating zero channels alone does not prove a small schedule.

The statements above describe the original compiler pin. Concurrent [f322911e08944e62429083a0710f7da0c32aabb0](https://github.com/grwtsk/math/commit/f322911e08944e62429083a0710f7da0c32aabb0) adds emitter accounting, elimination and Fourier source candidates, with native verification recorded as NOT_RUN. Concurrent [2d9323980232b79c435ca62c346cead0cd87f744](https://github.com/grwtsk/math/commit/2d9323980232b79c435ca62c346cead0cd87f744) adds a circuit/Galois bridge for the original circuit and validity predicate, with its own reported strict elaboration, targeted kernel replay and axiom audit. That bridge constructs actual circuit probabilities and proves their bounds; emitted-count equality and the weighted arithmetic source bridge are still separate. This continuation inspected those interfaces and preserves them, but does not include their modules in its 52-theorem native audit.

No complexity theorem is needed merely to state the arithmetic bound; a sound analytic proof could be computationally expensive. But even an ideal exact finite compiler evaluates a particular value. It does not turn that value into an asymptotic upper bound. The mathematical obligation is to construct a source-correct certificate or a weighted-defect argument with constants \(C,X_0\) independent of \(X,M,N\) and of the allowed growing CRT coefficients, valid for every intended block with \(X\ge X_0\). The argument must cover short and singleton CRT fibers through the aggregate, not presume cancellation in each fiber.

A finite simulation and a narrow verified transfer theorem are useful evidence about representation and error accounting. They do not establish this final uniform positive-energy or signed-remainder estimate. No implication from RH, Kakeya, abc, Mordell, knot representations, or Mandelbrot orbit coding to the missing source-linked cancellation appears in these pinned compiler declarations.

## 7. An exact cofactor Fourier consequence

This is an analytical consequence for the original finite ports, not an additional Lean-checked declaration. It compares directly with `energy_le_zero`, `remaining_energy_bound`, and `spike_comparison_floor` in the concurrent [BinarySignatureFourier.lean](../../ComputerScience/AlgorithmsInComputerScience/QuantumReconstruction/BinarySignatureFourier.lean), blob `87b5ebc17da5fae30f577a0b5ff05bd55e5788a8`. It retains the source weights and restrictions without assuming a circuit realization.

Choose an injection \(\ell\) from the finite set of actual cofactors to \(G=\mathbb F_2^s\). Define real channels using every original same-row port pair:

\[
C_e=M\sum_m\sum_{\substack{p,q\in\mathcal P_m\\\ell(u_p)+\ell(u_q)=e}}f_pf_q.
\]

Then \(C_0=\mathcal D_{\rm cof}\) by injectivity and \(\sum_eC_e=H_{44}\) by the exact partition. For the usual characters \(\chi_t(e)=(-1)^{t\cdot e}\), their unnormalized Fourier transform is

\[
F_t=\sum_e\chi_t(e)C_e
=M\sum_m\left(\sum_{p\in\mathcal P_m}\chi_t(\ell(u_p))f_p\right)^2.
\]

The definition of \(B=M\sum_m(\sum_p|f_p|)^2\) gives \(0\le F_t\le B\) for every \(t\), by the triangle inequality on each original row. Thus \(F_t^2\le BF_t\). Character orthogonality and Parseval give

\[
|G|^{-1}\sum_tF_t=C_0,\qquad
|G|^{-1}\sum_tF_t^2=\sum_eC_e^2.
\]

Consequently

\[
\boxed{\sum_eC_e^2\le B\mathcal D_{\rm cof}},\qquad
\sum_{e\ne0}C_e^2\le\mathcal D_{\rm cof}(B-\mathcal D_{\rm cof}).
\]

This also shows \(0\le\mathcal D_{\rm cof}\le B\), directly evident from grouping by cofactors. Let \(U\subseteq G\setminus\{0\}\) contain every nonzero supported channel and put \(Q=|U|\). Using the exact original collision identity \(H_{44}=\mathcal R+\mathcal D_{\rm cof}+\mathcal D_n\), Cauchy-Schwarz proves

\[
\boxed{|\mathcal R+\mathcal D_n|
\le\sqrt{Q\mathcal D_{\rm cof}(B-\mathcal D_{\rm cof})}.}
\]

Here \(\mathcal D_n\) is the signed same-column, distinct-cofactor contribution; it need not be nonnegative. If \(B=0\), every weight, channel and remainder vanishes. If \(U\) is empty, the nonzero-channel sum vanishes and the displayed inequality still holds. The safe inventory is \(U=G\setminus\{0\}\); a smaller support or unresolved set requires its actual zero certificates or subtraction of the known signed channels. Original masks, growing coefficients, real weights and CRT restrictions are preserved inside every \(f_p\).

For Equation (38), this route would suffice if one could prove uniformly

\[
Q\mathcal D_{\rm cof}(B-\mathcal D_{\rm cof})\ll X^4/L^{20},
\]

because the same-column contribution already belongs to the negligible collision error in the original asymptotic ranges. This new uniform bound has not been proved. Inserting the available estimates \(\mathcal D_{\rm cof}\ll X(M+D)L^7\) and \(B\ll X^2L^{11}\) would require the sufficient condition \(Q(M+D)\ll X/L^{38}\), which the finite construction does not provide.

For \(B>0\), the normalized channels \(W_e=C_e/B\) have a probability spectrum by the row triangle inequality just proved. Their readout is \(\widehat W(0)=\sum_eW_e=H_{44}/B\), while the energy bound is \(\sum_eW_e^2\le W_0\). These quantities cannot be identified. On \(G=\mathbb F_2^s\), the exact family \(W_e=2^{-s}\) has Fourier transform \(1_{t=0}\), energy \(2^{-s}\), and readout one. Therefore a general comparison \((\sum_eW_e)^2\le K\sum_eW_e^2\) requires \(K\ge2^s\). The uniform growing-signature factor cannot simply be dropped.

More generally, after a complete partition and exact evaluation of known cells, write \(c\) for their normalized signed sum, \(q\) for the number of unresolved cells, and \(\tau\) for the certified residual squared energy. The remaining sum has absolute value at most \(\sqrt{q\tau}\). With \(B\ll X^2L^{11}\), the sufficient positive-energy endpoint is \(c+\sqrt{q\tau}\ll L^{-21}\), including any encoding error. A separately controlled center and \(q\tau\ll L^{-42}\) would suffice. The spectral identity supplies neither of those uniform arithmetic inputs. Applying probability positivity directly to the distinct-only remainder would also be invalid in general: \(\mathcal R\) can be negative. The construction above uses the full Gram energy and restores the actual collisions.

## Verification record

The adjacent module was checked separately from the compiler with pinned Lean 4.34.1 and the existing Mathlib dependency at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Its 18 public theorem declarations passed strict warning-as-error elaboration at source SHA256 `9f87c861c2c88ba34827d028bc045dc533f1d8f54182d1a218645f27249a8109`, Git blob `962519d0ded097c4a83dd89cbc20a44bd7625826`. The coordinating exact-type/transitive-axiom audit passed for all 52 targeted theorems (these 18 plus 34 compiler/channel declarations), with only `propext`, `Classical.choice`, and `Quot.sound`, no omitted theorem and no unexpected axiom. Its output SHA-256 is `5f1165b1ced5df9d8a61155c6c294221b1452bc1bcf64b46b8a5e87d778824b9`. A separate fresh replay over the full imported closure was attempted and intentionally interrupted after approximately thirty minutes without completion (observed session exit 130); its status is **INCONCLUSIVE_INTERRUPTED**, not a completed kernel verification or a mathematical counterexample. The exact source-bound scope is also recorded in the linked compiler companion. No independent checker implementation or external human review is claimed. The finite mathematical statements and their proofs are as given above; the analytic state-preparation construction, rounding-error argument, binary Möbius table and cofactor Fourier specialization are explanatory arguments, not claimed as Lean theorems.


## Declaration-level provenance

All names below have namespace `GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoPhaseCertificates`. Each is a local finite consequence of the analytical argument in this record, with no external-paper attribution or claimed novelty. The comparison sources and exact original revisions are pinned at the start of this record. Each supplied certificate, original pair mask, positivity premise, and weighted symmetry remains explicit in the elaborated declaration. The maintained consumer is the original shift-two source; no entry supplies its uniform cancellation estimate.

| Declaration | Analytical proof and return |
|---|---|
| `signedPairs_abs_le_variation` | Triangle inequality on the original finite pair mask. |
| `variation_le_rowEnvelope` | Drop only the absolute-value mask and expand the positive square. |
| `zero_variation_forces_zero` | A nonnegative absolute value bounded by zero vanishes. |
| `normalized_certificate_transfer` | Triangle inequality around the supplied normalized center. |
| `log_precision_transfer` | Use the independent positive envelope and cancel 21 logarithmic powers. |
| `certificate_with_encoding_error` | Triangle inequality between original and encoded sums, then the normalized transfer. |
| `signedProbability_unit` | Divide the actual signed bound by a positive normalizer and rescale to [0,1]. |
| `probability_certificate_transfer` | Convert the probability error to twice the signed-bias error. |
| `energy_readout_remainder_error` | Subtract the same original collision sum and scale the probability error. |
| `energy_log_precision_transfer` | Use the upper certificate endpoint and the positive envelope. |
| `permutation_defect_identity` | Reindex the complete finite original sum by a permutation. |
| `permutation_defect_bound` | Apply the triangle inequality to the exact doubled-sum identity. |
| `weighted_phase_reversal_identity` | Substitute actual phase reversal into the reindexing identity. |
| `weighted_phase_reversal_bound` | Bound the unit phase after retaining the complete amplitude discrepancy. |
| `weighted_phase_cancellation` | Actual amplitude invariance makes that discrepancy exactly zero. |
| `unequal_amplitude_control` | Evaluate the two Boolean summands with weights two and one. |
| `clipped_mask_control` | Evaluate the two Boolean summands with one weight removed. |
| `polarization_forces_constant_amplitude` | Set translation to zero in the actual polarization supplier and take norms. |

For the simultaneous native verification of the repaired compiler and these transfers, see [PhaseChannelContraction.md](../../ComputerScience/AlgorithmsInComputerScience/QuantumReconstruction/PhaseChannelContraction.md). The separate numerical evaluations and precision boundaries are in [ShiftTwoArithmeticSimulation.md](ShiftTwoArithmeticSimulation.md).
