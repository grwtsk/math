"""Finite checks for deterministic local correction of a sparse bent translate.

Boolean ANF monomials and points are bit masks. The support-specific sampler
uses one field seed. A separate check verifies the joint small-bias sampler.
"""

from fractions import Fraction
from itertools import product

from sparse_shift_coset import FiniteField
from translation_coordinates import TranslationCoordinates


def weight(x):
    return bin(x).count("1")


def eval_anf(terms, x):
    return sum(x & term == term for term in terms) % 2


def submasks(mask):
    value = mask
    while value:
        yield value
        value = (value-1) & mask
    yield 0


def binary_field(bits):
    for lower in range(1 << bits):
        modulus = [(lower >> i) & 1 for i in range(bits)] + [1]
        try:
            return FiniteField(2, modulus)
        except ValueError:
            continue
    raise AssertionError("no irreducible binary modulus")


def choose_degree(degrees):
    r = sum(d > 2 for d in degrees)
    for k in range(2, 3 + 8*r):
        mass = sum(Fraction(1, 1 << (d-k)) for d in degrees if d > k)
        if 8*mass <= 1:
            return k
    raise AssertionError("weighted tail bound failed")


def tailored_cubes(n, k, tail):
    """Return the nonempty corners of each cube as offsets from its base."""
    count = len(tail)
    assert count > 0
    log_terms = (count-1).bit_length()
    h = k + log_terms + 4
    field = binary_field(h + log_terms + 1)
    marked = []
    for term in tail:
        positions = [i for i in range(n) if (term >> i) & 1][:h]
        marked.append(set(positions))
    spans = [{0} for _ in tail]
    columns = []
    for i in range(n):
        affected = [j for j, positions in enumerate(marked) if i in positions]
        c = next(v for v in range(field.size) if all(v not in spans[j] for j in affected))
        columns.append(c)
        for j in affected:
            spans[j] |= {v ^ c for v in spans[j]}
    assert all(len(span) == 1 << len(s) for span, s in zip(spans, marked))
    # The values 1,2,4,... encode basis vectors in the polynomial basis.
    coefficients = [[field.mul(alpha, c) for c in columns]
                    for alpha in range(1, 1 << (k+1))]
    return [[sum((weight(seed & c) % 2) << i for i, c in enumerate(row))
             for row in coefficients] for seed in range(field.size)]


def check_end_to_end():
    # Inner product plus the product of all five right input bits is bent.
    n = 10
    core = [(1 << i) | (1 << (5+i)) for i in range(5)]
    tail = [31 << 5]
    f = core + tail
    k = choose_degree([weight(t) for t in f])
    assert k == 2  # weighted mass is exactly 1/8.
    cubes = tailored_cubes(n, k, tail)
    key = TranslationCoordinates(FiniteField(2), n, {
        tuple((t >> i) & 1 for i in range(n)): 1 for t in core
    })
    queries = [sum(e << i for i, e in enumerate(q.powers)) for q in key.questions]
    points = set(x for mask in queries for x in submasks(mask))
    full_table = [eval_anf(f, x) for x in range(1 << n)]
    core_table = [eval_anf(core, x) for x in range(1 << n)]
    # Every translated read is one of these 1024 absolute base points.
    corrected = []
    maximum_errors = 0
    for base in range(1 << n):
        votes = sum(sum(full_table[base ^ c] for c in corners) % 2 for corners in cubes)
        expected = core_table[base]
        errors = len(cubes) - votes if expected else votes
        assert 2*errors < len(cubes)
        maximum_errors = max(maximum_errors, errors)
        corrected.append(int(2*votes > len(cubes)))
    for hidden in range(1 << n):
        readings = {x: corrected[x ^ hidden] for x in points}
        digits = [sum(readings[x] for x in submasks(mask)) % 2 for mask in queries]
        coset = key.decode(digits)
        recovered = sum(bit << i for i, bit in enumerate(coset.offset))
        assert recovered == hidden and coset.basis == ()
    return maximum_errors, len(cubes)


def check_small_bias():
    # Compute every character bias of an explicit joint direction distribution
    # on six bits and every translated conjunction at each of its three corners.
    field = binary_field(5)
    sample = []
    for w in range(field.size):
        row = [field.power(w, i) for i in range(6)]
        for v in range(field.size):
            sample.append(sum((weight(v & x) % 2) << i for i, x in enumerate(row)))
    size = len(sample)
    for mask in range(1, 64):
        signed_sum = sum((-1)**weight(mask & x) for x in sample)
        assert abs(signed_sum)*field.size <= size*5
    for combo in (1, 2, 3):
        corners = [((x & 7) if combo & 1 else 0) ^ ((x >> 3) if combo & 2 else 0)
                   for x in sample]
        for mask, origin in product(range(1, 8), range(8)):
            hits = sum((x ^ origin) & mask == mask for x in corners)
            density = Fraction(1, 1 << weight(mask))
            assert abs(Fraction(hits, size)-density) <= (1-density)*Fraction(5, field.size)


def check_bad_truncation():
    # Variables x_0,...,x_4,y_0,...,y_4. S consists of y_0,y_1.
    core = [(1 << i) | (1 << (5+i)) for i in range(5)] + [7 << 5]
    terms = core + [27 << 5]
    subset = 3 << 5

    def derivative(poly, x):
        return sum(eval_anf(poly, x ^ s) for s in submasks(subset)) % 2

    values = [eval_anf(terms, x) for x in range(1024)]
    assert all(sum(values[x] ^ values[x ^ d] for x in range(1024)) == 512
               for d in range(1, 1024))
    for b in range(32):
        if b & 24 == 0:
            continue
        differences = []
        for y in range(32):
            shift, point = b << 5, y << 5
            assert derivative(core, point ^ shift) ^ derivative(core, point) == (b >> 2) & 1
            observed = derivative(terms, point ^ shift) ^ derivative(terms, point)
            predicted = ((b >> 2) ^ ((b >> 3) & (y >> 4)) ^
                         ((b >> 4) & (y >> 3)) ^ ((b >> 3) & (b >> 4))) & 1
            assert observed == predicted
            differences.append(observed)
        assert sum(differences) == 16


if __name__ == "__main__":
    for counts in product(range(3), repeat=6):
        degrees = [d for d, count in enumerate(counts, 3) for _ in range(count)]
        assert choose_degree(degrees) <= 2 + 8*len(degrees)
    check_small_bias()
    check_bad_truncation()
    errors, seeds = check_end_to_end()
    print(f"Recovered all 1024 bent shifts, at most {errors}/{seeds} wrong cube votes."
          " Passed 729 degree-window cases, exact joint-bias and corner checks,"
          " and the balanced derivative counterexample.")
