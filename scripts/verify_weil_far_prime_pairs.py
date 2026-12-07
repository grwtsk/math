"""Enclose the distant-pair statistic, singular-series model and lattice remainder.

grwtsk contributors

The exact full window is v=log(64), b=log(512)=3v/2, h=exp(-sqrt(v)),
L=1/h. No selection of a theta crossing enters this finite calculation.
Run: uv run --no-project --with python-flint==0.9.0 scripts/verify_weil_far_prime_pairs.py
"""

from math import isqrt

from flint import acb, arb, ctx


def require(test, message):
    if not test:
        raise SystemExit(f"Verification failed: {message}")


def singular_series(last_shift):
    """Enclose all parity and odd-prime factors, including the infinite product tail."""
    cutoff = max(1_000_000, last_shift)
    sieve = bytearray(b"\x01") * (cutoff + 1)
    for p in range(2, isqrt(cutoff) + 1):
        if sieve[p]:
            sieve[p * p::p] = bytes((cutoff - p * p) // p + 1)
    product = arb(1)
    multipliers = [arb(0)] + [arb(0) if d % 2 else arb(2) for d in range(1, last_shift + 1)]
    for p in range(3, cutoff + 1, 2):
        if sieve[p]:
            product *= 1 - arb(1) / (p - 1)**2
            for d in range(2 * p, last_shift + 1, 2 * p):
                multipliers[d] *= arb(p - 1) / (p - 2)
    # For p > cutoff, p-1 >= cutoff. Extending the tail product to all
    # integer denominators j >= cutoff gives (cutoff-1)/cutoff by telescoping.
    twin_constant = product * (arb(cutoff - 1) / cutoff).union(1)
    return twin_constant, [factor * twin_constant for factor in multipliers]


def weight_primitive(x, log_x, h):
    """Primitive of (log x)^2/(h^2 x^2) dx, also for complex quadrature."""
    return -(log_x**2 + 2 * log_x + 2) / (h**2 * x)


def lattice_and_model(start, end, h, expansion, separation, primes):
    first = int(separation.floor().unique_fmpz()) + 1
    last = int(((expansion - 1) * end).floor().unique_fmpz())
    top = int((expansion * end).floor().unique_fmpz())
    require(first - 1 < separation < first, "strict lattice separation")
    twin_constant, series = singular_series(last)
    prime_set = set(primes)
    g = {n: 1 / arb(n).log() for n in range(start + 1, top + 1)}
    a = {n: int(n in prime_set) - weight for n, weight in g.items()}
    upper_weight, lower_weight = {}, {}
    for n in g:
        upper = arb(min(n, end))
        lower = (arb(n) / expansion).max(start)
        upper_weight[n] = weight_primitive(upper, upper.log(), h)
        lower_weight[n] = weight_primitive(lower, lower.log(), h)

    remainder, model = arb(0), arb(0)
    for d in range(first, last + 1):
        centered, background = arb(0), arb(0)
        for n in range(start + 1, top - d + 1):
            # The joint support in x is [max(start,(n+d)/exp(h)), min(n,end)].
            w = (upper_weight[n] - lower_weight[n + d]).max(0)
            centered += w * a[n] * a[n + d]
            background += w * g[n] * g[n + d]
        remainder += 2 * (centered - (series[d] - 1) * background)

        if d % 2:
            continue
        # Fubini gives the uncentered model contribution at this shift:
        # 2*S(d)*integral W(y,y+d)/(log(y)*log(y+d)) dy. The overlap
        # endpoints change formulas only at the two interior cuts below.
        left = (arb(d) / (expansion - 1)).max(start)
        right = expansion * end - d
        require(left < right, "positive continuous support")
        cuts = [left, right]
        for cut in (expansion * start - d, arb(end)):
            if left < cut < right:
                cuts.append(cut)
            else:
                require(cut < left or right < cut, "undecided continuous support cut")
        cuts.sort()
        for lower, upper in zip(cuts, cuts[1:]):
            middle = (lower + upper) / 2
            moving_lower = expansion * start < middle + d
            moving_upper = middle < end
            require(moving_lower or middle + d < expansion * start, "lower support branch")
            require(moving_upper or end < middle, "upper support branch")

            def integrand(y, analytic):
                lo = (y + d) / expansion if moving_lower else acb(start)
                hi = y if moving_upper else acb(end)
                w = weight_primitive(hi, hi.log(analytic=analytic), h)
                w -= weight_primitive(lo, lo.log(analytic=analytic), h)
                return w / (y.log(analytic=analytic) * (y + d).log(analytic=analytic))

            part = acb.integral(integrand, lower, upper, rel_tol=1e-15, abs_tol=1e-15)
            require(part.is_finite() and part.imag.contains(0), "continuous shift integral")
            model += 2 * series[d] * part.real
    return twin_constant, remainder, model


def continuous_pairs(left, right, separation):
    """Enclose both orderings of the separated continuous pairs on [left,right]."""
    width = (right - left - separation).max(0)
    if width == 0:
        return arb(0)
    # Integrate 2*(li(right)-li(y+L))/log(y) up to right-L. The two
    # factors are nonnegative, decreasing and convex there, as is their
    # product. Midpoints give a lower bound and trapezoids an upper bound.
    # Eight equal panels suffice. A zero width contributes zero.
    step = width / 8
    endpoint_density = 1 / right.log()

    # Inside each panel, bound the integral of 1/log(z) from y+L to
    # right by its own midpoint and trapezoid. This convexity step avoids
    # repeatedly evaluating logarithmic integrals at quadrature nodes.
    def midpoint_value(y):
        start = y + separation
        return (right - start) / (y.log() * ((start + right) / 2).log())

    def trapezoid_value(y):
        start = y + separation
        return (right - start) * (1 / start.log() + endpoint_density) / (2 * y.log())

    lower = sum(midpoint_value(left + (2 * k + 1) * step / 2) for k in range(8))
    upper = (trapezoid_value(left) + trapezoid_value(left + width)) / 2
    upper += sum(trapezoid_value(left + k * step) for k in range(1, 8))
    return (2 * step * lower).union(2 * step * upper)


def main(precision=160):
    ctx.prec = precision
    start, end = 64, 512
    h = (-arb(start).log().sqrt()).exp()
    expansion, separation = h.exp(), 1 / h
    require(7 < separation < 8 and expansion * end < 600, "finite geometry")
    primes = [p for p in range(start + 1, 600) if all(p % d for d in range(2, isqrt(p) + 1))]
    # As x varies, prime membership changes only at p and p/exp(h).
    # The dyadic subdivision controls the continuous integrals. All
    # breakpoints are sorted and checked with strict interval comparisons.
    mesh = 64
    points = [arb(k) / mesh for k in range(start * mesh, end * mesh + 1)]
    for p in primes:
        switch = arb(p) / expansion
        if start < switch < end:
            points.append(switch)
        else:
            require(switch < start or end < switch, "inconclusive breakpoint")
    points.sort()
    require(all(a < b for a, b in zip(points, points[1:])), "breakpoint ordering")
    bounds = {p: ((arb(p) - separation).li(), (arb(p) + separation).li()) for p in primes}

    def endpoint(x):
        y = expansion * x
        return x, y, x.li(), y.li(), weight_primitive(x, x.log(), h)

    pp, pm, mm = arb(0), arb(0), arb(0)
    left, y_left, li_left, li_y_left, initial = endpoint(points[0])
    for point in points[1:]:
        right, y_right, li_right, li_y_right, final = endpoint(point)
        weight = final - initial
        middle = (left + right) / 2
        top = expansion * middle
        active = []
        for p in primes:
            if middle < p < top:
                active.append(p)
            else:
                require(p < middle or top < p, "inconclusive prime membership")
        # Twice the unordered count. Integer differences >L are exactly >=8.
        pp += weight * (2 * sum(p - q >= 8 for i, p in enumerate(active) for q in active[:i]))
        # For all interior x, [right,exp(h)*left] is inside the counting
        # interval and [left,exp(h)*right] contains it. Each active prime
        # belongs to the closed inner interval. Monotonicity gives two
        # bounds for its separated continuous partner mass (one ordering).
        inner, outer = arb(0), arb(0)
        for p in active:
            minus, plus = bounds[p]
            inner += (minus - li_right).max(0) + (li_y_left - plus).max(0)
            outer += (minus - li_left).max(0) + (li_y_right - plus).max(0)
        pm += weight * inner.union(outer)
        mm += weight * continuous_pairs(right, y_left, separation).union(
            continuous_pairs(left, y_right, separation)
        )
        left, y_left, li_left, li_y_left, initial = right, y_right, li_right, li_y_right, final

    # Independent of the cell membership counts, integrate the original W
    # once per ordered prime pair. Its joint x-support is [q/exp(h),p]
    # intersected with the full window when q>p.
    direct = arb(0)
    for i, q in enumerate(primes):
        lo = (arb(q) / expansion).max(start)
        for p in primes[:i]:
            hi = arb(min(p, end))
            if q - p >= 8 and lo < hi:
                direct += 2 * (weight_primitive(hi, hi.log(), h) - weight_primitive(lo, lo.log(), h))
    require(pp.overlaps(direct) and abs(pp - direct) < arb("1e-32"), "ordered prime-pair check")

    signed = pp - 2 * pm + mm
    print(f"x in [{start},{end}], h=exp(-sqrt(log 64)), L=1/h")
    print("Ordered prime pairs:", pp.str(12))
    print("One prime/continuous ordering:", pm.str(12))
    print("Ordered continuous pairs:", mm.str(12))
    print("Signed distant-pair interval endpoints:", signed.lower().str(12), signed.upper().str(12))
    require(arb("-3.59") < signed < arb("-2.09"), "signed distant-pair enclosure")
    twin_constant, remainder, model = lattice_and_model(start, end, h, expansion, separation, primes)
    centered_model = model - mm
    difference = pp - 2 * pm + 2 * mm - model
    for name, value in (("Twin-prime product", twin_constant), ("Uncentered pair model", model),
                        ("Centered pair model M", centered_model), ("Lattice remainder E", remainder),
                        ("Observed difference C-M", difference)):
        print(name + " interval endpoints:", value.lower().str(12), value.upper().str(12))
    require(arb("-5.75") < centered_model < arb("-4.93"), "centered singular-series model")
    require(arb("2.8836") < remainder < arb("2.8840"), "positive actual lattice remainder")
    require(arb("1.34") < difference < arb("3.65"), "positive observed difference from model")


if __name__ == "__main__":
    main()
