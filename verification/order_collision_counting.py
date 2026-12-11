"""Finite checks for Shor frequency observations over modular units.

Collision and order arithmetic is exact. Trigonometric probabilities in this
fixture are floating-point cross-checks of the analytic tail estimates.
"""

from collections import Counter
from fractions import Fraction
from math import ceil, cos, gcd, lcm, pi, sin


def small_order(modulus, base, budget):
    power = 1
    for exponent in range(1, budget + 1):
        power = power * base % modulus
        if power == 1:
            return exponent
    return None


def fourier_character(modulus, base, window, t):
    t %= window
    return Fraction(((window-t) * (pow(base, t, modulus) == 1)
                     + t * (pow(base, window-t, modulus) == 1)), window)


def eigenphase_mass(window, order, j, y):
    d = (order*y-window*j) % (order*window)
    d = min(d, order*window-d)
    if d == 0:
        return 1.0
    numerator = sin(pi * (d % order) / order)
    denominator = window * sin(pi * d / (window * order))
    return (numerator / denominator)**2


def gate_mass(modulus, base, window, y):
    """Independent direct Fourier sum, grouped by modular output addresses."""
    import cmath
    amplitudes = {}
    for x in range(window):
        label = pow(base, x, modulus)
        z = cmath.exp(2j*pi*(x*y % window)/window)
        amplitudes[label] = amplitudes.get(label, 0) + z
    return sum(abs(a)**2 for a in amplitudes.values()) / window**2


def interval_estimate(modulus, base, window, start, length, error):
    limit = ceil(min(10, 2 + window.bit_length()) / error)
    order = small_order(modulus, base, min(limit, modulus))
    if order is None:
        return length/window
    radius = 2 + ceil(1/error)
    value = 0.0
    for j in range(order):
        center = j*window//order
        bins = ({(center + i) % window for i in range(-radius, radius + 2)}
                if 2*radius+2 < window else range(window))
        for y in bins:
            if (y-start) % window < length:
                value += eigenphase_mass(window, order, j, y) / order
    return value


def denominators(y, window, bound):
    values = []
    previous, current = 1, 0
    while window:
        partial, remainder = divmod(y, window)
        previous, current = current, partial * current + previous
        if current > bound:
            break
        values.append(current)
        y, window = window, remainder
    return values


def accept_pair(modulus, base, window, threshold, y, z):
    return any(d <= threshold and pow(base, d, modulus) == 1
               for u in denominators(y, window, modulus)
               for v in denominators(z, window, modulus)
               for d in [lcm(u, v)])


def main():
    moment_cases = peak_cases = interval_cases = patterns = 0
    quotient_cases = decision_cases = 0
    for modulus in range(2, 26):
        for base in range(1, modulus):
            if gcd(base, modulus) != 1:
                continue
            order = small_order(modulus, base, modulus)
            for window in [1, 2, 5, 8, 15, 32]:
                labels = [pow(base, x, modulus) for x in range(window)]
                k, s = divmod(window, order)
                collisions = sum(v*v for v in Counter(labels).values())
                assert order * collisions == window**2 + s*(order-s)
                assert (collisions > window) == (order < window)
                for t in range(window):
                    count = sum(labels[x] == labels[(x+t) % window] for x in range(window))
                    assert fourier_character(modulus, base, window, t) == Fraction(count, window)
                    moment_cases += 1
                if modulus <= 10:
                    weights = [gate_mass(modulus, base, window, y) for y in range(window)]
                    for y, w in enumerate(weights):
                        eig = sum(eigenphase_mass(window, order, j, y) for j in range(order))
                        assert abs(w - eig/order) < 1e-12
                    for start in [0, window//2, window-1]:
                        for length in [1, max(1, window//2), window]:
                            truth = sum(w for y, w in enumerate(weights)
                                        if (y-start) % window < length)
                            approx = interval_estimate(modulus, base, window, start, length, 0.125)
                            assert abs(approx-truth) < 0.125
                            interval_cases += 1
                    for d in range(1, window+1):
                        if window % d:
                            continue
                        reduced_base = pow(base, window//d, modulus)
                        for u in range(d):
                            mass = sum(weights[u::d])
                            assert abs(mass-gate_mass(modulus, reduced_base, d, u)) < 1e-12
                            quotient_cases += 1

            window = 1 << (2*modulus**2-1).bit_length()
            for j in range(order):
                y = (2*j*window+order)//(2*order)
                assert eigenphase_mass(window, order, j, y) >= 4/pi**2 - 1e-12
                assert order//gcd(order, j) in denominators(y, window, modulus)
                peak_cases += 1
                for i in range(order):
                    z = (2*i*window+order)//(2*order)
                    assert not accept_pair(modulus, base, window, order-1, y, z)
                    if gcd(gcd(i, j), order) == 1:
                        assert accept_pair(modulus, base, window, order, y, z)
                        patterns += 1
            p0 = Fraction((window//order)**2*order
                          + (2*(window//order)+1)*(window % order), window**2)
            for sign in [-1, 1]:
                estimate = p0 + sign * Fraction(1, 8*modulus**2)
                assert round(1/estimate) == order
            if modulus <= 8:
                weights = [gate_mass(modulus, base, window, y) for y in range(window)]
                for threshold in (order-1, order):
                    p = sum(py*pz for y, py in enumerate(weights) for z, pz in enumerate(weights)
                            if accept_pair(modulus, base, window, threshold, y, z))
                    if threshold < order:
                        assert p == 0
                    else:
                        assert 1-(1-p)**32 > 0.875
                    decision_cases += 1

    # Large order triggers the uniform branch. Nondivisibility of r and Q
    # makes the exact interval law different from the uniform law.
    modulus, base, window = 257, 3, 1023
    assert small_order(modulus, base, 256) == 256
    approximation = interval_estimate(modulus, base, window, 14, 291, 0.125)
    assert approximation == 291/window
    truth = sum(eigenphase_mass(window, 256, j, y) for j in range(256)
                for y in range(14, 305)) / 256
    assert abs(approximation - truth) < 0.125
    for window in [129, 257, 341, 512, 769, 1023, 4151]:
        # The range of the prefix discrepancy is the largest cyclic interval error.
        order = 256
        partial = 0.0
        prefixes = [partial]
        for y in range(window):
            partial += 2/window * sum((1-u/window)*cos(2*pi*((u*y) % window)/window)
                                      for u in range(order, window, order))
            prefixes.append(partial)
        assert max(prefixes)-min(prefixes) <= 10/order
        assert abs(partial) < 1e-10
    print(f"{moment_cases} exact cyclic correlations, {interval_cases+1} interval estimates, "
          f"{peak_cases} nearest peaks, {patterns} coprime numerator pairs, "
          f"{quotient_cases} residue masses and {decision_cases} full pair effects checked.")


if __name__ == "__main__":
    main()
