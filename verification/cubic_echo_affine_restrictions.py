"""Finite checks for GRWTSK/QuantumTheory/QuantumComputation/CubicEchoAffineRestrictions.md."""

from fractions import Fraction


def parity(mask):
    return bin(mask).count("1") % 2


def diagonal(m, epsilon):
    """The measured bit is 0, followed by registers a, b, c."""
    gates = []
    for i in range(m):
        a, b, c = 1 + i, 1 + m + i, 1 + 2 * m + i
        gates.append(("ccz", a, b, c))
    # Wire 1 carries a_1; each other data wire appears once in M.
    for other in range(2, 3 * m + 1):
        gates.append(("ccz", 0, 1, other))
    if epsilon:
        gates.append(("z", 0))
    return gates


def raw_polynomial(width, diagonal_gates):
    """Label segments and toggle each gate's ANF monomial following Proposition 1."""
    hadamards = [("h", q) for q in range(width)]
    internal = diagonal_gates + hadamards + [("z", 0)] + hadamards + diagonal_gates
    labels = list(range(width))
    next_label = width
    monomials = set()
    for op, *wires in internal:
        if op == "h":
            wire, = wires
            mask = (1 << labels[wire]) | (1 << next_label)
            labels[wire] = next_label
            next_label += 1
        else:
            mask = sum(1 << labels[wire] for wire in wires)
        monomials.symmetric_difference_update((mask,))
    return next_label, monomials


def gate_probability(m, epsilon, gates):
    """Integer amplitudes with denominator 2**width after the second H layer."""
    width = 3 * m + 1
    size = 1 << width
    numerators = [1] * size  # numerators after the first H layer
    for _, *wires in gates:
        mask = sum(1 << w for w in wires)
        for j in range(size):
            if j & mask == mask:
                numerators[j] *= -1
    assert all(value == 1 - 2 * d_value(m, j, epsilon)
               for j, value in enumerate(numerators))
    for wire in range(width):
        bit = 1 << wire
        for low in range(size):
            if not low & bit:
                high = low ^ bit
                a, b = numerators[low], numerators[high]
                numerators[low], numerators[high] = a + b, a - b
    assert sum(v * v for v in numerators) == size * size
    return Fraction(sum(v * v for v in numerators[1::2]), size * size)


def d_value(m, bits, epsilon):
    mask = (1 << m) - 1
    a = (bits >> 1) & mask
    b = (bits >> (1 + m)) & mask
    c = (bits >> (1 + 2 * m)) & mask
    product = parity(a & b & c)
    coupling = (a & 1) * parity((a >> 1) ^ b ^ c) + epsilon
    return (product + (bits & 1) * coupling) % 2


def restricted_degree(normal, rhs):
    """ANF degree of abc+def on a nonempty affine hyperplane of F_2^6."""
    pivot = normal.bit_length() - 1
    free = [i for i in range(6) if i != pivot]
    values = []
    for j in range(32):
        point = sum(((j >> k) & 1) << wire for k, wire in enumerate(free))
        point |= (rhs ^ parity(point & normal)) << pivot
        values.append(int((point & 7) == 7) ^ int((point & 56) == 56))
    for bit in range(5):
        for j in range(32):
            if j & (1 << bit):
                values[j] ^= values[j ^ (1 << bit)]
    return max(bin(j).count("1") for j, value in enumerate(values) if value)


def main():
    for m in (1, 2, 3, 4):
        width = 3 * m + 1
        for epsilon in (0, 1):
            gates = diagonal(m, epsilon)
            assert len(gates) == 4 * m - 1 + epsilon
            probability = gate_probability(m, epsilon, gates)
            assert probability == Fraction(1 + 2 * epsilon, 4)
            if m == 1:
                n, monomials = raw_polynomial(width, gates)
                assert n == 3 * width
                gap = 0
                for point in range(1 << n):
                    x, y, z = ((point >> (k * width)) % (1 << width) for k in range(3))
                    expected = d_value(m, x, epsilon) ^ d_value(m, z, epsilon)
                    expected ^= parity((x ^ z ^ 1) & y)
                    value = sum((point & mask) == mask for mask in monomials) % 2
                    assert value == expected
                    gap += 1 - 2 * value
                assert Fraction(gap, 1 << (2 * width)) == 1 - 2 * probability
    for normal in range(1, 64):
        for rhs in (0, 1):
            assert restricted_degree(normal, rhs) == 3
    print("8 exact circuit probabilities, 8192 raw phase values, "
          "2 normalized gaps, and 126 affine hyperplane degrees verified.")


if __name__ == "__main__":
    main()
