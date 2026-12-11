"""Full-order thresholds in an order in Q × Q(sqrt(d)). Python 3, no packages."""

from fractions import Fraction
from itertools import combinations
from math import gcd, isqrt, lcm

from modular_order_via_pell import log_pell_root, multiplication_order


def lift(n, a):
    """Return (M,B,C) for the explicitly given rank-three multiplication table."""
    if n < 2 or gcd(n, a) != 1:
        raise ValueError("a must be a unit modulo n >= 2")
    h = 2*n + 1
    modulus = n*h
    residue = (1 + h*((a - 1) % n)) % modulus  # h = 1 modulo n
    trace = (residue + pow(residue, -1, modulus)) % modulus
    if trace % 2:
        assert modulus % 2
        trace += modulus
    b = trace//2 + 81*modulus
    return modulus, b, residue - b


def threshold(n, a, k):
    """A total query for the language of valid units with order greater than k."""
    if n < 2 or gcd(a, n) != 1 or k < 0 or k >= n:
        n, a, k = 2, 1, 1  # fixed valid no instance
    modulus, b, c = lift(n, a)
    lo, hi = log_pell_root(b, n.bit_length() + 4)
    midpoint = (k + Fraction(1, 2))*(lo + hi)/2
    return modulus, b, c, midpoint.numerator // midpoint.denominator


def table_product(left, right, modulus, b, c):
    """Multiply in the basis 1, (M,0), (C,sqrt(d))."""
    x, y, z = left
    u, v, w = right
    d = b*b - 1
    assert (c*c - d) % modulus == 0
    return (x*u + d*z*w,
            x*v + y*u + modulus*y*v + c*(y*w + z*v) + (c*c - d)//modulus*z*w,
            x*w + z*u)


def embedding(element, modulus, c):
    x, y, z = element
    return x + modulus*y + c*z, x, z


def check_unit(n, a):
    modulus, b, c = lift(n, a)
    h, d = 2*n + 1, b*b - 1
    assert isqrt(d) == b - 1 and d % 4 in (0, 3)
    assert (b+c) % n == a % n and (b+c) % h == 1
    assert (c*c - d) % modulus == 0
    left, right = (a, -3, 7), (n+2, 1, -5)
    s, x, y = embedding(left, modulus, c)
    t, u, v = embedding(right, modulus, c)
    assert embedding(table_product(left, right, modulus, b, c), modulus, c) == (
        s*t, x*u + d*y*v, x*v + y*u)

    order = multiplication_order(n, a)
    x, y = 1, 0
    for j in range(1, 2*order + 1):
        x, y = (b*x + d*y) % modulus, (x + b*y) % modulus
        for z in (-1, 1):
            for sign in (-1, 1):
                member = (z - sign*(x+c*y)) % modulus == 0
                assert member == (z == sign and j % order == 0)
    lo, hi = log_pell_root(b, n.bit_length() + 4)
    for k in range(n):
        *_, cut = threshold(n, a, k)
        if order > k:
            assert order*lo - cut > Fraction(15, 16)
        else:
            assert cut - order*hi > Fraction(15, 16)
    return n


def check_safe_semiprimes():
    checked = exceptional = 0
    for p, q in combinations((7, 11, 23, 47, 59), 2):
        n = p*q
        u, v = (p-1)//2, (q-1)//2
        # Independent subgroup tables in the two prime fields.
        squares = [{pow(i, 2, prime) for i in range(1, prime)} for prime in (p, q)]
        orders = [{i: multiplication_order(prime, i) for i in range(1, prime)}
                  for prime in (p, q)]
        for a in range(1, n):
            if gcd(a, n) != 1:
                continue
            a0, a1 = a % p, a % q
            qr = a0 in squares[0]
            if qr != (a1 in squares[1]):
                continue
            g = gcd(a*a - 1, n)
            if g > 1:
                assert g in (p, q) or (a in (1, n-1) and qr == (a == 1))
                exceptional += 1
            else:
                r = lcm(orders[0][a0], orders[1][a1])
                assert r == (u*v if qr else 2*u*v)
                assert (r > n//3) == (not qr)
                checked += 1
    return checked, exceptional


def main():
    triples = units = 0
    for n in range(2, 65):
        for a in range(1, n):
            if gcd(n, a) == 1:
                triples += check_unit(n, a)
                units += 1
    for bad in ((0, 1, 0), (6, 3, 0), (13, 2, -1), (16, 3, 16)):
        assert threshold(*bad) == threshold(2, 1, 1)
    # Large orders tested by their proven prime-power formulas, with rational bounds.
    for n, a, order in ((2**128, -1, 2), (3**50, 4, 3**49)):
        modulus, b, c = lift(n, a)
        assert pow(b + c, order, modulus) == 1
        assert pow(b + c, order//(2 if a == -1 else 3), modulus) != 1
        lo, hi = log_pell_root(b, n.bit_length() + 4)
        assert threshold(n, a, order - 1)[-1] < order*lo
        assert threshold(n, a, order)[-1] > order*hi
    ordinary, exceptional = check_safe_semiprimes()
    print(f"Checked {units} unit lifts, both signs of both components, "
          f"{triples} thresholds, four invalid/boundary cases and two large orders. "
          f"Safe-semiprime checks covered {ordinary} threshold and {exceptional} gcd cases.")


if __name__ == "__main__":
    main()
