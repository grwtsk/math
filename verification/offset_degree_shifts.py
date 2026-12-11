"""Finite checks for classical period recovery from low Boolean offset degree."""

from fractions import Fraction
from itertools import combinations, product
from random import Random

from sparse_shift_coset import FiniteField


def span(basis):
    points = [0]
    for direction in basis:
        points += [point ^ direction for point in points]
    return set(points)


def restrict_kernel(basis, images):
    """Kernel of a binary-linear map, expressed in ambient coordinates."""
    pivots = {}
    result = []
    for vector, image in zip(basis, images):
        while image:
            leading = image.bit_length()
            if leading not in pivots:
                pivots[leading] = (image, vector)
                break
            previous_image, previous_vector = pivots[leading]
            image ^= previous_image
            vector ^= previous_vector
        else:
            result.append(vector)
    return result


def cube(label, start, directions):
    """XOR of the values on a binary cube, with multiplicities, in Gray order."""
    result = label(start)
    for step in range(1, 1 << len(directions)):
        pivot = (step & -step).bit_length() - 1
        start ^= directions[pivot]
        result ^= label(start)
    return result


def periods(label, width, degree, trials, rng, coordinate_tuples=False):
    basis = [1 << i for i in range(width)]
    for order in reversed(range(degree)):
        if coordinate_tuples:
            tuples = combinations((1 << i for i in range(width)), order)
        else:
            tuples = ([rng.randrange(1 << width) for _ in range(order)]
                      for _ in range(trials if order else 1))
        for directions in tuples:
            origin = cube(label, 0, directions)
            images = [origin ^ cube(label, v, directions) for v in basis]
            basis = restrict_kernel(basis, images)
            if not basis:
                return []
    return basis


def exhaustive_periods(table):
    return {s for s in range(len(table))
            if all(value == table[x ^ s] for x, value in enumerate(table))}


def algebraic_degree(table):
    coefficients = table[:]
    width = len(table).bit_length() - 1
    for bit in range(width):
        mask = 1 << bit
        for x in range(len(table)):
            if x & mask:
                coefficients[x] ^= coefficients[x ^ mask]
    return max((bin(x).count("1") for x, v in enumerate(coefficients) if v), default=0)


def check_kernels():
    rng = Random(27)
    tables = [[mask >> x & 1 for x in range(8)] for mask in range(256)]
    for width in (4, 5, 6):
        for _ in range(25):
            # Pull arbitrary three-bit vector tables back through a linear map.
            columns = [rng.randrange(8) for _ in range(width)]
            small = [rng.randrange(16) for _ in range(8)]
            table = []
            for x in range(1 << width):
                image = 0
                for bit, column in enumerate(columns):
                    if x & (1 << bit):
                        image ^= column
                table.append(small[image])
            tables.append(table)
    for table in tables:
        width = len(table).bit_length() - 1
        expected = exhaustive_periods(table)
        for exact in (False, True):
            result = periods(table.__getitem__, width, algebraic_degree(table), 40, rng,
                             coordinate_tuples=exact)
            assert span(result) == expected
    return len(tables)


def check_contractions():
    width = 4
    size = 1 << width
    tested = 0
    for order in (1, 2, 3):
        monomials = [x for x in range(size) if bin(x).count("1") == order]
        bound = Fraction(1)
        for j in range(1, order + 1):
            bound *= 1 - Fraction(1, 2**j)
        for mask in range(1, 1 << len(monomials)):
            table = [sum((mask >> i & 1) * ((x & monomial) == monomial)
                         for i, monomial in enumerate(monomials)) % 2
                     for x in range(size)]
            hits = sum(cube(table.__getitem__, 0, directions)
                       for directions in product(range(size), repeat=order))
            fraction = Fraction(hits, size**order)
            assert fraction >= bound
            if mask == 1:
                assert fraction == bound
            tested += 1
    return tested


def check_field_labels():
    base = FiniteField(2, (1, 1, 1))
    field = FiniteField(2, (1, 1, 0, 0, 1))
    alpha = next(a for a in range(field.size) if field.power(a, 2) ^ a ^ 1 == 0)
    embed = (0, 1, alpha, alpha ^ 1)
    rng = Random(44)

    def polynomial(z):
        # An 81-squaring straight-line program with formal degree 2^81.
        y = z
        for _ in range(81):
            y = field.mul(y, y)
        return y ^ z

    checked = 0
    for z in range(field.size):
        for delta in (0, 1, 2):
            table = [polynomial(z ^ embed[x]) ^ (embed[delta] if tag else 0)
                     for tag in (0, 1) for x in range(base.size)]
            basis = periods(table.__getitem__, 3, 2, 36, rng)
            # Formal difference is s^(2^81)+s = s^2+s on the base field.
            correct = {s for s in range(base.size)
                       if (base.mul(s, s) ^ s) == delta}
            assert {v ^ 4 for v in span(basis) if v & 4} == correct
            checked += 1
        # A bad extension offset can hide a formal difference.
        value = field.power(z, 4) ^ z
        table = [0] * 4 + [value] * 4
        basis = periods(table.__getitem__, 3, 1, 36, rng)
        assert any(v & 4 for v in basis) == (z in embed)
        checked += 1
    return checked


def check_incomplete_stage():
    # With tag = bit 0 these are the two translates xy and (x+1)(y+1).
    def label(v):
        bit = v & 1
        return ((v >> 1 & 1) ^ bit) & ((v >> 2 & 1) ^ bit)

    assert all(label(v) == label(v ^ 7) for v in range(8))
    # If all order-one samples are zero, they remove no directions.
    images = [label(0) ^ label(1 << i) for i in range(3)]
    missed = span(restrict_kernel([1, 2, 4], images))
    assert all(v & 1 == 0 for v in missed)


if __name__ == "__main__":
    print(f"{check_kernels()} Boolean tables agreed with exhaustive period search")
    print(f"{check_contractions()} nonzero homogeneous forms met the contraction bound")
    print(f"{check_field_labels()} finite-field tagged labels checked")
    check_incomplete_stage()
    print("verified that a missed stage can cause a false rejection")
