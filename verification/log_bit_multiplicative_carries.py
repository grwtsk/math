"""Finite checks for the public residue carry calculations. Python 3, standard library."""

from fractions import Fraction
from itertools import product


def lifted_coordinate(y, order, prime, carry):
    """Evaluate with binary powering, using only group operations and carry calls."""
    identity_carry = carry(1, 1)

    def multiply(left, right):
        x, m = left
        z, n = right
        return x * z % prime, m + n + carry(x, z) - identity_carry

    result = (1, 0)
    power = (y, 0)
    remaining = order
    while remaining:
        if remaining & 1:
            result = multiply(result, power)
        remaining //= 2
        if remaining:
            power = multiply(power, power)
    assert result[0] == 1
    return result[1] % order


def check_character_carries(prime, order, generator):
    elements = [pow(generator, i, prime) for i in range(order)]
    assert len(set(elements)) == order and pow(generator, order, prime) == 1
    checks = 0
    for frequency in range(order):
        # Signed, deterministic, pointwise phase noise, followed by wraparound.
        turns = {
            y: (Fraction(round(Fraction(256 * (frequency * i % order), order))
                         + ((13 * y + frequency) % 5 - 2), 256) % 1)
            for i, y in enumerate(elements)
        }

        def corrected(x, y):
            delta = turns[x] + turns[y] - turns[x * y % prime]
            integer = round(delta)
            assert abs(delta - integer) < Fraction(1, 16)
            return integer

        def gauge(x):
            return ((x + frequency) % 7) - 3

        def changed(x, y):
            return corrected(x, y) + gauge(x) + gauge(y) - gauge(x * y % prime) + 4

        for carry in (corrected, changed):
            table = {(x, y): carry(x, y) for x, y in product(elements, repeat=2)}
            row = {x: sum(table[x, y] for y in elements) for x in elements}
            for x, y in product(elements, repeat=2):
                assert row[x] + row[y] - row[x * y % prime] == order * table[x, y]
            for i, y in enumerate(elements):
                answer = lifted_coordinate(y, order, prime, carry)
                assert answer == row[y] % order == frequency * i % order
                if frequency:
                    recovered = answer * pow(lifted_coordinate(generator, order, prime, carry),
                                             -1, order) % order
                    assert pow(generator, recovered, prime) == y
                checks += 1
    return checks


def check_residue_candidates(prime, order, generator):
    elements = [pow(generator, i, prime) for i in range(order)]
    log = {y: i for i, y in enumerate(elements)}
    fermat = {y: (pow(y, prime - 1, prime**2) - 1) // prime for y in elements}
    lift = {y: y * (1 + prime * fermat[y]) % prime**2 for y in elements}
    center = {y: (i + order // 2) % order - order // 2 for y, i in log.items()}
    nonzero = 0
    for x, y in product(elements, repeat=2):
        t, r = divmod(x * y, prime)
        kappa = t * pow(r, -1, prime) % prime
        assert (fermat[r] - fermat[x] - fermat[y]) % prime == kappa
        assert lift[x] * lift[y] % prime**2 == lift[r]
        nonzero += center[x] + center[y] != center[r]
    assert 4 * nonzero == order**2 - 1
    for x, y, z in product(elements, repeat=3):
        xy, yz, xyz = x * y % prime, y * z % prime, x * y * z % prime
        left = int(xy < x) + int(xyz < xy)
        right = int(yz < y) + int(xyz < x)
        u = int(xy < x) + int(xyz < xy) - int(xyz < x)
        assert u in (0, 1)
        assert (left != right) == (u != (yz < y))
    return order**2, order**3


def check_bit_carry_classification(q):
    # Include asymmetric tables too, with only the identity row/column fixed.
    positions = list(product(range(1, q), repeat=2))
    wraps = set()
    for k in range(q):
        mask = sum((int((k * x % q) + (k * y % q) >= q) << i)
                   for i, (x, y) in enumerate(positions))
        wraps.add(mask)
        if k:
            majority_errors = sum(((k * x % q) + (k * y % q) >= q) != (2 * (k * y % q) > q)
                                  for x, y in product(range(q), repeat=2))
            assert 4 * majority_errors == q**2 - 1
    found = set()
    for mask in range(1 << len(positions)):
        matrix = [[0] * q for _ in range(q)]
        for i, (x, y) in enumerate(positions):
            matrix[x][y] = (mask >> i) & 1
        if all(matrix[x][y] + matrix[(x + y) % q][z] ==
               matrix[y][z] + matrix[x][(y + z) % q]
               for x, y, z in product(range(1, q), repeat=3)):
            found.add(mask)
    assert found == wraps
    return 1 << len(positions)


def check_independent_comparators():
    for p in (3, 5, 7):
        mismatch = sum((z < x) != (z < y) for x, y, z in product(range(p), repeat=3))
        assert 3 * mismatch == p * (p**2 - 1)
        failures = 0
        for x, y, xy, yz, xyz in product(range(p), repeat=5):
            u = int(xy < x) + int(xyz < xy) - int(xyz < x)
            failures += u != (yz < y)
        assert 2 * failures == p**3 * (p**2 - 1)


def main():
    coordinates = pairs = triples = 0
    for params in ((7, 3, 2), (11, 5, 3), (23, 11, 2), (47, 23, 2)):
        coordinates += check_character_carries(*params)
        pcount, tcount = check_residue_candidates(*params)
        pairs += pcount
        triples += tcount
    check_independent_comparators()
    binary_tables = sum(check_bit_carry_classification(q) for q in (3, 5))

    def canonical_kappa(x, y):
        t, r = divmod(x * y, 11)
        return t * pow(r, -1, 11) % 11

    assert canonical_kappa(3, 9) + canonical_kappa(5, 5) == 15
    assert canonical_kappa(9, 5) + canonical_kappa(3, 1) == 4
    print(f"{coordinates} lifted coordinates, {pairs} field lifts, {triples} subgroup "
          f"triples, {binary_tables} binary tables, 3 independent-field checks, and the "
          "integer-lift counterexample passed")


if __name__ == "__main__":
    main()
