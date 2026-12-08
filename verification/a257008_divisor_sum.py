"""Compare two integer enumerations for the A257008 conjecture."""
from math import isqrt


def positive_divisors(q):
    return sum(1 if d * d == q else 2 for d in range(1, isqrt(q) + 1) if q % d == 0)


def forms_from_coefficients(n):
    d = n * n + 4
    count = 0
    for s in range(1, isqrt(d) + 1):
        for x in range(-isqrt(d - s * s), isqrt(d - s * s) + 1):
            y, remainder = divmod(d - s * s - x * x, 2 * s)
            if remainder == 0 and y > abs(x) and (x - y) % 2 == 0:
                count += 1
    return count


if __name__ == "__main__":
    initial = [1, 2, 3, 5, 5, 10, 7, 13, 14, 16, 12, 31]
    for n in range(1, 151):
        a = forms_from_coefficients(n)
        total = sum(positive_divisors(k * (n-k) + 1) for k in range(n + 1))
        if 2 * a != total or (n <= len(initial) and a != initial[n-1]):
            raise AssertionError((n, a, total))
    print("Matched both counts for every n from 1 through 150 and the 12 reference terms.")
