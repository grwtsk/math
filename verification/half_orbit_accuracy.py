"""Deterministic log recovery from two promised arcs of an odd cyclic group.

recover() uses public arithmetic and the supplied classifier. The fixture
constructs classifiers from known exponents to exercise the reduction.
"""

from fractions import Fraction
from itertools import product
from math import gcd


def nearest_anchor(exponent, width, q):
    """Left or right endpoint of the current circular grid gap."""
    left = exponent // width * width
    right = min(left + width, q)
    return left if exponent - left <= right - exponent else right % q


def recover(p, q, g, h, radius, classify):
    """On a validated group, return its log. classify returns 0 near 0, 1 near 1/2."""
    radius = Fraction(radius)
    if not 0 < radius <= Fraction(1, 8):
        raise ValueError("radius must lie in (0,1/8]")
    width = int(radius * q)
    if q == 2 or width == 0:
        value = 1
        for exponent in range(q):
            if value == h:
                return exponent
            value = value * g % p
        raise ValueError("target outside subgroup")

    shifts = {a: pow(g, -a, p) for a in range(0, q, width)}
    rows = []
    inverse_two = (q + 1) // 2
    power = 1
    for _ in range(width.bit_length()):
        power = power * inverse_two % q
        base = pow(h, power, p)
        answers = {a: classify(base * shift % p) for a, shift in shifts.items()}
        rows.append((power, answers))

    for start in range(0, q, width + 1):
        prefix = 0
        for j, (power, answers) in enumerate(rows):
            desired = power * (start + prefix) % q
            anchor = nearest_anchor(desired, width, q)
            prefix += int(answers[anchor]) << j
        candidate = start + prefix
        if prefix <= width and candidate < q and pow(g, candidate, p) == h:
            return candidate
    raise ValueError("no exponent verified")


def arc_label(x, q, radius):
    """Exact promised label at exponent x, or None in the unspecified region."""
    if min(x, q-x) <= radius*q:
        return 0
    if abs(2*x-q) <= 2*radius*q:
        return 1
    return None


def first_bin_predictor(p, q, g, h, radius, classify):
    """Return the constant seed polynomial 0/1, or None for one unbiased bit."""
    w = int(radius*q)
    if not w or q == 2:
        return recover(p, q, g, h, radius, classify) % 2
    residue = h
    candidate = 0
    inverse_two = (q+1) // 2
    inverse_g = pow(g, -1, p)
    for j in range(w.bit_length()):
        half = pow(residue, inverse_two, p)
        bit = classify(half)
        candidate += bit << j
        residue = pow(residue * (inverse_g if bit else 1) % p, inverse_two, p)
    if candidate <= w and pow(g, candidate, p) == h:
        return candidate % 2
    return None


def oracle_check(p, q, radius, fill, targets):
    logs = {pow(4, x, p): x for x in range(q)}
    assert len(logs) == q
    count = 0
    addresses = []
    for x in targets:
        calls = []

        def classify(y):
            calls.append(y)
            e = logs[y]
            b = arc_label(e, q, radius)
            return fill(e, y) if b is None else b

        assert recover(p, q, 4, pow(4, x, p), radius, classify) == x
        addresses.append(calls)
        count += 1
    return count, addresses


