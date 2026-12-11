"""Exact Clifford+T amplitude checks using binary code cosets at an eighth root."""

from collections import Counter

from clifford_monomial_endpoint import full_column, rotated
from doubly_even_echo import quadratic
from simon_polynomial_periods import basis, linear_combination, parity


def rotate_i(pair, power):
    a, b = pair
    return ((a, b), (-b, a), (-a, -b), (b, -a))[power % 4]


def record_state(n, gates, source):
    """Sparse Gaussian-integer Clifford simulation after replacing T gates by copies."""
    records = []
    expanded = []
    for gate in gates:
        op, *wires = gate
        if op in ("t", "td"):
            expanded.append(("cx", wires[0], n+len(records)))
            records.append(1 if op == "t" else -1)
        else:
            expanded.append(gate)
    state = {source: (1, 0)}
    hadamards = 0
    for op, *wires in expanded:
        next_state = {}
        target = 1 << wires[-1]

        def accumulate(x, pair):
            a, b = next_state.get(x, (0, 0))
            next_state[x] = (a+pair[0], b+pair[1])

        if op == "h":
            hadamards += 1
        for x, pair in state.items():
            if op == "h":
                accumulate(x & ~target, pair)
                accumulate(x | target, rotate_i(pair, 2 if x & target else 0))
            elif op in ("x", "cx"):
                flip = op == "x" or x & (1 << wires[0])
                accumulate(x ^ target if flip else x, pair)
            elif op in ("s", "sd", "z"):
                exponent = {"s": 1, "sd": -1, "z": 2}[op] if x & target else 0
                accumulate(x, rotate_i(pair, exponent))
            else:
                raise ValueError(op)
        state = {x: pair for x, pair in next_state.items() if pair != (0, 0)}
    assert all((a*a+b*b)*len(state) == 1 << hadamards for a, b in state.values())
    return state, records, hadamards


def check_slice(selected, directions, expected, counts):
    origin = min(selected)
    axes = basis([record ^ origin for record in selected])
    d = len(axes)
    labels = [origin ^ linear_combination(y, axes) for y in range(1 << d)]
    assert set(labels) == set(selected)
    anchor = selected[origin]
    rotations = {rotate_i(anchor, k): k for k in range(4)}
    phase = [rotations[selected[label]] for label in labels]
    low = sum((phase[1 << i] % 2) << i for i in range(d))
    assert all((k % 2) == parity(y & low) for y, k in enumerate(phase))
    high = [k//2 for k in phase]
    columns = []
    phi = 0
    for j, direction in enumerate(directions):
        mask = sum(((v >> j) & 1) << i for i, v in enumerate(axes))
        offset = (origin >> j) & 1
        if direction == -1:
            offset ^= 1
            phi -= 1  # -(0 or 1) equals its complemented bit minus one.
        columns.append((mask, offset))
    if low:
        columns += [(low, 0)] * 2
    blocks = 0
    while True:
        constant, linear, pairs = quadratic(high, d)
        if not pairs:
            break
        i, j = pairs[0]
        rows = [0] * d
        for u, v in pairs:
            rows[u] ^= 1 << v
            rows[v] ^= 1 << u
        a, b = rows[i], rows[j]
        columns += [(a, 0), (b, 0), (a ^ b, 0)] * 2
        high = [v ^ (parity(y & a) | parity(y & b)) for y, v in enumerate(high)]
        blocks += 1
    phi += 4*constant
    if linear:
        columns += [(linear, 0)] * 4
    t = len(directions)
    assert blocks <= d//2 and len(columns) <= t + 6*(d//2) + 6 <= 4*t+6
    counts["max length"] = max(counts["max length"], len(columns))
    counts["phase correction"] += int(phi % 8 != 0)
    counts["quadratic"] += int(blocks > 0)
    counts["i phase"] += int(any(k % 2 for k in phase))
    counts["affine"] += int(any(offset for _, offset in columns))
    counts["nonreal anchor"] += int(anchor[1] != 0)
    words = set()
    for y, record in enumerate(labels):
        word = sum((parity(y & form) ^ offset) << j for j, (form, offset) in enumerate(columns))
        words.add(word)
        desired = 2*phase[y] + sum(v*((record >> j) & 1) for j, v in enumerate(directions))
        assert (phi + bin(word).count("1") - desired) % 8 == 0
    # Every record coordinate occurs as a column, so each coset word occurs once.
    assert len(words) == 1 << d
    result = [0]*4
    for word in words:
        term = rotated((anchor[0], 0, anchor[1], 0), phi + bin(word).count("1"))
        result = [a+b for a, b in zip(result, term)]
    assert tuple(result) == expected


def main():
    cases = [
        (1, [("h", 0), ("t", 0), ("h", 0)]),
        (1, [("h", 0), ("td", 0), ("h", 0)]),
        (1, [("h", 0), ("s", 0), ("h", 0), ("td", 0), ("h", 0)]),
        (2, [("x", 1), ("t", 0), ("sd", 1), ("t", 1), ("td", 0)]),
        (2, [("h", 0), ("h", 1), ("h", 1), ("cx", 0, 1), ("h", 1),
             ("s", 0), ("t", 1), ("td", 0), ("h", 0), ("h", 1)]),
        (2, [("h", 0), ("s", 0), ("t", 0), ("cx", 0, 1), ("h", 1),
             ("td", 1), ("x", 0), ("sd", 1), ("h", 0), ("t", 1)]),
    ]
    counts = Counter()
    for n, gates in cases:
        for source in range(1 << n):
            direct, h = full_column(n, gates, source)
            state, directions, record_h = record_state(n, gates, source)
            assert record_h == h
            for target, expected in enumerate(direct):
                selected = {x >> n: pair for x, pair in state.items() if x % (1 << n) == target}
                if selected:
                    check_slice(selected, directions, expected, counts)
                    counts["nonempty"] += 1
                else:
                    assert expected == (0, 0, 0, 0)
                    counts["empty"] += 1
    # At output zero these numerators are 1+ζ and 1+ζ^-1 over the common denominator 2.
    assert full_column(1, cases[0][1], 0) == ([(1, 1, 0, 0), (1, -1, 0, 0)], 2)
    assert full_column(1, cases[1][1], 0) == ([(1, 0, 0, -1), (1, 0, 0, 1)], 2)
    assert all(counts[k] for k in ("quadratic", "i phase", "affine", "nonreal anchor",
                                   "phase correction", "empty"))
    print(f"Passed {len(cases)} exact Clifford+T circuits, all {counts['nonempty']} nonempty "
          f"and {counts['empty']} empty basis transitions. Maximum code length {counts['max length']}; "
          f"all lengths ≤4t+6. Checked {counts['affine']} slices with nonzero coset offsets "
          f"and {counts['i phase']} with odd relative powers of i.")


if __name__ == "__main__":
    main()
