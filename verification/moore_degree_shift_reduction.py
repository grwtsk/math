"""Finite reference checks for the succinct degree-oracle shift reduction.

Expanded formal polynomials stand in for oracle circuits in these checks.
The scalar solver asks only packed univariate degrees. The homogeneous solver
uses orbit products for the leading-form independence queries.
"""

from itertools import combinations, product
from random import Random

from sparse_shift_coset import FiniteField, _expand_small


def add(p, q):
    result = dict(p)
    for monomial, value in q.items():
        value ^= result.get(monomial, 0)
        if value:
            result[monomial] = value
        else:
            del result[monomial]
    return result


def multiply(field, p, q):
    result = {}
    for a, x in p.items():
        for b, y in q.items():
            monomial = tuple(i + j for i, j in zip(a, b))
            result[monomial] = result.get(monomial, 0) ^ field.mul(x, y)
    return {a: x for a, x in result.items() if x}


def degree(p):
    return max((sum(a) for a in p), default=-1)


def translated(field, p, shift):
    """Expand via binary powers, retaining formal exponents of any size."""
    q = {}
    for a, x in p.items():
        term = {(0,) * len(a): x}
        for i, (e, h) in enumerate(zip(a, shift)):
            while e:
                bit = e & -e
                exponent = tuple(bit if j == i else 0 for j in range(len(a)))
                factor = {exponent: 1}
                if h:
                    factor[(0,) * len(a)] = field.power(h, bit % (field.size - 1))
                term = multiply(field, term, factor)
                e ^= bit
        q = add(q, term)
    return q


def polynomial_one(n):
    return {(0,) * n: 1}


def pivot_product(field, n, entries):
    pending = list(entries)
    result = polynomial_one(n)
    while pending:
        pivot, *later = pending
        result = multiply(field, result, pivot)
        pending = [multiply(field, x, add(x, pivot)) for x in later]
    return result


def independent_top(field, n, entries, k):
    return degree(pivot_product(field, n, entries)) == k * (2**len(entries) - 1)


def direct_product(field, n, entries):
    result = polynomial_one(n)
    for size in range(1, len(entries) + 1):
        for selected in combinations(entries, size):
            total = {}
            for x in selected:
                total = add(total, x)
            result = multiply(field, result, total)
    return result


def packed_degree(field, p, weights):
    """Degree after monomial substitution and interleaving binary coordinates."""
    return max((field.m * sum(e * w for e, w in zip(a, weights)) + x.bit_length() - 1
                for a, x in p.items()), default=-1)


