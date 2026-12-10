# Exact finite replay of the paired-path quantum compiler

Local attribution: grwtsk contributors.

This executable reference follows the paired-path emitter and phase-channel argument in `grwtsk/math` at commit `bc32977584864b4fe12d752b08459fd77169331d`. It simulates finite circuits, retains the original ordered path witnesses, and checks the source's normalization and cancellation identities using exact arithmetic. It does not establish Equation (38), a uniform arithmetic cancellation theorem, or a polynomial-time simulator for arbitrary circuits.

## Source and reproducibility

The simulator contains the complete source commit and expected published Git blob identifiers. The exact dependencies are `FunctionalCNF.lean`, `CompilerBounds.lean`, `QuadraticProbability.lean`, and `ResidualReconstruction.lean`, together with the three new compiler/channel modules and their adjacent mathematical record. It is self-contained and does not need a local checkout or an operational manifest to execute.

Run, from this directory:

```sh
python simulate_compiler.py
```

To additionally verify source bytes, use `--source-root PATH`, where `PATH` contains the original pinned `GRWTSK/` tree. The independent verification workspace has exact source copies under `pinned/` and a `source_manifest.json`; `python simulate_compiler.py --source-root pinned` checks all eight published blobs. These operational files are not simulator dependencies. A repaired later source must be compared with its own pin rather than silently substituted for the original blobs.

Only the Python standard library is used. The run writes `compiler_simulation_results.json`, or the optional `--output PATH`. The result records a SHA-256 digest of the complete simulator script, its source-check status, and all finite cases. Rational coefficients are `fractions.Fraction`; every complex scalar is represented exactly as

\[
a+b\sqrt2+i(c+d\sqrt2),\qquad a,b,c,d\in\mathbb Q.
\]

No floating-point comparison participates in the compiler checks. The executable reference is independently implemented Python. It is not a translation-correctness theorem for the Python code or a Lean kernel replay. Native verification of the source modules is a separate work product.

## What is implemented

| Repository definition or argument | Executable correspondence | Preserved data |
| --- | --- | --- |
| `QuantumPathCompiler.step`, `runPath` | `run_path` | Original gate order, old/new Hadamard bits, three phase bits, fresh Boolean output variables |
| `addConstant`, `compileResidue` | `add_constant`, `compile_residue` | Constants 0/1, both ordered path-choice vectors, equality of every endpoint bit, accepted readout, residue modulo eight |
| `FunctionalCNF.gateFormula` | `gate_formula` | Literal AND/OR/XOR Tseitin clauses; no auxiliary multiplicity introduced |
| Functional execution | `execution`, `compiled_count` | Every declared path-choice variable, including irrelevant choices retained by tautologies |
| Circuit path expansion | `direct_path`, `direct_counts` | Independent scalar phase calculation and original accepted endpoint pairs |
| Quantum circuit semantics | `state_probability` | Exact state-vector H/T/CNOT updates in the same number field |
| Signature partition | `odd_forms`, `phase_channels` | Original path multiplicity and actual phase difference, including zero-total signatures |
| Quadratic radical argument | `gauss_channel_replay` | Actual affine constraints, original path pairs, full mod-four quadratic function and radical witnesses |

`compile_residue` checks the fresh-variable inequalities for each finite emitted program. These finite checks do not replace the general Lean emitter invariant missing at the simulated `bc32977584864b4fe12d752b08459fd77169331d` revision; the later emitter-accounting candidate is identified below. The literal CNF is also checked independently by a small exact DPLL model counter on selected instances. Variables removed by Boolean simplification remain counted as declared free variables.

### Exact normalization

For a circuit with \(h\) Hadamards, each original path has amplitude \(2^{-h/2}\omega^{r(u)}\), where \(\omega=e^{i\pi/4}\). The accepted probability is

\[
p=2^{-h}\sum_{\substack{u,v\\E(u)=E(v)\text{ accepted}}}
\omega^{r(u)-r(v)}.
\]

The emitted residue CNF for \(k\) counts exactly the finite input witnesses selected by the source filter in each tested instance. Its count is compared with an independent enumeration of the original path pairs. If those eight counts are \(N_k\), ordered-pair symmetry gives

\[
N_k=N_{-k\bmod8},\qquad
p=\frac{N_0-N_4+(N_1-N_3)\sqrt2}{2^h}.
\]

The simulator compares this expression with independently evolved exact state vectors. It never divides by the number of Boolean auxiliary assignments: the functional gate construction determines those outputs uniquely.

