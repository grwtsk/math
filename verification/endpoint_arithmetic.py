"""Exact coin-history and spectral checks for padding a dyadic acceptance probability."""

from fractions import Fraction
from itertools import product


def count_histories(h, k, cutoff):
    """Count using all independent coin histories, for every original acceptance count a."""
    ordinary = [0] * (1 << h)
    guard_accepts = 0
    for outcome, selector, guard in product(
        range(1 << h), range(1 << k), range(1 << (h + 1))
    ):
        if selector < cutoff:
            ordinary[outcome] += 1
        elif selector == cutoff and guard == 0:
            guard_accepts += 1
    # The original coin computation accepts exactly when outcome < a.
    accepted = guard_accepts
    yield Fraction(accepted, 1 << (2 * h + k + 1))
    for count in ordinary:
        accepted += count
        yield Fraction(accepted, 1 << (2 * h + k + 1))


def residue(value, modulus):
    return value.numerator * pow(value.denominator, -1, modulus) % modulus


def valuation_two(value):
    def exponent(n):
        assert n != 0
        return (abs(n) & -abs(n)).bit_length() - 1

    return exponent(value.numerator) - exponent(value.denominator)


def power_traces(active_trace, highest):
    """Trace of the jth power of a determinant-one, two-dimensional active block."""
    previous, current = Fraction(2), active_trace
    for _ in range(highest):
        yield current
        previous, current = current, active_trace * current - previous


def companion_traces(trace_mod, modulus, highest):
    """Independently multiply by the characteristic polynomial's companion matrix."""
    a, b, c, d = 1, 0, 0, 1
    for _ in range(highest):
        a, b, c, d = (
            (a * trace_mod + b) % modulus, -a % modulus,
            (c * trace_mod + d) % modulus, -c % modulus,
        )
        yield (a + d) % modulus


def lift_odd_root(quadratic, linear, constant, digits):
    """Lift the simple root 1 mod 2 by testing both possible next bits."""
    root, modulus = 1, 2
    assert (quadratic + linear + constant) % 2 == 0 and linear % 2 == 1
    for _ in range(1, digits):
        candidates = [r for r in (root, root + modulus)
                      if ((quadratic * r + linear) * r + constant) % (2 * modulus) == 0]
        assert len(candidates) == 1
        root, modulus = candidates[0], 2 * modulus
    return root


def check_root_units(trace, v, fixed_digits):
    scaled = trace * (1 << v)
    assert scaled.denominator == 1
    # Lift beyond the guarantee, including past the first nonzero bit of 2^(2v).
    digits = 2 * v + fixed_digits + 3
    square_scale = 1 << (2 * v)
    unit = lift_odd_root(1, -scaled.numerator, square_scale, digits)
    reciprocal = lift_odd_root(square_scale, -scaled.numerator, 1, digits)
    assert unit * reciprocal % (1 << digits) == 1
    for value in (scaled.numerator, unit, reciprocal):
        assert (value - 1) % (1 << fixed_digits) == 0


def check_grid(h, precision, modulus, fixed_digits=0):
    assert modulus >= 1 and modulus % 2 == 1 and precision >= 1 and fixed_digits >= 0
    multiple = (1 << fixed_digits) * modulus
    k = ((1 << precision) * multiple - 1).bit_length()
    cutoff = ((1 << k) - 1) // multiple * multiple
    assert 1 <= (1 << k) - cutoff <= multiple
    exponent = h + k + 1
    denominator = 1 << exponent
    reference_trace = 4 * (1 - Fraction(1, denominator)) ** 2 - 2
    coefficient = residue(-reference_trace, modulus)
    highest = 8
    expected_traces = list(companion_traces(-coefficient, modulus, highest))
    probabilities = list(count_histories(h, k, cutoff))
    for a, observed in enumerate(probabilities):
        padded = Fraction(2 * cutoff * a + 1, denominator)
        assert observed == padded
        assert padded.denominator == denominator and 0 < padded < 1
        assert abs(padded - Fraction(a, 1 << h)) <= Fraction(1, 1 << precision)
        active_trace = 4 * (1 - padded) ** 2 - 2
        assert residue(-active_trace, modulus) == coefficient  # X² − trace·X + 1
        # The Newton polygon of X² − trace·X + 1 has slopes ±(-v₂(trace)).
        v = 2 * (exponent - 1)
        assert valuation_two(active_trace) == -v
        if fixed_digits:
            b = denominator - padded.numerator
            assert (b + 1) % (1 << fixed_digits) == 0
            check_root_units(active_trace, v, fixed_digits)
        for j, value in enumerate(power_traces(active_trace, highest), start=1):
            assert residue(value, modulus) == expected_traces[j - 1]
            assert valuation_two(value) == -2 * j * (exponent - 1)
    if precision >= 8:
        # These two tested spectra agree locally while their actual words
        # meet the global operator-distance promise at opposite endpoints.
        p_no, p_yes = probabilities[0], probabilities[-1]
        assert 4 * (1 - (1 - p_no) ** 2) <= Fraction(1, 16)
        assert 4 * (1 - p_yes ** 2) <= Fraction(1, 16)
    return len(probabilities)


if __name__ == "__main__":
    grids = list(product(range(4), (1, 3), (3, 5, 9, 15)))
    grids += [(1, 8, 3), (0, 9, 15)]
    root_grids = [(0, 1, 1, 1), (2, 2, 3, 4), (0, 3, 5, 7),
                  (1, 8, 3, 3), (2, 3, 9, 2)]
    root_cases = sum(check_grid(*grid) for grid in root_grids)
    cases = root_cases + sum(check_grid(*grid) for grid in grids)
    print(f"Checked {cases} dyadic probabilities on {len(grids) + len(root_grids)} grids, "
          "including both endpoints at high precision and powers 1 through 8.")
    print(f"Independently lifted both 2-adic root units for {root_cases} cases "
          f"on {len(root_grids)} positive-digit grids.")
