"""Finite checks for the Fourier reduction and shifted-character bounds."""

from cmath import exp, phase
from fractions import Fraction
from itertools import combinations
from math import pi, sqrt


def circular_distance(a, b):
    arc = (a - b) % 1
    return min(arc, 1 - arc)


def reconstruct(order, coarse):
    angle = coarse[-1]
    for observation in reversed(coarse[:-1]):
        candidates = (angle / 2, (angle + 1) / 2)
        angle = min(candidates, key=lambda t: circular_distance(t, observation))
    return round(order * angle) % order


def test_angle_lifting():
    count = 0
    for q in [3, 7, 11, 31, 53, 97, 255, 2**107 - 1]:
        cases = range(q) if q <= 255 else (0, 1, q // 2, q - 1, q // 3)
        for numerator in cases:
            angles = [
                Fraction((numerator << i) % q, q)
                for i in range((q - 1).bit_length() + 1)
            ]
            for perturbation in [(1,), (-1,), (-1, 1), (0, 1, -1)]:
                coarse = [
                    (t + Fraction(perturbation[i % len(perturbation)], 16)) % 1
                    for i, t in enumerate(angles)
                ]
                assert reconstruct(q, coarse) == numerator
                count += 1
    return count


def subgroup(p, q):
    for a in range(2, p):
        g = pow(a, (p - 1) // q, p)
        if g != 1:
            labels = [pow(g, e, p) for e in range(q)]
            assert len(set(labels)) == q and pow(g, q, p) == 1
            return g, labels
    raise AssertionError("no nontrivial subgroup element")


def coefficients(values, roots):
    q = len(values)
    return [
        sum(value * roots[-k * j % q] for j, value in enumerate(values)) / q
        for k in range(q)
    ]


def test_public_shifts(p, q):
    g, labels = subgroup(p, q)
    roots = [exp(2j * pi * i / q) for i in range(q)]
    # Synthetic imperfect predictor. The reconstruction only queries it by label.
    response = {
        y: (-1 if e % 2 else 1) * (-1 if e % 5 == 0 else 1)
        for e, y in enumerate(labels)
    }
    values = [response[y * y % p] for y in labels]
    spectrum = coefficients(values, roots)
    frequency = max(range(1, (q + 1) // 2), key=lambda k: abs(spectrum[k]))
    budget = sum(map(abs, spectrum))
    sample = [s for s in range(q) if s % 4 != 1]
    sparse_bias = max(
        abs(sum(roots[k * s % q] for s in sample) / len(sample))
        for k in range(1, q)
    )

    def estimate(y, shifts):
        return sum(
            response[pow(y * labels[s] % p, 2, p)] * roots[-frequency * s % q]
            for s in shifts
        ) / len(shifts)

    # Full quadrature isolates the phase and sign conventions on these fields.
    # A separate incomplete list checks the estimate with its measured bias.
    baseline = estimate(1, range(q))
    assert abs(baseline) > 1e-3
    all_shifted = [estimate(y, range(q)) for y in labels]
    by_label = dict(zip(labels, all_shifted))
    for exponent, y in enumerate(labels):
        target = roots[frequency * exponent % q] * spectrum[frequency]
        assert abs(all_shifted[exponent] - target) < 1e-9
        assert abs(estimate(y, sample) - target) <= sparse_bias * budget + 1e-9
        coarse = []
        power = y
        for _ in range((q - 1).bit_length() + 1):
            turns = phase(by_label[power] / baseline) / (2 * pi)
            coarse.append(Fraction(round(64 * turns) % 64, 64))
            power = (power * power) % p
        recovered = (reconstruct(q, coarse) * pow(frequency, -1, q)) % q
        assert pow(g, recovered, p) == y and recovered == exponent


def test_characters(p, q):
    _, labels = subgroup(p, q)
    roots = [exp(2j * pi * i / q) for i in range(q)]

    def legendre(a):
        value = pow(a % p, (p - 1) // 2, p)
        return -1 if value == p - 1 else value

    single = [legendre(1 + y) for y in labels]
    assert 0 not in single
    transformed = coefficients(single, roots)
    assert max(map(abs, transformed)) <= sqrt(p) / q + 1e-9
    assert sum(map(abs, transformed)) >= q / sqrt(p) - 1e-9
    target_spectrum = coefficients([(-1) ** e for e in range(q)], roots)
    target_weight = sum(map(abs, target_spectrum))
    count = 0
    for r in range(1, 5):
        for offsets in combinations(range(1, 6), r):
            values = []
            for y in labels:
                value = 1
                for c in offsets:
                    value *= legendre(y + c) or 1
                values.append(value)
            bound = (r * sqrt(p) + r + 1) / q
            assert max(map(abs, coefficients(values, roots))) <= bound + 1e-9
            correlation = abs(sum(v * (-1) ** e for e, v in enumerate(values))) / q
            assert correlation <= target_weight * bound + 1e-9
            count += 1
    return count


if __name__ == "__main__":
    angle_cases = test_angle_lifting()
    fields = [(7, 3), (11, 5), (23, 11), (47, 23), (107, 53), (167, 83)]
    product_cases = 0
    for field in fields:
        test_public_shifts(*field)
        product_cases += test_characters(*field)
    log_cases = sum(q for _, q in fields)
    print(f"{angle_cases} exact perturbed angle reconstructions")
    print(f"{log_cases} weak-response logarithms across {len(fields)} groups")
    print(f"{product_cases} shifted-character products")
