"""Exact finite checks of dithered rounding and a bounded real Boolean-circuit lift.

Model quantity for the end-to-end test: the probability that two independent
bits both equal one. The Boolean estimator on the rounded grid uses unary
output bits [k1*k2 >= ell], averaged over ell=1,...,D².
"""

from fractions import Fraction as F
from itertools import product
from random import Random


def threshold(d, m, j, r):
    return F(2*m*r + 2*j + 1, 2*m*d)


def rounded(x, d, m, j):
    points = [threshold(d, m, j, r) for r in range(d)]
    count = sum(x >= t for t in points)
    bad = any(abs(x-t) <= F(1, 3*d*m) for t in points)
    return count, bad


def restore(u):
    return u*u*(3-2*u)


# Increasing maps on the unit interval admit exact outward endpoint bounds.
# A fixed dyadic mesh keeps repeated cubic restoration from tripling bit size.
SCALE = 1 << 112


def enclose(lo, hi):
    return F((lo*SCALE).__floor__(), SCALE), F((hi*SCALE).__ceil__(), SCALE)


def complement(interval):
    lo, hi = interval
    return 1-hi, 1-lo


def restored_and(x, y):
    return enclose(restore(x[0]*y[0]), restore(x[1]*y[1]))


def restored_or(x, y):
    return complement(restored_and(complement(x), complement(y)))


def comparator_rounds(margin, eta):
    # Until the displacement reaches 1/4, R grows it by ≥11/8.
    rounds = 0
    displacement = margin/2
    while displacement < F(1, 4):
        displacement *= F(11, 8)
        rounds += 1
    # Once the endpoint error is ≤1/4 it evolves by e' ≤ 3e².
    error = F(1, 4)
    while error > eta:
        error = 3*error**2
        rounds += 1
    return rounds


def comparator(x, t, rounds):
    initial = (1+x-t)/2
    lo, hi = enclose(initial, initial)
    for _ in range(rounds):
        lo, hi = enclose(restore(lo), restore(hi))
    return lo, hi


def near_bit(interval, bit, eta):
    lo, hi = interval
    return 0 <= lo <= hi <= 1 and (lo >= 1-eta if bit else hi <= eta)


def grid_checks():
    checked = 0
    rng = Random(19310)
    for d, m in ((1, 1), (2, 3), (5, 7), (8, 13)):
        gap = F(1, 3*d*m)
        xs = {F(0), F(1), *(F(i, d) for i in range(d+1))}
        for j, r in product(range(m), range(d)):
            t = threshold(d, m, j, r)
            xs.update(t + delta for delta in (0, -gap, gap, -gap/2, gap/2))
        xs.update(F(rng.randrange(10001), 10000) for _ in range(21))
        for x in xs:
            bad = 0
            for j in range(m):
                k, flag = rounded(x, d, m, j)
                assert abs(x - F(k, d)) <= F(1, d)
                bad += flag
                checked += 1
            assert bad <= 1
        for n in (1, min(4, m), m+2):
            xs = [threshold(d, m, i % m, i % d) for i in range(n)]
            bad = {j for j in range(m) if any(rounded(x, d, m, j)[1] for x in xs)}
            assert len(bad) == min(n, m)
            # Bad outputs equal to 1 and good outputs equal to 0 saturate
            # the average contribution bound for the identically zero target.
            assert sum(F(int(j in bad), m) for j in range(m)) == F(min(n, m), m)
    return checked


def gate_checks():
    checked = 0
    for eta in (F(1, 12), F(1, 64), F(1, 1024)):
        # Extremal endpoints suffice by monotonicity of R(uv) on the square.
        valid = ((F(0), eta), (1-eta, F(1)))
        for a, b in product(range(2), repeat=2):
            lo, hi = (restore(valid[a][i] * valid[b][i]) for i in range(2))
            assert near_bit((lo, hi), a and b, eta)
            checked += 1
        for d, m in ((1, 1), (8, 13), (32, 61)):
            gap = F(1, 3*d*m)
            rounds = comparator_rounds(gap, eta)
            for t in (threshold(d, m, 0, 0), threshold(d, m, m-1, d-1)):
                assert comparator(t, t, rounds) == (F(1, 2), F(1, 2))
                for x in (0, t-gap, t+gap, 1):
                    assert near_bit(comparator(x, t, rounds), x >= t, eta)
                    checked += 1
    return checked


def grid_product(threshold_bits, d):
    """Simulate unary-output comparisons [k1*k2 >= ell] with AND, OR, NOT."""
    u, v = threshold_bits
    outputs = []
    for ell in range(1, d*d+1):
        gate = (F(0), F(0))
        for k in range(1, d+1):
            needed = (ell+k-1)//k
            if needed <= d:
                gate = restored_or(gate, restored_and(u[k-1], v[needed-1]))
        outputs.append(gate)
    return tuple(sum(out[i] for out in outputs)/(d*d) for i in range(2))


def lift_checks():
    d, m, eta = 5, 11, F(1, 64)
    gap = F(1, 3*d*m)
    rounds = comparator_rounds(gap, eta)
    first, last = threshold(d, m, 1, 1), threshold(d, m, m-1, d-1)
    points = [(F(0), F(1)), (F(1), F(1)), (first, last), (first, first),
              (first+gap, last-gap), (F(771, 997), F(519, 1061))]
    for x, y in points:
        low = high = F(0)
        bad_count = 0
        for j in range(m):
            p = [rounded(z, d, m, j) for z in (x, y)]
            bits = [[comparator(z, threshold(d, m, j, r), rounds) for r in range(d)] for z in (x, y)]
            lo, hi = grid_product(bits, d)
            assert 0 <= lo <= hi <= 1
            grid_value = F(p[0][0]*p[1][0], d*d)
            assert abs(grid_value-x*y) <= F(2, d)
            if any(flag for _, flag in p):
                lo, hi = F(0), F(1)  # Enclose every possible bounded bad output.
                bad_count += 1
            else:
                assert max(abs(lo-grid_value), abs(hi-grid_value)) <= eta
            low += lo/m
            high += hi/m
        assert bad_count <= 2
        bound = F(2, d) + eta + F(bad_count, m)
        assert max(abs(low-x*y), abs(high-x*y)) <= bound
    return len(points)


if __name__ == '__main__':
    print(f'{grid_checks()} scalar grid checks; 12 worst-case bad-dither vectors; '
          f'{gate_checks()} comparator/AND endpoint checks; {lift_checks()} complete lifted circuits')
