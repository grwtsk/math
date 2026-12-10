"""Independent finite checks for SimonPolynomialPeriods.md. Python 3, no packages."""

from collections import defaultdict
from itertools import product
from random import Random


def parity(x):
    return bin(x).count("1") % 2


def basis(rows):
    pivots = {}
    for x in rows:
        while x:
            i = x.bit_length() - 1
            if i not in pivots:
                pivots[i] = x
                break
            x ^= pivots[i]
    return [pivots[i] for i in sorted(pivots)]


def nullspace(rows, width):
    rows = basis(rows)
    pivots = {row.bit_length() - 1 for row in rows}
    ans = []
    for j in range(width):
        if j not in pivots:
            x = 1 << j
            for row in rows:
                x ^= parity(x & row) << (row.bit_length() - 1)
            ans.append(x)
    return ans


def linear_combination(coords, vectors):
    ans = 0
    for j, v in enumerate(vectors):
        if coords >> j & 1:
            ans ^= v
    return ans


def coefficient_rows(n, poly, directions, degree):
    # For each direction compare the translated rank-one summands to the original.
    terms = [(mon, shift, j) for j, s in enumerate(directions)
             for mon in poly for shift in (0, s)]
    masks = [sum(1 << i for i, term in enumerate(terms) if term[2] == j)
             for j in range(len(directions))]
    spaces = [[(1 << len(terms)) - 1]] + [[] for _ in range(degree)]
    for i in range(n):
        power_masks = [0] * (1 + min(degree, max((mon[i] for mon in poly), default=0)))
        for t, (mon, shift, _) in enumerate(terms):
            original = mon[i]
            for e in range(len(power_masks)):
                # In characteristic two (X+1)^d = product of X^(2^j)+1 for set bits j.
                present = (e & ~original) == 0 if shift >> i & 1 else e == original
                if present:
                    power_masks[e] |= 1 << t
        next_spaces = []
        for j in range(degree + 1):
            rows = (v & mask for e, mask in enumerate(power_masks[:j+1]) for v in spaces[j-e])
            next_spaces.append(basis(rows))
        spaces = next_spaces
    return [sum(parity(mask & row) << j for j, mask in enumerate(masks))
            for row in spaces[-1]]


def periods(n, polys):
    directions = [1 << j for j in range(n)]
    max_degree = max((sum(mon) for p in polys for mon in p), default=0)
    for degree in reversed(range(max_degree)):
        rows = [row for p in polys for row in coefficient_rows(n, p, directions, degree)]
        keep = nullspace(rows, len(directions))
        directions = [linear_combination(s, directions) for s in keep]
        if not directions:
            break
    return directions


def sparse_checks():
    rng = Random(627)
    for _ in range(96):
        n = rng.randrange(1, 7)
        polys = [rng.sample(range(1 << n), rng.randrange(1 << n)) for _ in range(2)]
        vals = [tuple(sum(x & m == m for m in p) % 2 for p in polys) for x in range(1 << n)]
        direct = {s for s in range(1 << n) if all(vals[x] == vals[x ^ s] for x in range(1 << n))}
        powers = [[tuple((mon >> i) & 1 for i in range(n)) for mon in p] for p in polys]
        found = periods(n, powers)
        assert {linear_combination(v, found) for v in range(1 << len(found))} == direct
    assert periods(40, [[(1,)*40]]) == []
    for _ in range(40):
        polys = [rng.sample([(i, j) for i in range(5) for j in range(5-i)], 5)]
        def value(x, y):
            terms = []
            for i, j in polys[0]:
                term = 1
                for z in [x]*i + [y]*j:
                    term = gf8_mul(term, z)
                terms.append(term)
            acc = 0
            for term in terms:
                acc ^= term
            return acc
        values = {(x, y): value(x, y) for x, y in product(range(8), repeat=2)}
        direct = {s for s in range(4) if all(
            v == values[x ^ (s & 1), y ^ (s >> 1)] for (x, y), v in values.items())}
        found = periods(2, polys)
        assert {linear_combination(v, found) for v in range(1 << len(found))} == direct


