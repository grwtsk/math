"""Exact checks for lexicographically least translates and the coefficient gadget."""

from functools import lru_cache
from itertools import product
from math import comb
from random import Random

from moore_degree_shift_reduction import add, field_vector, translated
from sparse_shift_coset import FiniteField, _expand_small


def highest_digit(polynomials):
    """Packed order: highest variable index first, most significant coefficient bit first."""
    return max(((powers[::-1], value.bit_length() - 1)
                for poly in polynomials for powers, value in poly.items()), default=None)


def canonical_translate(field, n, reference):
    directions = [1 << i for i in range(field.m * n)]
    offset = 0
    current = reference
    while directions:
        differences = [add(current, translated(field, current, field_vector(field, n, h)))
                       for h in directions]
        digit = highest_digit(differences)
        if digit is None:
            break
        reverse_powers, j = digit
        powers = reverse_powers[::-1]
        hits = [bool(d.get(powers, 0) & (1 << j)) for d in differences]
        pivot = hits.index(True)
        step = directions[pivot]
        if current.get(powers, 0) & (1 << j):
            offset ^= step
            current = translated(field, reference, field_vector(field, n, offset))
        directions = [h ^ step if hits[i] else h
                      for i, h in enumerate(directions) if i != pivot]
    return current, offset, directions


def verify_orbit(field, n, f):
    """Expand independently by integer binomial coefficients, then sort complete words."""
    orbit = [_expand_small(field, f, field_vector(field, n, s))
             for s in range(field.size**n)]
    support = sorted({e for poly in orbit for e in poly}, key=lambda e: e[::-1], reverse=True)

    def key(poly):
        return tuple(poly.get(e, 0) for e in support)

    lowest = min(orbit, key=key)
    sources = [f, orbit[-1]] if f != orbit[-1] else [f]
    for source in sources:
        actual, offset, kernel = canonical_translate(field, n, source)
        assert actual == lowest
        minimizers = [offset]
        for h in kernel:
            minimizers += [s ^ h for s in minimizers]
        base_shift = 0 if source == f else len(orbit) - 1
        expected = {s ^ base_shift for s, value in enumerate(orbit) if value == lowest}
        assert len(minimizers) == len(expected) and set(minimizers) == expected


def check_general():
    binary, field = FiniteField(2), FiniteField(2, (1, 1, 1))
    count = 0
    # Exhaust the two-variable binary multilinear sources and every GF4 quadratic.
    for coeffs in product(range(2), repeat=4):
        monomials = product(range(2), repeat=2)
        verify_orbit(binary, 2, {e: c for e, c in zip(monomials, coeffs) if c})
        count += 1
    for coeffs in product(range(4), repeat=3):
        verify_orbit(field, 1, {(i,): c for i, c in enumerate(coeffs) if c})
        count += 1
    rng = Random(90813)
    for base in (binary, field):
        for n in (1, 2, 3):
            for _ in range(9):
                f = {tuple(rng.randrange(3) for _ in range(n)): rng.randrange(1, base.size)
                     for _ in range(3)}
                verify_orbit(base, n, f)
                count += 1
    return count


def y_power(L, j):
    """Support of (X^L+X)^j by the characteristic-two binomial formula."""
    result = set()
    subset = j
    while True:
        result.add(j + (L - 1) * subset)
        if not subset:
            return result
        subset = (subset - 1) & j


@lru_cache(maxsize=None)
def small_binomial_translate(exponent):
    return frozenset(j for j in range(exponent + 1) if comb(exponent, j) % 2)


def evaluate(field, support, point):
    result = 0
    for e in support:
        result ^= field.power(point, e % (field.size - 1))  # point is nonzero
    return result


def check_gadget(field, support, D, t, independent_translate, p_at_one=None):
    assert all(0 <= j <= D for j in support)
    ell = (max(D, t) + 2).bit_length()
    if ell % 2 == 0:
        ell += 1
    L = 1 << ell
    invariant = set()
    for j in support:
        invariant ^= y_power(L, j)
    delta = y_power(L, t)
    f = {e + 1 for e in delta} ^ invariant
    shifted = f ^ delta
    assert (L * t in invariant) == (t in support)
    assert L * t not in {e + 1 for e in delta}
    assert max(f ^ shifted) == L * t
    assert f and shifted and f != shifted  # exactly two independent orbit vectors
    if independent_translate:
        direct = set()
        for e in f:
            direct ^= small_binomial_translate(e)
        assert direct == shifted
    # Direct standard algorithm recovers all canonical coefficients in these sparse cases.
    normal, offset, periods = canonical_translate(FiniteField(2), 1, {(e,): 1 for e in f})
    expected = shifted if t in support else f
    assert {(e,) for e in expected} == set(normal)
    assert offset == (t in support) and not periods
    # Consume the normalized polynomial only via evaluation at alpha in GF4.
    alpha = 2
    assert field.power(alpha, L % 3) ^ alpha == 1
    normal_value = evaluate(field, (e[0] for e in normal), alpha)
    if p_at_one is None:
        p_at_one = len(support) % 2
    recovered = normal_value ^ alpha ^ p_at_one
    assert recovered == (t in support)


