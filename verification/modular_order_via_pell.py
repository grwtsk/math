"""Check the one-query reduction from modular order to a Pell regulator.

order_via_pell calls its oracle with the radicand D of Z[sqrt(D)]. The oracle
returns any rational within 1/8 of the ordinary regulator. The self-check uses
continued fractions for finite examples, with independent comparisons by
modular multiplication and by the Pell coefficient recurrence.
"""

from fractions import Fraction
from functools import lru_cache
from math import gcd, isqrt, lcm


@lru_cache(maxsize=128)
def log_unit_interval(value, bits):
    """Enclose ln(value) on [1, 2] using a rational geometric tail bound."""
    assert 1 <= value <= 2
    z = (value - 1) / (value + 1)
    term = z
    total = Fraction(0)
    k = 1
    while True:
        total += 2 * term / k
        term *= z * z
        k += 2
        tail = 2 * term / (k * (1 - z * z))
        if tail <= Fraction(1, 1 << bits):
            return total, total + tail


@lru_cache(maxsize=1024)
def log_pell_root(x, bits):
    """Bound ln(x + sqrt(x^2-1)) in a rational interval of width <= 2^-bits."""
    assert x >= 2
    exponent = (2 * x - 1).bit_length() - 1
    work = bits + exponent.bit_length() + 3
    scale = 1 << work
    # Normalize to [1,2] and enclose by adjacent dyadics before the log series.
    scaled_root = isqrt((x * x - 1) * scale * scale)
    grid = (x * scale + scaled_root) >> exponent
    lower = Fraction(grid, scale)
    upper = Fraction(grid + 1, scale)
    base_lo, base_hi = log_unit_interval(Fraction(2), work)
    lo = exponent * base_lo + log_unit_interval(lower, work)[0]
    hi = exponent * base_hi + log_unit_interval(upper, work)[1]
    assert hi - lo <= Fraction(1, 1 << bits)
    return lo, hi


def split_odd_modulus(modulus, base):
    """Separate whole prime powers dividing base^2-1, without factoring."""
    difference = base * base - 1
    bad = gcd(modulus, pow(difference, modulus.bit_length(), modulus))
    return bad, modulus // bad


def even_trace_lift(base, good):
    inverse = pow(base, -1, good)
    residue = (base + inverse) * pow(2, -1, good) % good
    # The interval [4, 2*good+4) has one even representative of every class.
    return 4 + 2 * ((residue - 4) * pow(2, -1, good) % good)


def order_at_two_power(base, modulus):
    if modulus == 1:
        return 1
    order, value = 1, base % modulus
    while value != 1:
        value = value * value % modulus
        order *= 2
    return order


def order_via_pell(modulus, base, regulator):
    """Return exact modular order, or zero for an invalid modulus/nonunit."""
    if modulus < 2 or gcd(modulus, base) != 1:
        return 0
    base %= modulus
    two_part = modulus & -modulus
    odd = modulus // two_part
    two_order = order_at_two_power(base, two_part)
    if odd == 1:
        return two_order

    bad, good = split_odd_modulus(odd, base)
    square_order = bad // gcd(bad, base * base - 1)
    if good > 1:
        b = even_trace_lift(base, good)
        radicand = good * good * (b * b - 1)
        estimate = regulator(radicand)
        lo, hi = log_pell_root(b, good.bit_length() + 4)
        beta = (lo + hi) / 2
        conductor_index = round(estimate / beta)
        square_order = lcm(square_order, conductor_index)

    odd_order = square_order
    if pow(base, square_order, odd) != 1:
        odd_order *= 2
    return lcm(odd_order, two_order)


