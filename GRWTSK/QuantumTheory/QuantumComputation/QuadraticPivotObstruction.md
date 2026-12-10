# When eliminating a pair of path bits produces a quartic

There are uniformly generated real measurement circuits with either deterministic output. An exact Gaussian elimination of part of their echo gives a cubic on 8m bits. On that cubic, any unmerged tree built from affine bit queries, cubic-preserving character pivots and the four-term Fourier expansion below, terminating in quadratic sums, needs at least 2^(m−2) leaves. Arbitrary affine coordinate changes are allowed at every node. Allowing degree four instead gives an exact polynomial-bit-time evaluation, even starting at the same cubic. The distinction concerns the representation and the rules permitted inside the computation.

## Recognizing a cubic-preserving nonlinear pivot

Use the Boolean ring with addition modulo two and x²=x. Write G(F) for the unnormalized integer sum of (−1)^F. In coordinates s,t,w, a pair with constant second difference one has the unique decomposition

    F = st + s A(w) + t B(w) + C(w).

Here A,B have degree at most two and C has degree at most three. Summing s forces t=A(w), so G(F)=2G(C+AB). The factor two counts the agreeing s terms. This is the scalar form of nonlinear character substitution in the path-sum calculus. [Amy, Figure 2 and Proposition 3.1](https://arxiv.org/pdf/1805.06908) · [Weighted pivot identity in Lean](EchoCharacterElimination.lean)

Let T be the alternating third difference of F. For independent directions u,v giving the s,t axes, the second difference is constant exactly when T(u,v,−)=0. On the quotient by their span, the two-forms P=T(u,−,−) and Q=T(v,−,−) give the squarefree quadratic parts of A and B. The degree-four part of AB is P∧Q. Indeed the coefficient at four distinct indices is the sum over assignments of two indices to each factor. Repeated indices reduce to lower degree. Consequently the pivot preserves degree at most three exactly when P∧Q=0. This criterion survives translation and any choice of affine complement.

For a given nonzero u, one can search **all** v in polynomial bit time. Solve the linear equations T(u,v,−)=0 and P∧T(v,−,−)=0. On this solution space the function v ↦ ΔᵤF(v)+ΔᵤF(0) is linear since the polar form of the quadratic ΔᵤF vanishes there. Test that functional on a basis. A value of one supplies v independent of u and the required constant second difference. All entries require at most a polynomial number of binary operations in the explicit cubic dimension. This searches over all second directions for each given first direction. Searching an arbitrary first direction by enumerating the vector space costs exponential time.

**Rank lemma.** On any binary vector space, if an alternating two-form P has rank at least six, the kernel of B ↦ P∧B on two-forms consists exactly of 0 and P. In a Darboux basis write P as the sum of r ≥ 3 disjoint coordinate pairs. For a coefficient of B indexed by two coordinates which do not comprise a whole such pair, choose a pair disjoint from them. The quartet then contains only that whole pair of P, so the coefficient of P∧B on it is the specified coefficient of B. Hence all those coefficients of B vanish. For a quartet consisting of two whole pairs, the two corresponding coefficients of B must agree. This accounts for coordinates in the radical as well. Conversely P∧P=0 by cancellation in characteristic two.

## A one-bit measurement using a rank-one matrix

Let K have q=2^m elements, m ≥ 3. Write χ(k)=(−1)^Tr(k) for the absolute trace character and ⟨A,P⟩=Tr(Σᵢⱼ AᵢⱼPᵢⱼ) for the nondegenerate binary pairing on 2-by-2 matrices over K. Encode the input/output sides of a binary Hadamard transform in trace-dual bases so its signs are (−1)^⟨A,P⟩. A fixed field encoding and its trace-dual basis are computable by binary elimination. An explicit uniform infinite sequence uses m=1,2,4,8,… . Starting at K=F₂ with α=1 of absolute trace one, adjoin u satisfying u²+u=α and take the new α to be uα. The polynomial is irreducible because the image of x↦x²+x is the trace-zero hyperplane. The relative trace of u is one, preserving the stipulated absolute trace. Tower arithmetic and conversion to binary gate coefficients have polynomial bit cost in m. For all positive m, Shoup also gives a deterministic polynomial-time field construction in fixed characteristic. [Shoup, Theorem 3.2](https://www.shoup.net/papers/detirred.pdf#page=8)

Use registers Y=(a₁,a₂,b₁,b₂)∈K⁴, X∈K^(2×2), and one bit t. Let π(Y) be the matrix with entries aᵢbⱼ and let Q(P)=Tr(P₁₁P₂₂+P₁₂P₂₁). Choose a bit ε. Start on a zero input and apply these gates.

1. Apply Hadamards to all 8m+1 bits. Apply the diagonal sign (−1)^⟨X,π(Y)⟩.
2. Apply a Hadamard on each bit of X. For each Y the resulting register label is P=π(Y), by binary character orthogonality.
3. Apply the sign (−1)^[t(Q(P)+ε)], then a Hadamard on t. Read bit t.

The phases have binary degree at most three. Their gate lists use polynomially many Z, CZ and CCZ gates. Since det π(Y)=0 for all Y, the computed bit equals ε with certainty. Thus both sides of the decision promise occur. The construction remains valid with an arbitrary efficiently supplied calibration bit ε for each input. By itself this family implements an easy decision.

## Two exact evaluations of the same signed gap

In the literal echo U†ZₜU the full boundary Hadamards leave h=8m+2 internal Hadamards and N=16m+3 path variables. Its denominator is 4q¹². Write x,x' for the two outer labels of the X register, P for its middle label, and k,s,k' for the three labels of t. The raw phase is

    ⟨x+x', P+π(Y)⟩ + s(k+k'+1) + (k+k')(Q(P)+ε).

Summing s forces k'=k+1, then k is free. Change variables to A=x+x' and x', and sum the free x'. The net gap factor is 4q⁴. The normalized expectation becomes q^(−8) times the gap of ⟨A,P+π(Y)⟩+Q(P)+ε. This tracks all variables, including the free ones. [Montanaro, Proposition 1](https://arxiv.org/pdf/1607.08473)

**First eliminate P.** For α,β in K, Σ_{p,r} χ(pr+αp+βr)=qχ(αβ). Applying this twice gives a gap factor q². The residual and normalized expectation are

    gε(A,Y) = ⟨A,π(Y)⟩ + Q(A) + ε,
    E = q^(−6) G(gε) = q² mean((−1)^gε).

These are affine-character steps because the P register has a quadratic phase with affine external coefficients. The operator is the original single-bit measurement echo, and gε is its reduced scalar representation.

**Instead allow a temporary quartic.** Even at gε itself, pair the A₁₁,A₂₂ registers and the A₁₂,A₂₁ registers. Applying the same identity with the quadratic external coefficients πᵢⱼ(Y) gives q² times the gap on Y of Q(π(Y))+ε. The two quartic field products are both a₁a₂b₁b₂ and cancel. Hence G(gε)=(−1)^ε q⁶ and p=(1−E)/2=ε. In binary coordinates the trace pairs can be brought to dual form and summed bit by bit. Intermediate residuals have degree at most four, with O((m+1)^4) squarefree coefficient slots. Each substitution, coefficient cancellation and integer factor update takes polynomial bit time. This calculation uses the algebraic expression for gε and needs no enumeration of field elements or paths.

More generally, if explicit coordinates exhibit F=Σᵢ sᵢ(tᵢ+Aᵢ(w))+C(t,w), the whole block gives 2^k G(C(A(w),w)) for k pairs. The Aᵢ may be quadratic and C cubic, yielding degree at most six. All replacements can be expanded and cancellations computed in polynomial bit time. Repeating blocks stays polynomial per step under a fixed bound on the current degrees, because one simultaneous substitution then produces at most a fixed degree before cancellation. Efficient discovery and total branch and error budgets are additional requirements. The companion Lean theorem proves the register substitution for an arbitrary finite right-hand side and arbitrary integer weights. [Checked block substitution](QuadraticPivotBlock.lean) · [Signed accounting for mixed reductions](MixedCharacterFrontier.md)

## A uniform signed estimator for the whole register construction

Allow **any** explicitly given quadratic binary map π on s uniform data bits, and any quadratic Boolean readout Q(P,Y) on its output register and the data. Keep the first phase X·π(Y), the Hadamards on X, and the controlled sign (−1)^[tQ(P,Y)]. Character orthogonality still computes P=π(Y), so the exact echo is the *unscaled* uniform sign mean of Q(π(Y),Y). The resulting Boolean polynomial has degree at most four for every map and readout in this class. A nonzero quartic is allowed. No rank condition, small hitting set, or exact quartic gap oracle is needed.

Viola's degree-four sign generator gives a deterministic additive probability estimator. XOR four independent small-bias vectors, each with linear bias at most 2^(−56); the resulting sign-mean error is at most 16 (2^(−56))^(1/8) = 1/8, hence output-probability error at most 1/16. For example the finite-field generator of the character elimination note uses a field degree k=ceil(log₂(s+1))+56, with two k-bit elements per small-bias vector. Enumerate all 8k seed bits and evaluate the explicit map and readout for each seed. Construction of the field, evaluation per seed, storage of the signed integer accumulator, and final dyadic division give polynomial bit time in the circuit encoding. The enumeration has a large constant. The guarantee follows from the generator theorem; the finite fixture below checks the path identity. [Viola, Theorem 2](https://www.khoury.northeastern.edu/home/viola/papers/d.pdf) · [Pinned formal sign bound and uniformity](TotalLanguageEchoSigns.md)

The same proof applies to a fixed number of such coherent computations of quadratic maps into fresh registers, retaining earlier labels and performing a final quadratic readout. Each map doubles the upper bound on the degree in the original uniform bits. For fixed depth the final degree and number of independent generators are constants. Circuits with further interference between distinct data labels need another argument.

## A total-leaf bound in every affine basis

The top differential of gε is the binary trace of the alternating K-trilinear form T₀ obtained from Σᵢⱼ Aᵢⱼaᵢbⱼ. Its radical over K is zero. Testing a purported radical vector against an a-direction and a b-direction isolates each matrix entry of that vector. Testing against a matrix direction and a b-direction isolates its a-components. A matrix direction paired with an a-direction isolates its b-components. For any nonzero u the K-alternating two-form T₀(u,−,−) therefore has rank at least two. Its traced binary form has the same radical as a set. If its field pairing is nonzero on a witness w, field multiples of w detect it under the nondegenerate trace pairing. Its binary rank is thus at least 2m.

On any affine restriction of codimension c the third form restricts by pullback. For each surviving nonzero direction, restricting its contraction to the slice loses at most 2c in rank, by deleting c rows and c columns in an adapted basis. Therefore all nonzero contractions there have rank at least 2m−2c. For c ≤ m−3 this lower bound is at least six. There is no affine character direction or quadratic terminal. For a candidate pair u,v with constant second difference, both contractions descend to the quotient by the pair. Their ranks are unchanged there. The rank lemma makes a vanishing wedge imply equal contractions, since neither is zero. This would put u+v in the radical, contradicting the rank bound. Thus no such pair has a cubic-preserving nonlinear substitution either.

Specify the tree cost model. An affine bit query branches twice at codimension one. A coupled pair that would produce a quartic may instead branch four ways, using

    G(st+sA+tB+C) = G(C)+G(C+A)+G(C+B)−G(C+A+B).

All four child cubic parts are restrictions of the parent's cubic part to the common codimension-two complement. The same assertion holds for expanding an uncoupled pair with zero constant second difference by summing its four assignments. Allow arbitrary affine changes at every node, free-bit deletions, affine and cubic-preserving character pivots, and exact quadratic terminals. On gε, along every branch until total codimension reaches m−2, only the two- or four-child operations are possible. Lower terms and translations have no effect on this argument. Assign a node reached at codimension c weight 2^(−c) while following these operations. The weights are conserved at every split. The first nodes reaching the threshold have total weight one and each has weight at most 2^(−(m−2)). Thus at least 2^(m−2) nodes occur there, and every finished unmerged tree has at least that many leaves. This is a lower bound on total work in this tree model, even when the strategy chooses queries and bases adaptively. The starting polynomial is the exhibited echo residual. Schedules acting on the raw paths before this residual is formed, shared subproblems, block identities, and growth to higher degrees have different costs.

In particular gε has zero third radical and nonzero gap. The affine reductions displayed from the literal echo to this core are therefore exhaustive. The confluence theorem for nonzero gaps gives an affinely isomorphic residual for every schedule that exhausts affine characters before starting the mixed tree. This extension still allows a different outcome when nonlinear contractions are used earlier. [Affine pivot confluence](AffinePivotConfluence.md)

The exponential tree bound here even survives pruning any genuinely zero subproblem before the threshold. To see this, twist the full sign by an arbitrary linear character with coefficients L on A and α,β on a,b, and set ε=0 for the magnitude. Summing A introduces q²χ(det(π(Y)+L)). Since det π vanishes, the residual is a bilinear form in a,b with matrix formed by swapping the diagonal entries and the off-diagonal entries of L, plus linear and constant terms. For L nonzero this matrix has field rank at least one, giving twisted gap magnitude at most q⁵ by summing a. For L=0 and a nonzero linear twist on Y the gap is zero. The unperturbed gap is q⁶ up to its known sign. On a codimension-c affine slice its signed gap is 2^(−c) times a signed sum of the 2^c twists in its annihilator, with the unperturbed one entering positively. Its magnitude is at least 2^(−c)(q⁶−(2^c−1)q⁵)>0 when c≤m. Each child in the four-term rule is an affine restriction up to an overall sign, since fixing s,t selects C+sA+tB plus the fixed st. This proves the claimed nonvanishing for all those nodes. It also illustrates how scalar sign information can be much easier than an exact reduction tree.

## What absolute approximation can certify

For a codimension-c affine piece W with c<m, and any quadratic q₀ on W, write ψ=(−1)^(gε+q₀). Squaring its mean gives the mean over shifts d in the direction space of W of the sign mean of Δ_d(gε+q₀). A quadratic sign with binary polar rank R has mean zero or magnitude 2^(−R/2), by hyperbolic-pair elimination. Using the rank bound above for nonzero d gives

    |mean_W ψ|² ≤ 2^(−(8m−c)) + 2^(−m+c).

Consequently the absolute correlation on the full uniform domain of (−1)^gε with any indicator of an affine piece times a quadratic sign is at most √2·2^(−m/2). This follows by multiplying by 2^(−c); for c≥m the piece's mass alone suffices. The result also bounds *signed* combinations of these atoms by √2·2^(−m/2) times their total absolute coefficient weight.

A sharper bound for a full-domain quadratic twist uses the ranks of individual directions. Write a field direction as (M,u,w), with u,w in K² in the two data registers. In its contracted two-form the matrix-to-data block has rank equal to that of (p,s) ↦ u sᵀ + p wᵀ. If u and w are both nonzero its kernel consists of (λu,λw), so it has rank three. If exactly one is nonzero it has rank two. The matrix-to-matrix block is zero. An alternating matrix with that zero diagonal block and off-diagonal block of rank k has full rank at least 2k, by restricting to a nonsingular k-by-k minor and the opposite minor. Tracing to binary coordinates multiplies the ranks by m. Averaging the derivative bound for the three cases (both nonzero, exactly one, both zero) gives squared correlation at most

    (1−q^(−2))² q^(−3) + 2q^(−2)(1−q^(−2))q^(−2) + q^(−4)
       ≤ q^(−3) + 3q^(−4).

Extend any quadratic phase on a slice to a quadratic on the full space. The slice indicator is an average of signed linear characters from its annihilator. Every resulting full-domain twist has the same correlation bound, so each quadratic affine atom has absolute *ambient* correlation at most 2q^(−3/2).

Suppose an estimate for E uses a signed combination H of these atoms and certifies error by the absolute residual on paths, i.e. q² mean |(−1)^gε − H| ≤ 1/4. Then its probability error is at most 1/8. Its correlation with the true sign is at least 1−1/(4q²), so its absolute coefficient weight must be at least (1−1/(4q²)) q^(3/2)/2. A partition with one quadratic sign per leaf therefore needs exponentially many pieces even for this approximation certificate. The bound on coefficient weight alone does not imply an exponential count when coefficients can be large. An algorithm controlling only the scalar signed error can exploit the cancellation above at polynomial cost.

The standard-library fixture checks all 65,792 linear twists at m=1,2, eight integer-amplitude circuit probabilities including a readout with a surviving quartic, 711 contraction ranks across four fields, 1,134 fixed-direction searches compared with truth-table elimination, and four exterior-product kernels. Lean 4.34.1 checked the finite-register delta and block substitution with warnings as errors. Module-local kernel replay passed; the two statements use propext, Classical.choice and Quot.sound. The tree, correlation and complexity bounds are analytical arguments. The example establishes no lower bound on deterministic algorithms for arbitrary BQP languages. [Verification fixture](../../../verification/quadratic_pivot_obstruction.py)
