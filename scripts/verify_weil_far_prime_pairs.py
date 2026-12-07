"""Enclose the signed distant-pair statistic of WeilCenteredPrimeCountPairs.md.

grwtsk contributors

The exact full window is v=log(64), b=log(512)=3v/2, h=exp(-sqrt(v)),
L=1/h. No selection of a theta crossing enters this finite calculation.
Run: uv run --no-project --with python-flint==0.9.0 scripts/verify_weil_far_prime_pairs.py
"""

from math import isqrt

from flint import arb, ctx


def require(test, message):
    if not test:
        raise SystemExit(f"Verification failed: {message}")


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


def main():
    ctx.prec = 160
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

    def weight_primitive(x):
        log_x = x.log()
        # Primitive of (log x)^2/(h² x²) dx, the exact integration weight.
        return -(log_x**2 + 2 * log_x + 2) / (h**2 * x)

    def endpoint(x):
        y = expansion * x
        return x, y, x.li(), y.li(), weight_primitive(x)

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
                direct += 2 * (weight_primitive(hi) - weight_primitive(lo))
    require(pp.overlaps(direct) and abs(pp - direct) < arb("1e-32"), "ordered prime-pair check")

    signed = pp - 2 * pm + mm
    print(f"x in [{start},{end}], h=exp(-sqrt(log 64)), L=1/h")
    print("Ordered prime pairs:", pp.str(12))
    print("One prime/continuous ordering:", pm.str(12))
    print("Ordered continuous pairs:", mm.str(12))
    print("Signed distant-pair interval endpoints:", signed.lower().str(12), signed.upper().str(12))
    require(arb("-3.59") < signed < arb("-2.09"), "signed distant-pair enclosure")


if __name__ == "__main__":
    main()
