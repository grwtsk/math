"""Exact small checks for split conductor ideals and logarithmic-distance decoding."""

from fractions import Fraction
from itertools import combinations
from math import gcd, isqrt

from modular_order_via_pell import log_pell_root


def basis(slope, root, prime):
    """Coordinates in (1, sqrt(d)) of an integral basis for I_slope."""
    if slope == 1:
        return [(1, 0), (0, prime)]
    intercept = root * (slope + 1) * pow(slope - 1, -1, prime) % prime
    return [(prime, 0), (intercept, 1)]


def multiply(left, right, d):
    x, y = left
    u, v = right
    return x * u + d * y * v, x * v + y * u


def has_slope(z, slope, root, prime):
    x, y = z
    return (x + root * y - slope * (x - root * y)) % prime == 0


def check_product(slope, other, root, d, p):
    """Inclusion and index p imply equality with I_(slope*other)."""
    products = [multiply(u, v, d) for u in basis(slope, root, p)
                for v in basis(other, root, p)]
    assert all(has_slope(z, slope * other % p, root, p) for z in products)
    index = 0
    for (x, y), (u, v) in combinations(products, 2):
        index = gcd(index, x * v - y * u)
    assert index == p


def powers(generator, p):
    positions = {}
    value = 1
    while value not in positions:
        positions[value] = len(positions)
        value = value * generator % p
    assert value == 1
    return positions


def exponent_from_distance(a, w, p, j):
    """Solve a^k=w from any j with a^(2j)=w², allowing negative lifts."""
    j %= p - 1
    if pow(a, j, p) == w:
        return j
    odd_part = p - 1
    while odd_part % 2 == 0:
        odd_part //= 2
    exponent = odd_part
    while True:
        value = pow(a, exponent, p)
        if value == p - 1:
            return (j + exponent) % (p - 1)
        if value == 1:
            return None
        exponent *= 2


def main():
    products = distances = instances = 0
    for p in range(5, 32):
        if any(p % t == 0 for t in range(2, isqrt(p) + 1)):
            continue
        for a in range(2, p - 1):
            inv = pow(a, -1, p)
            root = (a - inv) * pow(2, -1, p) % p
            trace_half = (a + inv) * pow(2, -1, p) % p
            b = next(v for v in range(max(32, p), max(32, p) + 2 * p)
                     if v % 2 == 0 and v % p == trace_half)
            d = b * b - 1
            assert (root * root - d) % p == 0 and root != 0
            for slope in range(1, p):
                for other in range(1, p):
                    check_product(slope, other, root, d, p)
                    products += 1

            full, square = powers(a, p), powers(a * a % p, p)
            beta_lo, beta_hi = log_pell_root(b, 20)
            beta = (beta_lo + beta_hi) / 2
            for w in range(1, p):
                slope = w * w % p
                if slope not in square:
                    assert w not in full
                    continue
                j = square[slope]
                for wrap in (-1, 0, 1):
                    lift = j + wrap * len(square)
                    for error in (-1, 1):
                        # Include either orientation of the error. The interval
                        # for beta certifies the bound 5/4 on the corrected distance error.
                        measurement = lift * beta + error * Fraction(19, 16)
                        assert abs(lift) * (beta_hi - beta_lo) + Fraction(19, 16) < Fraction(5, 4)
                        scale = beta - error / (32 * (2 + abs(measurement)))
                        assert max(abs(scale - beta_lo), abs(scale - beta_hi)) <= 1 / (16 * (2 + abs(measurement)))
                        assert round(measurement / scale) == lift
                        witness = exponent_from_distance(a, w, p, lift)
                        assert (witness is None) == (w not in full)
                        if witness is not None:
                            assert pow(a, witness, p) == w
                            assert witness % len(full) == full[w]
                        distances += 1
                instances += 1
    print(f"Checked {products} ideal lattice products and {distances} wrapped "
          f"distance decodings across {instances} soluble squared-target ideals.")


if __name__ == "__main__":
    main()