def check():
    # Exhaust every completion of this small promised problem at every target.
    p, q, radius = 47, 23, Fraction(1, 8)
    unknown = [x for x in range(q) if arc_label(x, q, radius) is None]
    # The addresses must agree across opposite oracle responses.
    reference = None
    recovered = 0
    for bits in product((0, 1), repeat=len(unknown)):
        filler = dict(zip(unknown, bits))
        n, addresses = oracle_check(p, q, radius, lambda e, y: filler[e], range(q))
        if reference is None:
            reference = addresses
        assert addresses == reference
        recovered += n
        signs = []
        for e in range(q):
            bit = arc_label(e, q, radius)
            signs.append(1-2*(filler[e] if bit is None else bit))
        check_difference_predictor(signs, int(radius*q))
    print(f"{recovered} exact recoveries over all {2**len(unknown)} completions at order {q}")

    # Larger groups use a public-residue formula as hostile filler. The
    # answers on the promised arcs themselves still use fixture logs.
    samples = 0
    for p, q, radius in (
        (107, 53, Fraction(1, 17)),
        (167, 83, Fraction(1, 8)),
        (2039, 1019, Fraction(1, 73)),
    ):
        n, _ = oracle_check(p, q, radius, lambda e, y: (y*y+y//7) % 2, range(q))
        samples += n
        labels = {}
        for e in range(q):
            y = pow(4, e, p)
            b = arc_label(e, q, radius)
            labels[y] = (y % 2) if b is None else b
        signs = [1-2*labels[pow(4,e,p)] for e in range(q)]
        check_difference_predictor(signs, int(radius*q))
        check_difference_predictor([1-2*(pow(4,e,p) % 2) for e in range(q)], int(radius*q))
        for e in range(q):
            predicted = first_bin_predictor(p, q, 4, pow(4, e, p), radius, labels.__getitem__)
            assert predicted == (e % 2 if e <= int(radius*q) else None)
    print(f"{samples} targets at three larger orders, including short final bins")

    # With additive error 1/2-epsilon, every value in its error interval is
    # allowed. At each point choose the endpoint that tries to invert the bit.
    checks = 0
    for p, q, epsilon in (
        (7, 3, Fraction(1, 20)),
        (167, 83, Fraction(1, 8)),
        (2039, 1019, Fraction(1, 32)),
        (60539, 30269, Fraction(1, 3)),
    ):
        logs = {pow(4, e, p): e for e in range(q)}
        radius = epsilon / 4
        delta = Fraction(1, 2) - epsilon
        labels = {}
        for y, e in logs.items():
            overlap = 1 - Fraction(min(e, q-e), (q-1)//2)
            reply = overlap - delta if overlap >= Fraction(1, 2) else overlap + delta
            labels[y] = int(reply <= Fraction(1, 2))
            promised = arc_label(e, q, radius)
            if promised is not None:
                assert labels[y] == promised
        for e in {0, 1, q-1, q//2, q//3, (q*19)//27}:
            assert recover(p, q, 4, pow(4, e, p), radius, labels.__getitem__) == e
            checks += 1
    print(f"{checks} planted exponents with adverse pointwise overlap errors")

    # Make a 61-bit-order instance without a group-sized exponent table.
    # Build the mock answers only at the publicly scheduled query addresses.
    q = 2305843009213693951
    p = 52*q + 1
    g = pow(2, 52, p)
    # Lucas-Lehmer at exponent 61, then the order-q certificate for p:
    # each prime factor of p exceeds sqrt(p) because 2^52 has order q there.
    lucas = 4
    for _ in range(59):
        lucas = (lucas*lucas-2) % q
    assert lucas == 0 and q*q > p
    assert gcd(g-1, p) == 1 and pow(g, q, p) == 1
    radius = Fraction(1, 64)
    exponent = 1729382256910270464
    w = int(radius*q)
    lookup = {}
    power = 1
    for _ in range(w.bit_length()):
        power = power * ((q+1)//2) % q
        for a in range(0, q, w):
            e = (power*exponent-a) % q
            y = pow(g, e, p)
            bit = arc_label(e, q, radius)
            lookup[y] = (y & 1) if bit is None else bit
    assert recover(p, q, g, pow(g, exponent, p), radius, lookup.__getitem__) == exponent
    print(f"61-bit-order recovery with {len(lookup)} distinct supplied labels")


def check_difference_predictor(signs, step):
    q = len(signs)
    targets = [1 - 2*((2*r % q) % 2) for r in range(q)]
    twice_numerator = sum((signs[r] - signs[(r+step) % q])*targets[r] for r in range(q))
    start = (q+1)//2
    assert twice_numerator == 2*(sum(signs[:step]) - sum(signs[start:start+step]))


if __name__ == "__main__":
    check()
