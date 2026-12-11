"""Compile exact real Clifford/CCZ amplitudes to doubly even binary codes.

An affine binary form uses bit zero for its constant and bits 1,2,... for
variable labels. A phase polynomial is a set of squarefree monomial masks;
the empty monomial (mask 0) is one. Only the verification driver enumerates.
"""

from itertools import combinations
from random import Random

from echo_character_elimination import bits, toggle
from doubly_even_echo import direct, word


GATE_ARITY = {"H": 1, "X": 1, "Z": 1, "CX": 2, "CZ": 2, "CCZ": 3}


def affine_terms(form):
    terms = set(bits(form & ~1))
    if form & 1:
        terms.add(0)
    return terms


def multiply(left, right):
    terms = set()
    for a in left:
        for b in right:
            toggle(terms, a | b)
    return terms


def product_phase(*forms):
    result = {0}
    for form in forms:
        result = multiply(result, affine_terms(form))
    return result


def solve(equations):
    """Express pivot bits in lower free variables, or return None on contradiction."""
    rows = {}
    for form in equations:
        while form > 1:
            pivot = 1 << (form.bit_length()-1)
            if pivot not in rows:
                rows[pivot] = form ^ pivot
                break
            form ^= pivot ^ rows[pivot]
        else:
            if form == 1:
                return None
    reduced = {}
    for pivot, form in sorted(rows.items()):
        reduced[pivot] = linear_substitution(form, reduced)
    return reduced


def linear_substitution(form, substitution):
    value = form & 1
    for bit in bits(form & ~1):
        value ^= substitution.get(bit, bit)
    return value


def phase_substitution(terms, substitution):
    result = set()
    for monomial in terms:
        factors = [substitution.get(bit, bit) for bit in bits(monomial)]
        result ^= product_phase(*factors)
    return result


def split_quadratic(phase, a, b):
    """Write the phase as ab+aL+bM+R, returning L, M and R."""
    left = right = 0
    rest = set()
    for monomial in phase:
        if monomial == (a | b):
            continue
        if monomial & a:
            left ^= (monomial ^ a) or 1
        elif monomial & b:
            right ^= (monomial ^ b) or 1
        else:
            rest.add(monomial)
    return left, right, rest


def record_slice(n, gates, source, target):
    count = sum(g[0] == "CCZ" for g in gates)
    port_bits = ((1 << (3*count + 1))-1) & ~1
    wires = [(source >> i) & 1 for i in range(n)]
    phase, equations = set(), []
    records = [1 << i for i in range(1, 3*count+1)]
    next_record = hadamards = 0
    for name, *args in gates:
        ports = [wires[i] for i in args]
        if name == "H":
            hadamards += 1
            new = 1 << (3*count + hadamards)
            phase ^= product_phase(ports[0], new)
            wires[args[0]] = new
        elif name == "X":
            wires[args[0]] ^= 1
        elif name == "CX":
            wires[args[1]] ^= ports[0]
        elif name in ("Z", "CZ"):
            phase ^= product_phase(*ports)
        elif name == "CCZ":
            for value in ports:
                equations.append(value ^ records[next_record])
                next_record += 1
        else:
            raise ValueError(name)
    equations.extend(wire ^ ((target >> j) & 1) for j, wire in enumerate(wires))
    substitution = solve(equations)
    if substitution is None:
        return None
    phase = phase_substitution(phase, substitution)
    records = [linear_substitution(x, substitution) for x in records]
    internal = sum(1 << (3*count+i) for i in range(1, hadamards+1)
                   if (1 << (3*count+i)) not in substitution)
    correction = 0
    while True:
        pair = next((m for m in phase if bin(m & internal).count("1") == 2), 0)
        if not pair:
            break
        a, b = bits(pair)
        left, right, phase = split_quadratic(phase, a, b)
        phase ^= product_phase(left, right)
        correction += 1
        internal ^= pair

    equations = []
    for b in bits(internal):
        coefficient = 0
        for m in phase:
            if m & b:
                coefficient ^= (m ^ b) or 1
        equations.append(coefficient)
    phase = {m for m in phase if not m & internal}
    correction += bin(internal).count("1")
    restrictions = solve(equations)
    if restrictions is None:
        return None
    phase = phase_substitution(phase, restrictions)
    records = [linear_substitution(x, restrictions) for x in records]

    free_ports = [b for b in bits(port_bits) if b not in substitution and b not in restrictions]
    rename = {b: 1 << (i+1) for i, b in enumerate(free_ports)}
    return (len(free_ports), hadamards - 2*correction,
            phase_substitution(phase, rename),
            [linear_substitution(x, rename) for x in records])


