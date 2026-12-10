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


def circle_distance(a, b, modulus):
    diff = (a - b) % modulus
    return min(diff, modulus - diff)


def anchors_for(q):
    return [(2 * j * q + 32) // 64 % q for j in range(32)]


def possible_winners(x, q, anchors):
    # In units of 1/(8K), each reported overlap can differ by at most K.
    # A winner's upper endpoint must reach every competitor's lower endpoint.
    k = (q - 1) // 2
    scores = [8 * (k - circle_distance(x, a, q)) for a in anchors]
    best_lower = max(scores) - k
    return [a for a, score in zip(anchors, scores) if score + k >= best_lower]


def lift_candidates(q, coarse):
    # Enumerate every possible winning-anchor choice, merging identical lifts.
    candidates = set(coarse[-1])
    denominator = q
    for winners in reversed(coarse[:-1]):
        next_candidates = set()
        for t in candidates:
            for a in winners:
                center = a * (2 * denominator // q)
                d0 = circle_distance(t, center, 2 * denominator)
                d1 = circle_distance(t + denominator, center, 2 * denominator)
                assert d0 != d1
                next_candidates.add(t if d0 < d1 else t + denominator)
        candidates = next_candidates
        denominator *= 2
    return {(2 * t * q + denominator) // (2 * denominator) % q for t in candidates}


def test_adversarial(q, exponents):
    anchors = anchors_for(q)
    n = (q - 1).bit_length()
    for x in exponents:
        residues = [(x << i) % q for i in range(n + 1)]
        coarse = [possible_winners(r, q, anchors) for r in residues]
        for r, winners in zip(residues, coarse):
            assert all(6 * circle_distance(r, a, q) < q for a in winners)
        assert lift_candidates(q, coarse) == {x}


def test_dyadic_oracle(p, q):
    from log_bit_spectral_recovery import subgroup

    g, labels = subgroup(p, q)
    k = (q - 1) // 2
    anchors = anchors_for(q)
    n = (q - 1).bit_length()
    # A single fixed table of dyadics per group, rounding in opposite directions
    # on different public residues. The decoder sees only this table's responses.
    numerators = {}
    for e, y in enumerate(labels):
        exact_eighths = 8 * (k - min(e, q - e))
        value = (exact_eighths + (k - 1 if y % 2 else 0)) // k
        assert abs(k * value - exact_eighths) <= k
        numerators[y] = value
    for x, h in enumerate(labels):
        powers = [h]
        for _ in range(n):
            powers.append(pow(powers[-1], 2, p))
        shifts = [pow(g, -a, p) for a in anchors]
        queries = [[v * shift % p for shift in shifts] for v in powers]
        coarse = []
        for row in queries:
            outputs = [numerators[y] for y in row]
            coarse.append([anchors[outputs.index(max(outputs))]])
        answer, = lift_candidates(q, coarse)
        assert answer == x and pow(g, answer, p) == h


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
    groups = [(149, 37), (167, 83), (107, 53), (389, 97)]
    for p, q in groups:
        test_adversarial(q, range(q))
        test_dyadic_oracle(p, q)
    q = (1 << 61) - 1
    test_adversarial(q, [0, 1, q // 3, q // 2, q - 1])
    print(f'Exhausted all admissible anchor winners for {sum(q for _, q in groups)} small exponents '
          'and 5 exponents at 61-bit order; checked 4 fixed dyadic field oracles.')
