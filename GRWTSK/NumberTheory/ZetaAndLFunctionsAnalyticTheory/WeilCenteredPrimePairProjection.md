# An additive error bound for the actual distant-pair kernel

grwtsk contributors

Let \(h=e^{-\sqrt v}\), \(L=e^{\sqrt v}\) and \(I=[v,b]\), with \(b=3v/2\) or \(b=v+\log v\). Let \(d\eta(y)=\sum_p\delta_p(dy)-dy/\log y\) on \([2,\infty)\). Define
\[
 f_y(t)=\frac{t e^{-t/2}}h\,\mathbf 1_{[\log y-h,\log y]}(t),\quad
 W(y,z)=\langle f_y,f_z\rangle_{L^2(I)},\quad
 C_v(L)=\iint_{|y-z|>L}W(y,z)\,d\eta(y)d\eta(z).
\]
The two endpoint conventions give the same inner products. The actual ordinary count deficit \(Q\) satisfies \(Q(t)=-\int f_y(t)d\eta(y)\) almost everywhere. [Exact centering and positive-mass criterion](WeilCenteredPrimeCountPairs.md#which-prime-pairs-can-carry-an-exponential-second-moment)

## Averaging inside cells while retaining the separation restriction

Partition \([e^{v/2},e^{b/2}]\) into consecutive cells of length \(s\), truncating the last cell, and take their preimages under \(u=e^{t/2}\) in \(I\). Write \(J\) for one of these log-time intervals and \(P_s\) for the orthogonal projection onto the functions constant on each \(J\). For \(0<s\le1\) put
\[
 a_J(y)=\frac1h\int_{J\cap[\log y-h,\log y]} t e^{-t/2}\,dt,\qquad
 W_s(y,z)=\sum_J \frac{a_J(y)a_J(z)}{|J|},\qquad
 C_{v,s}(L)=\iint_{|y-z|>L}W_s(y,z)\,d\eta(y)d\eta(z).
\]
The one-dimensional integral is elementary, with primitive \(-2(t+2)e^{-t/2}\) before division by \(h\). The separation cutoff in \(C_{v,s}\) still uses the original \(y,z\).

Uniformly on every sufficiently late window,
\[
 \begin{split}
 C_v(L)-C_{v,s}(L)&=\sum_J\int_J |Q(t)-\overline Q_J|^2dt+
                O\!\left(v^2(1+L)s\,e^{-v/2}h^{-2}\right),\\
 \sum_J\int_J |Q(t)-\overline Q_J|^2dt
       &\ll v^3 h^{-2}(s+e^{-v/2})^2,\qquad
       \overline Q_J=|J|^{-1}\int_J Q .                                  \tag{1}
 \end{split}
\]
At \(s=1\), replacing the kernel by the cell averages changes the *signed distant-pair sum* by \(O(v^3 e^{2\sqrt v})\). At \(s=h^2\) the stronger bound is
\[
       |C_v(e^{\sqrt v})-C_{v,h^2}(e^{\sqrt v})|
                      \ll v^3 e^{-2\sqrt v}.                              \tag{2}
\]
It applies even if the two signed sums are large. This second choice needs at most \(1+e^{b/2+2\sqrt v}\) cells. A full cell at \(x=e^t\) has physical width comparable to \(\sqrt{x}\,e^{-2\sqrt v}\). No arithmetic assertion about pairs of primes is used in the compression.

To prove (1), write \(r_y=(1-P_s)f_y\). Then \(W-W_s=\langle r_y,r_z\rangle\). On the full square the integral of this kernel against \(\eta\otimes\eta\) is exactly \(\|(1-P_s)Q\|_2^2\). All measures have finite variation on the compact support in question. Orthogonality removes the cross term with the cell means, regardless of their size.

For the energy within a cell, take \(t,t'\in J\) and \(x=e^t\). We have \(|t'-t|\ll s/\sqrt{x}\) and \(|e^{t'}-x|\ll s\sqrt x\). The upper count endpoint moves by at most \(O(s\sqrt x)\) as well. The symmetric difference of the two physical intervals lies in two endpoint intervals. Its total prime and continuous mass is \(O(1+s\sqrt x)\), by counting integers. The original interval has total variation \(O(1+hx)\). Since the factor \(t e^{-t/2}/h\) changes by \(O(vs/(hx))\), these bounds give \(|Q(t')-Q(t)|\ll v(s+e^{-v/2})/h\) almost everywhere. Averaging over \(t'\) and integrating over \(I\) proves the second line of (1).

To restore the sharp separation cutoff, for \(e^v\le y\le e^{b+h}\) note that
\[
                      \|r_y\|_2^2\ll v^2 s/(h^2 y^{3/2}).
\]
The at most two cells containing an endpoint of the support of \(f_y\) have total length \(O(s/\sqrt y)\), and \(|f_y|\ll v/(h\sqrt y)\) on that support. On the interior cells the derivative satisfies the same bound. The cell lengths there are \(O(s/\sqrt y)\), and their total length is at most \(h\). Their contribution is \(O(v^2 s^2/(hy^2))\), also within the displayed bound. Cells cut by \(v\) or \(b\) can only shorten these estimates. Using \(2|\langle r_y,r_z\rangle|\le\|r_y\|_2^2+\|r_z\|_2^2\), the absolute contribution from \(|y-z|\le L\) is at most a constant times
\[
 (1+L) v^2 s h^{-2}\int_{e^v}^{e^{b+h}} y^{-3/2}\,d|\eta|(y)
 \ll (1+L)v^2 s h^{-2}e^{-v/2}.
\]
Here \(|\eta|\) has mass \(O(1+L)\) in any physical interval of length \(2L\), and the last integral is bounded by the sum and integral of \(y^{-3/2}\) using all integers. Subtraction from the full square proves (1) and then (2).

## The remaining cell means

On the full square the projected energy is the explicit nonnegative sum \(\sum_J |J|^{-1}|\int a_J\,d\eta|^2\). Taking \(s=1\), the earlier bound for the discarded close pairs and (1) give
\[
 \left|C_v(e^{\sqrt v})-\sum_J \frac{1}{|J|}
                 \left|\int a_J\,d\eta\right|^2\right|\ll v^3e^{2\sqrt v}.
\]
Thus a cofinal upper estimate for this sum would suffice. The cell estimates control the fluctuations *within* each cell. A constant input of size \(e^{dv}\) on the entire window, for any fixed \(d>0\), has zero within-cell variance and exponentially large energy in its means. For the prime measure the missing bound concerns precisely these means. The singular-series calculation identifies a different part of the same signed sum that already has subexponential size. End-to-end Lean verification and independent human review of (1)–(2) are NOT_RUN. [Sharp cutoff comparison](WeilCenteredPrimeCountPairs.md) · [Singular-series evaluation](WeilCenteredPrimePairSingularSeries.md)
