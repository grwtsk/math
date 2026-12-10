# Exact reduced-phase contraction: source correspondence and verification scope

Local attribution: **grwtsk contributors**. OpenAI ChatGPT assisted mathematical
derivation, Lean proof drafting, source comparison, and executable reference replay.
Coordination: [#1877](https://github.com/grwtsk/math/issues/1877), continuing #1867.
All six new mathematical files are **SOURCE_PROOF_CANDIDATE**. Their theorem scripts
are not reported as elaborated declarations. This record does not admit a proof of
P=BQP, Weil positivity, or a universal effective source comparison.

## Exact source identity

The compiler baseline is [bc32977584864b4fe12d752b08459fd77169331d](https://github.com/grwtsk/math/commit/bc32977584864b4fe12d752b08459fd77169331d).
The existing QuantumPathCompiler, FunctionalCNF, CompilerBounds,
QuadraticProbability, PhaseChannels, and PhaseChannelCertificates files are
preserved. The source amplitudes use the earlier CircuitSource and PathAmplitude
development at the same pinned revision.

The recovered project reference is quantum_compiler_extension.zip,
SHA-256 25797c9885a936a76c3ff8d7da54c3c8634a0a902785f9476ca53f88173c1177.
The archive's twelve manifest hashes match. Its original README.md has SHA-256
1e3c68da3978be4d593545419949bdd1df941da50a7dfb482ea115eed4b9225f;
phase_contraction.py has SHA-256
8a38fa893ca532d1a844d773fec16f27791e4150f07d0738545fe079486554c3.
This archive is project provenance, not a Lean proof oracle or a published
external theorem. Its executable test outputs are not admitted to the mathematical
source repository.

The exact new mathematical blobs are:

| Source | Git blob | Lexical theorem heads (including private lemmas) |
|---|---|---:|
| QuantumEmitterAccounting.lean | 724e9ab939d0ee695986020910e2722e570e67b6 | 27 |
| AffinePathReduction.lean | 0a13d0118945ad5cea41163405c0aba828f09458 | 18 |
| MixedPhaseElimination.lean | 0b01bd54742096fdc7457a58e6c5192fe1b25e74 | 22 |
| BinarySignatureFourier.lean | 87b5ebc17da5fae30f577a0b5ff05bd55e5788a8 | 32 |
| SourceSignatureFourier.lean | f3e3fd1ae12a9fb8d8e6746656141f637219ec0a | 18 |
| PhaseContractionAccounting.lean | 17addea04f3c577aaa0acfa2020e49053700cbb4 | 14 |

Total: 131 lexical theorem heads, not an elaborated theorem count. The optional
PhaseContractionExtension.lean import target has blob
831898e3cd1822211cd22473941af0a92a383ac9. The maintained dependency pins and root
imports are unchanged.

## 1. Literal emitter and affine path correspondence

[QuantumEmitterAccounting.lean](QuantumEmitterAccounting.lean) consumes the
actual emitted instruction sequence rather than merely a declared resource
budget. Its local namespace is
GRWTSK.QuantumReconstruction.QuantumEmitterAccounting.

The primary argument inspects the actual builder's gate emissions. An H contributes
two instructions and seven clauses per path; T contributes five and eighteen;
CNOT contributes one and four. The two paths share two pinned constants and have
2h independently allocated choice variables. Comparison of the three-bit phase
residue emits three compulsory instructions and popcount(k) optional XORs,
with 11+4popcount(k) clauses. The two pins, readout, endpoint equalities, three
phase-bit equalities, and retained input tautologies contribute
9+2q+2h filter clauses.

Thus the actual resource formulas are:

    variables = 6h + 10t + 2c + 5 + popcount(k)
    clauses   = 16h + 36t + 8c + 2q + 20 + 4popcount(k).

These formulas refer to the literal compiler selecting readout bit one; the
reference evaluator also supports bit zero. Finite addresses require the usual
valid source conditions. The syntactic freshness invariant does not itself
establish a gate's physical semantics.

Declaration correspondence:

- inventory_append, inventory_reverse, compile_length_inventory:
  count actual Tseitin clauses independently of output address.
- step_code_length, step_code_inventory, step_append, step_next:
  identify each emitted list and next-variable increment.
- pathVariables_eq, pathClauses_eq, run_resources:
  finite induction over the original ordered source.
- comparison_append, comparison_resources:
  exhaust all eight residues of the existing addConstant implementation.
- flatMap_length_const, endpoint_filter_length, retained_filter_length,
  filter_count, actual_emitted_resources:
  exact filter and full-source counts.
- wellFormed_append, step_code_wf, step_below, step_choice_remaining,
  step_ready, run_ready, comparison_ready, initial_below:
  extend the actual allocated prefix. Each Hadamard consumes one previously
  allocated choice. Remaining choices and the bound on all referenced wires and
  phase bits are maintained.
- emitted_wellFormed, emitted_count_without_freshness_premise:
  supply the fresh-variable condition required by the existing parsimonious
  functional CNF count theorem.

The last count equality is between solutions and filtered actual functional
executions, not yet the fully proved source-path correspondence of every filter.
The written compiler proof uses the local Boolean H/T tables and induction over
the gate list. A Lean refinement connecting that execution with the indexed
complex paths, including the selected bit and the full three-bit comparison, is
still required.

[AffinePathReduction.lean](AffinePathReduction.lean), namespace
GRWTSK.QuantumReconstruction.AffinePathReduction, constructs the mathematical
affine walk of the Python reference from the actual QuantumPathCompiler gate
list. A wire is an affine F2 form in the original Hadamard choices. H assigns a
fresh choice form and records four times the incoming/outgoing product; T records
the current affine bit; CNOT adds two affine forms. The actual initial assignment
is retained. Evaluation commutes with every step, then the full run by induction.

- dot_add_left, dot_add_right, fixed_eval, choice_eval, xor_eval,
  affine_equal_iff: concrete affine evaluation and equality constraints.
- liftBit_add, liftBit_four_add: exact Boolean phase lift.
- eval_initial, eval_put, eval_step, eval_run, choice_count:
  ordered symbolic-to-concrete correspondence.
- source_eval, source_endpoint_affine, source_phase_events,
  paired_endpoint_kernel: actual endpoint and event suppliers.
- exact_kernel_sum: reindexing the complete sum by a supplied finite equivalence.

Equal endpoints cancel the affine constants, giving E(u+v)=0 for the linear part
E of the endpoint map. Rank-nullity would give 2h-rank(E) free dimensions for
(u,v). The reference uses binary RREF. Constructing and verifying that exact RREF
equivalence, its rank, and the masks/choice-pointer implementation remains an
explicit obligation. The finite theorem does not replace the equivalence by an
unproved cost assignment.

## 2. Weighted phase degree and exact local elimination

[MixedPhaseElimination.lean](MixedPhaseElimination.lean), namespace
GRWTSK.QuantumReconstruction.MixedPhaseElimination, uses the existing actual
root8 character in PathAmplitude.

For Boolean bits the integer identity xor(a,b)=a+b-2ab holds. Induction expands
a parity into linear, quadratic and cubic terms with coefficients 1,-2,4
modulo eight. Terms of degree at least four vanish. Complementing the affine
bit subtracts this polynomial from one. A term of degree d has coefficient
divisible by 2^(d-1) (with the degree-zero convention in the file). When one
variable is replaced by a degree-j term, the resulting number of distinct bits
is at most d-1+j. The product coefficient is divisible by
2^((d-1)+(j-1)), hence has the required valuation. Boolean idempotence accounts
for repeated variables. H phases and the selected Z bias have the factor four.
This proves the elementary closure mechanism for the weighted phase class;
a complete sparse-list expansion and combination refinement is not supplied.

For an eliminated bit x the source phase has form
P0(y)+x(a+4M(y)), with even a and M a Boolean affine form. Summing both x values
produces root8(P0(y)) times 1+root8(a+4M(y)).
For a=0 or 4 this is twice the base phase on precisely one affine constraint and
zero elsewhere. For a=2 or 6 the factor is
(1+root8(a))*root8(P0(y)-a*M(y)).
The first case removes the constrained bit by its unique Boolean solution; the
second case changes the remaining phase with its exact complex prefactor.
There is no premise that the remaining P0 is Gaussian.

- bit_xor, bit_idempotent, bit_not, parity_weighted_degree,
  affine_complement_expansion: actual finite Boolean expansion.
- weighted_add, substitution_weighted, degree_four_vanishes:
  the integer divisibility argument above.
- clean_zero, clean_four, clean_two, clean_six: the four local phase factors.
- sum_bool_explicit, mixed_factor, eliminate_zero, eliminate_four,
  eliminate_two, eliminate_six: complete finite two-point sums.
- solve_affine_bit: one surviving Boolean value on an affine equation.
- bucket_eliminate, independent_components, four_xor:
  exact distributivity, product contraction, and the coefficient-four lift.

These identities are valid for any remaining finite phase domain, including
mixed non-Clifford terms. They do not assert that every live variable is clean,
that an arbitrary sparse coefficient table has polynomial width, or that an
executable elimination order is automatically found.

## 3. Concrete binary Fourier and complete affine cells

[BinarySignatureFourier.lean](BinarySignatureFourier.lean), namespace
GRWTSK.QuantumReconstruction.BinarySignatureFourier, uses G=F2^n represented
by Fin n -> ZMod 2. Its sign chi(t,e)=(-1)^(t.e) is a concrete function of the
binary dot product, not an unrelated positive Gram matrix.

For a nonzero t, translating the character sum by a unit coordinate at which t
is nonzero reverses its sign. The translation is a bijection, so the sum is zero.
For t=0 it equals |G|. This gives orthogonality and unnormalized Fourier inversion:

    sum_t chi(t,a) Fourier(W)(t) = |G| W(a).

Expand both finite sums and apply orthogonality to prove Parseval:

    sum_t Fourier(W)(t)^2 = |G| sum_e W(e)^2.

If every Fourier value lies in [0,1], its square is at most itself. Summing gives
sum W(e)^2 <= W(0). Inversion and the triangle inequality give |W(a)|<=W(0)<=1.

For an actual binary matrix L, define S(a)=sum_{L e=a} W(e). Direct expansion
gives Fourier(S)(t)=Fourier(W)(L^T t). This is valid even if L is not surjective,
with zero weights on empty cells. For a surjective L the fibers are precisely
the cosets of ker L. Hence the complete cells inherit the same energy and
pointwise bounds. For disjoint known and remaining cells K,R with union G,
Cauchy--Schwarz gives

    (sum_{a in R} S(a))^2 <= |R| (S(0) - sum_{a in K} S(a)^2).

The exact known-cell masses and the zero-fiber mass must have been computed or
certified. The inequality does not imply that obtaining them is cheap. A
finite proof-bearing interval can still be inconclusive.

- size_pos, size_eq, binarySign_add, binarySign_abs, chi_abs, chi_symm,
  chi_zero_left, chi_zero_right, chi_add_left, chi_add_right, self_add_zero,
  add_zero_iff_equal, sum_chi, orthogonal: concrete character algebra.
- inverse_raw, sum_fourier, parseval_raw, energy_le_zero, zero_le_one,
  zero_nonneg, cell_dominated: the finite comparison.
- dot_matrix, cell_fourier, cell_probabilitySpectrum, affine_cell_bound,
  affine_cell_energy: exact affine projection, including empty fibers.
- remaining_energy_bound: aggregate signed tail, not independent per-cell error.
- spike_fourier, spike_probabilitySpectrum, spike_sum, spike_energy,
  spike_comparison_floor: the hostile uniform-channel example.

The usual convolution-matrix diagonalization follows from the same character
orthogonality: its eigenvectors are the character columns and its eigenvalues
are Fourier(W)(t). That matrix statement is a written consequence here, not a
new separately checked Lean matrix theorem.

## 4. Source-bound Born readout and the remaining twist bridge

[SourceSignatureFourier.lean](SourceSignatureFourier.lean), namespace
GRWTSK.QuantumReconstruction.SourceSignatureFourier, uses the actual path index
type of CircuitSource, original root8 phase and original Hadamard normalization.
A binary signature function on those indices is supplied. Define each real
channel by grouping all endpoint-matched accepted pairs by their difference
signature. Multiplicity, acceptance, the sign of the real pair contribution, and
the original denominator are preserved.

Twisting an amplitude a(u) by the real sign chi(t,L(u)) multiplies a pair
contribution by chi(t,L(u)+L(v)). Summing over the complete signature set
therefore gives the Born readout of the twisted amplitudes. This quantity is
nonnegative by the sum of squares. Its upper bound requires normalization of
the actual twisted state. Arbitrary sign labels on path witnesses need not
preserve that normalization, so TwistedNormBound is explicit rather than silently
assuming every label is an allowed T insertion.

- selectedBorn_pairReal, selectedBorn_nonneg, selectedBorn_le_total:
  expand the imported actual finite Born pairing.
- twistedWeight_zero, pairReal_twist, channels_fourier,
  channels_fourier_nonneg, channels_spectrum_of_normBound:
  exact signature grouping and separate lower/upper bounds.
- endpointWeight_eq_sourceAmplitude, source_fourier, source_fourier_zero,
  source_fourier_nonneg, source_probabilitySpectrum, source_channel_energy,
  source_cell_bound: specialization to original source paths.
- root8_four, root8_binary_twist, four_t_path:
  the local Z=T^4 insertion law.

For an actual selected source T occurrence, insertion of four additional T gates
leaves every basis endpoint unchanged and changes that path's phase by four
times its current wire bit. Therefore the sign label used by the executable
reference has a unitary realization, by the ordinary gate semantics. To remove
the TwistedNormBound premise formally requires extracting those actual marked
occurrences, proving the global path-index correspondence, and proving the
source's total Born mass is one. These obligations are not discharged by the local
four-T identity. No arbitrary labels or unknown probabilities are inserted into
the original circuit syntax.

## 5. Coefficient and work accounting, and the obstruction

[PhaseContractionAccounting.lean](PhaseContractionAccounting.lean), namespace
GRWTSK.QuantumReconstruction.PhaseContractionAccounting, uses four integer
coordinates for 1,omega,omega^2,omega^3. The phase character has omega^4=-1.
Each original phase contributes one signed unit coordinate. In a sum of L
original terms, every coordinate has absolute value at most L. A disjoint
marginalization proof for a bucket is required to apply this bound to compressed
records. For a complete source with O(N) Boolean choices, a sum of at most
2^O(N) original terms has O(N)-bit coordinates.

The bias identity is 2 p_selected = p_total - chi_selected. To replace p_total
by one requires the actual norm-preservation premise. The CCZ phase identity is
the exact Boolean cubic identity used to compile a Toffoli with H/T/CNOT gates.
A complete local-gate word and global reversible conjunction refinement is still
needed for the large hostile circuit family.

The executable spike construction repeats the source word H,T,H,H,T^7,H,
twists the first T, applies X=H,T^4,H, and tests all body conditions with a
reversible conjunction. For the selected ports its twist spectrum is one at
zero and zero elsewhere. Fourier inversion therefore forces W(e)=1/2^n.
The total is one while the square energy is 2^-n. Any all-coordinate comparison
(sum W)^2 <= K sum W^2 on this representation requires K>=2^n.
This is not a lower bound on arbitrary classical simulation. The source family
itself is easy to simplify.

- unitCoefficient_bounds, unitCoefficient_return, phaseCoefficient_bounds,
  phaseCoefficient_return: exact representation and height bound.
- selected_bias_identity, bias_probability_of_total_one, ccz_phase:
  source-readout normalization and the local phase identity.
- delta_spectrum_uniform, delta_spectrum_comparison:
  quantitative obstruction from the actual delta-spectrum premise.
- bucketEntries_le, chosen_scale, routeScale_le_of_either,
  component_scale_budget, structural_cost_bound:
  finite enumeration and conditional total work.

If the produced bucket widths are at most w, the number of table entries is
bounded by the number of eliminated variables times 2^w. The cutset route
enumerates 2^k assignments. Meeting every non-Gaussian monomial leaves only
even-linear and coefficient-four quadratic terms, which admit the clean
elimination above. Independent component sums multiply, but their evaluation
work adds. Consequently a charged implementation satisfying the stated bound

    T <= (N+2)^14 * (1 + sum_i min(2^(w_i+1), 2^k_i))

has polynomial cost when the component count is polynomial and at least one
of the two scales per component is bounded by the same fixed polynomial.
The formal ledger implication does not itself count execution steps of the
Python implementation, prove disjoint coefficient supports throughout every
bucket update, or construct a uniform width/cutset schedule. The finite-machine
contract from #1866 remains the appropriate consumer for an actual all-source
complexity claim.

## 6. Reference replay and exact verification boundary

Both recovered standard-library Python suites were rerun from a separate copy
of the unchanged packet. Their results.json and twist_results.json matched the
saved JSON values and bytes, with SHA-256 respectively

    5b8d5cbfa45a8ef45f555f34d0c6b2bdecc2f06be9064f6c10f1496155671d3b
    95cf8150e9240f9e65c98c36b6dfdf698ba8a91cb7b92d21fc3fc8464fd54d5e.

The replay covers 720 weighted-degree comparisons, 300 independent dense
circuit comparisons, 320 literal residue counts (21,392 input evaluations),
540 source-twist comparisons, 2,298 coordinate-cell bounds, 2,478 direct
affine-cell comparisons, 24 Toffoli readout checks, and seven altered-source or
certificate rejections. It also reproduces the independent parity and interacting
chain examples, including the 96-body connected core of width five, and the
180-gate capped COVERAGE_FAILURE. The table-entry counters are not a measurement
of all primitive operations. No test extrapolation establishes universal coverage.

| Check | Status |
|---|---|
| Exact packet recovery and all twelve manifest hashes | PASS |
| Both exact reference replay suites | PASS, saved output bytes reproduced |
| Lean parsing/elaboration, expected-type inspection | NOT_RUN |
| Pinned Lean 4.34.1 / Mathlib d13f23b723b8a846827a245b89c10fc7d3f11612 build | NOT_RUN |
| Separate kernel replay and transitive axiom audit | NOT_RUN |
| External independent mathematical review and novelty review | NOT_RUN |

Lean/Lake are not installed in the reference runtime. The authorized local
gateway exposes only sofic; execution is not authorized. No compiler execution
was dispatched. The new sources are unverified proof scripts, even where the
written elementary arguments are complete. Publication does not establish
that every script elaborates. The earlier #1877 candidate dependencies also
retain their existing verification status. Operational logs stay outside this
repository.

## 7. Remaining target

First verify all exact candidate sources, repair any proof-script or type errors
without weakening the mathematical statements, and inspect the actual axiom
dependencies. Complete the literal emitter-to-source amplitude refinement,
marked-T twist normalization, RREF equivalence, sparse coefficient realization,
elimination schedule and actual bit-machine/replay costs. In particular, the
universal theorem is still unproved: construct, for every original circuit, a
uniformly polynomial source-derived schedule with total normalized signed residue
at most 1/32. The exact contraction and Fourier bounds above are useful
structural comparisons but neither guarantee that schedule nor derive it from
Weil positivity. The geometry and arithmetic of the retained fulcrum do not
provide the missing evaluator without a faithful effective bridge.

Issue #1877 remains open.