def compile_amplitude(n, gates, source=0, target=0):
    """Return (dimension, square-root denominator exponent, columns).

    For a nonempty record slice the amplitude is the signed code sum divided
    by sqrt(2)^exponent. None certifies an empty slice and amplitude zero.
    Columns use ordinary binary coordinate masks starting at bit zero.
    """
    if not isinstance(n, int) or n < 0:
        raise ValueError("Circuit width must be a nonnegative integer")
    if any(not isinstance(x, int) or x < 0 or x.bit_length() > n for x in (source, target)):
        raise ValueError("Basis states must fit the circuit width")
    gates = list(gates)
    for gate in gates:
        if not gate or gate[0] not in GATE_ARITY:
            raise ValueError(f"Unknown gate: {gate!r}")
        ports = gate[1:]
        if (len(ports) != GATE_ARITY[gate[0]]
                or any(not isinstance(i, int) or not 0 <= i < n for i in ports)
                or len(set(ports)) != len(ports)):
            raise ValueError(f"Invalid gate operands: {gate!r}")
    slice_data = record_slice(n, gates, source, target)
    if slice_data is None:
        return None
    dimension, exponent, phase, records = slice_data
    columns = []
    for j in range(0, len(records), 3):
        triple = records[j:j+3]
        a, b, c = (v & ~1 for v in triple)
        columns.extend((a, b, c, a ^ b, a ^ c, b ^ c, a ^ b ^ c))
        # OR on the linear parts contributes the same cubic leading form.
        phase ^= product_phase(*triple) ^ product_phase(a, b, c)
        for x in (a, b, c):
            phase ^= affine_terms(x)
        for x, y in combinations((a, b, c), 2):
            phase ^= product_phase(x, y)

    while True:
        pair = next((m for m in phase if bin(m).count("1") == 2), 0)
        if not pair:
            break
        a, b = bits(pair)
        left, right, rest = split_quadratic(phase, a, b)
        # ab+aL+bM = (a+M)(b+L)+LM. The affine parts of the
        # product and the lower terms of the OR block are linear.
        x, y = a ^ right, b ^ left
        u, v = x & ~1, y & ~1
        columns.extend((u, u, v, v, u ^ v, u ^ v))
        phase = rest ^ product_phase(left, right) ^ product_phase(x, y) ^ product_phase(u, v)
        phase ^= affine_terms(u) ^ affine_terms(v)
    linear = sum(m for m in phase if m)
    if linear:
        columns.extend([linear]*4)
    if 0 in phase:
        # The independent doubled two-dimensional simplex code has signed sum -2.
        a, b = 1 << (dimension+1), 1 << (dimension+2)
        columns.extend((a, a, b, b, a ^ b, a ^ b))
        dimension += 2
        exponent += 2
    return dimension, exponent, [v >> 1 for v in columns]


def signed_count(dimension, columns):
    weights = [bin(word(x, columns)).count("1") for x in range(1 << dimension)]
    assert all(w % 4 == 0 for w in weights)
    return 2 * sum(w % 8 == 0 for w in weights) - len(weights)


def main():
    rng = Random(403190)
    checked = 0
    for _ in range(160):
        n = rng.randrange(3, 6)
        gates = []
        for _ in range(rng.randrange(0, 27)):
            names = ("H", "H", "X", "Z", "CX", "CZ", "CCZ")
            name = rng.choice(names)
            arity = GATE_ARITY[name]
            gates.append((name, *rng.sample(range(n), arity)))
        source = rng.randrange(1 << n)
        numerator, h = direct(n, gates, source)
        for target in range(1 << n):
            result = compile_amplitude(n, gates, source, target)
            if result is None:
                assert numerator[target] == 0
            else:
                d, exponent, columns = result
                assert exponent >= 0 and exponent % 2 == h % 2
                assert len(columns) <= 16*sum(g[0] == "CCZ" for g in gates)+10
                signed = signed_count(d, columns)
                if exponent >= h:
                    assert numerator[target] << ((exponent-h)//2) == signed
                else:
                    assert numerator[target] == signed << ((h-exponent)//2)
            checked += 1

    # Hundreds of retained real-Clifford path variables on 96 wires, no dense
    # state vector. The middle H tensor gives equal weights to all 8 CCZ inputs.
    width = 96
    dense = [("CX", i, (i+1) % width) for i in range(width)]
    block = dense + [("H", i) for i in range(width)] + dense[::-1]
    unit = block + block[::-1]
    h3 = [("H", i) for i in range(3)]
    gates = unit + h3 + [("CCZ",0,1,2)] + h3 + unit
    d, exponent, columns = compile_amplitude(width, gates)
    signed = signed_count(d, columns)
    assert exponent % 2 == 0 and 4*signed == 3*(1 << (exponent//2))
    print(f"Verified {checked} exact amplitudes against dense simulation, "
          f"and a 96-wire circuit with one CCZ and exact amplitude 3/4 "
          f"using {len(columns)} output columns.")


if __name__ == "__main__":
    main()