### Concrete quadratic channels

The circuit's endpoint wires are tracked as Boolean affine forms in the \(h\) path choices. Equal affine T-gate forms are combined. The odd coefficients select the list \(L_j\); constant-only forms vanish from pair differences.

For each signature \(e=L(u+v)\), the simulator solves the endpoint, readout, and signature equations over \(\mathbb F_2\). It constructs a point and basis for the full affine solution set in the original \((u,v)\) variables. It does not identify distinct witnesses merely because they share an endpoint. In free coordinates \(y\in\mathbb F_2^D\), it computes

\[
q_e(y)=\frac{r(u)-r(v)+|e|}{2}\pmod4.
\]

The numerator is checked to be even. The code extracts the constant, linear, and cross coefficients, checks that every cross coefficient is even, and verifies the resulting polynomial at **every** point in the finite fiber. This is an exhaustive finite check, not a general symbolic proof of the degree bound.

The polarization matrix has diagonal entries equal to the linear coefficients modulo two and off-diagonal entries equal to half the quadratic cross coefficients. The simulator computes its radical. A supplied radical vector \(z\) with \(q_e(z)-q_e(0)=2\pmod4\) is checked pointwise to reverse the sign throughout the fiber, yielding zero Gauss sum. Otherwise it checks the exact squared magnitude

\[
\left|\sum_y i^{q_e(y)}\right|^2=2^{2D-\operatorname{rank}B_e}.
\]

Finally it verifies that the reconstructed channel

\[
W_e=2^{-h}\omega^{-|e|}\sum_y i^{q_e(y)}
\]

equals the original accepted-pair contribution. All channels sum back to the circuit probability. Each channel is checked to be real.

## Finite verification record

The deterministic suite uses seed `1877`, basic circuits, bounded random circuits, the source's HTH parity family, and the signed-expectation gadget `HTHTHTHTHTH`. It spans 1–3 qubits, 0–11 gates, 0–6 Hadamards, and up to 4,096 ordered path-choice pairs per circuit. Emitted instances have 5–94 variables, 22–310 clauses, and clause width at most three.

| Check | Completed comparisons |
| --- | ---: |
| Circuit instances | 63 |
| Emitted residue counts versus original ordered path counts | 504 |
| Independent exact DIMACS model counts | 64 |
| Exact state-vector probabilities | 63 |
| Complete signature partitions | 63 |
| Feasible concrete quadratic Gauss fibers | 90 |
| Exact sign-reversing radical witnesses | 41 |

All listed comparisons passed. Numerical simulation is not used as a substitute for an unbounded theorem.

For HTH on one bit, the two surviving acceptance channels are \(1/2\) and \(-\sqrt2/4\). The two- and three-component parity examples also have two surviving channels and probabilities \(1/4\) and \(1/2-\sqrt2/8\), respectively.

For `HTHTHTHTHTH`, the exact signed-expectation channels have five nonzero weights

\[
\frac{\sqrt2}{4},\quad-\frac14,\quad\frac14,\quad-\frac14,
\quad-\frac{\sqrt2}{8}.
\]

Their absolute mass is \(3/4+3\sqrt2/8>1\). This reproduces the companion's hostile example. Independent products can retain exponentially many nonzero signatures; removing zero channels and then enumerating survivors is not a demonstrated uniform polynomial-time method.

The certificate controls use exact rational weights. A genuine sign-reversing translation is accepted. Altering one amplitude by \(1/1000\) or clipping one member of a pair causes the old witness to be rejected, with nonzero residuals \(1/1000\) and \(3/7\). The purpose is to check the actual weighted cancellation hypothesis, rather than only the phase labels.

## Precise transfer required for Equation (38)

For the original arithmetic ports, put

\[
f_p=\beta_V(n)w_X(mn)a_h(d)\mu(u),\qquad p=(m,n,d,u),
\]

and retain the ordered pair set

\[
\Gamma=\{(p,q):m_p=m_q,\ n_p\ne n_q,\ u_p\ne u_q\}.
\]

Then the exact arithmetic residual is

\[
\mathcal R=M\sum_{(p,q)\in\Gamma}f_pf_q.
\]

The generic `sum_channels` identity can re-index this sum without error. It does not supply a useful channel bound. To apply the source's radical cancellation, a proposed translation must preserve the actual admissible pair set, every progression and CRT restriction, and the actual real weights, while reversing the complete signed contribution. A phase-only correspondence is insufficient. Swapping the two arithmetic ports preserves \(f_pf_q\); it is not a sign-reversing witness.