def gf8_mul(a, b):
    acc = 0
    while b:
        if b & 1:
            acc ^= a
        b >>= 1
        a <<= 1
        if a & 8:
            a ^= 11  # X^3 + X + 1
    return acc


def quantum_checks():
    for polynomial, expected_periods in [
        (lambda x, y: gf8_mul(x, y), {0}),
        (lambda x, y: x ^ y, {0, 3}),
        (lambda x, y: gf8_mul(x, x) ^ x ^ gf8_mul(y, y) ^ y, {0, 1, 2, 3}),
    ]:
        collisions = [0] * 4
        probs = [0] * 4
        encoded = [0] * 4
        for u, v in product(range(8), repeat=2):
            labels = [polynomial(u ^ (x & 1), v ^ (x >> 1)) for x in range(4)]
            for s in range(4):
                collisions[s] += sum(label == labels[x ^ s] for x, label in enumerate(labels))
            for y in range(4):
                for target, fn in ((probs, lambda t: t), (encoded, lambda t: t ^ (4 * (t & 3 == 3)))):
                    amplitudes = defaultdict(int)
                    for x, label in enumerate(labels):
                        amplitudes[fn(label)] += (-1) ** parity(x & y)
                    target[y] += sum(a*a for a in amplitudes.values())
        assert sum(probs) == 16 * 64 and probs == encoded
        assert {s for s in range(4) if collisions[s] == 4*64} == expected_periods
        for s in range(4):
            assert sum((-1)**parity(s & y) * probs[y] for y in range(4)) == 4 * collisions[s]
            assert s in expected_periods or 4*collisions[s] <= 4*64


def field_cube_checks():
    # GF(4) in the basis 1,a with a^2+a+1=0. Its absolute trace is the high bit.
    mul = ((0, 0, 0, 0), (0, 1, 2, 3), (0, 2, 3, 1), (0, 3, 1, 2))
    for k in (2, 3):
        counts = [0] * 4
        for entries in product(range(4), repeat=k*k):
            if k == 2:
                x, y, z, w = entries
                determinant = mul[x][w] ^ mul[y][z]
            else:
                a, b, c, d, e, f, g, h, i = entries
                determinant = (mul[a][mul[e][i] ^ mul[f][h]] ^
                               mul[b][mul[d][i] ^ mul[f][g]] ^
                               mul[c][mul[d][h] ^ mul[e][g]])
            counts[determinant] += 1
        invertible = 1
        for j in range(k):
            invertible *= 4**k - 4**j
        assert counts[1:] == [invertible // 3] * 3
        for a in (1, 2, 3):
            cube_sum = sum(count * (-1)**(mul[a][v] >> 1) for v, count in enumerate(counts))
            assert 3*cube_sum == 3 * 4**(k*k) - 4*invertible

    # Exhaust the complete Boolean direction cubes for a three-factor product.
    for dirs in product(range(4), repeat=6):
        ds = (dirs[:3], dirs[3:], (1, 2, 3))
        cube = [(0, 0, 0)]
        for direction in ds:
            cube += [tuple(x ^ h for x, h in zip(point, direction)) for point in cube]
        derivative = 0
        for x, y, z in cube:
            derivative ^= mul[mul[x][y]][z]
        (a, b, c), (d, e, f), (g, h, i) = ds
        det = (mul[a][mul[e][i] ^ mul[f][h]] ^ mul[b][mul[d][i] ^ mul[f][g]] ^
               mul[c][mul[d][h] ^ mul[e][g]])
        assert derivative == det


if __name__ == "__main__":
    sparse_checks()
    quantum_checks()
    field_cube_checks()
    print("Passed 96 multilinear and 40 general sparse period-space comparisons, a degree-40 monomial, "
          "three exact GF(8) Simon spectra, GF(4) determinant distributions at orders 2 and 3, and 4096 field derivative cubes.")
