"""Deterministic selected-bit estimates for the modular-order Fourier law.

The estimator uses rational arithmetic, certified trigonometric errors and
dyadic rounding. Only the independent small-register validation uses floats.
"""

from collections.abc import Mapping
from fractions import Fraction as F
from functools import lru_cache
from itertools import combinations, product
from math import ceil, gcd, isqrt

from order_collision_counting import fourier_character, gate_mass, small_order


def dyadic(x, bits):
    return F(round(x * (1 << bits)), 1 << bits)


def precision(tolerance):
    """Return p with 2^-p at most tolerance."""
    tolerance = F(tolerance)
    return max(0, tolerance.denominator.bit_length() - tolerance.numerator.bit_length() + 1)


@lru_cache(None)
def pi_dyadic(bits):
    """Machin's formula with alternating-series error smaller than 2^-bits."""
    cutoff = F(1, 1 << (bits+7))

    def atan_inverse(d):
        term = F(1, d)
        total = term
        n = 0
        while abs(term) > cutoff:
            term = -term * (2*n+1) / ((2*n+3)*d*d)
            total += term
            n += 1
        return total

    return dyadic(16*atan_inverse(5) - 4*atan_inverse(239), bits+2)


@lru_cache(maxsize=1024)
def trig_pi(x, bits, cosine):
    """Approximate sin(pi*x) or cos(pi*x) within 2^-bits for |x| <= 1/2."""
    assert abs(x) <= F(1, 2)
    angle = x * pi_dyadic(bits + 4)
    term = F(1) if cosine else angle
    degree = 0 if cosine else 1
    value = term
    # From degree one (sine) or degree two (cosine), Taylor term magnitudes
    # decrease for |angle|<2. The omitted alternating tail is <= its first term.
    while True:
        term = -term * angle**2 / ((degree+1)*(degree+2))
        degree += 2
        if abs(term) <= F(1, 1 << (bits+3)):
            break
        value += term
    return dyadic(value, bits + 2)


