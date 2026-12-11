"""Exact finite checks for bounded-span formal translation recovery in characteristic two.

Sparse coefficient vectors serve as an exact identity oracle. The solver closes
a basis under the generators, then uses powers of their difference operators.
The small-instance oracle independently enumerates ordinary binomial translates.
"""

from itertools import combinations, product
from random import Random

from sparse_shift_coset import FiniteField, _expand_small


class CapExceeded(Exception):
    pass


class BinaryBasis:
    def __init__(self):
        self.rows = {}

    def reduce(self, vector, label=0):
        for i in sorted(self.rows, reverse=True):
            if vector & (1 << i):
                row, partner = self.rows[i]
                vector ^= row
                label ^= partner
        return vector, label

    def insert(self, vector, label=0):
        remainder, partner = self.reduce(vector, label)
        if remainder:
            self.rows[remainder.bit_length() - 1] = remainder, partner
        return remainder, partner


def set_coefficient(polynomial, monomial, summand):
    value = polynomial.get(monomial, 0) ^ summand
    if value:
        polynomial[monomial] = value
    else:
        polynomial.pop(monomial, None)


def shift_axis(field, polynomial, axis, point):
    """Lucas's parity rule expands one nonzero shift, even at huge exponents."""
    result = {}
    for powers, c in polynomial.items():
        exponent = powers[axis]
        j = exponent
        while True:
            coeff = field.mul(c, field.power(point, (exponent - j) % (field.size - 1)))
            set_coefficient(result, powers[:axis] + (j,) + powers[axis + 1:], coeff)
            if not j:
                break
            j = (j - 1) & exponent
    return result


def matrix_vector(columns, vector):
    result = 0
    while vector:
        bit = vector & -vector
        result ^= columns[bit.bit_length() - 1]
        vector ^= bit
    return result


def act(matrices, direction, vector):
    while direction:
        bit = direction & -direction
        vector = matrix_vector(matrices[bit.bit_length() - 1], vector)
        direction ^= bit
    return vector


def orbit_model(field, n, source, cap):
    """Retain independent translates and all binary action matrices on their span."""
    basis = BinaryBasis()
    slots = {}
    polynomials = []
    generators = [(i, 1 << j) for i in range(n) for j in range(field.m)]
    matrices = [[] for _ in generators]

    def vector(poly):
        out = 0
        for monomial, coeff in poly.items():
            start = field.m * slots.setdefault(monomial, len(slots))
            out |= coeff << start
        return out

    def retain(poly):
        v = vector(poly)
        remainder, coordinates = basis.reduce(v)
        if not remainder:
            return coordinates
        if len(polynomials) >= cap:
            raise CapExceeded
        unit = 1 << len(polynomials)
        basis.insert(v, unit)
        polynomials.append(poly)
        return unit

    initial = retain(source)
    # Each retained translate supplies a fresh column to every generator matrix.
    for poly in polynomials:
        for index, (axis, point) in enumerate(generators):
            matrices[index].append(retain(shift_axis(field, poly, axis, point)))

    def coordinates(poly):
        rem, coord = basis.reduce(vector(poly))
        return None if rem else coord

    return initial, polynomials, matrices, coordinates


def solve(field, n, source, target, cap):
    initial, polynomials, matrices, coordinates = orbit_model(field, n, source, cap)
    target_vector = coordinates(target)
    if target_vector is None:
        return None
    offset = 0
    directions = [1 << i for i in range(len(matrices))]
    current = initial
    layer = [1 << j for j in range(len(polynomials))]
    while layer:
        next_layer = BinaryBasis()
        for v in layer:
            for matrix in matrices:
                next_layer.insert(v ^ matrix_vector(matrix, v))

        def quotient(v):
            return next_layer.reduce(v)[0]

        pivots = BinaryBasis()
        kernel = []
        for h in directions:
            image = quotient(act(matrices, h, current) ^ current)
            remaining, relation = pivots.insert(image, h)
            if not remaining:
                kernel.append(relation)
        residual, correction = pivots.reduce(quotient(target_vector ^ current))
        if residual:
            return None
        offset ^= correction
        current = act(matrices, correction, current)
        directions = kernel
        assert len(next_layer.rows) < len(layer)
        layer = [row for row, _ in next_layer.rows.values()]
    assert current == target_vector
    return offset, directions


def span(basis, offset=0):
    points = [offset]
    for h in basis:
        points += [p ^ h for p in points]
    assert len(set(points)) == len(points)
    return set(points)


def explicit_coset(field, n, source, target):
    matches = set()
    for h in product(range(field.size), repeat=n):
        if _expand_small(field, source, h) == target:
            matches.add(sum(c << (i * field.m) for i, c in enumerate(h)))
    return matches


