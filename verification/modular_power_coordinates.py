"""Exact finite checks for ModularPowerCoordinates.md. Uses only the standard library."""

from collections import Counter
from fractions import Fraction
from itertools import combinations, product
from math import gcd, isqrt


def parity(word):
    return bin(word).count("1") % 2


def degree(values):
    """Möbius inversion on the subset lattice, independently of the degree formula."""
    coeff = list(values)
    width = len(coeff).bit_length() - 1
    assert len(coeff) == 1 << width
    for i in range(width):
        bit = 1 << i
        for mask in range(len(coeff)):
            if mask & bit:
                coeff[mask] ^= coeff[mask ^ bit]
    return max(bin(i).count("1") for i, c in enumerate(coeff) if c)


def native_coordinates():
    tables = 0
    for k in range(1, 6):
        r = 3 << k
        modulus = (1 << r) - 1
        full_width = 2 * r
        assert modulus % 7 == 0 and modulus > 7
        assert modulus**2 <= 1 << full_width < 2 * modulus**2
        assert all(pow(2, j, modulus) != 1 for j in range(1, r))
        assert pow(2, r, modulus) == 1
        for width in range(k + 1, min(13, full_width) + 1):
            orbit = [pow(2, x, modulus) for x in range(1 << width)]
            assert all(label == 1 << (x % r) for x, label in enumerate(orbit))
            assert degree(y & 1 for y in orbit) == width - ((width-k) % 2 == 0)
            parity_mask = sum(1 << j for j in range(0, r, 3))
            assert all(parity(y & parity_mask) == (x % 3 == 0)
                       for x, y in enumerate(orbit))
            tables += 1
        probes = (0, (1 << full_width) - 1, (1 << (full_width - 1)) + 37)
        assert all(pow(2, x, modulus) == 1 << (x % r) for x in probes)
    return tables


def cube_checks():
    cubes = 0
    for width, order in product(range(1, 4), range(1, 4)):
        side = 1 << width
        counts = Counter()
        for directions in product(range(side), repeat=order):
            vertices = [(0, 1)]
            for delta in directions:
                vertices += [(y ^ delta, -sign) for y, sign in vertices]
            for x in range(side):
                phase = sum(sign * (x ^ vertex) for vertex, sign in vertices)
                counts[phase % 3] += 1
        assert counts[1] == counts[2]
        average = Fraction(counts[0] - counts[1], side ** (order + 1))
        assert average == (1 - Fraction(3, 2 ** (order + 1))) ** width
        cubes += sum(counts.values())
    return cubes


def correlation_checks():
    checks = 0
    # All affine polynomials in five variables, all quadratics in four,
    # and all cubics in three. Use the exact norm in Z[exp(2 pi i/3)].
    for width, d in ((5, 1), (4, 2), (3, 3), (7, 0)):
        side = 1 << width
        monomials = [m for m in range(side) if bin(m).count("1") <= d]
        basis = [sum(1 << x for x in range(side) if x & m == m) for m in monomials]
        classes = [sum(1 << x for x in range(c, side, 3)) for c in range(3)]
        char_power = (1 - Fraction(3, 2 ** (d + 2))) ** width
        for coefficients in range(1 << len(basis)):
            values = 0
            for i, term in enumerate(basis):
                if coefficients & (1 << i):
                    values ^= term
            if values and values != (1 << side) - 1:
                weight = bin(values).count("1")
                assert min(weight, side - weight) * (1 << d) >= side
            sums = [bin(mask).count("1") - 2 * bin(values & mask).count("1")
                    for mask in classes]
            u, v = sums[0] - sums[2], sums[1] - sums[2]
            squared = Fraction(u*u - u*v + v*v, side*side)
            assert squared ** (1 << d) <= char_power
            for mask in classes:
                error = Fraction(bin(values ^ mask).count("1"), side)
                # Rearranged error >= 1/3 - (2/3)*eta, with rational powers.
                if 1 - 3*error > 0:
                    assert ((1 - 3*error)/2) ** (2 ** (d+1)) <= char_power
            checks += 1
    return checks


