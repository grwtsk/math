"""Exact checks of the real Clifford/CCZ amplitude reduction to a doubly even code."""

from collections import Counter
from itertools import combinations

from simon_polynomial_periods import basis, linear_combination, parity


def direct(n, gates, source):
    """Dense simulation of the source circuit; amplitudes have denominator sqrt(2)^h."""
    amplitudes = [0] * (1 << n)
    amplitudes[source] = 1
    hadamards = 0
    for name, *wires in gates:
        bits = [1 << i for i in wires]
        if name == "H":
            bit = bits[0]
            for i in range(len(amplitudes)):
                if not i & bit:
                    a, b = amplitudes[i], amplitudes[i | bit]
                    amplitudes[i], amplitudes[i | bit] = a+b, a-b
            hadamards += 1
        elif name in ("X", "CX"):
            target = bits[-1]
            for i in range(len(amplitudes)):
                if not i & target and (name == "X" or i & bits[0]):
                    amplitudes[i], amplitudes[i | target] = amplitudes[i | target], amplitudes[i]
        elif name in ("Z", "CZ", "CCZ"):
            mask = sum(bits)
            for i in range(len(amplitudes)):
                if i & mask == mask:
                    amplitudes[i] = -amplitudes[i]
        else:
            raise ValueError(name)
    assert sum(a*a for a in amplitudes) == 1 << hadamards
    return amplitudes, hadamards


def clifford_records(n, gates, source):
    """Replace each CCZ by three fresh CNOT targets, then propagate a sparse state vector."""
    expanded = []
    records = 0
    for name, *wires in gates:
        if name == "CCZ":
            for wire in wires:
                expanded.append(("CX", wire, n + records))
                records += 1
        else:
            expanded.append((name, *wires))
    state = {source: 1}
    hadamards = 0
    for name, *wires in expanded:
        next_state = Counter()
        last = 1 << wires[-1]
        if name == "H":
            hadamards += 1
        for x, amplitude in state.items():
            if name == "H":
                next_state[x & ~last] += amplitude
                next_state[x | last] += -amplitude if x & last else amplitude
            elif name == "X" or name == "CX":
                flip = name == "X" or ((x >> wires[0]) & 1)
                next_state[x ^ last if flip else x] += amplitude
            elif name in ("Z", "CZ"):
                flip = all((x >> i) & 1 for i in wires)
                next_state[x] += -amplitude if flip else amplitude
            else:
                raise ValueError(name)
        state = {x: a for x, a in next_state.items() if a}
    assert sum(a*a for a in state.values()) == 1 << hadamards
    return state, records


def quadratic(table, d):
    """Interpolate the Boolean degree-at-most-two polynomial and check every point."""
    c = table[0]
    linear = sum((table[1 << i] ^ c) << i for i in range(d))
    pairs = []
    for i, j in combinations(range(d), 2):
        e, f = 1 << i, 1 << j
        if table[e | f] ^ table[e] ^ table[f] ^ c:
            pairs.append((i, j))
    for y, result in enumerate(table):
        cross = sum(((y >> i) & 1) * ((y >> j) & 1) for i, j in pairs)
        assert result == c ^ parity(linear & y) ^ (cross % 2)
    return c, linear, pairs


def word(y, columns):
    return sum(parity(y & form) << k for k, form in enumerate(columns))


