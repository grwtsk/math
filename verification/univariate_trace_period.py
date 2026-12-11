"""Exact formal coefficients for trace-period reductions and fixed period probes."""

from itertools import product
from math import comb

from formal_shift_spectrum import translate
from sparse_shift_coset import FiniteField


def add_term(poly, exponent, value):
    coefficient = poly.get(exponent, 0) ^ value
    if coefficient:
        poly[exponent] = coefficient
    else:
        poly.pop(exponent, None)


def add(left, right):
    result = dict(left)
    for exponent, value in right.items():
        add_term(result, exponent, value)
    return result


def multiply(left, right, field):
    result = {}
    for a, c in left.items():
        for b, d in right.items():
            add_term(result, a+b, field.mul(c, d))
    return result


def power(poly, n, field):
    result = {0: 1}
    while n:
        if n % 2:
            result = multiply(result, poly, field)
        poly = multiply(poly, poly, field)
        n //= 2
    return result


def value(poly, t, field):
    result = 0
    for e, coefficient in poly.items():
        result ^= field.mul(coefficient, field.power(t, e))
    return result


def field_embedding(base, extension):
    modulus = {j: c for j, c in enumerate(base.modulus) if c}
    root = next(t for t in range(extension.size) if value(modulus, t, extension) == 0)
    return [value(dict(enumerate(base.coordinates(x))), root, extension)
            for x in range(base.size)]


def trace_form(parameter, field):
    return {1 << j: field.power(parameter, 1 << j) for j in range(field.m)}


def make_coordinates(base, extension, arity, embedding):
    """Reserve trace parameter 1 for the tag; use independent binary basis
    parameters for the base-field digits of each ordinary coordinate."""
    assert extension.m >= arity * base.m + 1
    forms = []
    for i in range(arity):
        form = {}
        for j in range(base.m):
            parameter = 1 << (1+i*base.m+j)
            trace = trace_form(parameter, extension)
            form = add(form, multiply({0: embedding[1 << j]}, trace, extension))
        forms.append(form)
    return forms, trace_form(1, extension)


def substitute(poly, variables, embedding, field):
    result = {}
    for exponents, c in poly.items():
        term = {0: embedding[c]}
        for e, variable in zip(exponents, variables):
            term = multiply(term, power(variable, e, field), field)
        result = add(result, term)
    return result


def source_translate(poly, shift, field):
    """Multivariate binomial expansion in the original base field."""
    result = {}
    for exponents, coefficient in poly.items():
        for powers in product(*(range(e+1) for e in exponents)):
            value_at_shift = coefficient
            for e, k, a in zip(exponents, powers, shift):
                if comb(e, k) % 2 == 0:
                    value_at_shift = 0
                    break
                value_at_shift = field.mul(value_at_shift, field.power(a, e-k))
            add_term(result, powers, value_at_shift)
    return result


def check(base, extension, arity, left, right, expected_shifts, alias=False):
    embedding = field_embedding(base, extension)
    inverse = {x: i for i, x in enumerate(embedding)}
    forms, tag = make_coordinates(base, extension, arity, embedding)
    coordinates = [(tuple(inverse[value(form, h, extension)] for form in forms),
                    value(tag, h, extension)) for h in range(extension.size)]
    assert set(coordinates) == set(product(product(range(base.size), repeat=arity), (0, 1)))
    radix = max(2, 1 + max((max(e) for e in (*left, *right)), default=0))
    vanishing = {extension.size: 1, 1: 1}
    variables = [add(form, power(vanishing, radix**i, extension)) for i, form in enumerate(forms)]
    c0, c1 = [substitute(poly, variables, embedding, extension) for poly in (left, right)]
    for tag_poly in (tag, add(tag, power(vanishing, radix**arity, extension))):
        true_shifts = set()
        encoded = add(c0, multiply(tag_poly, add(c0, c1), extension))
        assert encoded and max(encoded) > 0
        if alias:
            assert all(value(encoded, h, extension) == 0 for h in range(extension.size))
        for h, (shift, bit) in enumerate(coordinates):
            f = source_translate(left, shift, base)
            g = source_translate(right, shift, base)
            is_period = translate(encoded, h, extension) == encoded
            assert is_period == ((f, g) == ((right, left) if bit else (left, right)))
            if bit and is_period:
                true_shifts.add(shift)
        assert true_shifts == expected_shifts
    return 2 * extension.size


