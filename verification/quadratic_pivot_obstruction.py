"""Finite checks for QuadraticPivotObstruction.md. Standard-library Python 3.9+."""

from itertools import combinations
from random import Random


def set_bits(mask):
    while mask:
        bit = mask & -mask
        yield bit
        mask ^= bit


def parity(mask):
    return bin(mask).count("1") & 1


def walsh_axis(values, bit):
    for offset in range(0, len(values), 2 * bit):
        for j in range(offset, offset + bit):
            a, b = values[j], values[j + bit]
            values[j], values[j + bit] = a + b, a - b


class Field:
    def __init__(self, m):
        self.m = m
        self.q = q = 1 << m
        modulus = {1: 3, 2: 7, 3: 11, 4: 19}[m]

        def product(a, b):
            c = 0
            while b:
                if b & 1:
                    c ^= a
                b >>= 1
                a <<= 1
                if a & q:
                    a ^= modulus
            return c

        self.mul = [[product(a, b) for b in range(q)] for a in range(q)]
        self.trace = []
        for a in range(q):
            t, x = 0, a
            for _ in range(m):
                t ^= x
                x = self.mul[x][x]
            assert x == a and t in (0, 1)
            self.trace.append(t)
        self.dual = [None] * q
        for a in range(q):
            key = sum(self.trace[self.mul[a][1 << j]] << j for j in range(m))
            assert self.dual[key] is None
            self.dual[key] = a

    def unpack(self, x):
        return [(x >> (self.m * i)) & (self.q - 1) for i in range(4)]

    def outer(self, y):
        a, b, c, d = self.unpack(y)
        return [self.mul[a][c], self.mul[a][d], self.mul[b][c], self.mul[b][d]]

    def readout(self, p, determinant):
        a, b, c, d = p
        return self.trace[self.mul[a][d] ^ (self.mul[b][c] if determinant else 0)]

    def pairing(self, a, p):
        return sum(self.trace[self.mul[x][y]] for x, y in zip(a, p)) % 2


def check_core_and_circuit(field):
    # A and Y are primary field coordinates; only measured Walsh labels P use
    # the trace-dual basis. Track exact integer amplitudes with one denominator.
    q = field.q
    block = q ** 4
    labels = [field.unpack(i) for i in range(block)]
    maps = [field.outer(y) for y in range(block)]
    initial = [1 - 2 * field.pairing(a, p) for p in maps for a in labels]

    # All linear twists of the reduced core, in primal binary coordinates.
    signs = [value * (1 - 2 * field.readout(labels[i % block], True))
             for i, value in enumerate(initial)]
    for bit in set_bits(len(signs) - 1):
        walsh_axis(signs, bit)
    assert signs[0] == q ** 6
    assert max(map(abs, signs[1:])) == q ** 5

    # Independent circuit evolution on every wire, including the readout bit.
    dual_labels = [[field.dual[j] for j in row] for row in labels]
    t = block * block
    nums = initial * 2
    for bit in set_bits(block - 1):
        walsh_axis(nums, bit)
    for determinant in (False, True):
        for flip in (0, 1):
            values = nums.copy()
            for i in range(t, 2*t):
                if field.readout(dual_labels[i % block], determinant) ^ flip:
                    values[i] *= -1
            walsh_axis(values, t)
            denominator = 4 * q ** 12
            assert sum(v*v for v in values) == denominator
            ones = sum(v*v for v in values[t:])
            selected = sum(field.readout(p, determinant) ^ flip for p in maps)
            assert block * ones == denominator * selected
            if determinant:
                assert ones == flip * denominator


def elimination_rows(rows):
    pivots = {}
    for row in rows:
        while row:
            j = row.bit_length() - 1
            if j not in pivots:
                pivots[j] = row
                break
            row ^= pivots[j]
    return pivots


def kernel(rows, n):
    pivots = elimination_rows(rows)
    basis = []
    for j in range(n):
        if j not in pivots:
            v = 1 << j
            for i, row in sorted(pivots.items()):
                v |= parity(row & v) << i
            basis.append(v)
    return basis


def contractions(cubics, n):
    columns = [set() for _ in range(n)]
    for triple in cubics:
        for bit in set_bits(triple):
            columns[bit.bit_length() - 1].add(triple ^ bit)
    return columns


