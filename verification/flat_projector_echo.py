"""Exact finite checks of the folded flat-state projector formula and quartic echoes."""

from fractions import Fraction
from itertools import product
from math import ceil
from random import Random

from bent_shift_correction import binary_field, eval_anf, submasks
from compile_echo_code import compile_amplitude
from doubly_even_echo import direct
from two_point_reflection import mcx


def sign(mask):
    return -1 if bin(mask).count("1") % 2 else 1


def pauli_product(select, generators):
    shift = parity = phase = 0
    for i, (a, b, c) in enumerate(generators):
        if select & (1 << i):
            phase ^= c ^ (bin(b & shift).count("1") % 2)
            shift ^= a
            parity ^= b
    return shift, parity, phase


def base_samples(nbits, field):
    samples = []
    for a in range(field.size):
        powers = [1]
        for _ in range(1, nbits):
            powers.append(field.mul(a, powers[-1]))
        for b in range(field.size):
            sample = sum(((1-sign(b & v))//2) << i for i, v in enumerate(powers))
            samples.append(sample)
    return samples


def convolution_mean(samples, degree, value):
    total = 0
    for draws in product(samples, repeat=degree):
        x = 0
        for sample in draws:
            x ^= sample
        total += value(x)
    return Fraction(total, len(samples)**degree)


def sign_mean(nbits, degree, error, value):
    """Deterministic additive approximation; value returns ±1 on a packed seed.

    The caller supplies a valid Boolean degree bound for the exponent.
    Choose direct enumeration whenever it has fewer terms.
    """
    error = Fraction(error)
    if degree < 0 or nbits < 0 or not 0 < error <= 1:
        raise ValueError("invalid degree, seed length or additive error")
    degree = min(degree, nbits)
    if degree == 0:
        return Fraction(value(0))
    if degree == 1:
        origin = value(0)
        return Fraction(origin if all(value(1 << i) == origin for i in range(nbits)) else 0)
    need = ceil((nbits-1) * (16/error)**(1 << (degree-1)))
    size_bits = max(1, (need-1).bit_length())
    if nbits <= 2*degree*size_bits:
        return Fraction(sum(value(x) for x in range(1 << nbits)), 1 << nbits)
    return convolution_mean(base_samples(nbits, binary_field(size_bits)), degree, value)


def folded_pair(n, left, right, inverse_left, forward_right,
                left_sign, right_sign, generators, degree, error):
    """Return the estimate before the known factor 2^((right-left)/2)."""
    directions = len(generators)
    if not 0 <= right <= left <= n:
        raise ValueError("invalid branch or projector dimensions")

    def value(draw):
        v = draw % (1 << right)
        z = (draw >> right) % (1 << directions)
        multiplier = draw >> (right + directions)
        y = forward_right(v)
        a, b, c = pauli_product(z, generators)
        decoded = inverse_left(y ^ a)
        return ((-1)**c * sign(b & y) * right_sign(v)
                * left_sign(decoded % (1 << left)) * sign(multiplier & (decoded >> left)))

    nbits = right + directions + n - left
    return sign_mean(nbits, degree, error, value)


def compare_pair(rng, n, left, right, generators):
    # The smaller branch is on the right. Compare integer numerators, clearing
    # the identical support and projector normalizations from both sums.
    side = 1 << n
    addresses = list(range(side))
    rng.shuffle(addresses)
    other = list(range(side))
    rng.shuffle(other)
    inverse = {y: x for x, y in enumerate(addresses)}
    a_sign = [rng.choice((-1, 1)) for _ in range(1 << left)]
    b_sign = [rng.choice((-1, 1)) for _ in range(1 << right)]
    clean_bits = n-left
    dense = folded = 0
    for z in range(1 << len(generators)):
        shift, b, c = pauli_product(z, generators)
        for v, bval in enumerate(b_sign):
            y = other[v]
            zsign = (-1)**c * sign(b & y) * bval
            for u, aval in enumerate(a_sign):
                if addresses[u] == y ^ shift:
                    dense += aval*zsign
            u = inverse[y ^ shift]
            for multiplier in range(1 << clean_bits):
                folded += sign(multiplier & (u >> left)) * a_sign[u % (1 << left)] * zsign
    assert folded == (1 << clean_bits)*dense
    directions = len(generators)
    nbits = right + directions + clean_bits
    tested = folded_pair(n, left, right, inverse.__getitem__, other.__getitem__,
                         a_sign.__getitem__, b_sign.__getitem__, generators, nbits, Fraction(1, 8))
    assert tested == Fraction(dense, 1 << (directions+right))


def native_gate(gate):
    name, *ports = gate
    if name == 'CCX':
        return [('H', ports[2]), ('CCZ', *ports), ('H', ports[2])]
    return [('CX' if name == 'CNOT' else name, *ports)]


def quartic_circuit(m, complement):
    # t is wire zero; data has 3m additional bits. Only two extra wires:
    # clean scratch for phase synthesis/borrowed controls and the measured flag.
    ndata = 3*m+1
    scratch, output = ndata, ndata+1
    hadamards = [('H', i) for i in range(ndata)]
    gates = hadamards.copy()
    for i in range(m):
        a = 3*i+1
        compute = native_gate(('CCX', 0, a, scratch))
        gates.extend(compute + [('CCZ', scratch, a+1, a+2)] + compute)
    gates.extend(hadamards)
    gates.extend(('X', i) for i in range(ndata))
    for gate in mcx(tuple(range(ndata)), output, scratch):
        gates.extend(native_gate(gate))
    if complement:
        gates.append(('X', output))
    return output+1, gates, output


def prob(m):
    return ((1 + Fraction(3, 4)**m)/2)**2


def check_coordinate_probes(rng):
    n = 7
    ball = [s for s in range(1 << n) if bin(s).count("1") <= 4]
    for _ in range(8):
        terms = [s for s in ball if rng.randrange(2)]
        center = rng.randrange(1 << n)
        # Upper triangular in binary coordinates, hence an invertible basis.
        basis = [(1 << i) | rng.randrange(1 << i) for i in range(n)]
        def probe(s):
            address = center
            for i, direction in enumerate(basis):
                if s & (1 << i):
                    address ^= direction
            return eval_anf(terms, address)

        local = {s: probe(s) for s in ball}
        recovered = [s for s in ball if sum(local[t] for t in submasks(s)) % 2]
        assert all(eval_anf(recovered, x) == probe(x) for x in range(1 << n))
    print('8 translated quartics recovered at all 128 addresses from radius-four probes')


def check():
    rng = Random(197)
    check_coordinate_probes(rng)
    for table in range(256):
        accepts = [((table >> tape) & 1) for tape in range(8)]
        zero_amplitude = Fraction(sum((-1)**(b*(1-accept)) for b in (0, 1)
                                      for accept in accepts), 16)
        assert zero_amplitude**2 == Fraction(sum(accepts), 8)**2
    print('256 random-tape predicates checked against the squared acceptance probability')
    field = binary_field(2)
    samples = base_samples(3, field)
    for mask in range(1, 8):
        def parity(x):
            return sign(mask & x)

        bias = Fraction(sum(map(parity, samples)), len(samples))
        assert 0 <= bias <= Fraction(2, field.size)
        for degree in (2, 3):
            assert convolution_mean(samples, degree, parity) == bias**degree
    print('14 parity identities for the enumerated small-bias convolutions')
    # Real commuting Paulis: X0 Z1 and Z0 X1 commute via two local anticommutes.
    pair_count = 0
    for n in range(2, 6):
        generators = [(1, 2, 1), (2, 1, 0)] + [(0, 1 << i, i % 2) for i in range(2, n)]
        for left in range(n+1):
            for right in range(left+1):
                compare_pair(rng, n, left, right, generators)
                pair_count += 1
    print(f'{pair_count} projector overlaps with signed sources and variable support dimensions')
    for m in (1, 2, 3):
        for flip in (False, True):
            n, gates, out = quartic_circuit(m, flip)
            echo = gates + [('Z', out)] + gates[::-1]
            numerators, h = direct(n, echo, 0)
            exact = Fraction(numerators[0], 1 << (h//2))
            assert exact == (1-2*prob(m))*(-1 if flip else 1)
            d, K, columns = compile_amplitude(n, echo)
            assert K % 2 == 0 and 0 <= K-d <= n
            assert K//2 >= 4*m+1 and d-K//2 >= m-2
            print(f'm={m} complement={int(flip)} E={exact} rank={d} K={K} length={len(columns)}')
    for flip in (False, True):
        n, gates, out = quartic_circuit(7, flip)
        echo = gates + [('Z', out)] + gates[::-1]
        d, K, columns = compile_amplitude(n, echo)
        print(f'promised m=7 complement={int(flip)} rank={d} K={K} length={len(columns)}')
        assert d-K//2 >= 7-2
    for m in (7, 8, 20, 100):
        p = prob(m)
        assert p <= Fraction(1,3) and (1-2*p).denominator == 1 << (4*m+1)


if __name__ == '__main__':
    check()
