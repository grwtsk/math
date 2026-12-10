"""Finite checks for the random-encoding parity oracle, using exact counts."""

from fractions import Fraction
from itertools import permutations
from math import gcd


def one_query_full(q):
    """Best deterministic one-query rule, enumerating every encoding and observation."""
    encodings = []
    for rest in permutations(range(2, q)):
        enc = (0, 1, *rest)
        dec = [0] * q
        for exponent, label in enumerate(enc):
            dec[label] = exponent
        encodings.append((enc, dec))
    correct = 0
    for target in range(q):
        best = 0
        for a in range(q):
            for b in range(q):
                for sign in (-1, 1):
                    counts = [[0, 0] for _ in range(q)]
                    for enc, dec in encodings:
                        result = enc[(dec[a] + sign * dec[b]) % q]
                        counts[result][dec[target] % 2] += 1
                    best = max(best, sum(max(row) for row in counts))
        correct += best
    return Fraction(correct, q * len(encodings))


def one_query_orbits(q):
    """Quotient by label permutations fixing 0, 1, and the given target."""
    # A target outside {0,1} can be named 2. Two arguments need ≤2 new names.
    best = Fraction(0)
    for a in range(5):
        for b in range(5):
            fresh = sorted({a, b} - {0, 1, 2})
            for sign in (-1, 1):
                counts = [[0, 0] for _ in range(6)]
                trials = 0
                for exponents in permutations(range(2, q), 1 + len(fresh)):
                    dec = dict(zip([0, 1, 2, *fresh], [0, 1, *exponents]))
                    exponent = (dec[a] + sign * dec[b]) % q
                    # Unnamed result labels are equiprobable by symmetry.
                    label = next((k for k, v in dec.items() if v == exponent), 5)
                    counts[label][exponents[0] % 2] += 1
                    trials += 1
                success = Fraction(sum(max(row) for row in counts), trials)
                best = max(best, success)
    return (2 + (q - 2) * best) / q


def fourier_relations():
    for q in range(2, 31):
        # Determine the character phases on a fiber directly. Where they
        # vary, they have equal multiplicities on a coset of a nontrivial
        # subgroup, so their complex roots of unity sum to zero.
        for x in range(q):
            fiber = [(a, b) for a in range(q) for b in range(q)
                     if (a + b * x) % q == 1]
            for j in range(q):
                for k in range(q):
                    phase_counts = [0] * q
                    for a, b in fiber:
                        phase_counts[(j * a + k * b) % q] += 1
                    occupied = {i for i, count in enumerate(phase_counts) if count}
                    size = len(occupied)
                    assert (size == 1) == (k == j * x % q)
                    assert q % size == 0
                    period = q // size
                    assert occupied == {(j + t * period) % q for t in range(size)}
                    assert all(phase_counts[i] == period for i in occupied)
        good = 0
        for k in range(q):
            for l in range(q):
                differences = [d for d in range(q) if d * k % q == d * l % q == 0]
                assert len(differences) == gcd(gcd(k, l), q)
                good += len(differences) == 1
        assert 4 * good >= q * q


def explicit_subgroup_shifts():
    # Build direct exponent tables for every odd-order element of the listed
    # prime fields. The reduction itself queries just their low-bit tables.
    tested = 0
    for p in (3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47):
        for g in range(2, p):
            exponents = {}
            power = 1
            while power not in exponents:
                exponents[power] = len(exponents)
                power = power * g % p
            q = len(exponents)
            if q % 2 == 0:
                continue
            width = (q - 1).bit_length()
            shifts = [pow((q + 1) // 2, j, q) for j in range(width)]
            low_bit = {h: x % 2 for h, x in exponents.items()}
            for h, x in exponents.items():
                targets = [pow(h, shift, p) for shift in shifts]
                word = sum(low_bit[v] << j for j, v in enumerate(targets))
                assert (-q * word) % (1 << width) == x
                tested += 1
    print(f"Nonadaptive fixed-LSB recovery verified for {tested} explicit subgroup instances.")


if __name__ == "__main__":
    for q in (5, 7, 47):
        optimum = one_query_orbits(q)
        if q <= 7:
            assert optimum == one_query_full(q)
        # Three initial forms and up to three new forms per operation.
        bound = Fraction(q + 1, 2 * q) + Fraction(15, q)
        assert optimum <= bound
        print(f"q={q}, optimal one-query average success {optimum}, bound {min(1, bound)}")
    explicit_subgroup_shifts()
    fourier_relations()
    print("Two-sample recovery counts verified for all orders 2 through 30.")