def check_gadgets():
    field = FiniteField(2, (1, 1, 1))
    count = 0
    for mask in range(64):
        support = {j for j in range(6) if mask & (1 << j)}
        for t in range(8):
            check_gadget(field, support, 5, t, True)
            count += 1
    # Binary-encoded products are the hard coefficient family. Evaluate P(1)
    # on the factored input, and independently count the indexed subsets.
    for weights in ((1, 1), (1, 4), (2, 3), (2, 5, 5), (1, 2, 3, 5)):
        counts = [0] * (sum(weights) + 1)
        for choice in product((0, 1), repeat=len(weights)):
            counts[sum(w * bit for w, bit in zip(weights, choice))] += 1
        support = {i for i, c in enumerate(counts) if c % 2}
        value = 1
        for w in weights:
            value = field.mul(value, 1 ^ field.power(1, w))
        for t in range(len(counts)):
            check_gadget(field, support, sum(weights), t, True, p_at_one=value)
            count += 1
    # Degree and coefficient indices have thousands of bits; support remains sparse.
    hi = 1 << 4096
    for t in (0, hi, hi + 1, hi + 2):
        check_gadget(field, {1, hi, hi + 1}, hi + 1, t, False)
        count += 1
    return count


def geometric_sum(field, x, count):
    """Evaluate 1+...+x^(count-1) using only O(log(count+1)) field gates."""
    power, total = 1, 0
    for digit in bin(count)[2:]:
        total = field.mul(total, 1 ^ power)
        power = field.mul(power, power)
        if digit == "1":
            total ^= power
            power = field.mul(power, x)
    return total


def sparse_value(field, support, x):
    if not x:
        return int(0 in support)
    return evaluate(field, support, x)


def check_degree_gadget(field, support, D, k, expand):
    """Compare the degree decision with the canonical circuit readout in GF4."""
    assert 0 <= k <= D and all(0 <= j <= D for j in support)
    ell = (D + 4).bit_length()
    if ell % 2 == 0:
        ell += 1
    L = 1 << ell
    # I=1+(T+1)P and J=T^(k+1) * sum_{v<D+1-k} T^v.
    I = {0} ^ support ^ {j + 1 for j in support}
    d = max(I)
    assert d == (1 + max(support) if support else 0)
    assert len(I) % 2 == 1
    count = D + 1 - k

    def circuit_value(x):
        y = field.power(x, L) ^ x
        i_value = 1 ^ field.mul(1 ^ y, sparse_value(field, support, y))
        j_value = field.mul(field.power(y, k + 1), geometric_sum(field, y, count))
        return field.mul(x, i_value) ^ j_value

    expected = bool(support) and max(support) >= k
    if expand:
        delta, j_poly = set(), set()
        for j in I:
            delta ^= y_power(L, j)
        for j in range(k + 1, D + 2):
            j_poly ^= y_power(L, j)
        f = {e + 1 for e in delta} ^ j_poly
        assert max(delta) == L * d and L * d not in {e + 1 for e in delta}
        assert (L * d in j_poly) == expected
        normal, offset, periods = canonical_translate(FiniteField(2), 1, {(e,): 1 for e in f})
        assert not periods
        for x in range(4):
            assert circuit_value(x) == sparse_value(field, f, x)
        alpha = 2
        # The only consumer of the returned normal polynomial is this point evaluation.
        readout = sparse_value(field, (e[0] for e in normal), alpha) ^ circuit_value(alpha)
        assert readout == offset == expected
    else:
        # The long geometric sum is kept as a circuit. Independently check its
        # evaluation identity at every field point and the two possible readouts.
        for y in range(4):
            total = geometric_sum(field, y, count)
            if y == 1:
                assert total == count % 2
            else:
                assert field.mul(y ^ 1, total) == (field.power(y, count) ^ 1)
        assert circuit_value(2) == (2 ^ (count % 2))
        assert (circuit_value(2) ^ circuit_value(3)) == 1


def check_degree_gadgets():
    field = FiniteField(2, (1, 1, 1))
    cases = clock_cases = 0
    for D in range(7):
        for mask in range(1 << (D + 1)):
            support = {j for j in range(D + 1) if mask & (1 << j)}
            for k in range(D + 1):
                check_degree_gadget(field, support, D, k, True)
                cases += 1
    hi = 1 << 4096
    D = hi + 2
    for support in (set(), {0}, {1, hi}, {hi + 2}):
        for k in (hi, hi + 1, hi + 2):
            check_degree_gadget(field, support, D, k, True)
            cases += 1
        for k in (0, 1, hi // 2):
            check_degree_gadget(field, support, D, k, False)
            clock_cases += 1
    return cases, clock_cases


if __name__ == "__main__":
    degree_cases, clock_cases = check_degree_gadgets()
    print(f"{check_general()} formal orbits matched exhaustive minima and minimizer cosets; "
          f"{check_gadgets()} coefficient and {degree_cases} degree gadgets passed the GF4 "
          f"readout, plus {clock_cases} succinct geometric-sum checks")
