"""Exact finite checks for MixedCharacterFrontier.md. Uses only Python 3."""

from itertools import product
from random import Random


def dot(x, y):
    return bin(x & y).count("1") % 2


def features(terms, x):
    return sum((dot(a, x) ^ u) * (dot(b, x) ^ v)
               for a, u, b, v in terms) % 2


def folded(terms):
    """Integer signed weights from the four-way rule, denominator 4**m."""
    weights = {0: 1}
    for a, u, b, v in terms:
        children = {}
        for key, w in weights.items():
            for alpha, beta in product(range(2), repeat=2):
                target = key ^ (alpha * a) ^ (beta * b)
                sign = (-1) ** ((alpha * u) ^ (beta * v) ^ (alpha * beta))
                children[target] = children.get(target, 0) + sign * w
        weights = {key: value for key, value in children.items() if value}
    return weights


def dual_basis(basis):
    """Solve basis[i] · dual[j] = [i=j] over the binary field."""
    width = len(basis)
    rows = [x | (1 << (width + i)) for i, x in enumerate(basis)]
    for i in range(width):
        j = next(j for j in range(i, width) if rows[j] >> i & 1)
        rows[i], rows[j] = rows[j], rows[i]
        for k in range(width):
            if k != i and rows[k] >> i & 1:
                rows[k] ^= rows[i]
    return [sum(((row >> (width + i)) & 1) << j for j, row in enumerate(rows))
            for i in range(width)]


def polar_spectrum(width, terms):
    """Nonzero Walsh signs and polar rank, without enumerating the radical."""
    def q(x):
        return features(terms, x)

    constant = q(0)
    polar_rows = [0] * width
    for a, _, b, _ in terms:
        for j in range(width):
            if a >> j & 1:
                polar_rows[j] ^= b
            if b >> j & 1:
                polar_rows[j] ^= a

    def polar(x, y):
        result = 0
        while x:
            first = x & -x
            result ^= dot(polar_rows[first.bit_length() - 1], y)
            x ^= first
        return result

    remaining = [1 << i for i in range(width)]
    paired = []
    radical = []
    while remaining:
        e = remaining.pop()
        partner = next((i for i, x in enumerate(remaining) if polar(e, x)), None)
        if partner is None:
            radical.append(e)
            continue
        f = remaining.pop(partner)
        paired.extend((e, f))
        remaining = [x ^ (polar(x, f) * e) ^ (polar(x, e) * f) for x in remaining]

    rank = len(paired)
    basis = paired + radical
    dual = dual_basis(basis)
    base = 0
    for d, k in zip(dual[rank:], radical):
        base ^= (q(k) ^ constant) * d
    signs = {}
    for coords in range(1 << rank):
        gamma = base
        for j, d in enumerate(dual[:rank]):
            if coords >> j & 1:
                gamma ^= d
        exponent = constant
        for e, f in zip(paired[::2], paired[1::2]):
            exponent ^= (q(e) ^ constant ^ dot(e, gamma)) * (q(f) ^ constant ^ dot(f, gamma))
        signs[gamma] = (-1) ** exponent
    return rank, signs


def check():
    # Compare raw paired expansion, direct dual sums, and polar construction.
    rng = Random(18479)
    for _ in range(256):
        width = rng.randrange(7)
        bound = 1 << width
        terms = [(rng.randrange(bound), rng.randrange(2), rng.randrange(bound), rng.randrange(2))
                 for _ in range(rng.randrange(9))]
        rank, signs = polar_spectrum(width, terms)
        weights = folded(terms)
        assert len(signs) == 1 << rank
        assert weights.keys() == signs.keys()
        for g in range(bound):
            walsh_sum = sum((-1) ** (features(terms, x) ^ dot(g, x)) for x in range(bound))
            assert walsh_sum == signs.get(g, 0) * (1 << (width - rank // 2))
            assert weights.get(g, 0) == signs.get(g, 0) * (1 << (len(terms) - rank // 2))

    # 122 features, rank two. The first 40 pairs alone have rank 80.
    count = 40
    terms = []
    for a, b, d in [(1 << (3*i), 2 << (3*i), 4 << (3*i)) for i in range(count)]:
        terms.extend(((a, 0, b, 0), (a, 0, d, 0), (a, 0, b ^ d, 0)))
    # Adverse ordering separates all cancellations.
    terms = terms[::3] + terms[1::3] + terms[2::3]
    p = 1 << (3 * count)
    terms.append((p, 0, p << 1, 0))
    rank, signs = polar_spectrum(3 * count + 2, terms)
    assert rank == 2 and signs == {0: 1, p: 1, p << 1: 1, 3 * p: -1}

    # A quartic sign on four fresh bits and a cubic sign on three others.
    total = sum((-1) ** (int((x & 15) == 15) ^ int((x >> 4) == 7)) for x in range(128))
    assert total == 84
    print("Passed 256 signed Fourier comparisons, 122-feature sparse spectrum, and exact promise margin.")


if __name__ == "__main__":
    check()
