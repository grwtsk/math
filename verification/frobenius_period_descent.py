"""Frobenius descent with formal identity queries for small coefficient fields."""

from itertools import product

from formal_shift_spectrum import translate
from sparse_shift_coset import FiniteField


def reduce_vector(x, pivots):
    for bit in sorted(pivots, reverse=True):
        if x & (1 << bit):
            x ^= pivots[bit]
    return x


def quotient_basis(generators, subspace=()):
    """Independent representatives extending subspace inside its ambient space."""
    pivots = {}
    representatives = []
    for vectors, record in ((subspace, False), (generators, True)):
        for x in vectors:
            y = reduce_vector(x, pivots)
            if y:
                pivots[y.bit_length() - 1] = y
                if record:
                    representatives.append(x)
    return representatives


def span(vectors):
    values = [0]
    for v in vectors:
        values += [x ^ v for x in values]
    return values


def preimage(domain_basis, target_basis, linear_map):
    """Basis of all domain elements mapped into the specified target space."""
    rows = {}
    kernel = []
    for source, image in [(0, v) for v in target_basis] + [
            (x, linear_map(x)) for x in domain_basis]:
        while image:
            pivot = image.bit_length() - 1
            if pivot not in rows:
                rows[pivot] = (image, source)
                break
            row, lift = rows[pivot]
            image ^= row
            source ^= lift
        else:
            if source:
                kernel.append(source)
    return kernel


def descent(field, k, is_period, is_shift=None):
    """Return the period basis and an optional shift in the 2-primary subfield.

    is_period and is_shift answer formal identities for the input polynomial(s).
    The input coefficients are defined over GF(2^k). Each quotient enumeration
    has at most 2^k elements, regardless of the size of the shift field.
    """
    assert field.m % k == 0
    d = field.m // k
    e = d & -d
    binary_basis = [1 << i for i in range(field.m)]
    domain = preimage(binary_basis, [], lambda x: field.power(x, 1 << (k*e)) ^ x)
    difference = lambda x: field.power(x, 1 << k) ^ x
    periods = []
    for _ in range(e):
        space = preimage(domain, periods, difference)
        reps = quotient_basis(space, periods)
        assert len(reps) <= k
        valid = [x for x in span(reps) if x and is_period(x)]
        periods.extend(quotient_basis(valid, periods))
    offset = None
    if is_shift is not None:
        candidates = preimage(domain, periods, difference)
        reps = quotient_basis(candidates, periods)
        assert len(reps) <= k
        offset = next((x for x in span(reps) if is_shift(x)), None)
    return periods, offset


def absolute_trace(field, x):
    result = 0
    for _ in range(field.m):
        result ^= x
        x = field.mul(x, x)
    return result


def check(field, k, f, g):
    assert all(field.power(c, 1 << k) == c for c in (*f.values(), *g.values()))
    translated = {s: translate(f, s, field) for s in range(field.size)}
    per = lambda s: translated[s] == f
    shift = lambda s: translated[s] == g
    d = field.m // k
    subdegree = k * (d & -d)
    small = {s for s in translated if field.power(s, 1 << subdegree) == s}
    basis, witness = descent(field, k, per, shift)
    assert set(span(basis)) == {s for s in small if per(s)}
    assert (witness is not None) == any(shift(s) for s in translated)
    if witness is not None:
        assert witness in small and shift(witness)
    exists = any(absolute_trace(field, s) == 1 and per(s) for s in translated)
    assert exists == any(absolute_trace(field, v) == 1 for v in basis)
    if k == 1:
        fixed_candidate = next(s for s in sorted(small) if absolute_trace(field, s))
        assert per(fixed_candidate) == exists


def main():
    four = FiniteField(2, (1, 1, 1))
    eight = FiniteField(2, (1, 1, 0, 1))
    sixteen = FiniteField(2, (1, 1, 0, 0, 1))
    sixty_four = FiniteField(2, (1, 1, 0, 0, 0, 0, 1))
    count = 0
    for field, k in ((four, 1), (eight, 1), (sixteen, 1), (sixteen, 2),
                     (sixty_four, 1), (sixty_four, 2)):
        coeffs = [c for c in range(field.size) if field.power(c, 1 << k) == c]
        for a, b in product(coeffs, repeat=2):
            f = {i: c for i, c in ((1, a), (2, b), (4, 1)) if c}
            for c in coeffs:
                g = {**f, 0: c} if c else dict(f)
                check(field, k, f, g)
                count += 1
        nonlinear = {5: 1, 3: 1}
        for g in (nonlinear, translate(nonlinear, 1, field), {2: 1}, {}):
            check(field, k, nonlinear, g)
            count += 1
        check(field, k, {}, {})
        count += 1

    # A linearized polynomial of exponential degree needs only constant-term PIT
    # after translation. The evaluation below computes this formal difference.
    j = 4097
    term = lambda s: sixty_four.power(s, 1 << (j % sixty_four.m)) ^ s
    basis, witness = descent(sixty_four, 1, lambda s: term(s) == 0,
                             lambda s: term(s) == 1)
    assert set(span(basis)) == {0, 1}
    assert witness is not None and term(witness) == 1
    print(f"Checked {count} formal pairs over four fields against exhaustive shifts, "
          "including odd-part descent and the single prime-field trace witness; "
          "verified one degree-2^4097 case.")


if __name__ == "__main__":
    main()