def contract(columns, u):
    result = set()
    for bit in set_bits(u):
        result ^= columns[bit.bit_length() - 1]
    return result


def polar_rows(form, n):
    rows = [0] * n
    for pair in form:
        for bit in set_bits(pair):
            rows[bit.bit_length() - 1] ^= pair ^ bit
    return rows


def wedge(left, right):
    return parity_terms(a | b for a in left for b in right if not a & b)


def parity_terms(monomials):
    result = set()
    for term in monomials:
        result.symmetric_difference_update((term,))
    return result


def value(terms, x):
    return sum((term & x) == term for term in terms) % 2


def find_partner(terms, n, u):
    columns = contractions([t for t in terms if bin(t).count("1") == 3], n)
    p = contract(columns, u)
    fourth = {}
    for j, q in enumerate(columns):
        for monomial in wedge(p, q):
            fourth[monomial] = fourth.get(monomial, 0) | (1 << j)
    for v in kernel(polar_rows(p, n) + list(fourth.values()), n):
        if value(terms, 0) ^ value(terms, u) ^ value(terms, v) ^ value(terms, u ^ v):
            return v
    return None


def directly_eligible(table, n, u, v):
    if u == v or not v:
        return False
    if any(table[x] ^ table[x ^ u] ^ table[x ^ v] ^ table[x ^ u ^ v] != 1
           for x in range(1 << n)):
        return False
    span, rest = {0, u, v, u ^ v}, [0]
    for bit in set_bits((1 << n) - 1):
        if bit not in span:
            span |= {x ^ bit for x in span}
            rest += [x ^ bit for x in rest]
    reduced = [table[x ^ v] if table[x] ^ table[x ^ u] else table[x] for x in rest]
    for bit in set_bits(len(reduced) - 1):
        for x in range(len(reduced)):
            if x & bit:
                reduced[x] ^= reduced[x ^ bit]
    return all(not coefficient or bin(x).count("1") <= 3 for x, coefficient in enumerate(reduced))


def check_rank(field, rng):
    m = field.m
    terms = set()
    for j in range(4):
        for x in range(m):
            for a in range(m):
                for b in range(m):
                    if field.trace[field.mul[1 << x][field.mul[1 << a][1 << b]]]:
                        terms.add((1 << (j*m + x)) | (1 << ((4+j//2)*m + a)) |
                                  (1 << ((6+j%2)*m + b)))
    n = 8*m
    columns = contractions(terms, n)
    directions = ([*range(1, 1 << n)] if m == 1 else
                  [1 << i for i in range(n)] + [rng.randrange(1, 1 << n) for _ in range(128)])
    for u in directions:
        rank = len(elimination_rows(polar_rows(contract(columns, u), n)))
        assert rank >= 2*m


def main():
    for m in (1, 2):
        check_core_and_circuit(Field(m))
    rng = Random(20261210)
    for m in (1, 2, 3, 4):
        check_rank(Field(m), rng)
    n = 6
    for _ in range(18):
        terms = {mask for mask in range(1 << n)
                 if bin(mask).count("1") <= 3 and rng.randrange(3) == 0}
        table = [value(terms, x) for x in range(1 << n)]
        for u in range(1, 1 << n):
            v = find_partner(terms, n, u)
            if v is None:
                assert not any(directly_eligible(table, n, u, w) for w in range(1, 1 << n))
            else:
                assert directly_eligible(table, n, u, v)
    # For rank-six and rank-eight canonical forms, check the full kernel on two-forms.
    for n in (6, 7, 8, 9):
        pairs = [(1 << i) | (1 << j) for i, j in combinations(range(n), 2)]
        p = {3 << i for i in range(0, n-1, 2)}
        rows = {}
        for j, pair in enumerate(pairs):
            for term in wedge(p, {pair}):
                rows[term] = rows.get(term, 0) | (1 << j)
        assert kernel(rows.values(), len(pairs)) == [sum(1 << j for j, a in enumerate(pairs) if a in p)]
    print("65,792 Walsh coefficients, 8 circuit probabilities, 711 contraction ranks, "
          "1,134 fixed-direction searches, and 4 wedge kernels checked.")


if __name__ == "__main__":
    main()
