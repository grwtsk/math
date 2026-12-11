# Coefficient queries in succinct finite-field shift equivalence

For arbitrary division-free circuits over $\mathbb F_2$, evaluating the binary digit polynomial at one prescribed Boolean input is already $\oplus\mathrm P$-hard. So is evaluating a single Hasse derivative of power-of-two order at zero. These obstructions apply even to univariate products of binary-exponent binomials and a monomial. On exactly this univariate source over $\mathbb F_2$, shift *equivalence* reduces to two ordinary polynomial identity tests, for shifts zero and one. Thus solving the decision problem need not expose the hard intermediate coefficients.

The sparse shift algorithm at revision `c598db18` replaces a monomial $X^e$ by the squarefree monomial $\prod_{j:e_j=1}Y_j$, with $e_j$ the binary digits of $e$. On a written sparse list this costs polynomial time and the translated coefficient constraints can be computed without expanding the translate. A circuit with many multiplications on the same variable does not supply such a list. Dvir, Oliveira and Shpilka's Theorem 1.5 uses homogeneous components and derivatives, takes time polynomial in the numerical degree, and assumes characteristic zero or greater than that degree. Passing from $\mathbb F_2$ to $\mathbb F_{2^m}$ increases the number of evaluation points while preserving characteristic two. [Sparse source and hypotheses](https://github.com/grwtsk/math/blob/c598db1861bd52cd57b0afb3c63e0de5c9fc39c9/GRWTSK/FieldTheoryAndPolynomials/SparsePolynomialShifts.md) · [Succinct circuit encoding](https://github.com/grwtsk/math/blob/c598db1861bd52cd57b0afb3c63e0de5c9fc39c9/GRWTSK/QuantumTheory/QuantumComputation/SuccinctFormalShifts.md) · [Dvir, Oliveira and Shpilka, Theorem 1.5](https://www.cs.princeton.edu/~zdvir/papers/DOS13.pdf#page=5)

## Isolating one coefficient with one digit query

Take positive binary-encoded integers $a_1,\ldots,a_l$ and target $t\ge0$. Define
$$
 F(X)=\prod_{i=1}^l(1+X^{a_i}),\qquad S=\sum_i a_i .
$$
The coefficient $[X^t]F$ over $\mathbb F_2$ is the parity of the number of indexed subsets of weights summing to $t$. A circuit with additions and multiplications constructs each power by repeated squaring in $O(\log(1+a_i))$ gates.