def check_small_cases():
    rng = Random(324187)
    checked = 0
    for field in (FiniteField(2), FiniteField(2, (1, 1, 1))):
        for n in (1, 2, 3):
            for _ in range(10):
                f = {tuple(rng.randrange(4) for _ in range(n)): rng.randrange(1, field.size)
                     for _ in range(4)}
                h = tuple(rng.randrange(field.size) for _ in range(n))
                positives = _expand_small(field, f, h)
                targets = [f, positives, {(0,) * n: 1}, {}]
                for g in targets:
                    answer = solve(field, n, f, g, field.size**n)
                    actual = set() if answer is None else span(answer[1], answer[0])
                    assert actual == explicit_coset(field, n, f, g)
                    checked += 1
    return checked


def polynomial_sum(p, q):
    result = p.copy()
    for e, value in q.items():
        set_coefficient(result, e, value)
    return result


def polynomial_product(field, p, q):
    result = {}
    for a, c in p.items():
        for b, d in q.items():
            set_coefficient(result, tuple(x + y for x, y in zip(a, b)), field.mul(c, d))
    return result


def moore_independent(field, polynomials):
    """Triangular pivot product, testing binary independence in the fraction field."""
    waiting = list(polynomials)
    while waiting:
        pivot, *rest = waiting
        if not pivot:
            return False
        waiting = [polynomial_product(field, q, polynomial_sum(pivot, q)) for q in rest]
    return True


def check_moore():
    field = FiniteField(2, (1, 1, 1))
    _, polynomials, _, coordinates = orbit_model(field, 1, {(3,): 1}, 4)
    assert len(polynomials) == 4
    checked = 0
    for mask in range(1 << len(polynomials)):
        poly = {}
        for j, v in enumerate(polynomials):
            if mask >> j & 1:
                poly = polynomial_sum(poly, v)
        assert coordinates(poly) == mask
        assert not moore_independent(field, polynomials + [poly])
        # An in-span target uses bit j iff replacing basis element j preserves rank.
        lookup = sum(1 << j for j in range(len(polynomials))
                     if moore_independent(field, polynomials[:j] + polynomials[j+1:] + [poly]))
        assert lookup == mask
        checked += 1
    outside = {(7,): 1}
    assert coordinates(outside) is None and moore_independent(field, polynomials + [outside])
    return checked + 1


def check_limits():
    field = FiniteField(2)
    offset, kernel = solve(field, 3, {}, {}, 0)
    assert span(kernel, offset) == set(range(8))
    assert solve(field, 3, {}, {(0, 0, 0): 1}, 0) is None

    # A linear-size cubic form with exponentially many distinct translates.
    n = 24
    f = {tuple(3 if i == j else 0 for i in range(n)): 1 for j in range(n)}
    try:
        orbit_model(field, n, f, n)
    except CapExceeded:
        pass
    else:
        raise AssertionError("accepted a span larger than the cap")
    origin, basis, _, _ = orbit_model(field, n, f, n + 1)
    assert origin == 1 and len(basis) == n + 1
    shift = sum(1 << j for j in range(n) if j % 3 == 1)
    target = f
    for j in range(n):
        if shift & (1 << j):
            target = shift_axis(field, target, j, 1)
    assert solve(field, n, f, target, n + 1) == (shift, [])
    assert solve(field, n, f, {(0,) * n: 1}, n + 1) is None

    # This formal polynomial vanishes on GF4 but has nonconstant formal terms.
    # Translation by a GF4 element contributes zero from the two Frobenius terms.
    ext = FiniteField(2, (1, 1, 1))
    huge = {(1 << 4096,): 1, (1,): 1}
    assert solve(ext, 1, huge, {}, 1) is None
    offset, kernel = solve(ext, 1, huge, huge, 1)
    assert span(kernel, offset) == {0, 1, 2, 3}
    g = polynomial_sum(huge, {(3,): 1})
    shifted = shift_axis(ext, g, 0, 3)
    assert solve(ext, 1, g, shifted, 4) == (3, [])


def check_regular_kernel():
    field = FiniteField(2)
    n = 3
    f = {(1,) * n: 1}
    _, basis, _, coordinates = orbit_model(field, n, f, 2**n)
    assert len(basis) == 2**n
    one = {(0,) * n: 1}
    obstructor = polynomial_sum(f, one)
    assert coordinates(obstructor) is not None
    assert solve(field, n, f, obstructor, 2**n) is None
    monomials = list(product(range(2), repeat=n))
    for count in range(1, len(monomials) + 1):
        for support in combinations(monomials, count):
            poly = dict.fromkeys(support, 1)
            maximal = max(support, key=sum)
            for i, bit in enumerate(maximal):
                if bit:
                    poly = polynomial_sum(poly, shift_axis(field, poly, i, 1))
            assert poly == one
    return (1 << len(monomials)) - 1


if __name__ == "__main__":
    small = check_small_cases()
    probes = check_moore()
    check_limits()
    kernels = check_regular_kernel()
    print(f"{small} formal shift cosets, {probes} Moore coordinate probes, and {kernels} "
          "nonzero regular-module vectors checked; zero/cap, 24-variable and high-degree cases passed")