The arithmetic source includes Möbius signs, truncated Mangoldt factors, a real radial weight, clipped intervals, and growing coefficients. No supplied source theorem represents that complete weighted function as the mod-four quadratic phase on an affine binary space used above. Reversible computation of these quantities, if constructed, would still require an explicit probability/amplitude encoding with controlled approximation and normalization. It would not establish the size of the resulting probability.

There is a precise obstruction to directly inserting the whole arithmetic weight into the source's quadratic-Gauss interface. Its polarization law is

\[
f(x+z)\overline{f(x)}=f(z)\overline{f(0)}\chi(x,z).
\]

For a character with \(\chi(x,0)=1\), substitution of \(z=0\) forces \(|f(x)|^2=|f(0)|^2\) for every \(x\). The complete arithmetic amplitudes vary, and extending a clipped mask by zero also varies their modulus. A separate amplitude representation or weighted cancellation lemma is therefore needed. The exact re-indexing theorem, which allows arbitrary weights, does not have this obstruction; it also does not give a saving by itself.

### Ideal coherent readout of the actual ports

`simulate_arithmetic_readout.py` supplies a separate connection between the arithmetic packet and a coherent readout. It uses arbitrary-real state preparation through explicit Householder matrices. This is **not** an emitted H/T/CNOT circuit, an efficient preparation routine, or a claimed approximation theorem for the gate compiler.

For each actual row, set

\[
A_m=\sum_{p\in\mathcal P_m}|f_p|,\qquad
|a_m\rangle=\sum_{p\in\mathcal P_m}\sqrt{|f_p|/A_m}\,|p\rangle
\]

when \(A_m>0\). A real unitary \(U_m\) maps \(|0\rangle\) to \(|a_m\rangle\). Let \(S_m\) apply the phase \(\operatorname{sgn}(f_p)\), with arbitrary phase on zero-amplitude ports. Then, exactly,

\[
\langle0|U_m^*S_mU_m|0\rangle
=\frac{\sum_p f_p}{A_m}.
\]

Prepare the row superposition with amplitudes \(A_m/\sqrt{\sum_jA_j^2}\), and perform the corresponding controlled row operation. Measuring zero in the port register, while accepting every row register, has probability

\[
p_{\rm energy}
=\frac{\sum_m|\sum_pf_p|^2}{\sum_mA_m^2}
=\frac{H_{44}}{B},\qquad B=M\sum_mA_m^2.
\]

Consequently,

\[
\boxed{\mathcal R=Bp_{\rm energy}-D_{\rm cof}-D_n.}
\]

This is an exact finite mathematical encoding for the original weights; the implementation checks its finite binary64 realization. Rows with \(A_m=0\) have zero row amplitude. Padding states have zero preparation amplitude. The complete sign of \(f_p\), including any negative centered coefficient, is retained.

This separate ideal-readout script requires NumPy; the exact H/T/CNOT reference above uses only the Python standard library.

Run it on an actual-port packet produced by `radial_arithmetic_simulator.py`:

```sh
python simulate_arithmetic_readout.py PATH_TO_PORT_PACKET.json
```

The result includes hashes of both the complete script and input bytes. For the selected actual-source block \(X=1024,M=22,N=23,V=2\), it retains 196 ports, uses a 16-dimensional row register and a 64-dimensional port register, and gives

\[
p_{\rm energy}\approx0.05767550130505249,\qquad
H_{44}\approx9579.794857400257,
\]

\[
\mathcal R\approx4812.49607480906,\qquad
B\approx166098.16370267165.
\]

The computed recovery of \(\mathcal R\) differs from the independently recomputed collision expression by less than \(4\times10^{-12}\); the maximum entrywise unitarity discrepancy is below \(6\times10^{-16}\). These are floating-point consistency checks. The arithmetic simulator's separate interval record supplies the finite source enclosures.

For this probability encoding, an acceptance error \(\eta\) creates arithmetic error at most \(B\eta\), assuming exact scale and collision terms. A unit-constant target \(X^2/(\log X)^{10}\) would require \(\eta\le2.46593\times10^{-8}\) in this finite example. Even an exact readout leaves the same task: prove uniformly that \(Bp_{\rm energy}-D_{\rm cof}-D_n\) is small. The simulation demonstrates the coherent sum and preserves the arithmetic quantity; it does not reduce it. The finite source radius here exceeds \(X\), so the reported values are not an asymptotic counterexample.