Here is a parsimonious reduction from 3-CNF satisfiability. Use one decimal digit column per variable and per clause. For each variable create a true weight and a false weight, each with one in its variable column. In a clause column give each weight the number of literal occurrences it satisfies for that variable value. For each clause add two independent slack weights with digits one and two in that column alone. The target has variable digits one and clause digits four. Even choosing every available weight makes each clause digit at most six, so there are no carries. The variable columns force exactly one truth value per variable. A clause satisfied in $j=1,2,3$ positions has exactly one choice of slack digits totaling $4-j$; an unsatisfied clause has none. Thus the construction preserves the exact count, and binary writing of the resulting integers costs polynomially many bits. Parity-3SAT is $\oplus\mathrm P$-complete by the parsimonious computation-tableau or deterministic-gate encoding of a Boolean verifier. [Koiran and Perifel, general fixed-characteristic coefficient complexity](https://doi.org/10.1016/j.tcs.2007.08.008)

Choose $R=2^k>S+t+1$ with $k$ of order $\log(2+S+t)$, and form
$$
 P(X)=X^{R-1-t}(1+X)F(X).
$$
It has degree less than $2R$. In the digit encoding of $P$, evaluate at $Y_0=\cdots=Y_{k-1}=1$, $Y_k=0$. A monomial survives precisely when its exponent is less than $R$. Hence this single query returns
$$
 \sum_{j<R}[X^j]P
 =\sum_{i=0}^{t}\big([X^i]F+[X^{i-1}]F\big)
 =[X^t]F.
$$
The coefficient at exponent $-1$ is zero. This proves hardness for the fixed form of query “all low coordinates one, highest coordinate zero.” If additional leading digit positions are present in the supplied syntactic bound, set them to one. In particular an algorithm that constructs any polynomial-size, evaluable circuit for the full digit polynomial in deterministic polynomial time would put $\oplus\mathrm P$ in P. This does not rule out nonuniform circuit existence.

For a Hasse derivative, $D^{(j)}F(0)=[X^j]F$ by its binomial coefficient formula. The same reduction works when the requested order is constrained to be a power of two. Use $D^{(R)}(X^{R-t}F)(0)$. A formal circuit for that entire derivative would give the hard bit by evaluation at zero. An ordinary iterated derivative behaves differently in characteristic two, where the second derivative of every univariate polynomial vanishes. [Lean coefficient and cutoff identities](SuccinctDigitObstructions.lean)

## What a degree oracle supplies

Let $\mathrm{DegSLP}_2$ ask whether the actual degree of a univariate binary circuit polynomial is at most a binary threshold, with $\deg 0=-\infty$. This oracle decides ordinary formal PIT. For univariate $C$, test $\deg(XC)\le0$. For multivariate $C$, first substitute $X_i=T^{(D+1)^{i-1}}$ for a syntactic degree bound $D\ge1$. Distinct possible monomials receive distinct exponents and repeated squaring implements the substitutions with polynomially many gates.

An oracle for the order of vanishing at zero gives an equivalent degree-threshold test. Assign each gate its syntactic bound $d$ (zero for constants, one for the variable, maximum at addition, sum at multiplication). Build the reversed polynomial $T^d C(1/T)$ at each gate. At a product multiply the reversed children. At a sum multiply each reversed child by $T^{d-d_i}$ before adding. All binary bounds and powers have polynomial bit cost. At a nonzero output the valuation of the reversal is $d-\deg C$. Reversing interchanges the roles of the minimum and maximum exponents, with zero handled by the conventions $+\infty$ and $-\infty$. A valuation threshold $\operatorname{ord}_0 C\ge j$ tests vanishing modulo $T^j$. A binary $j$ can specify a quotient algebra with exponentially many basis elements.

A highest coefficient can be found by a degree test in a setting where an arbitrary coefficient cannot. If $\deg C\le j$ is already known, then $[T^j]C$ is exactly the bit $[\deg C=j]$. On the hard family $P$ above, the total degree is $R-t+S$ and the valuation is $R-1-t$, independently of the cancellations in its interior. For weights $(1,4)$ and $(2,3)$, take $t=1$ and $R=8$. The two polynomials have the same degree and valuation and opposite digit-query answers. This example rules out reading the desired interior bit from these two endpoint values alone.

Koiran and Perifel give a $\mathrm{coNP}^{\oplus\mathrm P}$ upper bound for binary degree thresholds in characteristic two, and P-hardness under logspace reductions. Kayal's degree algorithm uses randomized reduction **from degree to coefficients**. The coefficient lower bound above does not prove $\oplus\mathrm P$-hardness for degree testing or shift equivalence. Unrestricted binary formal PIT itself is in coRP. Random evaluation in an explicit extension of size at least four times the syntactic degree has small error and uses polynomially many bits. Thus a polynomial-time Turing reduction from the hard digit or Hasse evaluation to ordinary field PIT would imply $\oplus\mathrm P\subseteq\mathrm{BPP}$ by per-query amplification, including for adaptive reductions. Extra degree information remains a separate assumption. [Koiran and Perifel, §5](https://fileserver-az.core.ac.uk/download/52328879.pdf#page=15) · [Kayal, Theorem 14](https://eccc.weizmann.ac.il/report/2010/073/download/#page=11)

## Taking differences or multiplying over every translation

Let $C$ be the binary arithmetization of a 3-CNF formula on $n$ variables with $m$ clauses. A clause is one plus the product of its unsatisfied-literal indicators, and the formula is the product of the clauses. It agrees with the Boolean truth table and has formal degree at most $3m$. Write $\Delta_i C(X)=C(X+e_i)+C(X)$ for the coordinate finite difference. Expanding one difference per coordinate gives
$$
 (\Delta_n\cdots\Delta_1 C)(0)=\sum_{v\in\mathbb F_2^n}C(v)=\#\mathrm{SAT}(C)\pmod2 .
$$
So even evaluating that particular mixed finite difference at a single public point is $\oplus\mathrm P$-hard, using only unit-coordinate directions in a fixed order and polynomial formal degree. The cost of forming all iterated differences cannot be counted as the cost of one translated-circuit subtraction.

The polynomial ring is a domain, so the polynomial $\prod_{s\in\mathbb F_2^n}(C_0(X+s)-C_1(X))$ vanishes identically exactly when the input pair is shift-equivalent. The displayed product has exponentially many factors. Its value at $X=0$ with $C_0=C$ and $C_1=1$ is one precisely when the Boolean formula is unsatisfiable. Thus even this one-point evaluation is coNP-hard, and a deterministic polynomial-time constructor of an ordinary polynomial-size circuit computing the entire product would imply P = NP. Formal shift equivalence to the constant one, by contrast, is exactly the identity $C\equiv1$ because translation is invertible. The evaluation at zero and the identity of the orbit product are different questions. These reductions isolate specific obstacles to constructing an intermediate representation. A procedure that decides only the shift language can avoid them.

Lean 4.34.1 checked the Hasse coefficient at zero and the two cumulative coefficient identities with warnings as errors against Mathlib revision `d13f23b723b8a846827a245b89c10fc7d3f11612`. Fresh kernel replay passed. All three theorems transitively use `propext`, `Classical.choice` and `Quot.sound`. The counting and complexity reductions are analytical. A separate fixture checked all underlying exact counts, digit queries, finite differences and orbit products on 387 small formulas, including repeated literals and unsatisfiable inputs. It also checked the degree/valuation counterexample and two 4,097-bit target indices. Run `python3 -B verification/succinct_digit_obstructions.py`. [Finite verifier](../../../verification/succinct_digit_obstructions.py)
