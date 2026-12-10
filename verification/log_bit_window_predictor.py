"""Public-input interval predictor and finite checks for the half-orbit criterion."""

from bisect import bisect_left
from cmath import exp
from math import isqrt, log, pi


def interval_predictor(p, q, g, h, width):
    """On validated prime-order inputs, return 0, 1, or None for the seed bit."""
    if not (p > 2 and 2 <= q < p and 1 < g < p and 1 <= h < p and width >= 1):
        raise ValueError("expected subgroup parameters and a positive width")
    width = min(width, isqrt(q - 1) + 1)
    length = min(q, width * width)
    value = 1
    babies = []
    for j in range(width):
        babies.append((value, j))
        value = value * g % p
    babies.sort()
    step = pow(value, -1, p)
    target = h
    for i in range((length + width - 1) // width):
        at = bisect_left(babies, (target, 0))
        if at < len(babies) and babies[at][0] == target:
            exponent = i * width + babies[at][1]
            if exponent < length:
                return exponent % 2
        target = target * step % p
    return None


def public_predictor(p, q, g, h):
    """One fixed polynomial clock on validated tuples; None denotes P(z)=z."""
    return interval_predictor(p, q, g, h, p.bit_length() ** 2)


def mean_sign(polynomial):
    return 0 if polynomial is None else 1 - 2 * polynomial


def half_product(p, q, g, h):
    """Test-only reference, linear in q. Vanishes exactly at even exponents."""
    result = 1
    root = 1
    for _ in range((q + 1) // 2):
        result = result * (h - root) % p
        root = root * g * g % p
    return result


def sparse_interpolation(p, q, g):
    """All q coefficients of the exact sign polynomial over the prime field."""
    return [
        2 * pow(q * (1 + pow(g, -k, p)), -1, p) % p for k in range(q)
    ]


def validate():
    groups = [(7, 3), (11, 5), (23, 11), (47, 23), (107, 53), (167, 83)]
    count = 0
    for p, q in groups:
        g = next(a for a in range(2, p) if pow(a, q, p) == 1)
        labels = [pow(g, e, p) for e in range(q)]
        coeffs = sparse_interpolation(p, q, g)
        assert all(coeffs)
        for e, y in enumerate(labels):
            assert (half_product(p, q, g, y) == 0) == (e % 2 == 0)
            interpolated = 0
            for term in reversed(coeffs):
                interpolated = (interpolated * y + term) % p
            assert interpolated == (-1) ** e % p
            assert public_predictor(p, q, g, y) == e % 2
        for width in range(1, isqrt(q - 1) + 3):
            length = min(q, width**2)
            response = [mean_sign(interval_predictor(p, q, g, y, width)) for y in labels]
            assert response == [(-1) ** e if e < length else 0 for e in range(q)]
            assert sum(a * (-1) ** e for e, a in enumerate(response)) == length
            roots = [exp(-2j * pi * k / q) for k in range(q)]
            norm = sum(
                abs(sum(a * roots[k * e % q] for e, a in enumerate(response))) / q
                for k in range(q)
            )
            assert norm <= 5 + 2 * log(length) + 1e-12
            count += q
    assert [public_predictor(7, 2, 6, y) for y in (1, 6)] == [0, 1]
    p, q, g = 1_000_000_007, 500_000_003, 4
    width = p.bit_length() ** 2
    length = width * width
    for e in (0, width - 1, width, length - 1, length, length + 1, q - 1):
        expected = e % 2 if e < length else None
        assert public_predictor(p, q, g, pow(g, e, p)) == expected
    return count


if __name__ == "__main__":
    print(f"{validate()} interval responses and 178 half-orbit interpolations checked; 7 large-group boundary checks passed")