### Exact certificate implication

Suppose a disjoint partition \(\Gamma=\bigsqcup_s\Gamma_s\) has actual real channel sums

\[
C_s=M\sum_{(p,q)\in\Gamma_s}f_pf_q
\]

and validated enclosures \(|C_s-c_s|\le r_s\). Then

\[
\boxed{\quad |\mathcal R|\le\left|\sum_s c_s\right|+\sum_s r_s.\quad}
\]

This follows by summing the enclosure errors and applying the triangle inequality. It is the direct arithmetic meaning of `mergeCells` and `certified_additive_precision`. To prove the requested estimate, one must provide these certificates uniformly for all sufficiently large \(X\) and every admissible block, with the right side \(O(X^2/(\log X)^{10})\). A certificate constructor requiring that inequality as input does not produce it.

For any permutation \(\pi\) of an actual finite channel and its actual weights \(F\), a useful exact defect bound is

\[
\left|\sum_\gamma F(\gamma)\right|
\le\frac12\sum_\gamma|F(\gamma)+F(\pi\gamma)|.
\]

Indeed, permutation invariance gives twice the original sum as the sum of the paired expressions. This includes exact sign cancellation as the zero-defect case and exposes the full weighted error that an approximate pairing must control. The simulator does not supply small total defects for the arithmetic family.

### Normalized accuracy is not the raw arithmetic budget

Let

\[
T=M\sum_{(p,q)\in\Gamma}|f_pf_q|.
\]

If \(T=0\), then \(\mathcal R=0\). Otherwise a direct signed normalization is \(s=\mathcal R/T\). An estimate \(|s-\widehat s|\le\eta\) gives raw error \(T\eta\).

If a quantum acceptance probability is used instead, set \(p=(1+\mathcal R/T)/2\). Then

\[
|\mathcal R-T(2\widehat p-1)|\le2T\eta
\quad\text{when }|p-\widehat p|\le\eta.
\]

The source's constant promise precision \(\eta=1/32\) gives raw error \(T/16\) in this probability encoding. It does not automatically meet \(X^2/(\log X)^{10}\). With the available coarse absolute-mass envelope \(T\ll X^2(\log X)^{11}\), a sufficient error scale would be \(\eta\ll(\log X)^{-21}\), together with a correspondingly small certified center. Constants and the eventual threshold must be uniform in the blocks. That additional center estimate contains the desired arithmetic cancellation.

If the arithmetic amplitudes are approximated with relative error at most \(\epsilon\), the pair-sum error is at most \((2\epsilon+\epsilon^2)T\). This follows from expanding \((f_p+\delta_p)(f_q+\delta_q)-f_pf_q\). Any circuit preparation or rational approximation must account for this error as well.

## Remaining obligations

The simulated source pin records unfinished general emitter/path semantics, concrete quadratic elimination and certificate production, and uniform scheduling guarantees. Concurrent commit [f322911e08944e62429083a0710f7da0c32aabb0](https://github.com/grwtsk/math/commit/f322911e08944e62429083a0710f7da0c32aabb0) adds candidate emitter invariants, elimination and Fourier accounting. Concurrent commit [2d9323980232b79c435ca62c346cead0cd87f744](https://github.com/grwtsk/math/commit/2d9323980232b79c435ca62c346cead0cd87f744) adds the actual circuit/Galois probability bridge with its own reported native verification. These developments are preserved and discussed in [PhaseChannelContraction.md](PhaseChannelContraction.md); they were not added to this finite replay or the 52-theorem audit. The present replay detects normalization or mask errors on its stated instances. For the arithmetic application, an exact compiled source bridge and uniform small-center-plus-radius bound are still required. Equation (38) remains open after these simulations.


## Related maintained source

See [PhaseChannelContraction.md](PhaseChannelContraction.md) for exact compiler declarations and native verification. The arithmetic source and reproducible block simulation are described in [ShiftTwoArithmeticSimulation.md](../../../NumberTheory/MultiplicativeNumberTheory/ShiftTwoArithmeticSimulation.md); the general weighted transfer proofs are in [ShiftTwoPhaseCertificates.md](../../../NumberTheory/MultiplicativeNumberTheory/ShiftTwoPhaseCertificates.md). Raw result files are generated by the scripts and are not maintained source dependencies.
