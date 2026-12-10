"""Finite arithmetic checks for LogBitGeneratorRank.md. Run with Python 3."""

from collections import Counter
from fractions import Fraction
from math import isqrt


def is_prime(n):
    return n >= 2 and all(n % d for d in range(2, isqrt(n) + 1))


def recover_prime_ratio(h, p, bound):
    """Enumerate convergents k/b of h/p and test the bounded positive lift."""
    u, v = h, p
    k0, k1, b0, b1 = 0, 1, 1, 0
    while v:
        quotient, remainder = divmod(u, v)
        k0, k1 = k1, quotient * k1 + k0
        b0, b1 = b1, quotient * b1 + b0
        if b1 > bound:
            break
        a = h * b1 - k1 * p
        if 2 <= a <= bound and a != b1 and is_prime(a) and is_prime(b1):
            return a, b1
        u, v = v, remainder
    return None


def check_field(p):
    bound = isqrt((p - 1) // 2)
    primes = [a for a in range(2, bound + 1) if is_prime(a)]
    all_ratios = {}
    for a in primes:
        for b in primes:
            if a != b:
                residue = a * pow(b, -1, p) % p
                assert residue not in all_ratios
                all_ratios[residue] = (a, b)
    for h in range(1, p):
        assert recover_prime_ratio(h, p, bound) == all_ratios.get(h)

    groups = 0
    for q in range(2, p):
        if (p - 1) % q or not is_prime(q):
            continue
        groups += 1
        index = (p - 1) // q
        # The map a -> a^q has kernel H, so its fibers index the cosets.
        cosets = Counter(pow(a, q, p) for a in primes)
        covered = [h for h in all_ratios if pow(h, q, p) == 1]
        assert len(covered) == sum(n * (n - 1) for n in cosets.values())
        assert index * (len(covered) + len(primes)) >= len(primes) ** 2
        g = next(h for h in range(2, p) if pow(h, q, p) == 1)
        logs = {pow(g, e, p): e for e in range(q)}
        for h in covered:
            a, b = all_ratios[h]
            diff = (logs[pow(a, index, p)] - logs[pow(b, index, p)]) % q
            assert diff == index * logs[h] % q
            if index % q:
                assert diff * pow(index, -1, q) % q == logs[h]
            else:
                assert diff == 0
        if q > 2:
            assert sum((-1) ** logs[h] for h in covered) == 0
    return groups


def exact_rank(rows):
    matrix = [[Fraction(x) for x in row] for row in rows]
    rank = 0
    for col in range(len(rows[0])):
        pivot = next((i for i in range(rank, len(rows)) if matrix[i][col]), None)
        if pivot is None:
            continue
        matrix[rank], matrix[pivot] = matrix[pivot], matrix[rank]
        for i in range(rank + 1, len(rows)):
            scale = matrix[i][col] / matrix[rank][col]
            if scale:
                for j in range(col, len(rows[0])):
                    matrix[i][j] -= scale * matrix[rank][j]
        rank += 1
    return rank


def check_generators(q):
    exponents = range(1, q)
    rows = [[(-1) ** (z * pow(r, -1, q) % q) for z in exponents] for r in exponents]
    m = (q - 1) // 2
    assert exact_rank(rows) == m  # Small-order observation only.
    for r, row in zip(exponents, rows):
        assert sum(row) == 0
        assert all(row[z - 1] == -row[q - z - 1] for z in exponents)
        assert {z for z in exponents if row[z - 1] == 1} == {
            r * 2 * j % q for j in range(1, m + 1)
        }

    # Work in a finite field containing all (q-1)st roots. Character identities
    # reduce exactly there, without choosing a floating-point comparison tolerance.
    n = q - 1
    ell = next(k * n + 1 for k in range(1, 1000) if is_prime(k * n + 1))
    root = next(a for a in range(2, ell) if len({pow(a, j, ell) for j in range(n)}) == n
                and pow(a, n, ell) == 1)
    primitive = next(a for a in exponents if len({pow(a, j, q) for j in range(n)}) == n)
    logs = {pow(primitive, j, q): j for j in range(n)}
    for k in range(n):
        chi = {z: pow(root, k * logs[z], ell) for z in exponents}
        eigenvalue = sum(rows[0][z - 1] * chi[z] for z in exponents) % ell
        if k:
            assert eigenvalue == 2 * chi[2] * sum(chi[j] for j in range(1, m + 1)) % ell
        for r, row in zip(exponents, rows):
            assert sum(row[z - 1] * chi[z] for z in exponents) % ell == eigenvalue * chi[r] % ell


if __name__ == '__main__':
    fields = [p for p in range(3, 500) if is_prime(p)]
    groups = sum(check_field(p) for p in fields)
    orders = [q for q in range(3, 44) if is_prime(q)]
    for q in orders:
        check_generators(q)
    print(f'Checked {len(fields)} prime fields, {groups} subgroup orders, and {len(orders)} sign matrices.')
