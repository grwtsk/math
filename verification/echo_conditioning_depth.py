"""Exact finite checks of the tree invariant and reversible measurement family."""

from fractions import Fraction


def valuation(value):
    assert value
    return (value & -value).bit_length() - 1


def gap(table, dimension):
    return (1 << dimension) - 2 * bin(table).count("1")


def check_truth_tables():
    high_degree = sum(1 << i for i in range(16) if bin(i).count("1") > 2)
    masks = []
    for bit in (1, 2, 4, 8):
        masks.append(sum(1 << i for i in range(16) if i & bit == 0))
    pivots = quadratics = 0
    for table in range(1 << 16):
        g = gap(table, 4)
        children = [gap(table & 255, 3), gap(table >> 8, 3)]
        assert g == sum(children)
        if g:
            assert min(valuation(child) for child in children if child) <= valuation(g)
        if (table & 255) == (table >> 8):
            assert g == 2 * children[0]
        anf = table
        for bit, mask in zip((1, 2, 4, 8), masks):
            anf ^= (anf & mask) << bit
        if not anf & high_degree:
            quadratics += 1
            assert g * g % 16 == 0

        slices = [(table >> (4 * i)) & 15 for i in range(4)]
        if all(bin(row).count("1") % 2 for row in slices):
            pivots += 1
            residual = 0
            for i, row in enumerate(slices):
                c = row & 1
                a = c ^ ((row >> 1) & 1)
                b = c ^ ((row >> 2) & 1)
                residual |= (c ^ (a & b)) << i
            assert g == 2 * gap(residual, 2)
    assert quadratics == 2048 and pivots == 4096


def and_gadget(controls, scratch, target):
    chain = []
    accumulator = controls[0]
    for wire, dest in zip(controls[1:-1], scratch):
        chain.append((accumulator, wire, dest))
        accumulator = dest
    return chain + [(accumulator, controls[-1], target)] + list(reversed(chain))


def circuit(n):
    m = n * n
    flags = list(range(m, m + n))
    scratch = list(range(m + n, m + 2 * n - 2))
    target = m + 2 * n - 2
    extra = [target + 1, target + 2]
    generated = []
    for i, flag in enumerate(flags):
        generated.extend(and_gadget(list(range(i * n, (i + 1) * n)), scratch, flag))
    generated.extend(and_gadget(flags, scratch, target))
    generated.append((*extra, target))
    assert len(generated) == (n + 1) * (2 * n - 3) + 1
    return target + 3, flags, scratch, target, extra, generated


def exact_raw_gap(width, internal):
    # Contract the unnormalized H and signed diagonal matrices. Initial and
    # final outer H entries are all +1 when their external bit is zero.
    values = [1] * (1 << width)
    for op, *wires in internal:
        if op == "h":
            step = 1 << wires[0]
            for start in range(0, len(values), 2 * step):
                for lo in range(start, start + step):
                    a, b = values[lo], values[lo + step]
                    values[lo], values[lo + step] = a + b, a - b
        else:
            mask = sum(1 << j for j in wires)
            for j in range(len(values)):
                if j & mask == mask:
                    values[j] = -values[j]
    return sum(values)


def check_circuit(n):
    m = n * n
    width, flags, scratch, target, extra, gates = circuit(n)
    assert width == m + 2 * n + 1
    count = 0
    for fair in range(1 << (m + 2)):
        data = fair % (1 << m)
        extra_bits = fair >> m
        state = data | (extra_bits << extra[0])
        for a, b, c in gates:
            if state & (1 << a) and state & (1 << b):
                state ^= 1 << c
        assert all(not state & (1 << j) for j in scratch)
        for i, flag in enumerate(flags):
            block = ((1 << n) - 1) << (i * n)
            assert bool(state & (1 << flag)) == (data & block == block)
        assert state % (1 << m) == data and state >> extra[0] == extra_bits
        actual = bool(state & (1 << target))
        assert actual == ((data == (1 << m) - 1) ^ (extra_bits == 3))
        count += actual

    probability = Fraction(count, 1 << (m + 2))
    assert probability == Fraction(1, 4) + Fraction(1, 1 << (m + 1))
    boundary = [("h", i) for i in range(width)]
    core = [("h", i) for i in [*range(m), *extra]]
    for a, b, c in gates:
        core.extend([("h", c), ("ccz", a, b, c), ("h", c)])
    for complement in (0, 1):
        flip = [("h", target), ("z", target), ("h", target)] if complement else []
        after_boundary = boundary + core + flip
        internal = after_boundary + [("z", target)] + list(reversed(after_boundary))
        h = sum(gate[0] == "h" for gate in internal)
        raw = exact_raw_gap(width, internal)
        denominator = 1 << (width + h // 2)
        assert h % 2 == 0
        assert Fraction(raw, denominator) == (-1) ** complement * (1 - 2 * probability)
        assert width + h - 2 * valuation(raw) == m - 2 * n - 1


if __name__ == "__main__":
    check_truth_tables()
    for order in (2, 3):
        check_circuit(order)
    print("65536 Boolean tables, 2048 quadratic leaves, 4096 pivot identities, "
          "2112 basis inputs and 4 exact gate-level echoes verified.")
