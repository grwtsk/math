"""Exact checks of the strict-majority reduction to sparse doubly even binary codes."""

from collections import Counter
from itertools import product

from simon_polynomial_periods import basis, parity


class Circuit:
    def __init__(self, inputs):
        self.inputs = inputs
        self.gates = []

    def gate(self, op, *args):
        self.gates.append((op, args))
        return self.inputs + len(self.gates) - 1

    def evaluate(self, assignment, output):
        wires = list(assignment)
        for op, args in self.gates:
            a = wires[args[0]]
            if op == "AND":
                result = a & wires[args[1]]
            elif op == "XOR":
                result = a ^ wires[args[1]]
            elif op == "NOT":
                result = a ^ 1
            elif op == "COPY":
                result = a
            else:
                raise ValueError(op)
            wires.append(result)
        return wires[output]


def pad_strict(source, output):
    """Multiply the yes-minus-no gap by four and subtract two, including on ties."""
    n = source.inputs
    padded = Circuit(n+3)
    wires = list(range(n))
    for op, args in source.gates:
        wires.append(padded.gate(op, *(wires[i] for i in args)))
    selector, u, v = range(n, n+3)
    exception = padded.gate("AND", u, padded.gate("NOT", v))
    for i in range(n):
        exception = padded.gate("AND", exception, padded.gate("NOT", i))
    # On selector one, u is balanced before one accepting input is removed.
    right = padded.gate("XOR", u, exception)
    left = wires[output]
    difference = padded.gate("XOR", left, right)
    result = padded.gate("XOR", left, padded.gate("AND", selector, difference))
    return padded, result


def bounded_fanout(source, output):
    demand = Counter(i for _, args in source.gates for i in args)
    demand[output] += 1
    bounded = Circuit(source.inputs)

    def copies(wire, count):
        leaves = []
        while count > 2:
            leaves.append(wire)
            wire = bounded.gate("COPY", wire)
            count -= 1
        return leaves + [wire]*count

    leaves = [copies(i, demand[i]) for i in range(source.inputs)]
    for j, (op, args) in enumerate(source.gates, source.inputs):
        wire = bounded.gate(op, *(leaves[i].pop() for i in args))
        leaves.append(copies(wire, demand[j]))
    result = leaves[output].pop()
    assert not any(leaves)
    uses = Counter(i for _, args in bounded.gates for i in args)
    uses[result] += 1
    assert max(uses.values()) <= 2
    return bounded, result


def monomial(forms):
    if len(forms) == 1:
        return [forms[0]] * 4
    if len(forms) == 2:
        a, b = forms
        return [a, a, b, b] + [a ^ b] * 6
    a, b, c = forms
    return [a, b, c, a ^ b ^ c] + [a ^ b, a ^ c, b ^ c] * 7


