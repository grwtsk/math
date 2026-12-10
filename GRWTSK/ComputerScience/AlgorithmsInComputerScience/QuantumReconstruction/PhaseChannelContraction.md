# Paired-path phase contraction: source and scope

Local attribution: grwtsk contributors. Continuation of [#1867](https://github.com/grwtsk/math/issues/1867), published foundation at `da39d1af93d01556dd908daa32b6b55236c4b974`. Coordinating verification: [#1877](https://github.com/grwtsk/math/issues/1877). Local consequences, not an external paper adaptation. No novelty or independent human review claim.

**Evidence status:** the original source candidates were checked and the two phase modules repaired without supplying the missing arithmetic or circuit hypotheses. Strict warning-as-error elaboration and exact-type/transitive-axiom inspection passed for the 34 compiler/channel theorems; they were audited together with the 18 arithmetic transfer theorems. The pinned environment is Lean 4.34.1 and Mathlib d13f23b723b8a846827a245b89c10fc7d3f11612. Fresh kernel replay of the full imported closure was attempted, then intentionally interrupted after approximately thirty minutes without a completed result; its status is INCONCLUSIVE_INTERRUPTED. See the source-bound continuation below. Whole-repository build and a full upstream rebuild are NOT_RUN. No new axioms, proof placeholders, root imports, dependency changes or CI changes were introduced. These finite verified interfaces do not prove a circuit simulator complexity bound or Equation (38).

## Source path and consumers

- QuantumPathCompiler.lean emits the actual AND/OR/XOR functional program and endpoint/phase filters. The truth tables for H and T are explicit. Its original count theorem invokes #1867 with the fresh-variable premise. The later source candidate QuantumEmitterAccounting.lean supplies a general emitter invariant; the circuit/Galois bridge is also now available, with the separate evidence scopes described below. Equality of the emitted counts with those circuit coefficients remains an additional obligation.
- PhaseChannels.lean transports the original weighted pairs by (u,d) -> (u,u+d), tests endpoint equality using the additive endpoint map, and proves exact partition into signatures. The phase-bit identity is integral, not floating point. The sign-reversing permutation, four one-bit factors, autocorrelation identity and radical energy theorem passed the strict elaboration and axiom inspection recorded below. The radical theorem explicitly consumes a polarization law and witnesses for nontrivial characters.
- PhaseChannelCertificates.lean proves common-action range inclusion and rank monotonicity, soundness of linear combinations of necessary survival equations, absolute mass and dyadic cell bounds, proof-bearing exact/unresolved/refined/disjoint-union cells, additive interval and promise separation, and parity bias product and accumulated error.

## Primary mathematical argument

For h Hadamards, a path has h Boolean choices, amplitude 2^(-h/2) omega^r, omega=exp(i*pi/4). All endpoint wires are affine in those choices. T contributes the current affine bit; H contributes four times the product of the old and new bits; CNOT changes the target by XOR. After combining coincident linear forms and removing constants, write r=2g+sum L_j modulo 8, g quadratic modulo 4 with even cross terms, and L_j the remaining odd linear forms. Paired-path acceptance is the normalized sum of omega^(r(u)-r(v)) over equal accepted endpoints. Phase-residue counts give A=N_0-N_4, B=N_1-N_3, p=(A+B sqrt(2))/2^h. The automorphism fixing i and negating sqrt(2) replaces H by -H and T by T^5; the other sqrt(2)-negating embedding also negates i and instead uses T^3. The later verified circuit/Galois bridge uses the first convention and proves both circuit probability bounds. Identifying its integer coefficients with the emitted phase-residue counts is still separate.

Write d=u+v over F2, K=ker E, K0=K intersect ker L, e=Ld. Choose a linear section d_e. The accepted affine space A times K0 has dimension D; each e gives d=d_e+k. By the integral Boolean difference identity, r(u)-r(u+d)=2q_e(y)-|e| mod 8 with q_e=g(u)-g(u+d)+sum e_j L_j(u). Its polarization B_e is symmetric over F2 and affine in e: translation affects only the affine part of g, and the lifted L_j have fixed polarization. Thus W_e=2^(-h) omega^(-|e|) sum_y i^q_e(y). Swapping the original paths preserves e and conjugates W_e, hence W_e is real.

For a quadratic phase q(x,y)=q0(y)+a x+2x M(y), the exact sum over x=0,1 is i^q0(1+i^a(-1)^M). Even a either imposes an affine constraint or cancels; odd a contributes (1+i^a)i^(-a M). For a radical vector z, q(y+z)-q(y)=q(z)-q(0) is even. Difference 2 reverses all signs, so translation cancels the whole sum. Expanding its squared magnitude gives |G|^2=2^D sum_{z in rad B} i^(q(z)-q(0)); the inner sum is either zero or 2^(D-rank B). Therefore |W_e| is zero or 2^(D-h-rank(B_e)/2). The formal radical energy interface leaves the concrete ZMod 4 polarization, character and rank-nullity suppliers explicit.

For an affine signature cell e=e0+span(v_j), let V be the common kernel of B(e0+v_j)-B(e0). Every B agrees on V, so dim B(e0)(V) is a rank lower bound rho. Common radical witnesses impose necessary equations (q_e(z)-q_e(0))/2=0 over F2. In cell coordinates these are quadratic: the translation term of g contributes twice a binary affine form, the e-weighted linear-bit terms have degree at most two modulo four, and the whole difference is even. Linear combinations cancelling the quadratic coefficients yield affine consequences. The code proves the linear-consequence and common-action interfaces; extracting the actual matrices, proving the degree bound and executable elimination correspondence are remaining formal tasks.

A cell of dimension k has at most 2^k signatures, each of magnitude at most 2^(D-h-floor(rho/2)). The cell bound is their product. The certificate type is indexed by the original weight and signature set, with proof of |sum-center|<=radius. Refinement must prove every discarded weight zero, and merge requires disjointness. The root error budget is the sum of unresolved radii, not a probabilistic estimate. A normalized radius 1/32 gives raw error 2^h/32 and separates the 1/3 vs 2/3 promise.

Independent Bernoulli parity combines p,q by p+q-2pq, so biases multiply. If local probabilities lie in [0,1], the parity approximation error is bounded by the sum of local absolute errors, by telescoping the biases of modulus <=1. The source proves this for the scalar parity fold, not a general quantum tensor factorization. Disjoint components plus a final parity fan-in are a sufficient circuit-level condition whose extraction remains to be formalized.

## Hostile controls and complexity boundary

The HTH parity family has 2^n signatures and only two survivors; p=(1-2^(-n/2))/2. The signed expectation gadget HTHTHTHTHTH has five nonzero weights sqrt(2)/4, -1/4, 1/4, -1/4, -sqrt(2)/8. Independent copies have 5^n nonzero signed-expectation signatures with total absolute mass (3/4+3sqrt(2)/8)^n. The corresponding parity-acceptance decomposition has those 5^n nonconstant channels with total absolute mass (3/4+3sqrt(2)/8)^n/2, together with the constant channel 1/2. Thus cancellation of zero signatures plus singleton enumeration is not a general polynomial bound. A proof-bearing interval with a large residual is not evidence of a useful approximation. Neither a small per-node arithmetic cost nor a proof that a supplied schedule is sound constructs a polynomial-size schedule.

The previous executable reference (outside this repository) reported 360 Gauss comparisons, 366 exact circuit comparisons, 320 independent CNF counts, 1098 capped runs with 92 inconclusive, 50 parity-factorization comparisons, and altered-certificate rejection. These are prior finite reference results, not new Lean execution, a translation theorem, or independent proof verification.

## Required next formal increments

1. The native checks and scope-preserving repairs are recorded below. Remaining source-level obligations are unchanged by successful checking of the finite interfaces.
2. Review and verify the later emitter-accounting source candidate, establish full emitted-filter equivalence with ordered paths, and connect its exact phase counts to the actual circuit coefficients and the verified #1867 rational decision. Preserve the separate completed circuit/Galois bridge.
3. Instantiate the general finite radical theorem on actual binary quadratic phases, prove the affine dependence and rank-nullity/cardinality formula, implement/replay quadratic elimination and affine refinement from the source circuit. Establish exact real channel return and rational dyadic endpoints.
4. Prove the concrete contraction engine's cost in an explicit bit model, including coefficient sizes. The exact logarithmic-signature-rank and independent-factor cases are sufficient conditions. The proof-carrying finite certificate is not yet a polynomial-time certificate producer or a verifier for arbitrary DIMACS.
5. Open global theorem: for every valid circuit of size m, construct a schedule in uniform polynomial time with polynomial total bit cost and normalized residual <=1/32. No such uniform guarantee is proved. Existence alone without efficient construction does not give P=BQP.


## Source-bound compiler/arithmetic continuation

The executable mathematical comparisons are maintained in
[QuantumCompilerSimulation.md](QuantumCompilerSimulation.md),
[simulate_compiler.py](simulate_compiler.py), and
[simulate_arithmetic_readout.py](simulate_arithmetic_readout.py).
The original arithmetic source is evaluated by
[radial_arithmetic_simulator.py](../../../NumberTheory/MultiplicativeNumberTheory/radial_arithmetic_simulator.py)
and described in
[ShiftTwoArithmeticSimulation.md](../../../NumberTheory/MultiplicativeNumberTheory/ShiftTwoArithmeticSimulation.md).
The precise transfer and weighted-defect lemmas are in
[ShiftTwoPhaseCertificates.lean](../../../NumberTheory/MultiplicativeNumberTheory/ShiftTwoPhaseCertificates.lean)
and its [mathematical record](../../../NumberTheory/MultiplicativeNumberTheory/ShiftTwoPhaseCertificates.md).
These links are subject-source consumers; raw run logs, caches and operational manifests are not maintained here.

### Concurrent source advances preserved

[f322911e08944e62429083a0710f7da0c32aabb0](https://github.com/grwtsk/math/commit/f322911e08944e62429083a0710f7da0c32aabb0) adds emitter accounting, affine-path and finite elimination candidates, binary Fourier comparison, and contraction accounting; see [PhaseContractionExtension.md](PhaseContractionExtension.md). Its `emitted_wellFormed` and `emitted_count_without_freshness_premise` declarations address the previously separate freshness supplier. That addition records native verification as NOT_RUN; it is not included in the 52-theorem audit here.

[2d9323980232b79c435ca62c346cead0cd87f744](https://github.com/grwtsk/math/commit/2d9323980232b79c435ca62c346cead0cd87f744) adds [QuantumGaloisBridge.md](QuantumGaloisBridge.md) and five modules. Its `GRWTSK.QuantumReconstruction.GaloisBridge.Compiler.bridge` uses the existing circuit and validity predicate, constructs integer coefficients and actual complex probabilities, and proves both probability bounds without a supplied probability or unitarity hypothesis. That source record reports strict elaboration, targeted kernel replay and a standard-axiom audit; this continuation inspected its interfaces but did not independently repeat that scope. Its coefficient/count correspondence and an arithmetic state-preparation theorem are separate.

The binary Fourier comparison retains every unresolved cell. Its energy bound concerns `sum_e W(e)^2`, whereas the readout is `sum_e W(e)`. The exact family `W(e)=2^(-s)` has energy and zero channel both `2^(-s)`, but readout one. The cofactor specialization in [ShiftTwoPhaseCertificates.md](../../../NumberTheory/MultiplicativeNumberTheory/ShiftTwoPhaseCertificates.md) proves an actual-weight finite spectral inequality and states the missing growing-signature estimate. None of these advances establishes Equation (38) or a uniform efficient contraction schedule. All concurrent source additions are preserved by this publication.

### Actual repair scope

The initial phase-channel candidate had a missing unfolding of `translate` in the autocorrelation reindexing proof and lacked a decidable-equality instance for the finite-membership conditional in the radical-energy theorem's statement. Strict checking also exposed unused section/simp parameters and redundant tactics. The repaired source unfolds the actual permutation and gives `gauss_energy_on_radical` the explicit `[DecidableEq V]` instance; no polarization, character, sign-reversal or arithmetic hypothesis is removed. The unused finite-type parameter of `pairWeight_change` is omitted.

The certificate candidate's parity-error induction used an addition monotonicity lemma with the wrong orientation. It now uses `add_le_add (le_refl _) (ih ht)`. The unnecessary section-wide decidable-equality instance is removed and supplied exactly where `mergeCells` forms a finite union. No certificate constructor, radius, premise or target inequality is weakened. `QuantumPathCompiler.lean` and the four older dependency files are unchanged from the pinned source.

The finite Python simulation checks the original emitter at `bc32977584864b4fe12d752b08459fd77169331d`, not a different circuit encoding. Its optional source-pin verification intentionally requires those original bytes. The corrected Lean module bytes below have the same finite semantic content with the repairs just described; the Python simulation is not a formal Python/Lean translation theorem.

### Declaration-level provenance and return

All declarations in the following table are local consequences of the primary finite arguments above, authored under `grwtsk contributors`; they are not new external-paper adaptations. Prefix `QPC` means `GRWTSK.QuantumReconstruction.QuantumPathCompiler`, `PC` means `GRWTSK.QuantumReconstruction.PhaseChannels`, and `PCC` means `GRWTSK.QuantumReconstruction.PhaseChannelCertificates`. Their exact upstream local source is commit `bc32977584864b4fe12d752b08459fd77169331d`; the emitter blob is `02ae187297fafbe98d42443af00f63f1f0752c64`, the original phase blob is `f4fb3d4a83a764f35164f8fb37952716ed78908b`, and the original certificate blob is `a71fbe848416f77d093f1ada1737c67b24b3daeb`.

| Declaration | Complete finite argument and consumer | Retained supplier or limitation |
|---|---|---|
| `QPC.count_from_functional_execution` | Applies the existing functional CNF execution/count equivalence to the emitted filter. | Explicit `WellFormed`; not a proof that every emitted circuit has it. |
| `QPC.t_phase_update` | Exhaustive four-bit truth table for addition of a wire bit modulo eight. | Local phase update only. |
| `QPC.h_phase_update` | Exhaustive five-bit truth table for the Hadamard sign. | Local phase update only. |
| `PC.bit_difference` | Four Boolean cases give the integral XOR difference. | Exact Boolean operands. |
| `PC.odd_phase_difference` | Sum the preceding identity. | Finite index set. |
| `PC.endpoint_equal_iff` | Cancel the common affine offset and use additivity. | Additive endpoint map. |
| `PC.pairWeight_change` | Substitute the explicit bijection and the endpoint equality. | Full original acceptance and weights remain. |
| `PC.paired_sum_difference` | Reindex the full pair sum by that bijection. | No bound on the resulting sum. |
| `PC.sum_channels` | Exchange finite sums; each witness has exactly one label. | Complete label partition. |
| `PC.sum_sign_cancel` | Translation preserves the sum and negates every summand; divide by two. | Actual full-function reversal. |
| `PC.even_phase_factor` | Two Boolean evaluations of `1+sign`. | One-bit algebra only. |
| `PC.even_negative_phase_factor` | Two Boolean evaluations of `1-sign`. | One-bit algebra only. |
| `PC.odd_positive_phase_factor` | Two Boolean evaluations and `i²=-1`. | One-bit algebra only. |
| `PC.odd_negative_phase_factor` | Two Boolean evaluations and `i²=-1`. | One-bit algebra only. |
| `PC.common_witness_zero` | Apply full-function translation cancellation to every cell member. | One actual shared witness. |
| `PC.gauss_autocorrelation` | Exchange the original double sum and reindex each translation. | Entire finite additive carrier. |
| `PC.gauss_energy_on_radical` | Use the supplied polarization law; trivial characters sum to cardinality, nontrivial sign-reversing characters sum to zero. | Actual phase/character law and witnesses; no arithmetic instantiation. |
| `PCC.common_action_le_range` | Every common-restriction image vector is an actual vector in each full image. | Agreement on the supplied subspace. |
| `PCC.common_action_rank_lower` | Apply finite-dimensional rank monotonicity to the range inclusion. | Finite-dimensional codomain. |
| `PCC.linear_consequence_zero` | A linear combination of zero survival equations is zero. | Original equations already hold. |
| `PCC.finite_mass_bound` | Triangle inequality followed by the supplied pointwise bound. | Actual weight bound. |
| `PCC.dyadic_cell_bound` | Multiply cardinal and pointwise bounds, combine exponents. | Both suppliers remain explicit. |
| `PCC.rank_rounding_exponent` | Integer arithmetic verifies conservative rounding. | Rank is at most dimension. |
| `PCC.certified_additive_precision` | Transitivity with the stored `Certificate.sound`. | Supplied certificate and radius bound. |
| `PCC.certified_interval` | Rewrite the absolute-error inequality as two ordered endpoints. | Supplied certificate. |
| `PCC.normalized_to_raw` | Pull a nonnegative scale through the absolute value. | Actual scale is retained. |
| `PCC.promise_separation` | Compare the two promise thresholds using the error endpoints. | Fixed one-third/two-thirds promise. |
| `PCC.parity_bias` | Expand `1-2(p+q-2pq)` and factor. | Scalar probabilities; no circuit independence theorem. |
| `PCC.parity_unit_interval` | Elementary interval inequalities for the scalar combination. | Both inputs in `[0,1]`. |
| `PCC.bias_abs_le_one` | Rewrite `[0,1]` as a bias in `[-1,1]`. | Probability interval. |
| `PCC.parity_error` | Exact two-term difference and triangle inequality. | The relevant two biases have modulus at most one. |
| `PCC.parityFold_bias` | Induct and use the two-input factorization. | Scalar list. |
| `PCC.parityFold_unit` | Induct with interval closure. | All local probabilities in `[0,1]`. |
| `PCC.parityFold_error` | Induct with the two-input error bound, then add local errors. | Both probability lists stay in `[0,1]`. |

The proof-bearing definitions `exactCell`, `unresolvedCell`, `refineCell`, and `mergeCells` are also checked as definitions. Respectively they require an exact sum, an original-sum bound, zero discarded original weights, and disjoint cells. None produces a small radius without its corresponding supplier.

### Exact verification and limits

The repaired source SHA-256 identities are:

- `PhaseChannels.lean`: `e267ee8b6a5675b2ad19d90e8d5806b6c214e459d4a33b1f3cc369f48bf12401` (Git blob `e42ce659e3a28306a7e1369bf5c45237154c2435`).
- `PhaseChannelCertificates.lean`: `78ab4a8da9f359eb5db25290e428b4e739e8162268f7e2338d1a20749c4551a4` (Git blob `3065c35616ce9c576e147a11bb867785e4b65ecb`).
- Unchanged `QuantumPathCompiler.lean`: `8d41d70ffeb9938597439c3e884706e0f602f90832b3f4868bca9c2c3f05f879`.

The three modules, four pinned local dependencies, new arithmetic module, and aggregate imported successfully under `-DwarningAsError=true`. Exact elaborated types and transitive axioms were inspected for all 52 targeted theorems (34 here and 18 arithmetic transfers). Only `propext`, `Classical.choice`, and `Quot.sound` appeared; no theorem was omitted, and no `sorryAx` or new analytic axiom appeared. The type/axiom output SHA-256 is `5f1165b1ced5df9d8a61155c6c294221b1452bc1bcf64b46b8a5e87d778824b9`.

The separate `leanchecker --fresh --verbose QuantumArithmeticCompilerCheck` attempt did not complete after approximately thirty minutes and was intentionally interrupted (observed session exit 130). Its status is **INCONCLUSIVE_INTERRUPTED**, not PASS and not NOT_RUN. No completed fresh-kernel result or kernel-output digest is claimed. The bound import inventory contained 10,753 modules and 42,985 compiled objects (7,620,898,296 bytes). This interruption does not identify a mathematical failure in a target declaration; it leaves that additional verification step incomplete. The completed strict elaboration and type/axiom observations above remain separately recorded.

A fresh process of the same Lean checker is separate from elaboration, but it is not an independent kernel implementation. Existing pinned upstream build objects were reused. Whole-repository compilation, rebuilding all upstream dependencies, an independent checker implementation, external human review, general Python translation correctness, efficient arbitrary-real state preparation, the uniform circuit schedule, and the arithmetic cancellation obligation are NOT_RUN or NOT_ESTABLISHED as appropriate. Native checking of these finite interfaces does not discharge their explicit mathematical suppliers.
