"""Check the threshold construction on explicitly expanded small Pell units.

The period enclosure uses rational arithmetic. For these finite examples the
distance guard is computed from the known period; the polynomial-time general
guard in the accompanying argument instead uses the real quadratic infrastructure.
"""

from fractions import Fraction as F
from functools import lru_cache
from math import isqrt


MESH = F(1, 8)


def fundamental_unit(d):
    """First convergent of sqrt(d) having norm plus or minus one."""
    root = isqrt(d)
    if root * root == d:
        raise ValueError("positive nonsquare required")
    m, den, a = 0, 1, root
    p0, p1, q0, q1 = 0, 1, 1, 0
    while True:
        p0, p1 = p1, a * p1 + p0
        q0, q1 = q1, a * q1 + q0
        if abs(p1 * p1 - d * q1 * q1) == 1:
            return p1, q1
        m = den * a - m
        den = (d - m * m) // den
        a = (root + m) // den


def log_on_unit_interval(x):
    """Enclose log(x) for rational 1 <= x <= 2 using the atanh series."""
    assert 1 <= x <= 2
    z = (x - 1) / (x + 1)
    term, partial = z, F(0)
    for i in range(20):
        partial += term / (2 * i + 1)
        term *= z * z
    return 2 * partial, 2 * (partial + term / (41 * (1 - z * z)))


LOG_TWO = log_on_unit_interval(F(2))


def log_interval(x):
    exponent = x.numerator.bit_length() - x.denominator.bit_length()
    if x < 1 << exponent:
        exponent -= 1
    assert exponent >= 0
    lo, hi = log_on_unit_interval(x / (1 << exponent))
    return lo + exponent * LOG_TWO[0], hi + exponent * LOG_TWO[1]


def regulator_interval(d):
    x, y = fundamental_unit(d)
    denominator = 1 << 72
    root_lower = isqrt(d * denominator**2)
    lo = log_interval(x + F(y * root_lower, denominator))[0]
    hi = log_interval(x + F(y * (root_lower + 1), denominator))[1]
    assert 0 < hi - lo < F(1, 1 << 48)
    return lo, hi, x * x - d * y * y


def distance_bounds(t, lo, hi):
    """Lower and upper bounds on |t-period| for period in [lo,hi]."""
    return max(0, lo - t, t - hi), max(abs(t - lo), abs(t - hi))


def make_threshold_oracle(lo, hi, cutoff):
    center = (lo + hi) / 2
    h = MESH

    @lru_cache(maxsize=None)
    def threshold(j):
        y = j * h
        k = y // center
        # All test points are nonnegative. Check that the two multiples used
        # also bracket the adjacent candidates for every admissible period.
        assert k == 0 or (k - F(1, 2)) * hi < y
        assert (k + F(3, 2)) * lo > y
        distances = [distance_bounds(y, i * lo, i * hi) for i in {k, k + 1}]
        lower = min(a for a, _ in distances)
        upper = min(b for _, b in distances)
        flag = min(abs(y - k * center), abs(y - (k + 1) * center)) <= cutoff
        if flag:
            assert upper <= h / 8
        else:
            assert lower >= h / 16
        b = y + (h / 2 if flag else 0)
        assert distance_bounds(b, lo, hi)[0] >= h / 16
        return b

    return threshold


def check_local_refinement(lo, hi):
    """Compare the half-integer cuts with exact bounds on the norm-one log."""
    # The midpoint is a stand-in for evaluating the compact power product.
    # Outside the refinement promise choose arbitrary and conflicting outputs.
    center = (lo + hi) / 2
    for noise in (-F(1, 40), F(1, 40)):
        def cutoff(k):
            if abs(center - k) <= 1 + (hi - lo):
                estimate = center + noise
            else:
                estimate = F((-1)**abs(k) * 10000)
            low, high = k + F(3, 8), k + F(5, 8)
            cut = low if abs(estimate - low) >= abs(estimate - high) else high
            assert distance_bounds(cut, lo, hi)[0] >= F(3, 32)
            return cut

        left, right = -1, 1
        while cutoff(right) < lo:
            right *= 2
        while right - left > 1:
            k = (left + right) // 2
            if cutoff(k) < lo:
                left = k
            else:
                assert cutoff(k) > hi
                right = k
        assert cutoff(left) < lo <= hi < cutoff(right)
        assert max(abs(right - lo), abs(right - hi)) <= F(5, 8)


def check_order(d):
    lo, hi, norm = regulator_interval(d)
    multiplier = 2 if norm < 0 else 1
    check_local_refinement(multiplier * lo, multiplier * hi)
    coarse_labels = []
    for cutoff in (MESH * F(5, 64), MESH * F(7, 64)):
        boundary = make_threshold_oracle(lo, hi, cutoff)
        left, right = 0, 1
        while boundary(right) < lo:
            right *= 2
        assert boundary(left) < lo <= hi < boundary(right)
        while right - left > 1:
            mid = (left + right) // 2
            if boundary(mid) < lo:
                left = mid
            else:
                assert hi < boundary(mid)
                right = mid
        width = boundary(right) - boundary(left)
        assert MESH / 2 <= width <= 3 * MESH / 2
        guess = (boundary(left) + boundary(right)) / 2
        assert max(abs(guess - lo), abs(guess - hi)) <= 3 * MESH / 4
        coarse_labels.append(left)

        for multiple in (1, 2, 5, 13):
            near = (multiple * lo) // MESH
            for j in range(max(0, near - 2), near + 3):
                assert MESH / 2 <= boundary(j + 1) - boundary(j) <= 3 * MESH / 2
    return norm, coarse_labels


def check_guard_edges():
    # In the transition band either value is permitted. This exhausts both
    # choices on a dyadic mesh at and around four different multiples.
    h = MESH
    checked = 0
    for i in range(129, 257):
        period = h * i / 64
        for k in range(5):
            for j in range(-9, 10):
                y = k * period + h * j / 64
                distance = abs(y - k * period)
                for flag in (False, True):
                    if (flag and distance > h / 8) or (not flag and distance < h / 16):
                        continue
                    b = y + (h / 2 if flag else 0)
                    assert abs(b - period) >= h / 16
                    checked += 1
    return checked


def main():
    orders = [d for d in range(2, 257) if isqrt(d)**2 < d]
    results = [check_order(d) for d in orders]
    assert fundamental_unit(2) == (1, 1)
    assert fundamental_unit(3) == (2, 1)
    assert any(n == 1 for n, _ in results) and any(n == -1 for n, _ in results)
    print(f"Verified period guards, local-refinement cutoffs and regulator brackets for {len(orders)} quadratic orders, "
          f"including {sum(n == -1 for n, _ in results)} negative-norm units; "
          f"{check_guard_edges()} admissible exact boundary cases.")


if __name__ == "__main__":
    main()