def peak_mass(Q, u, j, y, tolerance):
    """Dyadic approximation of one eigenphase kernel value with certified error."""
    D = (u*y-Q*j) % (u*Q)
    D = min(D, u*Q-D)
    if D == 0:
        return F(1)
    if D % u == 0:
        return F(0)
    num_arg = F(min(D % u, u - D % u), u)
    den_arg = F(D, u*Q)
    bits = precision(tolerance) + (u*Q).bit_length() + 4
    while True:
        err = F(1, 1 << bits)
        num = trig_pi(num_arg, bits, False)
        den = trig_pi(den_arg, bits, False)
        if den > err:
            low = (max(F(0), num-err) / (Q*(den+err)))**2
            high = min(F(1), ((num+err) / (Q*(den-err)))**2)
            if high-low <= tolerance:
                return dyadic((high+low)/2, precision(tolerance) + 2)
        bits += max(4, bits//2)


def matches(y, constraints):
    return all(((y >> i) & 1) == bit for i, bit in constraints)


def selected_label(y, positions):
    return sum(((y >> pos) & 1) << j for j, pos in enumerate(positions))


def known_odd_order(modulus, base, m, positions, weights, u, error):
    """Average the shared table over the high bits and sum the odd-order peaks."""
    value = pow(base, u, modulus)
    v = 0
    while value != 1:
        value = value**2 % modulus
        v += 1
    uniform = sum(weights.values(), F(0)) / (1 << len(positions))
    if v >= m:
        return uniform
    low_width = m - v
    Q = 1 << low_width
    low_mask = sum(1 << j for j, pos in enumerate(positions) if pos < low_width)
    if not low_mask or u >= Q:
        return uniform
    high_count = len(positions) - bin(low_mask).count("1")
    conditional = {}
    for pattern, weight in weights.items():
        key = pattern & low_mask
        conditional[key] = conditional.get(key, F(0)) + weight / (1 << high_count)
    radius = ceil(2/error) + 2
    tolerance = error / (8*(2*radius + 2))
    total = F(0)
    for j in range(u):
        center = j*Q//u
        bins = (range(Q) if Q <= 2*radius+2 else
                ((center+i) % Q for i in range(-radius, radius+2)))
        for y in bins:
            weight = conditional.get(selected_label(y, positions), 0)
            if weight:
                total += weight * peak_mass(Q, u, j, y, tolerance)
    return total/u


def fejer_modes(M, H):
    if M <= H:
        # Representatives of every nonzero odd Fourier coefficient, including
        # the unpaired Nyquist frequency when M=2.
        return [0] + [j if j <= M//2 else j-M for j in range(1, M, 2)]
    return [0] + [j for j in range(1, H, 2)] + [-j for j in range(1, H, 2)]


@lru_cache(maxsize=4096)
def coefficient(M, H, b, digits):
    """Zero-bit coefficient with total real/imaginary error below 2^-digits."""
    if b == 0:
        return F(1, 2), F(0)
    if M > H:
        # Continuous half-interval, convolved with the order-H Fejer kernel.
        imaginary = -F(H-abs(b), H*b) / pi_dyadic(digits+4)
        return F(0), dyadic(imaginary, digits+3)
    # Exact discrete half-period Fourier coefficient: (1-i*cot(pi*b/M))/M.
    # |sin(pi*b/M)| >= 2/M. The extra log2(M) guard bits bound cotangent
    # error after division by M.
    guard = digits + M.bit_length() + 6
    theta = F(b, M)
    sine = trig_pi(theta, guard, False)
    cosine = trig_pi(theta, guard, True)
    return F(1, M), dyadic(-cosine/(M*sine), digits+3)


def fejer_table(modulus, base, m, positions, weights, H, error):
    """Evaluate one multilinear table extension with a common Fejer cutoff."""
    Q = 1 << m
    periods = [1 << (i+1) for i in positions]
    modes = [fejer_modes(M, H) for M in periods]
    term_count = 1
    for choices in modes:
        term_count *= len(choices)
    k = len(positions)
    table_mass = sum(weights.values(), F(0))
    # The exact individual coefficient norms are <=1. The product error is
    # <=k*2^(k-1)*2^-digits, uniformly over all term_count terms.
    # A row's combined multiplier has magnitude <= sum(weights) <= 2^k.
    digits = precision(error/(16 * max(1,k) * (1 << k) * term_count * max(1, table_mass)))

    @lru_cache(None)
    def table_character(active):
        # At each nonzero Fourier frequency, changing a bit constraint from
        # zero to one negates its coefficient. The constant coefficient is 1/2
        # for both. This sums all patterns without repeating the mode scan.
        return sum((weight * (-1)**(bin(pattern & active).count("1") % 2)
                    for pattern, weight in weights.items()), F(0))

    total = F(0)
    for row in product(*modes):
        active = sum(1 << j for j, b in enumerate(row) if b)
        multiplier = table_character(active)
        if not multiplier:
            continue
        t = sum(b*(Q//M) for b, M in zip(row, periods)) % Q
        mean = fourier_character(modulus, base, Q, t)
        if not mean:
            continue
        real, imaginary = F(1), F(0)
        for M, b in zip(periods, row):
            x, y = coefficient(M, H, b, digits)
            real, imaginary = real*x-imaginary*y, real*y+imaginary*x
        total += multiplier*mean*real
    return total


def fejer_effect(modulus, base, m, constraints, H, error):
    positions = [i for i, _ in constraints]
    pattern = sum(bit << j for j, (_, bit) in enumerate(constraints))
    return fejer_table(modulus, base, m, positions, {pattern: F(1)}, H, error)


def selected_probability(modulus, base, m, constraints, error):
    """Additive-error estimate for distinct bit constraints (bit 0 is the LSB)."""
    constraints = tuple(constraints)
    return selected_event(modulus, base, m, [i for i, _ in constraints],
                          [tuple(bit for _, bit in constraints)], error)


def selected_event(modulus, base, m, positions, accepted_patterns, error):
    """Estimate a Boolean event or a mapping from patterns to weights in [0,1].

    A pattern tuple follows the supplied positions in order. Omitted patterns
    have value zero. All patterns use one cutoff H for the entire readout.
    """
    positions = tuple(positions)
    error = F(error)
    if (modulus < 2 or not 0 <= base < modulus or gcd(modulus, base) != 1
            or m < 0 or not 0 < error <= 1
            or any(not 0 <= i < m for i in positions)
            or len(set(positions)) != len(positions)):
        raise ValueError("invalid modular unit, register, precision, or bit positions")
    k = len(positions)
    items = (accepted_patterns.items() if isinstance(accepted_patterns, Mapping)
             else ((pattern, 1) for pattern in accepted_patterns))
    weights = {}
    for pattern, value in items:
        pattern = tuple(pattern)
        weight = F(value)
        if len(pattern) != k or any(bit not in (0, 1) for bit in pattern) or not 0 <= weight <= 1:
            raise ValueError("invalid selected pattern or weight")
        if weight:
            weights[sum(bit << j for j, bit in enumerate(pattern))] = weight
    if not k or not weights:
        return weights.get(0, F(0))
    h = error/(64*k)
    H = ceil(1/h**2)
    odd_base = pow(base, 1 << modulus.bit_length(), modulus)
    u = small_order(modulus, odd_base, min(H, modulus))
    if u is not None:
        return known_odd_order(modulus, base, m, positions, weights, u, error)
    if 1 << m <= H:
        return sum(weights.values(), F(0)) / (1 << k)
    return min(F(1), max(F(0), fejer_table(modulus, base, m, positions, weights, H, error)))


def main():
    small_patterns = forced = 0
    for modulus, base in [(2, 1), (5, 2), (7, 2), (9, 2), (13, 2), (21, 2), (97, 5)]:
        for m in (1, 3, 5):
            Q = 1 << m
            weights = [gate_mass(modulus, base, Q, y) for y in range(Q)]
            for places in combinations(range(m), min(m, 2)):
                for signs in product(range(2), repeat=len(places)):
                    constraints = list(zip(places, signs))
                    expected = sum(p for y, p in enumerate(weights) if matches(y, constraints))
                    value = selected_probability(modulus, base, m, constraints, F(1, 8))
                    assert abs(float(value) - expected) < 0.002
                    small_patterns += 1
                    # All periods <=Q: independent exact discrete expansion.
                    direct = fejer_effect(modulus, base, m, constraints, Q, F(1, 2**18))
                    assert abs(float(direct)-expected) < 2**-18
                    forced += 1
    assert selected_probability(9, 2, 0, [], F(1, 8)) == 1

    # A genuinely correlated nonadjacent pattern from an order-three base.
    Q = 32
    weights = [gate_mass(7, 2, Q, y) for y in range(Q)]
    constraints = [(0, 0), (2, 0)]
    joint = sum(w for y, w in enumerate(weights) if matches(y, constraints))
    separate = 1
    for condition in constraints:
        separate *= sum(w for y, w in enumerate(weights) if matches(y, [condition]))
    assert abs(joint-13/32) < 1e-12 and abs(separate-21/64) < 1e-12
    xor_patterns = [(0, 1), (1, 0)]
    xor_truth = sum(w for y, w in enumerate(weights) if ((y ^ (y >> 2)) & 1))
    xor = selected_event(7, 2, 5, [0, 2], xor_patterns, F(1, 8))
    assert abs(float(xor)-xor_truth) < 0.002
    for truth_mask in range(16):
        entries = [p for p in product(range(2), repeat=2)
                   if (truth_mask >> (p[0] + 2*p[1])) & 1]
        observed = selected_event(7, 2, 5, [2, 0], entries, F(1, 64))
        direct = sum(w for y, w in enumerate(weights) if (truth_mask >> selected_label(y, [2, 0])) & 1)
        assert abs(float(observed)-direct) < 0.002
    # A dense 12-bit rational table on a 16-bit register. This modular base
    # has order 32, hence exactly 32 equally likely, explicitly known outputs.
    large_positions = [15, 0, 8, 14, 5, 2, 12, 9, 1, 13, 3, 11]
    dense_weights = {pattern: F((sum((i+1)*v for i, v in enumerate(pattern))**2) % 17, 16)
                     for pattern in product(range(2), repeat=len(large_positions))}
    base_32 = pow(5, 3, 97)
    assert pow(base_32, 16, 97) != 1 and pow(base_32, 32, 97) == 1
    dense_truth = sum(dense_weights[tuple((y >> i) & 1 for i in large_positions)]
                      for y in range(0, 1 << 16, (1 << 16)//32)) / 32
    assert selected_event(97, base_32, 16, large_positions, dense_weights, F(1, 8)) == dense_truth

    # A long register with an odd component and five independent high bits.
    p_low = selected_probability(97, 5, 83, [(1, 1)], F(1, 16))
    joint_long = selected_probability(97, 5, 83, [(1, 1), (82, 0)], F(1, 16))
    assert joint_long == p_low/2

    # Actual large-odd-order path, using the announced threshold, at 1/8 and
    # for a pair of widely separated bits. A recurrence for the exact frequency
    # mass makes the validation O(Q * floor(Q/r)), with no DFT of a large state.
    modulus, base, order = 1000003, 4, 500001
    assert all(166667 % divisor for divisor in range(2, isqrt(166667)+1))
    assert pow(base, order, modulus) == 1
    assert all(pow(base, order//p, modulus) != 1 for p in (3, 166667))
    from math import cos, pi
    for m, constraints, err in [(19, [(18, 0)], F(1, 8)),
                                (19, [(0, 1), (18, 1)], F(1, 2))]:
        Q = 1 << m
        assert order > ceil((64*len(constraints)/err)**2)
        estimate = selected_probability(modulus, base, m, constraints, err)
        expected = sum(1 + 2*(1-order/Q)*cos(2*pi*((order*y) % Q)/Q)
                       for y in range(Q) if matches(y, constraints)) / Q
        assert abs(float(estimate)-expected) < min(float(err), 0.002)
    # The same large-order mode scan must handle a whole bounded readout using
    # one cutoff; the three nonzero table values need not be equal or dyadic.
    table = {(0, 0): F(2, 7), (0, 1): F(3, 5), (1, 0): F(1)}
    positions = [0, 18]
    estimate = selected_event(modulus, base, 19, positions, table, F(1, 2))
    floating_table = {p: float(v) for p, v in table.items()}
    expected = sum((1 + 2*(1-order/Q)*cos(2*pi*((order*y) % Q)/Q))
                   * floating_table.get((y & 1, (y >> 18) & 1), 0) for y in range(Q)) / Q
    assert abs(float(estimate)-expected) < 0.002
    # Truncate at a deliberately smaller H to test mixed and continuous
    # coefficient products with nonzero character means. Compare to direct
    # evaluation of the very same trigonometric functions on every label.
    from math import sin
    for constraints, H in [([(0, 0), (3, 1)], 5), ([(2, 1), (4, 0)], 6)]:
        ref = 0.0
        for y, p in enumerate(weights):
            smooth = 1.0
            for i, bit in constraints:
                M = 1 << (i+1)
                if M <= H:
                    factor = float(y % M < M//2)
                else:
                    factor = 0.5 + sum(2*(1-b/H)*sin(2*pi*b*y/M)/(pi*b)
                                       for b in range(1, H, 2))
                smooth *= 1-factor if bit else factor
            ref += p*smooth
        estimate = fejer_effect(7, 2, 5, constraints, H, F(1, 2**18))
        assert abs(float(estimate)-ref) < 2**-18
    # Read the multilinear extension directly from the eight table corners;
    # this independently checks the signs of the combined Fourier coefficients.
    positions = [4, 0, 2]
    H = 6
    corners = {pattern: F((3*pattern[0] + pattern[1] + 5*pattern[2]) % 7, 6)
               for pattern in product(range(2), repeat=3)}
    corner_masks = {sum(b << j for j, b in enumerate(p)): w for p, w in corners.items()}
    ref = 0.0
    for y, p in enumerate(weights):
        zeros = []
        for i in positions:
            M = 1 << (i+1)
            z = (float(y % M < M//2) if M <= H else
                 0.5 + sum(2*(1-b/H)*sin(2*pi*b*y/M)/(pi*b) for b in range(1, H, 2)))
            zeros.append(z)
        for corner, weight in corners.items():
            prob = float(weight)
            for z, b in zip(zeros, corner):
                prob *= 1-z if b else z
            ref += p * prob
    estimate = fejer_table(7, 2, 5, positions, corner_masks, H, F(1, 2**18))
    assert abs(float(estimate)-ref) < 2**-18
    print(f"Verified {small_patterns} selected patterns, {forced} discrete expansions, "
          "16 Boolean tables, a 12-bit weighted table, three forced smoothing cases, "
          "an 83-bit register and three true large-odd-order cases.")


if __name__ == "__main__":
    main()