def order_threshold_query(modulus, base, k, multiple=None):
    """Compare square order, or full order when given a verified order multiple."""
    if modulus < 2 or gcd(modulus, base) != 1 or not 0 <= k < modulus:
        return 1, 0
    base %= modulus
    two_order = 1
    if multiple is not None:
        if multiple < 1 or pow(base, multiple, modulus) != 1:
            return 1, 0
        odd_exponent = multiple // (multiple & -multiple)
        value = pow(base, odd_exponent, modulus)
        while value != 1:
            value = value * value % modulus
            two_order *= 2
    two_part = modulus & -modulus
    bad, good = split_odd_modulus(modulus // two_part, base)
    if good == modulus and multiple is None:
        b = even_trace_lift(base, good)
        conductor = good
    else:
        known = lcm(order_at_two_power(base * base, two_part),
                    bad // gcd(bad, base * base - 1), two_order)
        step = lcm(known, 2)
        # B=1+step*v ensures B odd and B=1 modulo the known order.
        v = 0
        if good > 1:
            residue = even_trace_lift(base, good)
            v = (residue - 1) * pow(step, -1, good) % good
        b = 1 + step * v
        period = step * good
        if b < 5:
            b += ((5 - b + period - 1) // period) * period
        conductor = good * known
    d = conductor * conductor * (b * b - 1)
    lo, hi = log_pell_root(b, modulus.bit_length() + 4)
    index = (8 * k + 4) * (lo + hi) / 2
    index = index.numerator // index.denominator
    return (d, index) if index < 8 * (4 * d)**2 else (1, 0)


@lru_cache(maxsize=4096)
def first_norm_one_x(d):
    """Independent finite oracle model: first norm-one convergent of sqrt(d)."""
    a0 = isqrt(d)
    assert a0 * a0 < d
    m, den, a = 0, 1, a0
    p0, p1, q0, q1 = 0, 1, 1, 0
    while True:
        p0, p1 = p1, a * p1 + p0
        q0, q1 = q1, a * q1 + q0
        if p1 * p1 - d * q1 * q1 == 1:
            return p1
        m = den * a - m
        den = (d - m * m) // den
        a = (a0 + m) // den


def multiplication_order(modulus, base):
    value = base % modulus
    order = 1
    while value != 1:
        value = value * base % modulus
        order += 1
    return order


def first_scalar_index(b, modulus):
    """First vanishing coefficient, using U_0=0, U_1=1."""
    previous, value = 0, 1
    for k in range(1, modulus + 1):
        if value == 0:
            return k
        previous, value = value, (2 * b * value - previous) % modulus
    raise AssertionError("no scalar index within the split-component bound")


def check(modulus, base):
    calls = []
    odd = modulus // (modulus & -modulus)
    bad, good = split_odd_modulus(odd, base)
    expected = multiplication_order(modulus, base)
    for direction in (-1, 1):
        def oracle(d):
            calls.append(d)
            b = even_trace_lift(base, good)
            assert d == good * good * (b * b - 1) and d % 4 == 3
            j = first_scalar_index(b, good)
            assert j == multiplication_order(good, base * base)
            # The Pell x-coordinate equals the Chebyshev value T_j(b).
            x0, x1 = 1, b
            for _ in range(1, j):
                x0, x1 = x1, 2 * b * x1 - x0
            assert first_norm_one_x(d) == x1
            lo, hi = log_pell_root(x1, 7)
            # Probe both ends of the allowed additive-error interval.
            return lo + Fraction(1, 8) if direction == 1 else hi - Fraction(1, 8)

        assert order_via_pell(modulus, base, oracle) == expected
    assert len(calls) == 2 * int(good > 1)
    return good > 1, bad > 1 and good > 1, modulus % 2 == 0


def main():
    cases = queries = mixed = even = 0
    for modulus in range(2, 129):
        for base in range(1, modulus):
            if gcd(base, modulus) == 1:
                uses_query, is_mixed, is_even = check(modulus, base)
                cases += 1
                queries += int(uses_query)
                mixed += int(is_mixed)
                even += int(is_even)
    assert cases > queries > mixed > 0 and even > 0
    # 3^4 and 5^3 in the ramified and split components respectively.
    assert split_odd_modulus(81 * 125, 7) == (81, 125)
    assert check(8 * 81 * 125, 7) == (True, True, True)
    def unexpected(_):
        raise AssertionError("unexpected regulator query")
    for n, a in [(0, 3), (1, 0), (15, 3), (12, 0)]:
        assert order_via_pell(n, a, unexpected) == 0
        assert order_threshold_query(n, a, 0) == (1, 0)
    assert order_via_pell(32, -1, unexpected) == 2
    assert order_threshold_query(1 << 80, 1, (1 << 80) - 1) == (1, 0)
    assert order_threshold_query(7, 3, 1, multiple=5) == (1, 0)
    decisions = [[0, 0], [0, 0]]
    for n in range(2, 65):
        for a in range(1, n):
            if gcd(a, n) != 1:
                continue
            full = multiplication_order(n, a)
            for case, multiple in enumerate((None, 12 * full)):
                threshold = full if case else multiplication_order(n, a * a)
                for k in range(n):
                    d, index = order_threshold_query(n, a, k, multiple)
                    expected = threshold > k
                    if d == 1:
                        assert not expected
                    else:
                        assert d % 4 in (0, 3) and 0 <= index < 8 * (4 * d)**2
                        lo, hi = log_pell_root(first_norm_one_x(d), 7)
                        y = Fraction(index, 8)
                        if expected:
                            assert lo > y + Fraction(1, 16)
                        else:
                            assert hi < y
                    decisions[case][expected] += 1
                assert order_threshold_query(n, a, n, multiple) == (1, 0)
    print(f"{cases} unit inputs for 2 <= n <= 128: {queries} used one regulator "
          f"query, {cases - queries} used zero, {mixed} had both odd "
          f"components, {even} had even modulus. Both error directions passed; "
          "the mixed repeated-prime-power example and invalid inputs passed.")
    for name, counts in zip(("square order", "full order with multiple"), decisions):
        print(f"All {sum(counts)} {name} comparisons for 2 <= n <= 64 passed "
              f"both guard choices ({counts[1]} yes, {counts[0]} no).")


if __name__ == "__main__":
    main()