def code_sum(signs, triples, d):
    """Return the signed sum on all 2^d parameters and the code dimensions."""
    columns = []
    for a, b, c in triples:
        columns.extend((a, b, c, a ^ b, a ^ c, b ^ c, a ^ b ^ c))
    cubic_weights = [bin(word(y, columns)).count("1") for y in range(1 << d)]
    assert all(k % 4 == 0 for k in cubic_weights)
    remainder = [bit ^ ((k // 4) % 2) for bit, k in zip(signs, cubic_weights)]
    blocks = 0
    while True:
        constant, linear, pairs = quadratic(remainder, d)
        if not pairs:
            break
        i, j = pairs[0]
        rows = [0] * d
        for u, v in pairs:
            rows[u] ^= 1 << v
            rows[v] ^= 1 << u
        a, b = rows[i], rows[j]
        columns.extend((a, a, b, b, a ^ b, a ^ b))
        # The block contributes OR(a,b); its quadratic part removes the pivot rows.
        remainder = [v ^ (parity(y & a) | parity(y & b)) for y, v in enumerate(remainder)]
        blocks += 1
        assert blocks <= d // 2
    if linear:
        columns.extend([linear] * 4)
    assert len(columns) <= 7 * len(triples) + 3*d + 4
    words = Counter(word(y, columns) for y in range(1 << d))
    rank = len(basis(columns))
    multiplicity = 1 << (d-rank)
    assert len(words) == 1 << rank and set(words.values()) == {multiplicity}
    weights = {w: bin(w).count("1") for w in words}
    assert all(k % 4 == 0 for k in weights.values())
    for y, bit in enumerate(signs):
        assert bit == constant ^ ((weights[word(y, columns)] // 4) % 2)
    signed = (-1)**constant * multiplicity * sum((-1)**(k//4) for k in weights.values())
    assert signed == sum((-1)**v for v in signs)
    return signed, rank, blocks


def check_circuit(n, gates, source, counts):
    amplitudes, h = direct(n, gates, source)
    state, records = clifford_records(n, gates, source)
    support_size = len(state)
    assert support_size & (support_size - 1) == 0
    assert all(a*a*support_size == 1 << h for a in state.values())
    for target, actual in enumerate(amplitudes):
        selected = {x >> n: a for x, a in state.items() if x % (1 << n) == target}
        if not selected:
            assert actual == 0
            counts["empty"] += 1
            continue
        magnitude = abs(next(iter(selected.values())))
        assert all(abs(a) == magnitude for a in selected.values())
        origin = min(selected)
        axes = basis([v ^ origin for v in selected])
        d = len(axes)
        labels = [origin ^ linear_combination(y, axes) for y in range(1 << d)]
        assert set(labels) == set(selected)
        phase = [int(selected[v] < 0) for v in labels]
        quadratic(phase, d)
        triples = []
        for j in range(0, records, 3):
            forms = []
            for k in range(j, j+3):
                mask = sum(((v >> k) & 1) << i for i, v in enumerate(axes))
                forms.append(mask)
                assert all(((v >> k) & 1) == (((origin >> k) & 1) ^ parity(mask & y))
                           for y, v in enumerate(labels))
            triples.append(forms)
            for y, v in enumerate(labels):
                phase[y] ^= int((v >> j) & 7 == 7)
        signed, rank, blocks = code_sum(phase, triples, d)
        assert rank == d  # The seven selectors include every individual record coordinate.
        assert actual == magnitude * signed
        assert actual*actual*support_size == signed*signed*(1 << h)
        counts["slices"] += 1
        counts["cancelled"] += int(signed == 0)
        counts["negative"] += int(signed < 0)
        counts["positive"] += int(signed > 0)
        counts["max_pairs"] = max(counts["max_pairs"], blocks)
    return amplitudes, h


def main():
    counts = Counter()
    h3 = [("H", i) for i in range(3)]
    h4 = h3 + [("H", 3)]
    ccz = ("CCZ", 0, 1, 2)
    circuits = [
        (3, [ccz], 0),
        (3, [ccz], 7),
        (3, [("H", 1), ("Z", 0), ("CZ", 1, 2), ("CX", 0, 2)], 1),
        (3, h3 + [ccz, ("CX", 0, 2), ("H", 0), ("X", 1), ccz] + h3, 3),
        (4, h4 + [ccz, ("CCZ", 1, 2, 3), ("CZ", 0, 1)] + h4, 0),
    ]
    for n, gates, source in circuits:
        check_circuit(n, gates, source, counts)
    # These two U† Z U expectations are exactly +1/2 and -1/2.
    for flip in (False, True):
        u = h3 + [ccz, ("H", 0)] + ([("X", 0)] if flip else [])
        amplitudes, h = check_circuit(3, u + [("Z", 0)] + u[::-1], 0, counts)
        assert h % 2 == 0
        assert amplitudes[0] * 2 == (-1 if flip else 1) * (1 << (h//2))
    # Three parameters but one active linear form: each codeword occurs four times.
    assert code_sum([parity(y & 1) for y in range(8)], [], 3) == (0, 1, 0)
    assert code_sum([1] * 8, [], 3) == (-8, 0, 0)
    assert all(counts[k] > 0 for k in ("empty", "cancelled", "negative", "positive"))
    assert counts["max_pairs"] == 2
    print(f"Passed 7 exact circuits: {counts['slices']} affine output slices, "
          f"{counts['empty']} empty slices, {counts['cancelled']} cancellations, "
          "two signed half-amplitude echoes and two multiplicity checks.")


if __name__ == "__main__":
    main()