def sign(labels, columns):
    weight = sum(parity(labels & c) for c in columns)
    assert weight % 4 == 0
    return (-1)**(weight//4)


def check_monomials():
    for arity, length in ((1, 4), (2, 10), (3, 25)):
        columns = monomial([1 << i for i in range(arity)])
        assert len(columns) == length
        for labels in range(1 << arity):
            assert sign(labels, columns) == (-1)**(labels == (1 << arity)-1)


def compile_code(circuit, output):
    gates = len(circuit.gates)
    wires = circuit.inputs + gates
    core = wires + gates
    blocks = []
    for j, (op, args) in enumerate(circuit.gates):
        lam = 1 << (wires+j)
        block = monomial([lam, 1 << (circuit.inputs+j)])
        if op == "AND":
            block += monomial([lam, 1 << args[0], 1 << args[1]])
        elif op in ("XOR", "NOT", "COPY"):
            for i in args:
                block += monomial([lam, 1 << i])
            if op == "NOT":
                block += monomial([lam])
        else:
            raise ValueError(op)
        blocks.append(block)
    terminal = monomial([1 << output])
    a, b = 1 << core, 1 << (core+1)
    negative = [a, a, b, b, a ^ b, a ^ b]
    columns = [c for block in blocks for c in block] + terminal + negative
    rows = core + 2
    for i in range(rows):
        columns.extend([1 << i] * 8)
    assert len(basis(columns)) == rows
    assert all(bin(c).count("1") <= 3 for c in columns)
    assert max(sum((c >> i) & 1 for c in columns) for i in range(rows)) <= 60
    # A binary span is doubly even iff generators are doubly even and all pairs
    # have even intersection. Check both properties on the actual assembled matrix.
    generators = [sum(((c >> i) & 1) << j for j, c in enumerate(columns)) for i in range(rows)]
    assert all(bin(g).count("1") % 4 == 0 for g in generators)
    assert all(parity(g & h) == 0 for j, g in enumerate(generators) for h in generators[:j])
    return blocks, terminal, negative, columns


def checked_sum(circuit, output, exhaustive):
    blocks, terminal, negative, columns = compile_code(circuit, output)
    wires = circuit.inputs + len(blocks)
    rows = wires + len(blocks) + 2
    negative_factor = sum(sign(z << (rows-2), negative) for z in range(4))
    assert negative_factor == -2
    # Sum out each multiplier in the actual columns. Each local relation has
    # exactly one surviving output, so there is no need to enumerate invalid wire histories.
    tables = []
    for j, ((_, args), block) in enumerate(zip(circuit.gates, blocks)):
        unique_args = tuple(dict.fromkeys(args))
        table = {}
        for values in product((0, 1), repeat=len(unique_args)):
            x = sum(v << i for i, v in zip(unique_args, values))
            local = []
            for z in (0, 1):
                state = x | (z << (circuit.inputs+j))
                local.append(sum(sign(state | (lam << (wires+j)), block) for lam in (0, 1)))
            assert sorted(local) == [0, 2]
            table[values] = local.index(2)
        tables.append((unique_args, table))
    total = 0
    for inputs in product((0, 1), repeat=circuit.inputs):
        values = list(inputs)
        for args, table in tables:
            values.append(table[tuple(values[i] for i in args)])
        assert values[output] == circuit.evaluate(inputs, output)
        total += sign(values[output] << output, terminal)
    signed = negative_factor * (1 << len(blocks)) * total
    if exhaustive:
        assert signed == sum(sign(x, columns) for x in range(1 << rows))
    return signed


def two_bit_function(truth):
    circuit = Circuit(2)
    zero = circuit.gate("XOR", 0, 0)
    result = circuit.gate("NOT", zero) if truth & 1 else zero
    a, b, c, d = [(truth >> j) & 1 for j in range(4)]
    terms = [(a ^ b, 0), (a ^ c, 1)]
    if a ^ b ^ c ^ d:
        terms.append((1, circuit.gate("AND", 0, 1)))
    for present, wire in terms:
        if present:
            result = circuit.gate("XOR", result, wire)
    return circuit, result


def main():
    check_monomials()
    small = []
    for op, args in (("AND", (0, 1)), ("XOR", (0, 1)), ("NOT", (0,)), ("COPY", (0,)),
                     ("AND", (0, 0)), ("XOR", (0, 0))):
        source = Circuit(2)
        small.append((source, source.gate(op, *args)))
    for op in ("AND", "XOR"):
        source = Circuit(2)
        node = source.gate(op, 0, 1)
        output = source.gate("COPY", source.gate("NOT", node))
        small.append((source, output))
    for source, output in small:
        circuit, output = bounded_fanout(source, output)
        gap = sum(2*circuit.evaluate(x, output)-1 for x in product((0, 1), repeat=2))
        assert checked_sum(circuit, output, True) == (1 << (len(circuit.gates)+1)) * gap
    ties = 0
    for truth in range(16):
        source, output = two_bit_function(truth)
        assert all(source.evaluate((x & 1, x >> 1), output) == (truth >> x) & 1 for x in range(4))
        gap = 2*bin(truth).count("1") - 4
        padded, output = pad_strict(source, output)
        circuit, output = bounded_fanout(padded, output)
        signed = checked_sum(circuit, output, False)
        assert signed == (1 << (len(circuit.gates)+1)) * (4*gap-2)
        assert (signed > 0) == (gap > 0) and signed != 0
        if gap == 0:
            assert signed < 0
            ties += 1
    print(f"Passed 14 local sign assignments, {len(small)} exhaustive codeword sums, and all 16 "
          f"two-bit strict-majority tables, including {ties} strictly negative ties.")


if __name__ == "__main__":
    main()
