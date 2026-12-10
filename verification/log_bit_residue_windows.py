"""Finite checks for LogBitResidueWindows.md. Run with Python 3."""

from cmath import exp
from collections import Counter
from itertools import product
from math import log, pi


def root(x):
    return exp(2j*pi*x)


def spectrum(values):
    n = len(values)
    roots = [root(-k/n) for k in range(n)]
    return [sum(x*roots[t*j % n] for j, x in enumerate(values))/n for t in range(n)]


def close(a, b):
    assert abs(a-b) < 1e-8, (a, b)


def window_fourier():
    count = 0
    for p, B, K in product((17, 31, 47), (1, 2, 4, 8), (2, 4, 8)):
        for v in range(K):
            period = B*K
            chars = [root(v*(j//B)/K) for j in range(period)]
            coeffs = spectrum(chars)
            for t in range(period):
                want = sum(root(-t*j/period) for j in range(B))/B if t % K == v else 0
                close(coeffs[t], want)
            field = [chars[j % period] for j in range(p)]
            for j, val in enumerate(field):
                close(sum(coeffs[t]*root(t*j/period) for t in range(period)), val)
            assert sum(map(abs, spectrum(field))) <= (4+log(2*B))*(4+log(2*p))
            count += 1
    return count


def comparator(p):
    for b in range(p):
        for a in range(p):
            actual = sum(root(-(a*x+b*y)/p) for x in range(p) for y in range(x+1, p))/p**2
            if b:
                want = (root(-b/p)*int((a+b) % p == 0) - int(a == 0))/(p*(1-root(-b/p)))
            elif a:
                want = 1/(p*(1-root(-a/p)))
            else:
                want = (p-1)/(2*p)
            close(actual, want)


def subgroups(p, q):
    for n in range(2, p):
        g = pow(n, (p-1)//q, p)
        if g != 1:
            return [pow(g, j, p) for j in range(q)]
    raise AssertionError("subgroup missing")


def moments(p, q):
    H = subgroups(p, q)
    for a in (1, 5):
        bias = [sum(root(t*y/p) for y in H)/q for t in range(p)]
        for k in range(q):
            tw = sum(root(k*j/q+a*y/p) for j, y in enumerate(H))/q
            rhs = sum(root(k*j/q)*bias[a*(u-1) % p] for j, u in enumerate(H))/q
            close(abs(tw)**2, rhs)
            assert abs(tw)**2 <= 1/q + max(map(abs, bias[1:])) + 1e-8
    # Weighted Fourier completion, including removal of a pole in H.
    signs = [(-1)**j for j in range(q)]
    coeffs = spectrum(signs)
    pole = H[1]
    for u in (1, 2, q-1):
        trace = [root((y + pow((y-pole) % p, p-2, p))/p) if y != pole else 0 for y in H]
        expected = sum(s*trace[u*j % q] for j, s in enumerate(signs))/q
        spectral = spectrum(trace)
        close(expected, sum(coeffs[-u*k % q]*spectral[k] for k in range(q)))


def exact_lookup(p, q, offset, width):
    H = subgroups(p, q)
    B, K = 1 << offset, 1 << width
    cells = Counter((y//B) % K for y in range(p))
    same_bin = sum(v*(v-1) for v in cells.values())
    collision_total = errors = 0
    for a, b in product(range(1,p), range(p)):
        bins = {}
        for j, y in enumerate(H):
            v = (((a*y+b) % p)//B) % K
            data = bins.setdefault(v, [0, 0])
            data[j % 2] += 1
        pairs = sum(sum(row)*(sum(row)-1) for row in bins.values())//2
        wrong = sum(min(row) for row in bins.values())
        assert wrong <= pairs
        collision_total += pairs
        errors += wrong
    assert 2*collision_total == q*(q-1)*same_bin
    assert errors <= collision_total


if __name__ == "__main__":
    n = window_fourier()
    for p in (5, 11, 17):
        comparator(p)
    for p, q in ((23, 11), (47, 23), (103, 17)):
        moments(p, q)
    for offset, width in ((0, 3), (1, 3), (2, 2), (3, 2)):
        exact_lookup(23, 11, offset, width)
    print(f"Passed {n} window spectra, 435 comparator coefficients, 3 subgroup "
          "completion/twist cases, and 4 exact affine collision averages.")