def span(vectors):
    elements = [0]
    for v in vectors:
        elements += [v ^ h for h in elements]
    return elements


def nilpotent_chain(start, length, frobenius):
    chain = []
    x = start
    for _ in range(length):
        chain.append(x)
        x ^= frobenius[x]
    assert x == 0
    return chain


def subspace_polynomial(basis, field):
    """Adjoin one binary basis direction at a time to the roots of a linearized polynomial."""
    poly = {1: 1}
    for v in basis:
        c = value(poly, v, field)
        assert c != 0
        squared = {2*j: field.mul(a, a) for j, a in poly.items()}
        poly = add(squared, {j: field.mul(c, a) for j, a in poly.items()})
    return poly


def formal_periods(poly, field):
    # For each power-of-two monomial the full formal difference is constant.
    assert all(j > 0 and j & (j-1) == 0 for j in poly)
    return {h for h in range(field.size) if translate(poly, h, field) == poly}


def probe_barrier(base, field):
    """Compare the GF(4)-coefficient graphs with their trace-zero hyperplanes."""
    e = field.m // base.m
    assert base.size == 4 and e in (2, 4)
    embedding = field_embedding(base, field)
    square = [field.power(t, 2) for t in range(field.size)]
    fourth = [square[square[t]] for t in range(field.size)]
    absolute_trace = trace_form(1, field)
    trace_one = {t for t in range(field.size) if value(absolute_trace, t, field) == 1}
    relative_trace = {4**i: 1 for i in range(e)}
    theta = next(t for t in range(field.size) if value(relative_trace, t, field) == 1)
    a = embedding[2]
    assert a ^ square[a] == 1 and 1 ^ square[1] == 0

    # z_theta[z] is z(N)theta, with z's binary digits used as coefficients.
    z_theta = span(nilpotent_chain(theta, e, fourth))
    generators = [field.mul(a, theta) ^ t for t in z_theta]
    chains = [nilpotent_chain(v, e, fourth) for v in generators]

    def adaptive(probe):
        low = 0
        for j in range(e-1):
            # This trace-zero query tests the next bit of z in either member of the pair.
            if not probe(chains[low][e-j-1]):
                low |= 1 << j
        return probe(generators[low]) or probe(generators[low | (1 << (e-1))])

    seen = set()
    for chain in chains:
        yes = subspace_polynomial(chain, field)
        # Squaring preserves the zero set and gives the two inputs equal degrees.
        kernel = subspace_polynomial(chain[1:], field)
        no = {2*j: square[c] for j, c in kernel.items()}
        assert max(yes) == max(no) == 1 << e
        assert set(yes.values()) | set(no.values()) <= set(embedding)
        yes_periods = formal_periods(yes, field)
        no_periods = formal_periods(no, field)
        assert yes_periods == set(span(chain))
        assert no_periods == set(span(chain[1:])) == yes_periods - trace_one
        distinguishing = yes_periods ^ no_periods
        assert len(distinguishing) == 1 << (e-1)
        assert seen.isdisjoint(distinguishing)
        seen.update(distinguishing)
        assert adaptive(yes_periods.__contains__) and not adaptive(no_periods.__contains__)
    assert seen == trace_one

    # For binary coefficients the absolute Frobenius on this power-of-two
    # extension has one Jordan block. Its invariant subspaces form this chain.
    probe = min(trace_one)
    binary_chain = nilpotent_chain(probe, field.m, square)
    for j in range(field.m + 1):
        basis = binary_chain[j:]
        poly = subspace_polynomial(basis, field)
        assert set(poly.values()) <= {0, 1}
        periods = formal_periods(poly, field)
        assert periods == set(span(basis))
        assert (probe in periods) == bool(periods & trace_one) == (j == 0)
    pairs = 1 << e
    return pairs, field.m + 1, field.size * (2*pairs + field.m + 1)


