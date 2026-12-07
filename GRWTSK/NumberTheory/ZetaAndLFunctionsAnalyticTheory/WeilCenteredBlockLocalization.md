# How much a translated window certificate pays for distant cells

grwtsk contributors

For a finite decomposition of a centered Weil test into integer-indexed pieces, certificates on all translated windows of \(m\) consecutive pieces give a lower margin \(\mu-B/m\). Here \(B\) bounds the weighted sum of mixed interactions missing from those certificates. The [Lean module](WeilCenteredBlockLocalization.lean) also proves an obstruction to bounding the absolute interactions uniformly.

## Exact counts and the local decision

Write \(f=\sum_{i\in E} f_i\), where \(E\subset\mathbb Z\) is finite and every \(f_i\) is a smooth compactly supported complex test. For each integer start \(s\) set \(D_s=E\cap[s,s+m)\). Use every translate meeting \(E\), including those extending past an endpoint. The number of starts containing both \(i\) and \(j\) equals \((m-|i-j|)_+\), since the eligible starts are the intersection of \((i-m,i]\) and \((j-m,j]\). Each diagonal occurs \(m\) times. Each ordered pair is missing exactly \(\min(m,|i-j|)\) times. [Exact weighted double sum](WeilCenteredBlockLocalization.provenance/sum_localized.md).

Choose feature vectors \(Y_i\) in a complex Hilbert space and form the signed residual
\[
 q_{ij}=\Re\mathcal B(f_i,f_j)-\Re\langle Y_i,Y_j\rangle,
\]
where \(\mathcal B\) is the full centered arithmetic pairing. Suppose every local residual diagonal \(\sum_{i,j\in D_s}q_{ij}\) is bounded below by \(\mu\sum_{i\in D_s}e_i\), with \(e_i\ge0\). For distinct cells use bounds \(q_{ij}\ge-c_{ij}(e_i+e_j)/2\) with symmetric \(c_{ij}\), and finite row budgets
\[
 \sum_{j\in E}\min(m,|i-j|)\,c_{ij}\le B\qquad(i\in E).
\]
Sum the local estimates, then interchange \(i,j\) in half of the missing interaction charge. Each mass costs at most \(B\). Restoring the global square gives
\[
 \mathcal Q(f)\ge\left\|\sum_iY_i\right\|^2+(\mu-B/m)\sum_i e_i .
\]
Full arithmetic window certificates apply directly for \(Y_i=0\). Retaining other features requires local lower bounds after subtracting their squared norms. For overlapping smooth pieces, the local mass estimate must use their actual sum. In particular, if \(f_i=\phi_i f\) with real nonnegative cutoffs, then \(\|\sum_{i\in D_s}f_i\|_2^2\ge\sum_{i\in D_s}\|f_i\|_2^2\) pointwise under the integral. [Gram-corrected arithmetic bound](WeilCenteredBlockLocalization.provenance/arithmetic_floor_after_gram.md).

## Prime sparsity and the residual budget

For the bounded transfer operator on a disjoint grid of \(N\) half-open cells of width \(h>0\), write the positive displacement of one prime power as \(\log(p^r)/h=q+\theta\) with integer \(q\) and \(0\le\theta<1\). Up to endpoints, lengths \(h(1-\theta)\) and \(h\theta\) from cell \(i\) land in cells \(i+q\) and \(i+q+1\). The positive shift has \((N-q)_+\) directed pairs of the first type and, when \(\theta>0\), \((N-q-1)_+\) of the second. Its adjoint reverses the orientations. These counts bound the work for one displacement. Accumulation over displacements and the pole contribution still enter the signed residual estimate. [Exact split](WeilCenteredBlockLocalization.provenance/shift_offset_exact.md) and [finite pair count](WeilCenteredBlockLocalization.provenance/pair_count_at_offset.md).

## Why absolute charges fail on unrestricted translates

Assume RH and choose a smooth test with \(\mathcal Q(f)>0\). For a fixed step \(t>0\), the real pairing of \(f\) with its translate by \(nt\) is the real part of
\[
 K(n)=\sum_\rho m_\rho |F(\rho)|^2 e^{int\,\Im\rho}.
\]
The weights sum absolutely to \(\mathcal Q(f)\). Powers of the phase vector in the compact product of unit circles have the identity as a cluster point along unbounded positive integers. Absolute summability makes evaluation continuous there. Thus \(\Re K(n)>\mathcal Q(f)/2\) at infinitely many \(n\). For any \(m>0\) and finite budget one can select sufficiently many such \(n\ge m\) so their absolute row charge exceeds the budget. Negating all selected translates gives the corresponding adverse sign against the unshifted anchor. [Recurrence of the actual Weil pairing](WeilCenteredBlockLocalization.provenance/translated_correlation_recurrence.md) and [unbounded finite row charges](WeilCenteredBlockLocalization.provenance/translated_absolute_row_unbounded.md).

For the displayed gluing test one needs \(B/m\le\mu\), where the local margin may itself shrink with support width. A family of signed residual estimates meeting this condition on arbitrarily large arithmetic windows remains open. [Window margin upper bound](WeilCenteredSchurMargin.md).
