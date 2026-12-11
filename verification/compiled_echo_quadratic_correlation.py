"""Finite checks for CompiledEchoQuadraticCorrelation.md, using Python 3."""

from fractions import Fraction
from itertools import combinations, product
from random import Random

from compile_echo_code import compile_amplitude, record_slice
from doubly_even_echo import direct
from simon_polynomial_periods import basis, linear_combination, nullspace


weight = getattr(int, "bit_count", lambda x: bin(x).count("1"))


def set_bits(mask):
    while mask:
        bit = mask & -mask
        yield bit
        mask ^= bit


def grover(m):
    hadamards = [("H", i) for i in range(3)]
    flips = [("X", i) for i in range(3)]
    mark = flips + [("CCZ", 0, 1, 2)] + flips
    readout = [("H", 3), ("CCZ", 0, 1, 3), ("CCZ", 0, 2, 3), ("H", 3)]
    return hadamards + (mark + hadamards + mark + hadamards) * m + readout


def echo(m, flip):
    unitary = grover(m)
    if flip:
        unitary.append(("X", 3))
    return unitary + [("Z", 3)] + unitary[::-1]


def row_words(columns, dimension):
    rows = [0] * dimension
    for j, column in enumerate(columns):
        for bit in set_bits(column):
            rows[bit.bit_length() - 1] |= 1 << j
    return rows


def signed_count(rows):
    """Enumerate in Gray order, flipping just one generator row per word."""
    word = 0
    total = 1
    for j in range(1, 1 << len(rows)):
        word ^= rows[(j & -j).bit_length() - 1]
        w = weight(word)
        assert w % 4 == 0
        total += 1 if w % 8 == 0 else -1
    return total


def check_centers(rows, length, seed):
    """Check the Z4 quadratic expansion of the ambient-center correction."""
    rng = Random(seed)
    for _ in range(32):
        center = rng.getrandbits(length)
        message = rng.getrandbits(len(rows))
        word = linear_combination(message, rows)
        chosen = [row for i, row in enumerate(rows) if message >> i & 1]
        overlap = sum(weight(row & center) for row in chosen)
        overlap -= 2*sum(weight(a & b & center) for a, b in combinations(chosen, 2))
        delta = weight(word ^ center) - weight(word) - weight(center)
        assert (delta + 2*overlap) % 8 == 0


def code_cubic(columns):
    """Triple row intersections modulo two, directly from the emitted columns."""
    odd_columns = set()
    for column in columns:
        odd_columns.symmetric_difference_update((column,))
    triples = set()
    for column in odd_columns:
        for i, j, k in combinations(set_bits(column), 3):
            triples.symmetric_difference_update((i | j | k,))
    return triples


def oracle_tensor(gates, records):
    marked_inputs = []
    cubic = set()
    for j, gate in enumerate(g for g in gates if g[0] == "CCZ"):
        if gate == ("CCZ", 0, 1, 2):
            triple = [form >> 1 for form in records[3*j:3*j+3]]
            marked_inputs.extend(triple)
            for a, b, c in product(*(set_bits(form) for form in triple)):
                if len({a, b, c}) == 3:
                    cubic.symmetric_difference_update((a | b | c,))
    return marked_inputs, cubic