def constrained_shifts(field):
    """Compare encoded matches with independent binomial expansions and bit maps."""
    q = field.size
    trace = trace_form(1, field)
    low_bit_form = next(
        form for form in (trace_form(a, field) for a in range(1, q))
        if all(value(form, 1 << j, field) == int(j == 0) for j in range(field.m)))
    shear = add({1: 1}, multiply({0: 2}, low_bit_form, field))

    def absolute_trace(x):
        result = 0
        for _ in range(field.m):
            result ^= x
            x = field.mul(x, x)
        return result

    maps = ((trace, absolute_trace), ({2: 1}, lambda x: field.mul(x, x)),
            (shear, lambda x: x ^ ((x & 1) << 1)), ({}, lambda x: 0))
    reference = {2: 1, 1: 1}
    shifted = add(reference, {0: field.mul(2, 2) ^ 2})
    invariant = {q: 1, 1: 1}
    pairs = ((reference, reference), (reference, shifted), (invariant, invariant),
             (invariant, {}))
    comparisons = 0
    for left, right in pairs:
        source = {(e,): v for e, v in left.items()}
        target = {(e,): v for e, v in right.items()}
        shifts = {s for s in range(q) if source_translate(source, (s,), field) == target}
        degree = max((*left, *right, 0))
        marker = power(invariant, degree+1, field)
        for form, bit_map in maps:
            assert all(value(form, s, field) == bit_map(s) for s in range(q))
            encoded_left = add(left, multiply(marker, form, field))
            for c in range(q):
                encoded_right = add(right, multiply(marker, add(form, {0: c}), field))
                matches = {s for s in range(q) if translate(encoded_left, s, field) == encoded_right}
                assert matches == {s for s in shifts if bit_map(s) == c}
                if left == right == reference and form == trace and c == 1:
                    assert matches == ({1} if field.m % 2 else set())
                comparisons += q
    return comparisons


def main():
    binary = FiniteField(2)
    four = FiniteField(2, (1, 1, 1))
    eight = FiniteField(2, (1, 1, 0, 1))
    sixteen = FiniteField(2, (1, 1, 0, 0, 1))
    linearized = {(2,): 1, (1,): 1}
    cases = [
        (binary, four, 1, {(3,): 1}, {(i,): 1 for i in range(4)}, {(1,)}, False),
        (binary, four, 1, {}, linearized, set(), True),
        (binary, eight, 2, {(1, 1): 1}, {(1, 1): 1, (0, 1): 1}, {(1, 0)}, False),
        (four, sixteen, 1, linearized, add(linearized, {(0,): 1}), {(2,), (3,)}, False),
        (four, sixteen, 1, linearized, add(linearized, {(0,): 2}), set(), False),
        (four, sixteen, 1, {}, {(4,): 1, (1,): 1}, set(), True),
    ]
    count = sum(check(*case) for case in cases)
    print(f"Passed {len(cases)} formal examples, two tag substitutions, and {count} exact "
          "period comparisons over GF(4), GF(8), and GF(16), including two functional aliases.")
    field256 = FiniteField(2, (1, 1, 0, 1, 1, 0, 0, 0, 1))
    runs = [probe_barrier(four, field) for field in (sixteen, field256)]
    pairs, binary_spaces, probes = map(sum, zip(*runs))
    print(f"Passed {pairs} equal-degree GF(4)-coefficient yes/no pairs and {binary_spaces} "
          f"GF(2)-coefficient subspaces, checking all {probes} formal period queries. "
          "The distinguishing sets partition the trace-one inputs at e=2 and e=4. "
          "The adaptive e+1 probe decision succeeded on every pair.")
    constraints = sum(constrained_shifts(field) for field in (four, eight))
    print(f"Passed {constraints} constrained-shift comparisons over GF(4) and GF(8), "
          "including the trace-one reverse reduction, Frobenius, a binary shear, and zero.")


if __name__ == "__main__":
    main()
