"""Finite checks for unlabeled heavy-frequency recovery. Run using Python 3.

These small examples use full finite quadrature and floating-point twiddles.
They test the reduction given an observable and a separate finite bias estimate.
"""

from cmath import exp
from functools import lru_cache
from math import cos, pi

from log_bit_spectral_recovery import coefficients, subgroup


TOLERANCE = 1e-9


def phase(turns):
    return exp(2j * pi * turns)


def fejer_score(length, cell, expectation):
    # Each signed t=a-b has length-|t| representations in [0,length)^2.
    center = (cell + 0.5) / length
    return sum((length - abs(t)) * expectation(t) * cos(2 * pi * t * center)
               for t in range(1 - length, length)) / (length * length)


def find_candidates(q, threshold, expectation, perturb):
    """Explore only retained children. expectation(t) is the base's response at t."""
    retained = [0]
    length = 1
    while length < 2 * q:
        length *= 2
        children = [2 * parent + side for parent in retained for side in (0, 1)]
        retained = []
        for cell in children:
            score = fejer_score(length, cell, expectation)
            error = perturb(length, cell)
            assert abs(error) <= threshold / 16
            if score + error >= threshold / 4:
                retained.append(cell)
        assert len(retained) <= 16 / (3 * threshold)
    candidates = set()
    for k in retained:
        # Check the exact half-open bin using integer arithmetic.
        j = (k * q + length - 1) // length
        if j * length < (k + 1) * q:
            candidates.add(j)
    return candidates


def test_recovery(p, q):
    g, labels = subgroup(p, q)
    roots = [phase(j / q) for j in range(q)]
    # This signed input is even on exponents, and vanishes at e=0. Its
    # correlation with canonical exponent parity is zero for every odd q.
    values = [(3 * roots[2 * e % q].real - 2 * roots[3 * e % q].real - 1) / 6
              for e in range(q)]
    by_label = dict(zip(labels, values))
    assert max(map(abs, values)) <= 1 + TOLERANCE
    assert abs(sum((-1) ** e * values[e] for e in range(q))) < TOLERANCE
    spectrum = coefficients(values, roots)
    assert spectrum[2].real > 0 and spectrum[3].real < 0
    masses = [abs(z) ** 2 for z in spectrum]
    variance = sum(masses[1:])
    budget = sum(map(abs, spectrum))
    threshold = (variance / budget) ** 2
    heavy = {k for k, mass in enumerate(masses) if mass >= threshold}
    assert heavy - {0} and max(masses[1:]) + TOLERANCE >= threshold

    @lru_cache(maxsize=None)
    def autocorrelation(y):
        # The same observable and the same g-shifts are used for every base.
        return sum(by_label[y * z % p] * by_label[z] for z in labels) / q

    observed_spectrum = coefficients([autocorrelation(y) for y in labels], roots)
    assert max(abs(c - mass) for c, mass in zip(observed_spectrum, masses)) < TOLERANCE
    assert abs(sum(masses) - autocorrelation(1)) < TOLERANCE

    # Omitting one shift gives cyclic bias 1/(q-1). Compare each shifted
    # estimate against the exact autocorrelation with the input Fourier budget.
    for y in labels:
        incomplete = sum(by_label[y * z % p] * by_label[z] for z in labels[1:]) / (q - 1)
        assert abs(incomplete - autocorrelation(y)) <= budget ** 2 / (q - 1) + TOLERANCE

    def estimate(base):
        def shifted(t):
            return autocorrelation(pow(base, t % q, p))

        # Include bounded, signed score errors, including near the final level.
        def perturb(length, cell):
            return threshold / 16 * (-1 if (length + cell) % 3 == 0 else 1)

        return find_candidates(q, threshold, shifted, perturb)

    references = estimate(g) - {0}
    assert heavy - {0} <= references
    for x, h in enumerate(labels):
        if h == 1:
            assert x == 0
            continue
        candidates = estimate(h)
        assert {j * x % q for j in heavy} <= candidates
        ratios = {k * pow(j, -1, q) % q for j in references for k in candidates}
        assert {v for v in ratios if pow(g, v, p) == h} == {x}


def test_uniform_and_biased_scores():
    q = 11
    spectrum = {0: 0.1, 1: 0.3, 10: 0.3, 4: 0.15, 7: 0.15}
    cases = 0
    for length in (2, 4, 8, 16, 32):
        # Omit the last residue. The bias is exactly 1/(length-1).
        sample = range(length - 1)
        bias = 1 / (length - 1)
        assert max(abs(sum(phase(a * k / length) for a in sample) / len(sample))
                   for k in range(1, length)) <= bias + TOLERANCE
        all_scores = []
        roots = [phase(k / length) for k in range(length)]
        for cell in range(length):
            center = (cell + 0.5) / length
            expected = 0
            sampled = 0
            bias_bound = 0
            for j, mass in spectrum.items():
                wave = [phase(a * (j / q - center)) for a in range(length)]
                full_mean = sum(wave) / length
                sub_mean = sum(wave[a] for a in sample) / len(sample)
                wave_budget = sum(map(abs, coefficients(wave, roots)))
                assert abs(full_mean - sub_mean) <= bias * wave_budget + TOLERANCE
                expected += mass * abs(full_mean) ** 2
                sampled += mass * abs(sub_mean) ** 2
                bias_bound += 2 * mass * bias * wave_budget
                if cell == (j * length) // q:
                    assert abs(full_mean) ** 2 + TOLERANCE >= 4 / pi ** 2

            def response(t):
                return sum(mass * cos(2 * pi * (j * t % q) / q) for j, mass in spectrum.items())

            direct = sum(response(a - b) * cos(2 * pi * (a - b) * center)
                         for a in sample for b in sample) / len(sample) ** 2
            assert abs(direct - sampled) < TOLERANCE
            assert abs(sampled - expected) <= bias_bound + TOLERANCE
            assert abs(fejer_score(length, cell, response) - expected) < TOLERANCE
            all_scores.append(expected)
            cases += 1
        assert abs(sum(all_scores) - sum(spectrum.values())) < TOLERANCE
    return cases


if __name__ == '__main__':
    groups = [(29, 7), (23, 11), (47, 23), (59, 29), (107, 53)]
    for p, q in groups:
        test_recovery(p, q)
    cells = test_uniform_and_biased_scores()
    print(f'Checked {sum(q for _, q in groups)} logarithms, {len(groups)} zero-correlation observables, '
          f'and {cells} full and biased cell scores.')
