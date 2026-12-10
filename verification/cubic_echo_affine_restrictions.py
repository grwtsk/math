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


def segment_polynomial(width, internal):
    """Label segments and toggle each gate's ANF monomial following Proposition 1."""
    labels = list(range(width))
    next_label = width
    monomials = set()
    edges = {}
    for position, (op, *wires) in enumerate(internal):
        if op == "h":
            wire, = wires
            edges[position] = labels[wire], next_label
            mask = (1 << labels[wire]) | (1 << next_label)
            labels[wire] = next_label
            next_label += 1
        else:
            mask = sum(1 << labels[wire] for wire in wires)
        monomials.symmetric_difference_update((mask,))
    return next_label, monomials, edges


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


def pad_ccz(internal):
    padded = []
    pairs = []
    for gate in internal:
        if gate[0] == "ccz":
            for wire in gate[1:]:
                pairs.append(len(padded))
                padded.extend([("h", wire)] * 2)
        padded.append(gate)
        if gate[0] == "ccz":
            for wire in reversed(gate[1:]):
                pairs.append(len(padded))
                padded.extend([("h", wire)] * 2)
    return padded, pairs


def unpad(n, terms, edges, pairs):
    """Apply the delta from each summed character and compact surviving labels."""
    terms = terms.copy()
    removed = set()
    for position in reversed(pairs):
        a, b = edges[position]
        mid, c = edges[position + 1]
        assert mid == b
        u, v, w = 1 << a, 1 << b, 1 << c
        incident = {term for term in terms if term & v}
        assert incident == {u | v, v | w}
        terms -= incident
        substituted = set()
        for term in terms:
            if term & w:
                term = (term ^ w) | u
            substituted.symmetric_difference_update((term,))
        terms = substituted
        removed.update((b, c))
    keep = [i for i in range(n) if i not in removed]
    return {sum(1 << j for j, i in enumerate(keep) if term & (1 << i)) for term in terms}


def transfer_gap(width, internal):
    """Unnormalized path sum by local matrices on the physical wires."""
    values = [1] * (1 << width)
    for op, *wires in internal:
        if op == "h":
            bit = 1 << wires[0]
            for low in range(len(values)):
                if low & bit == 0:
                    a, b = values[low], values[low | bit]
                    values[low], values[low | bit] = a + b, a - b
        else:
            mask = sum(1 << w for w in wires)
            for j in range(len(values)):
                if (j & mask) == mask:
                    values[j] = -values[j]
    return sum(values)


def check_padding(width, internal):
    m = sum(gate[0] == "ccz" for gate in internal)
    n, raw, _ = segment_polynomial(width, internal)
    padded, pairs = pad_ccz(internal)
    pn, terms, edges = segment_polynomial(width, padded)
    assert pn - n == len(padded) - len(internal) == 12 * m
    assert len(pairs) == 6 * m
    triples = [term for term in terms if bin(term).count("1") == 3]
    occupied = 0
    for triple in triples:
        assert occupied & triple == 0
        occupied |= triple
    assert len(triples) == m
    assert unpad(pn, terms, edges, pairs) == raw
    before = transfer_gap(width, internal)
    assert transfer_gap(width, padded) == before * (1 << (6 * m))
    return before


def main():
    for m in (1, 2, 3, 4):
        width = 3 * m + 1
        for epsilon in (0, 1):
            gates = diagonal(m, epsilon)
            assert len(gates) == 4 * m - 1 + epsilon
            probability = gate_probability(m, epsilon, gates)
            assert probability == Fraction(1 + 2 * epsilon, 4)
            if m == 1:
                layer = [("h", q) for q in range(width)]
                internal = gates + layer + [("z", 0)] + layer + gates
                n, monomials, _ = segment_polynomial(width, internal)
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
                assert check_padding(width, internal) == gap
    # Duplicate CCZs can cancel in the original ANF; interleaved non-diagonal
    # gates and shared operands change when two segment labels can coincide.
    fragment = [("ccz", 0, 1, 2), ("cz", 1, 3), ("ccz", 0, 1, 2),
                ("h", 1), ("ccz", 1, 2, 3), ("h", 0)]
    check_padding(4, fragment + [("z", 0)] + list(reversed(fragment)))
    check_padding(1, [("h", 0), ("z", 0), ("h", 0)])
    for normal in range(1, 64):
        for rhs in (0, 1):
            assert restricted_degree(normal, rhs) == 3
    print("8 exact circuit probabilities, 8192 raw phase values, "
          "2 normalized gaps, 126 affine hyperplane degrees, and 4 padding round trips verified.")


if __name__ == "__main__":
    main()