def check_total_degree_packing(field, n, p, bound):
    base = 1 << max(1, bound.bit_length())
    width = base**n
    weights = [width + base**i for i in range(n)]
    packed = packed_degree(field, p, weights)
    assert max(-1, packed // (field.m * width)) == degree(p)


def combine(vectors, mask):
    out = 0
    for i, v in enumerate(vectors):
        if mask >> i & 1:
            out ^= v
    return out


def field_vector(field, n, v):
    return tuple((v >> (i * field.m)) % field.size for i in range(n))


def scalar_step(p, columns, field, weights):
    k = max(packed_degree(field, q, weights) for q in [p] + columns)
    if k < 0:
        return True
    rhs = packed_degree(field, p, weights) == k
    active = [packed_degree(field, q, weights) == k for q in columns]
    if not any(active):
        return None
    pivot = active.index(True)
    kernel = [(1 << i) ^ (int(bit) << pivot) for i, bit in enumerate(active) if i != pivot]
    return int(rhs) << pivot, kernel


def homogeneous_step(p, columns, field, n):
    k = max(degree(q) for q in [p] + columns)
    if k < 0:
        return True
    basis = []
    pivots = []
    free = []
    for i, q in enumerate(columns):
        if independent_top(field, n, basis + [q], k):
            basis.append(q)
            pivots.append(1 << i)
        else:
            free.append(i)
    if independent_top(field, n, basis + [p], k):
        return None

    def coordinates(q):
        bits = [independent_top(field, n, basis[:i] + [q] + basis[i + 1:], k)
                for i in range(len(basis))]
        return sum(v for v, present in zip(pivots, bits) if present)

    return coordinates(p), [(1 << i) ^ coordinates(columns[i]) for i in free]


def solve(field, n, f, g, method):
    dimension = field.m * n
    offset = 0
    directions = [1 << j for j in range(dimension)]
    base = 1 << max(1, max(degree(f), degree(g)).bit_length())
    weights = [base**i for i in range(n)]
    for _ in range(dimension + 1):
        p = add(translated(field, f, field_vector(field, n, offset)), g)
        cols = [add(translated(field, f, field_vector(field, n, h)), f) for h in directions]
        step = (scalar_step(p, cols, field, weights) if method == "scalar"
                else homogeneous_step(p, cols, field, n))
        if step is None:
            return set()
        if step is True:
            return {offset ^ combine(directions, v) for v in range(1 << len(directions))}
        shift, kernel = step
        assert len(kernel) < len(directions)
        offset ^= combine(directions, shift)
        directions = [combine(directions, v) for v in kernel]
    raise AssertionError("dimension bound exceeded")


def forward_bits(circuit):
    """Coefficient bitset from ordinary forward polynomial operations over F2."""
    values = []
    for op, *inputs in circuit:
        if op in ("0", "1", "x"):
            result = {"0": 0, "1": 1, "x": 2}[op]
        else:
            left, right = (values[i] for i in inputs)
            if op == "+":
                result = left ^ right
            else:
                result = 0
                while right:
                    if right & 1:
                        result ^= left
                    left <<= 1
                    right >>= 1
        values.append(result)
    return values[-1]


def routing_bits(circuit):
    """XOR the monomials at the leaves of the binary-demand nondeterminism."""
    def descend(i, demands, exponent):
        if i < 0:
            return 1 << exponent
        d = demands[i]
        op, *inputs = circuit[i]
        if not inputs:
            if op == "0" and d:
                return 0
            return descend(i - 1, demands, exponent + (d if op == "x" else 0))
        left, right = inputs
        if op == "*":
            updated = demands.copy()
            updated[left] += d
            updated[right] += d
            return descend(i - 1, updated, exponent)
        result = 0
        part = d
        while True:
            updated = demands.copy()
            updated[left] += part
            updated[right] += d - part
            result ^= descend(i - 1, updated, exponent)
            if part == 0:
                return result
            part = (part - 1) & d

    return descend(len(circuit) - 1, [0] * (len(circuit) - 1) + [1], 0)


def main():
    rng = Random(49037)
    fields = [FiniteField(2), FiniteField(2, (1, 1, 1))]
    cosets = 0
    products = 0
    for field in fields:
        for n in (1, 2):
            monomials = [a for a in product(range(4), repeat=n) if sum(a) <= 3]
            def sample():
                values = {a: rng.randrange(field.size) for a in monomials}
                return {a: x for a, x in values.items() if x}

            for i in range(24):
                f = sample()
                h = field_vector(field, n, rng.randrange(field.size**n))
                g = sample() if i % 2 else _expand_small(field, f, h)
                expected = {v for v in range(field.size**n)
                            if _expand_small(field, f, field_vector(field, n, v)) == g}
                for method in ("scalar", "homogeneous"):
                    assert solve(field, n, f, g, method) == expected
                cosets += 1
            for i in range(8):
                entries = [sample() for _ in range(3)]
                if i % 2:
                    entries[-1] = add(entries[0], entries[1])
                norm = pivot_product(field, n, entries)
                assert norm == direct_product(field, n, entries)
                check_total_degree_packing(field, n, norm, 3 * (2**len(entries) - 1))
                products += 1

    # Exhaustive pairs of Boolean-coefficient univariate formal cubics.
    for fbits, gbits in product(range(16), repeat=2):
        f = {(i,): 1 for i in range(4) if fbits >> i & 1}
        g = {(i,): 1 for i in range(4) if gbits >> i & 1}
        expected = {v for v in range(2) if _expand_small(fields[0], f, (v,)) == g}
        for method in ("scalar", "homogeneous"):
            assert solve(fields[0], 1, f, g, method) == expected
        cosets += 1

    # Over F4, (X+h)^(2^4096+1) expands to X^(2^4096+1) + h X^(2^4096)
    # + h X + h^2. Its distinct leading difference coefficient encodes h.
    field = fields[1]
    exponent = 1 << 4096
    f = {(exponent + 1,): 1}
    for h in (1, 2, 3):
        g = {**f, (exponent,): h, (1,): h, (0,): field.mul(h, h)}
        for method in ("scalar", "homogeneous"):
            assert solve(field, 1, f, g, method) == {h}
        cosets += 1
    circuits = [[("x",), ("1",), ("+", 0, 1), ("*", 2, 2), ("*", 2, 3)],
                [("x",), ("+", 0, 0), ("*", 1, 1)]]
    for _ in range(64):
        circuit = [("0",), ("1",), ("x",)]
        for i in range(3, 10):
            circuit.append((rng.choice(("+", "*")), rng.randrange(i), rng.randrange(i)))
        circuits.append(circuit)
    for circuit in circuits:
        assert routing_bits(circuit) == forward_bits(circuit)
    print(f"{cosets} full shift cosets checked by both procedures; "
          f"{products} orbit products and degree packings checked; "
          f"{len(circuits)} DAGs checked by binary-demand routing.")


if __name__ == "__main__":
    main()
