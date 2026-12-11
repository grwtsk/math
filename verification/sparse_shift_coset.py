"""Recover all additive shifts of two sparse formal finite-field polynomials.

An element of GF(p^m) is an integer whose base-p digits are its coefficients
in the supplied polynomial basis. A polynomial is a dict from n-tuples of
nonnegative exponents to field elements. No truth table is constructed.
"""

from itertools import product
from math import comb, isqrt
from typing import NamedTuple


def polynomial_remainder(a, b, p):
    """Remainder of two coefficient lists over GF(p), lowest degree first."""
    a = list(a)
    inverse = pow(b[-1], -1, p)
    while a and a[-1] == 0:
        a.pop()
    while len(a) >= len(b):
        offset = len(a) - len(b)
        scale = a[-1] * inverse
        for i, coeff in enumerate(b):
            a[offset + i] = (a[offset + i] - scale * coeff) % p
        while a and a[-1] == 0:
            a.pop()
    return a


class FiniteField:
    """GF(p)[t]/(modulus); omit the modulus for the prime field."""

    def __init__(self, p, modulus=None):
        if p < 2 or any(p % i == 0 for i in range(2, isqrt(p) + 1)):
            raise ValueError("p must be prime")
        self.p = p
        self.modulus = tuple((0, 1) if modulus is None else modulus)
        self.m = len(self.modulus) - 1
        if (self.m < 1 or self.modulus[-1] != 1 or
                any(not 0 <= c < p for c in self.modulus)):
            raise ValueError("supply a monic modulus with canonical coefficients")
        self.size = p**self.m
        if self.m > 1:
            self._check_irreducible()

    def coordinates(self, a):
        coords = []
        for _ in range(self.m):
            a, c = divmod(a, self.p)
            coords.append(c)
        return coords

    def encode(self, coords):
        a = 0
        for c in reversed(coords):
            a = a * self.p + c % self.p
        return a

    def add(self, a, b):
        if self.p == 2:
            return a ^ b
        if self.m == 1:
            return (a + b) % self.p
        return self.encode([x+y for x, y in zip(self.coordinates(a), self.coordinates(b))])

    def neg(self, a):
        if self.p == 2:
            return a
        if self.m == 1:
            return (-a) % self.p
        return self.encode([-x for x in self.coordinates(a)])

    def mul(self, a, b):
        if not a or not b:
            return 0
        if a == 1:
            return b
        if b == 1:
            return a
        if self.m == 1:
            return a * b % self.p
        coeffs = [0] * (2*self.m - 1)
        right = self.coordinates(b)
        for i, x in enumerate(self.coordinates(a)):
            for j, y in enumerate(right):
                coeffs[i+j] += x*y
        return self.encode(polynomial_remainder([c % self.p for c in coeffs], self.modulus, self.p))

    def power(self, a, exponent):
        out = 1
        while exponent:
            if exponent & 1:
                out = self.mul(out, a)
            a = self.mul(a, a)
            exponent >>= 1
        return out

    def _check_irreducible(self):
        # Every reducible degree-m polynomial has a factor of degree <= m/2.
        # The degree-d irreducibles divide X^(p^d)-X.
        x = self.p
        y = x
        for _ in range(self.m // 2):
            y = self.power(y, self.p)
            a = self.modulus
            b = self.coordinates(self.add(y, self.neg(x)))
            while b and b[-1] == 0:
                b.pop()
            while b:
                a, b = b, polynomial_remainder(a, b, self.p)
            if len(a) != 1:
                raise ValueError("modulus is reducible")


class Echelon:
    """Normalized row basis over the specified field, indexed by leading column."""

    def __init__(self, field):
        self.field = field
        self.rows = {}

    def insert(self, row):
        f = self.field
        for i in range(len(row)):
            c = row[i]
            if not c:
                continue
            if i not in self.rows:
                inv = f.power(c, f.size - 2)
                self.rows[i] = [f.mul(inv, x) for x in row]
                return True
            factor = f.neg(c)
            row = [f.add(x, f.mul(factor, y)) for x, y in zip(row, self.rows[i])]
        return False


class ShiftCoset(NamedTuple):
    offset: tuple
    basis: tuple  # directions in GF(p^m)^n, with scalars in GF(p)


def _solve(rows, width, p):
    """Solve augmented rows dot (u,1) = 0 over the prime field."""
    if width in rows:
        return None
    free = [j for j in range(width) if j not in rows]

    def back_substitute(last, free_axis=None):
        x = [0] * width + [last]
        if free_axis is not None:
            x[free_axis] = 1
        for j in sorted(rows, reverse=True):
            x[j] = -sum(a*b for a, b in zip(rows[j][j+1:], x[j+1:])) % p
        return x[:-1]

    return back_substitute(1), [back_substitute(0, j) for j in free]


def _lift_terms(f, g, n, field):
    """Position (i,j) means the formal variable x_i^(p^j)."""
    terms = []
    positions = set()
    for poly in (f, g):
        block = []
        for exps, coeff in poly.items():
            if (len(exps) != n or any(not isinstance(e, int) or e < 0 for e in exps)
                    or not isinstance(coeff, int) or not 0 <= coeff < field.size):
                raise ValueError("invalid exponent tuple or coefficient")
            if not coeff:
                continue
            digits = {}
            for i, e in enumerate(exps):
                j = 0
                while e:
                    e, v = divmod(e, field.p)
                    if v:
                        digits[i, j] = v
                    j += 1
            positions.update(digits)
            block.append((digits, coeff))
        terms.append(block)
    positions = sorted(positions)
    dense = [[(tuple(digits.get(pos, 0) for pos in positions), coeff)
              for digits, coeff in block] for block in terms]
    return positions, dense


def degree_witness_rows(field, positions, blocks, degree):
    """Return (digit monomial, raw coefficient row) spanning one degree layer.

    Each block is (lifted sparse terms, original-variable shift). Rows refer
    to actual monomials, are independent over field, and span the combined
    coefficient rows of all blocks at the requested total digit degree.
    """
    if degree < 0:
        raise ValueError("degree must be nonnegative")
    terms = []
    for slot, (poly, shift) in enumerate(blocks):
        tied = [field.power(shift[i], field.p**(j % field.m)) for i, j in positions]
        terms.extend((digits, coeff, tied, slot) for digits, coeff in poly)
    spaces = {0: [((), [c for _, c, _, _ in terms])]}
    for i in range(len(positions)):
        local_degree = max((digits[i] for digits, _, _, _ in terms), default=0)
        next_spaces = {}
        echelon = {}
        for e in range(min(degree, local_degree) + 1):
            diagonal = []
            for digits, _, shift, _ in terms:
                a = digits[i]
                c = (field.mul(comb(a, e) % field.p, field.power(shift[i], a-e))
                     if e <= a else 0)
                diagonal.append(c)
            if not any(diagonal):
                continue
            for t, space in spaces.items():
                if t + e > degree:
                    continue
                if t+e not in next_spaces:
                    next_spaces[t+e] = []
                    echelon[t+e] = Echelon(field)
                for mon, row in space:
                    new_row = [field.mul(x, y) for x, y in zip(row, diagonal)]
                    if echelon[t+e].insert(new_row):
                        next_spaces[t+e].append((mon + (e,), new_row))
        spaces = next_spaces
    result = []
    independent = Echelon(field)
    for mon, row in spaces.get(degree, []):
        outputs = [0] * len(blocks)
        for value, (_, _, _, slot) in zip(row, terms):
            outputs[slot] = field.add(outputs[slot], value)
        if independent.insert(outputs):
            result.append((mon, tuple(outputs)))
    return result


def _degree_equations(field, prime, positions, f, g, offset, directions, degree):
    zero = (0,) * len(offset)
    r = len(directions)
    blocks = [(f, h) for h in directions] + [(f, zero), (f, offset), (g, zero)]
    equations = Echelon(prime)
    for _, outputs in degree_witness_rows(field, positions, blocks, degree):
        differences = [field.add(v, field.neg(outputs[r])) for v in outputs[:r]]
        differences.append(field.add(outputs[r+1], field.neg(outputs[r+2])))
        for prime_row in zip(*(field.coordinates(x) for x in differences)):
            equations.insert(prime_row)
    return equations.rows


def combine_vectors(field, start, coefficients, vectors):
    """Add the specified linear combination of vectors to start."""
    result = list(start)
    for c, vector in zip(coefficients, vectors):
        for i, v in enumerate(vector):
            result[i] = field.add(result[i], field.mul(c, v))
    return tuple(result)


def sparse_shift_coset(field, n, f, g):
    """Return None or ShiftCoset(a,H) for all shifts s with f(X+s)=g(X).

    field is a FiniteField(p, modulus). f and g use polynomial-basis integer
    coefficients and exponent-tuple keys. H is a basis over the prime field.
    Runtime is polynomial in the sparse encoding length and field degree
    for fixed characteristic; the identity tested is in the polynomial ring.
    """
    if n < 0:
        raise ValueError("n must be nonnegative")
    positions, (f, g) = _lift_terms(f, g, n, field)
    prime = FiniteField(field.p)
    offset = (0,) * n
    directions = [tuple(field.p**j if i == axis else 0 for i in range(n))
                  for axis in range(n) for j in range(field.m)]

    max_degree = max((sum(digits) for digits, _ in f+g), default=0)
    for k in range(max_degree, -1, -1):
        rows = _degree_equations(field, prime, positions, f, g, offset, directions, k)
        solution = _solve(rows, len(directions), field.p)
        if solution is None:
            return None
        step, kernel = solution
        offset = combine_vectors(field, offset, step, directions)
        directions = [combine_vectors(field, (0,)*n, v, directions) for v in kernel]
    return ShiftCoset(offset, tuple(directions))


def _expand_small(field, polynomial, shift):
    """Independent direct binomial expansion on the original small exponents."""
    result = {}
    for powers, c in polynomial.items():
        for monomial in product(*(range(e+1) for e in powers)):
            value = c
            for e, j, h in zip(powers, monomial, shift):
                value = field.mul(value, comb(e, j) % field.p)
                value = field.mul(value, field.power(h, e-j))
            result[monomial] = field.add(result.get(monomial, 0), value)
    return {monomial: c for monomial, c in result.items() if c}


def _points(field, coset):
    if coset is None:
        return set()
    points = {coset.offset}
    for v in coset.basis:
        points = {tuple(field.add(a, field.mul(c, b)) for a, b in zip(u, v))
                  for c in range(field.p) for u in points}
    assert len(points) == field.p**len(coset.basis)
    return points


def _check_witness_rows(field):
    """Check both the coefficient values at the labels and their spanning claim."""
    f = {(4, 2): 1, (1, 1): field.size-1, (0, 0): 1}
    g = {(3, 1): 1, (0, 2): field.size-1}
    positions, (lf, lg) = _lift_terms(f, g, 2, field)
    h = (field.size-1, 1)
    blocks = [(lf, h), (lg, (1, 0)), (lf, (0, 0))]
    expanded = [_expand_small(field, p, s) for p, s in
                [(f, h), (g, (1, 0)), (f, (0, 0))]]
    support = set().union(*(p.keys() for p in expanded))
    max_k = max(sum(d) for block, _ in blocks for d, _ in block)
    for k in range(max_k + 1):
        check = Echelon(field)
        for mon, row in degree_witness_rows(field, positions, blocks, k):
            assert sum(mon) == k
            original = [0, 0]
            for (i, j), digit in zip(positions, mon):
                original[i] += digit * field.p**j
            assert row == tuple(p.get(tuple(original), 0) for p in expanded)
            assert check.insert(row)
        for exps in support:
            if sum(exps[i] // field.p**j % field.p for i, j in positions) == k:
                assert not check.insert([p.get(exps, 0) for p in expanded])


def _checks():
    from random import Random

    rng = Random(1943)
    f2, f3 = FiniteField(2), FiniteField(3)
    f4 = FiniteField(2, (1, 1, 1))
    f9 = FiniteField(3, (1, 0, 1))
    assert f4.mul(2, 2) == 3 and f9.mul(3, 3) == 2
    try:
        FiniteField(2, (1, 0, 1))
    except ValueError:
        pass
    else:
        raise AssertionError("reducible modulus accepted")

    count = 0

    def compare(field, n, f, g):
        nonlocal count
        target = {m: c for m, c in g.items() if c}
        expected = {a for a in product(range(field.size), repeat=n)
                    if _expand_small(field, f, a) == target}
        found = _points(field, sparse_shift_coset(field, n, f, g))
        assert found == expected, (field.size, f, g, expected, found)
        count += 1

    for field, n, mons in [(f2, 2, list(product(range(2), repeat=2))),
                           (f3, 1, [(0,), (1,)]), (f4, 1, [(0,), (2,)])]:
        polys = [dict(zip(mons, c)) for c in product(range(field.size), repeat=len(mons))]
        for f, g in product(polys, repeat=2):
            compare(field, n, f, g)

    for field in (f2, f3, f4, f9):
        _check_witness_rows(field)
        for _ in range(12):
            n = 2
            polys = [{(rng.randrange(4), rng.randrange(3)): rng.randrange(field.size)
                      for _ in range(3)} for _ in range(2)]
            shift = tuple(rng.randrange(field.size) for _ in range(n))
            compare(field, n, polys[0], _expand_small(field, polys[0], shift))
            compare(field, n, *polys)
    compare(f2, 0, {(): 1}, {(): 1})
    compare(f2, 1, {(2,): 1}, {(1,): 1})  # Same Boolean function, different formal polynomials.
    f = {(2, 0): 1, (1, 0): 1}
    g = {**f, (0, 0): 1}
    assert _points(f4, sparse_shift_coset(f4, 2, f, g)) == set(product((2, 3), range(4)))
    # Three exponent encodings whose *numeric* values cannot be expanded.
    for field, j, h in [(f2, 4096, 1), (f4, 4097, 2), (f9, 1025, 3)]:
        power = field.p**j
        conjugate = field.power(h, field.p**(j % field.m))
        f = {(power+1,): 1}
        g = {**f, (power,): h, (1,): conjugate, (0,): field.mul(h, conjugate)}
        assert _points(field, sparse_shift_coset(field, 1, f, g)) == {(h,)}
    return count


if __name__ == "__main__":
    print(f"Passed {_checks()} direct formal comparisons, a GF(4) affine coset,"
          " four monomial witness span checks, and three high-exponent cases.")