def check_echo(m, flip, expected):
    gates = echo(m, flip)
    numerators, hadamards = direct(4, gates, 0)
    assert hadamards % 2 == 0
    assert Fraction(numerators[0], 1 << (hadamards // 2)) == expected
    dimension, exponent, columns = compile_amplitude(4, gates)
    raw_dimension, raw_exponent, _, records = record_slice(4, gates, 0, 0)
    assert (raw_dimension, raw_exponent) == (12*m + 4, 12*m + 8)
    assert dimension - raw_dimension == exponent - raw_exponent in (0, 2)
    assert len(basis(columns)) == dimension
    rows = row_words(columns, dimension)
    assert all(weight(row) % 4 == 0 for row in rows)
    assert all(weight(a & b) % 2 == 0 for a, b in combinations(rows, 2))

    marked_inputs, expected_cubic = oracle_tensor(gates, records)
    assert len(basis(marked_inputs)) == len(marked_inputs) == 12*m
    assert code_cubic(columns) == expected_cubic
    if m <= 1:
        assert Fraction(signed_count(rows), 1 << (exponent // 2)) == expected
        check_centers(rows, len(columns), seed=41*m + flip)
    return dimension


def check_joint(m, j, probability, flip):
    anchor = 4 + m
    vertices = list(range(4, anchor))
    edges = list(combinations(vertices, 2))
    unitary = grover(j) + [("H", i) for i in vertices + [anchor]]
    unitary += [("CCZ", u, v, anchor) for u, v in edges]
    unitary += [("H", 4), ("CX", 4, 3)]
    if flip:
        unitary.append(("X", 3))
    gates = unitary + [("Z", 3)] + unitary[::-1]
    numerators, hadamards = direct(anchor + 1, gates, 0)
    expectation = (1 - 2*probability) * (-1 if flip else 1) / 2
    assert abs(expectation) >= Fraction(11, 32)
    assert Fraction(numerators[0], 1 << (hadamards // 2)) == expectation

    dimension, exponent, columns = compile_amplitude(anchor + 1, gates)
    raw_d, raw_k, _, records = record_slice(anchor + 1, gates, 0, 0)
    assert (raw_d, raw_k) == (12*j + m + 5, 12*j + 2*m + 10)
    assert dimension - raw_d == exponent - raw_k in (0, 2)
    marked_inputs, tensor = oracle_tensor(gates, records)
    assert code_cubic(columns) == tensor
    first_clique = 2*j + 2
    vertex_forms = {}
    for i, (u, v) in enumerate(edges):
        start = 7*(first_clique + i)
        a, b, _, edge = columns[start:start + 4]
        assert vertex_forms.setdefault(u, a) == a
        assert vertex_forms.setdefault(v, b) == b
        assert edge == a ^ b
    assert len(basis(marked_inputs + list(vertex_forms.values()))) == 12*j + m


def max_quadratic_gap(points, dimension, blocks):
    """Enumerate local affine/quadratic signs using packed truth tables."""
    phase = 0
    masks = [1 << i for i in range(dimension)]
    masks += [a | b for a, b in combinations(masks, 2)]
    terms = [0] * len(masks)
    for local, point in enumerate(points):
        parity = sum(((point >> (3*j)) & 7) == 7 for j in range(blocks)) % 2
        phase |= parity << local
        for j, mask in enumerate(masks):
            if local & mask == mask:
                terms[j] |= 1 << local
    # The omitted constant flips the sign and preserves the absolute gap.
    size = 1 << dimension
    best = abs(size - 2*weight(phase))
    for j in range(1, 1 << len(terms)):
        phase ^= terms[(j & -j).bit_length() - 1]
        best = max(best, abs(size - 2*weight(phase)))
    return best


def check_correlation():
    slices = 0
    for blocks in (1, 2):
        n = 3 * blocks
        peak = max_quadratic_gap(range(1 << n), n, blocks)
        assert Fraction(peak, 1 << n) == Fraction(3, 4) ** blocks
        for normal in range(1, 1 << n):
            directions = nullspace([normal], n)
            for offset in (0, normal & -normal):
                points = [offset ^ linear_combination(j, directions)
                          for j in range(1 << (n - 1))]
                peak = max_quadratic_gap(points, n - 1, blocks)
                fidelity = Fraction(peak**2, len(points) * (1 << n))
                assert fidelity <= Fraction(9, 16) ** blocks
                slices += 1
    return slices


def main():
    y, next_y = 1, 1
    circuits = largest = 0
    probabilities = []
    for m in range(17):
        probability = Fraction(y*y, 1 << (2*m + 2))
        probabilities.append(probability)
        assert 0 < probability <= Fraction(2, 7)
        for flip in (False, True):
            expectation = (1 - 2*probability) * (-1 if flip else 1)
            largest = max(largest, check_echo(m, flip, expectation))
            circuits += 1
        y, next_y = next_y, 3*next_y - 4*y
    joint = 0
    for m in range(2, 8):
        j = min(range(m, m + 4), key=probabilities.__getitem__)
        assert probabilities[j] <= Fraction(5, 32)
        for flip in (False, True):
            check_joint(m, j, probabilities[j], flip)
            joint += 1
    slices = check_correlation()
    print(f"Verified {circuits} compiled four-wire echoes through {largest} code "
          f"dimensions, four complete signed counts, 128 ambient-center checks, "
          f"quadratic overlaps on two full cubes and {slices} hyperplanes, "
          f"and {joint} combined clique echoes.")


if __name__ == "__main__":
    main()
