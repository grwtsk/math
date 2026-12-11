# Prime-aligned Schur and cyclotomic compression

Local mathematical attribution: grwtsk contributors. AI-assisted construction.
Coordination: [#1880](https://github.com/grwtsk/math/issues/1880), continuations of #1875 and #1877.
Inspected source baseline: bc32977584864b4fe12d752b08459fd77169331d.
The initial publication recorded the Lean checks as unperformed. The two-prime
continuation supplies an explicit nonnegativity proof for the weighted remainder
and checks the six declarations in the pinned toolchain. The updated verification
scope is recorded in [Two-prime Schur alignment](WeilTwoPrimeSchurAlignment.md).
The operational simulation, interval boxes and run records are separate from
this pure mathematical source. No claim of a new independent RH proof.

## Exact existing sources and consumer

- WeilCenteredArithmetic.lean: full signed arithmetic form, including every
  prime-power shift and the signed pole pairing.
- WeilCenteredGalerkinSchur.lean and WeilCenteredSchurExhaustion.lean/.md:
  lower gamma-filter truncations, physical mass, complementary and mixed
  corrections, and the whole-window cofinal RH criterion.
- WeilCenteredOrdinaryPrimeRampTransfer.md: a separate return to Schur samples
  from the upstream Alpoge arithmetic estimate before its zero-exclusion
  step. This route shares the upstream arithmetic input.
- GRWTSK/ComputerScience/AlgorithmsInComputerScience/QuantumReconstruction/
  QuantumPathCompiler.lean and PhaseChannels.lean: original paired-path
  phase compiler source candidates at #1877.
- PolynomialForestNetwork.lean (#1875): typed external ports and positive
  ordered traversal. Such positivity does not establish quadratic-form sign.

## Algebraic improvement and declaration provenance

**reciprocal_remainder.** Put x=a^2, m=abar^2 and s=t^2.
Expand 1/(x+s) about 1/(m+s) with its exact quadratic remainder.
Both denominators must be nonzero.

**weighted_mean_cancel**, **weighted_group_lower.** For a finite nonempty
group of rates a_j>0 with w_j=2/a_j, W=sum w_j and m=sum(w_j a_j^2)/W,
the weighted first-order remainder vanishes. The second-order remainder is
nonnegative for s>=0. Consequently

    sum_j w_j s/(a_j^2+s) >= W s/(m+s).

Replace these filters by one rate sqrt(m) with kernel coefficient
W sqrt(m)/2. The contact sum W and the second-derivative budget
W m=sum_j 2a_j are preserved exactly. Plancherel returns the lower
multiplier to the same original physical test class. All omitted
original filters also have nonnegative multipliers. The pole and prime
terms are unchanged. The Lean lemmas concern the scalar inequality;
the operator and analytic source instantiation is the written argument.

**aligned_no_mixed.** For an idempotent E commuting with P, (1-E) P E=0,
by associativity and idempotence. In the first active-prime window,
write [0,W] for a translated interval with log 2 < W < min(log 3,2 log 2).
Let u=log 2 and r=W-u. Divide [0,r] into equal cells and translate them
by u to [u,W]; divide the middle interval [r,u] separately. Let U be
the discontinuous piecewise-affine subspace on these cells. The original
compressed shift by u and its adjoint exchange the matching affine cells
and vanish on the middle interval. Their sum P preserves U. Since P is
self-adjoint, U-perp is invariant too, and the orthogonal projection
commutes with P. There is only the actual prime 2 in this window.
The use of broken affine functions is valid for the bounded lower
truncation on L2; the original full form is tested on its original domain.
A common mesh invariant under several incommensurable log shifts need
not be finite. This result is not a general elimination of prime tails.

**aligned_mixed_floor.** Write H=alpha I-P+V for the bounded lower
truncation, where V includes the full pole and retained exponential
kernels. For piecewise affine projection Pi, let
b >= ||(1-Pi)V||. Interpolating V f on each cell and applying Poincare
first to the interpolation error and then to its mean-zero derivative gives
b <= h_max^2/pi^2 (sum_j 2a_j+(2A+2sinh A)/4) as a usable bound
(the right side may be taken as b). The bound uses
||C_a''|| <= 2a, and the pole kernel's second derivative is one quarter
of the pole kernel. For grouped kernels the derivative budget is identical.
Writing f=v+w in the orthogonal splitting, let p>=||P|| and
d=alpha-p-b-mu>0. The mixed prime block vanishes, and the compact mixed
term costs at most 2b||v||||w||. The complementary term after subtracting
mu mass is at least d||w||^2. Completing a square proves the floor if

    K - (mu+b^2/d) G is positive semidefinite,

where K is the actual retained matrix of H and G the physical mass matrix.
The Lean scalar lemma is the corresponding last inequality, not a proof
of the operator assumptions or of the computed matrix sign.

**cyclotomic_norm.** In Z[z]/(z^4+1) with z=exp(i pi/4), every amplitude
numerator has four integer coefficients. Multiplication by z is the exact
signed permutation (a,b,c,d)->(-d,a,b,c). The real and imaginary components
are a+sqrt(2)(b-d)/2 and c+sqrt(2)(b+d)/2. Their squared norm is the
stated polynomial in sqrt(2). Given H Hadamards, global denominator
2^(H/2) normalizes the state. The sum of all path prefixes arriving at a
complete wire state is sufficient for every subsequent gate by linearity.
Induction over H/T/CNOT gate semantics therefore gives a state-merged
exact compiler using O(g 2^q) coefficient operations for q wires and g
gates. It uses O(2^q) four-integer records with O(H+1)-bit coefficients
and is not a polynomial-time bound in unrestricted q. No phase signs
are clipped. No quantum hardware or BQP collapse is claimed.

## Exact scope of the remaining Schur route

The preceding bounded-form estimate gives a sound whole-window certificate
when all analytic and numerical premises are discharged. It does not
give successful certificates cofinally. The existing all-complex-test
criterion needs, for every j, some n>=4j and mu>0 with WindowFloor(n/4,mu).
The original bounded filter complementary barrier is not removed by
Jensen grouping: alpha grows logarithmically with retained original
filter count, while the actual prime translation norm grows on the
exponential radius scale. See WeilCenteredSchurExhaustion.md.
Neither traversal positivity nor finite circuit success supplies the
cofinal arithmetic lower bound. The external Alpoge input is a separate
conditional supplier and must not be used circularly in a claimed
independent Schur proof.
