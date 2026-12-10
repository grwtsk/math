"""Evaluate modular interval autocorrelation by Euclidean floor sums."""

from fractions import Fraction


def floor_sum(n, modulus, slope, offset):
    """Sum floor((slope*i + offset)/modulus) for 0 <= i < n."""
    total = 0
    sign = 1
    while n:
        whole_slope, slope = divmod(slope, modulus)
        whole_offset, offset = divmod(offset, modulus)
        total += sign * (whole_slope * n * (n - 1) // 2 + whole_offset * n)
        height = (slope * (n - 1) + offset) // modulus
        if not height:
            break
        total += sign * height * n
        sign = -sign
        n, modulus, slope, offset = height, slope, modulus, modulus - offset + slope - 1
    return total


def interval_response(p, first, length, y):
    """Return |S intersect yS|/|S| for a non-wrapping nonzero interval."""
    if not (1 <= first < first + length <= p and 1 <= y < p):
        raise ValueError("invalid interval or multiplier")
    offset = y * first - first
    count = floor_sum(length, p, y, offset) - floor_sum(length, p, y, offset - length)
    return Fraction(count, length)


if __name__ == "__main__":
    cases = 0
    for p in (5, 7, 11, 17, 23, 31):
        for first in range(1, p):
            for length in range(1, p - first + 1):
                interval = range(first, first + length)
                for y in range(1, p):
                    reference = sum((x * y) % p in interval for x in interval)
                    assert interval_response(p, first, length, y) == Fraction(reference, length)
                    cases += 1
    print(f"{cases} exact modular interval overlaps checked")
