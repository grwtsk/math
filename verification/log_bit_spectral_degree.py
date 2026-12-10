"""Exact small cyclic examples for spectral degree and grid restrictions."""

from fractions import Fraction


def overlap_counts(indices, q):
    counts = [0] * q
    for a in indices:
        for b in indices:
            counts[(a - b) % q] += 1
    return counts


def conjugate_remainder(values, j):
    # Up to common normalization, evaluate the transform at a primitive root
    # by reducing modulo 1+X+...+X^(q-1). Coefficients stay exact integers.
    q = len(values)
    coeffs = [0] * q
    for e, value in enumerate(values):
        coeffs[-j * e % q] += value
    return tuple(c - coeffs[-1] for c in coeffs[:-1])


def normalized_variance(values, denominator):
    q = len(values)
    mean = Fraction(sum(values), q * denominator)
    second_moment = Fraction(sum(x * x for x in values), q * denominator ** 2)
    return second_moment - mean ** 2


def check_set(indices, q):
    size = len(indices)
    counts = overlap_counts(indices, q)
    degree = len({conjugate_remainder(counts, j) for j in range(1, q)})
    stabilizer = {a for a in range(1, q) if all(counts[a * e % q] == counts[e] for e in range(q))}
    assert degree * len(stabilizer) == q - 1
    mean = Fraction(size, q)
    variance = normalized_variance(counts, size)
    assert variance <= Fraction(degree, q - 1) * (1 - mean) ** 2

    # Check the variance consequence for every singleton decomposition whose
    # whole-group coefficient is an attained value. This does not test Sanders's theorem.
    for constant in set(counts):
        singleton_weight = sum(abs(x - constant) for x in counts)
        assert variance <= Fraction(2 * singleton_weight, size * q)
    return degree, variance


def check_progression(q, length):
    indices = range(length)
    counts = overlap_counts(indices, q)
    assert counts == [max(0, length - min(e, q - e)) for e in range(q)]
    degree, variance = check_set(indices, q)
    assert degree == (q - 1) // 2
    assert variance == Fraction(2 * length ** 2 + 1, 3 * length * q) - Fraction(length, q) ** 2
    if length == (q - 1) // 2:
        for e, count in enumerate(counts):
            distance = length - count
            assert e in (distance, -distance % q)


if __name__ == '__main__':
    subsets = 0
    for q in (3, 5, 7, 11):
        for mask in range(1, 1 << q):
            indices = [j for j in range(q) if mask >> j & 1]
            check_set(indices, q)
            subsets += 1
    progressions = 0
    for q in (5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53):
        for length in range(2, (q + 1) // 2):
            check_progression(q, length)
            progressions += 1
    print(f'Checked {subsets} nonempty subsets and {progressions} progression lengths exactly.')
