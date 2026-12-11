"""Exact finite checks for the leading-bit order reduction, using only the standard library."""

from collections import Counter
from fractions import Fraction
from math import gcd

from order_collision_counting import small_order


def leading_zero(window, order):
    """Endpoint formula for the zero-valued most significant Fourier bit."""
    assert window >= 2 and window & (window-1) == 0 and order > 0
    if order % 2 == 0:
        return Fraction(1, 2)
    remainder = window % (2*order)
    distance = min(remainder, 2*order-remainder)
    return (1 + Fraction(window**2-distance**2, order*window**2))/2


def fourier_bit(labels, position):
    """Sum the literal DFT probabilities in the power basis of the cyclotomic field."""
    window = len(labels)
    half = window//2
    differences = Counter((u-v) % window for u in range(window)
                          for v in range(window) if labels[u] == labels[v])
    # For a power-of-two window the primitive root z satisfies z^(Q/2)=-1.
    coefficients = [0]*half
    for y in range(window):
        if (y >> position) & 1 == 0:
            for shift, count in differences.items():
                i = y*shift % window
                coefficients[i % half] += count if i < half else -count
    assert not any(coefficients[1:])
    return Fraction(coefficients[0], window**2)


def exact_distribution_checks():
    cases = 0
    for modulus in range(2, 33):
        for base in range(1, modulus):
            if gcd(base, modulus) != 1:
                continue
            order = small_order(modulus, base, modulus)
            for bits in range(1, 6):
                Q = 1 << bits
                labels = [pow(base, x, modulus) for x in range(Q)]
                for drop in range(bits):
                    reduced = order // gcd(order, 1 << drop)
                    expected = leading_zero(Q >> drop, reduced)
                    assert fourier_bit(labels, bits-drop-1) == expected
                    cases += 1
    return cases


def class_checks():
    checks = 0
    for Q in (2, 4, 8, 16, 32, 64, 128, 256):
        for r in range(1, 2*Q+1):
            zero = [0]*r
            nyquist = [0]*r
            for x in range(Q):
                zero[x % r] += 1
                nyquist[x % r] += 1 if x % 2 == 0 else -1
            d = Fraction(sum(n*n for n in zero) - sum(n*n for n in nyquist), Q*Q)
            assert (1+d)/2 == leading_zero(Q, r)
            if r % 2:
                assert 0 <= Fraction(1, r)-d <= Fraction(r, Q*Q)
            else:
                assert d == 0
            checks += 1
    return checks


def recover_order(modulus, base, leading_oracle):
    """The oracle receives just one modular instance. Its signed error may be adversarial."""
    n = modulus.bit_length()
    Q = 1 << (2*modulus*modulus-1).bit_length()
    stripped = pow(base, 1 << n, modulus)
    w = 2*leading_oracle(modulus, stripped, Q) - 1
    u = round(1/w)
    value = pow(base, u, modulus)
    order = u
    while value != 1:
        value = value*value % modulus
        order *= 2
    return order


def recover_unchanged_source(modulus, window, bit_oracle):
    for drop in range(window.bit_length()-1):
        p = bit_oracle(window.bit_length()-2-drop)
        signed = 2*p - 1
        if signed > Fraction(1, 2*modulus):
            return (1 << drop)*round(1/signed)
    raise AssertionError("no detectable odd-order marginal")


def recovery_checks():
    queries = recovered = 0
    for modulus in range(2, 121):
        Q = 1 << (2*modulus*modulus-1).bit_length()
        for base in range(1, modulus):
            if gcd(modulus, base) != 1:
                continue
            r = small_order(modulus, base, modulus)
            eps = Fraction(1, 16*modulus**2)
            for noise in (-eps, eps):
                def leading_oracle(n, a, window):
                    nonlocal queries
                    queries += 1
                    return leading_zero(window, small_order(n, a, n)) + noise

                def bit_oracle(bit):
                    drop = Q.bit_length()-2-bit
                    reduced = r // gcd(r, 1 << drop)
                    return leading_zero(Q >> drop, reduced) + noise

                assert recover_order(modulus, base, leading_oracle) == r
                assert recover_unchanged_source(modulus, Q, bit_oracle) == r
                recovered += 1
    assert queries == recovered
    return recovered


if __name__ == "__main__":
    print(f"{exact_distribution_checks()} single-bit DFT projections in exact cyclotomic arithmetic")
    print(f"{class_checks()} DC and Nyquist class comparisons")
    print(f"{recovery_checks()} worst-endpoint perturbations for each of two recovery algorithms")
