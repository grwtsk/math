"""Exact CRT and clipping checks for grwtsk/math #1884. Python 3.10+."""
# Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
from fractions import Fraction
from itertools import product
from math import gcd, isqrt, lcm, prod


def squarefree(n):
    return n >= 1 and all(n % (p*p) for p in range(2, 1 + isqrt(n)))


def inverse(a, q):
    return 0 if q == 1 else pow(a, -1, q)


def canonical(n1, n2, d1, d2):
    if any(v <= 0 or v % 2 == 0 for v in (n1, n2, d1, d2)):
        return None
    if gcd(n1, d1) != 1 or gcd(n2, d2) != 1:
        return None
    g = gcd(d1, d2)
    if (n1-n2) % g:
        return None
    a = (-2*inverse(n1, d1)) % d1
    b = (-2*inverse(n2, d2)) % d2
    assert (b-a) % g == 0
    q = d2//g
    j = ((b-a)//g * inverse(d1//g, q)) % q
    ell = lcm(d1, d2)
    c = a+d1*j
    return c if c % 2 else c+ell, 2*ell


def ceil_div(a, b):
    return -((-a)//b)


def clipped(X, H, V, M, n1, n2):
    # Fractions give exact floors, including negative strict lower cuts.
    lo = max(M, V+1, (X-H)//n1+1, (X-H)//n2+1)
    hi = min(2*M-1, X//n1, X//n2)
    return lo, hi


def indexed(n1, n2, d1, d2, lo, hi):
    data = canonical(n1, n2, d1, d2)
    if data is None:
        return []
    r, step = data
    return [r+step*k for k in range(ceil_div(lo-r, step), (hi-r)//step+1)]


def passes(m, n1, n2, d1, d2):
    u1, u2 = (m*n1+2)//d1, (m*n2+2)//d2
    return (n1 != n2 and squarefree(d1) and squarefree(d2)
            and gcd(d1, u1) == gcd(d2, u2) == 1 and u1 != u2)


def direct(X, H, V, M, n1, n2, d1, d2):
    # Independent forward scan. The caller supplies any key-only cuts.
    raw = [m for m in range(M, 2*M) if m > V and m % 2
           and n1 % 2 and n2 % 2 and d1 > 0 and d2 > 0
           and all(X-H < m*n <= X and (m*n+2) % d == 0
                   for n, d in ((n1, d1), (n2, d2)))]
    def ports(n, d):
        result = {}
        if d < 1 or not squarefree(d) or n % 2 == 0:
            return result
        for m in range(M, 2*M):
            if m <= V or m % 2 == 0 or not X-H < m*n <= X:
                continue
            u, rem = divmod(m*n+2, d)
            if rem == 0 and gcd(d, u) == 1:
                result[m] = u
        return result

    left, right = ports(n1, d1), ports(n2, d2)
    actual = sorted(m for m in left.keys() & right.keys()
                    if n1 != n2 and left[m] != right[m])
    return raw, actual


def check():
    # At X=1024 the literal width exceeds X, so H=X gives the same
    # mask on positive products. The companion ShiftTwoOddRowIndex.md proves the exact inequality.
    key = (5, 7, 3, 5)
    lo, hi = clipped(1024, 1024, 2, 64, 5, 7)
    raw, actual = direct(1024, 1024, 2, 64, *key)
    assert indexed(*key, lo, hi) == raw == [89, 119]
    assert actual == [119] and canonical(*key) == (29, 30)
    for m in raw:
        a, b = (m*5+2)//3, (m*7+2)//5
        print(f"m={m} k={(m-29)//30} u=({a},{b}) gcd=({gcd(3,a)},{gcd(5,b)})")

    count = 0
    for X, H, V, M in [(67, Fraction(29, 2), 1, 8), (128, 64, 2, 16),
                         (128, 0, 2, 16), (311, 427, 3, 32), (1024, 1024, 2, 64)]:
        for n1, n2, d1, d2 in product(range(1,14), range(1,14), range(1,14), range(1,14)):
            key = n1, n2, d1, d2
            lo, hi = clipped(X, H, V, M, n1, n2)
            raw, actual = direct(X, H, V, M, *key)
            candidates = indexed(*key, lo, hi)
            assert candidates == raw and [m for m in candidates if passes(m, *key)] == actual
            if len(actual) > 1:
                assert H > 2*lcm(d1, d2)*max(n1, n2)
            count += 1
    print(f"{count} clipped fixed-column tests passed")

    phases = 0
    for n1, n2, d1, d2 in product((1,3,5,7,9), (1,3,5,7,9),
                                   (1,3,5,7,9,15,21), (1,3,5,7,9,15,21)):
        data = canonical(n1,n2,d1,d2)
        ell = lcm(d1,d2)
        direct_res = [m for m in range(1, 2*ell, 2)
                      if (m*n1+2)%d1 == (m*n2+2)%d2 == 0]
        assert direct_res == ([] if data is None else [data[0]])
        if data and squarefree(d1) and squarefree(d2):
            r, step = data
            primes = [p for p in range(2, ell+1) if ell%p == 0
                      and all(p%q for q in range(2,isqrt(p)+1))]
            keep = []
            for p in primes:
                bad = set()
                for n, d in ((n1,d1),(n2,d2)):
                    if d%p == 0:
                        slope, start = step*n//d, (r*n+2)//d
                        bad.add((-start*inverse(slope,p))%p)
                keep.append(p-len(bad))
            good = sum(all(gcd(d, ((r+step*k)*n+2)//d)==1
                           for n,d in ((n1,d1),(n2,d2))) for k in range(ell))
            assert good == prod(keep)
        phases += 1
    print(f"{phases} entire-period tests passed")

    for X in range(4,513):
        scales = [1<<k for k in range(X.bit_length())]
        # Enlarge the mask to X/2 < mn <= X. For each m, solve for the
        # integer n range without imposing any parity or divisor cut.
        live = [(M,N) for M,N in product(scales, repeat=2)
                if any(max(N, X//(2*m)+1) <= min(2*N-1, X//m)
                       for m in range(M,2*M))]
        K = X.bit_length()-1
        assert all(X < 8*M*N and M*N <= X for M,N in live)
        assert all(sum(row==M for row,_ in live)<=3 for M in scales)
        assert len(live) <= 3*K
    print("509 dyadic block inventories passed")


if __name__ == "__main__":
    check()