def folded_graphs():
    checks = 0
    width = 5
    side = 1 << width
    # Native powers mod 63, native order-six powers mod 91, and one injective
    # recoding whose triples can be linearly dependent even for distinct labels.
    for labels in ([pow(2, x, 63) for x in range(6)],
                   [pow(10, x, 91) for x in range(6)], [0, 6, 1, 3, 2, 5]):
        assert len(set(labels)) == 6
        space = 1 << max(labels).bit_length()
        count = Counter(labels[x % 6] for x in range(side))
        total = 0
        for v, z in product(range(side), repeat=2):
            dirty = labels[v % 6] ^ labels[(v ^ z) % 6]
            j = (v ^ z) & 1
            high = (v >> 1) ^ (z >> 1)
            for lam in range(space):
                constant = parity(lam & labels[v % 6])
                table = [parity(lam & labels[j+2*c]) for c in range(3)]
                bit = constant ^ table[high % 3]
                assert bit == parity(dirty & lam)
                total += 1 - 2*bit
                checks += 1
        assert Fraction(total, space*side**2) == Fraction(sum(h*h for h in count.values()), side**2)
    return checks


def conditioned_affine_distance():
    """Exact optimum with the low shift bit supplied freely to each predictor."""
    h = 11  # Full Shor width t=12 at N=63, k=1.
    side = 1 << h
    optimal_errors = []
    for table in range(8):
        walsh = [1 - 2*((table >> (x % 3)) & 1) for x in range(side)]
        stride = 1
        while stride < side:
            for base in range(0, side, 2*stride):
                for i in range(base, base + stride):
                    a, b = walsh[i], walsh[i+stride]
                    walsh[i], walsh[i+stride] = a+b, a-b
            stride *= 2
        optimal_errors.append((side - max(map(abs, walsh))) // 2)
    total = 0
    for low_bit, lam in product(range(2), range(64)):
        table = sum(((lam >> (low_bit + 2*c)) & 1) << c for c in range(3))
        total += optimal_errors[table]
    error = Fraction(total, 2*64*side)
    # Compare against 1/4 - (5/8)^(h/4)/2 in rational arithmetic.
    assert error == Fraction(1, 4)
    for table, best in enumerate(optimal_errors):
        majority = bin(table).count("1") >= 2
        assert best == sum(((table >> (x % 3)) & 1) != majority for x in range(side))
    assert (Fraction(1, 2) - 2*error)**4 <= Fraction(5, 8)**h < Fraction(1, 16)
    return error


def multiplier_triples():
    checks = 0
    for triple in combinations(range(16), 3):
        constant = sum(len({parity(lam & w) for w in triple}) == 1 for lam in range(16))
        assert constant == 4
        checks += 1
    return checks


def first_prime(residue, modulus):
    p = residue
    while p < 2 or any(p % i == 0 for i in range(2, isqrt(p) + 1)):
        p += modulus
    return p


def exact_order_element(p, r):
    for b in range(2, p):
        a = pow(b, (p - 1) // r, p)
        if pow(a, r // 2, p) != 1 and pow(a, r // 3, p) != 1:
            assert pow(a, r, p) == 1
            return a
    raise AssertionError("no element of the prescribed order")


def semiprimes():
    checks = 0
    for k in range(2, 11):
        r = 3 << k
        p = first_prime(1, 2*r)
        q = first_prime(1+r, 2*r)
        modulus = p*q
        ap = exact_order_element(p, r)
        aq = exact_order_element(q, r//2)
        a = ap + p * ((aq-ap) * pow(p, -1, q) % q)
        assert pow(a, r, modulus) == 1
        assert all(pow(a, r // divisor, modulus) != 1 for divisor in (2, 3))
        assert gcd(pow(a, r//2, modulus)-1, modulus) == q
        checks += 1
    return checks


if __name__ == "__main__":
    print(f"{native_coordinates()} native ANF tables")
    print(f"{cube_checks()} binary cubes")
    print(f"{correlation_checks()} polynomial correlation comparisons")
    print(f"{folded_graphs()} folded seed comparisons")
    print(f"optimal affine section error at N=63: {conditioned_affine_distance()}")
    print(f"{multiplier_triples()} distinct encoding triples")
    print(f"{semiprimes()} semiprimes with successful factor extraction")
    assert 61**3063 < 64**3031  # eta < 1/64 for the width-3072 quartic example.
    print("quartic threshold at N=2^1536-1 passed")
