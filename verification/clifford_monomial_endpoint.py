"""Exact Clifford–monomial–Clifford endpoint selector and independent small checks.

Gate tuples use (name, wire indices), with tag=0, free target=1, and work at 2+.
The splitter is given C1,M,C2 in temporal order. Time/memory depend polynomially
on source length and qubit count. The small dense comparison runs only in tests.
"""

from dataclasses import dataclass
from random import Random


def inverse(word):
    names = {"s": "sd", "sd": "s", "t": "td", "td": "t"}
    return [(names.get(op, op), *args) for op, *args in reversed(word)]


def parity(x):
    return bin(x).count("1") % 2


def multiply(a, b):
    """Product of Paulis i^k X^u Z^v."""
    u, v, k = a
    x, z, l = b
    return u ^ x, v ^ z, (k + l + 2*parity(v & x)) % 4


def conjugate(row, gate):
    op, a, *extra = gate
    x, z, k = row
    A = 1 << a
    if op == "x":
        k += 2 * bool(z & A)
    elif op == "z":
        k += 2 * bool(x & A)
    elif op in ("s", "sd"):
        if x & A:
            z ^= A
            k += 1 if op == "s" else -1
    elif op == "h":
        if x & z & A:
            k += 2
        if (x ^ z) & A:
            x ^= A
            z ^= A
    elif op == "cx":
        B = 1 << extra[0]
        if x & A:
            x ^= B
        if z & B:
            z ^= A
    else:
        raise ValueError(f"unknown Clifford gate {op}")
    return x, z, k % 4


@dataclass
class Support:
    base: int
    rows: dict

    def relative_phase(self, point):
        """Return k with amplitude(point)=i^k amplitude(base), or None."""
        difference = point ^ self.base
        acc = (0, 0, 0)
        while difference:
            row = self.rows.get(difference.bit_length() - 1)
            if row is None:
                return None
            acc = multiply(acc, row)
            difference ^= row[0]
        return (acc[2] + 2*parity(acc[1] & self.base)) % 4

    def labels(self):
        points = [self.base]
        for row in self.rows.values():
            points.extend([point ^ row[0] for point in points])
        return points


def stabilizer_column(n, word, address):
    generators = [(0, 1 << j, 2*((address >> j) & 1)) for j in range(n)]
    for gate in word:
        generators = [conjugate(row, gate) for row in generators]
    translations, constraints = {}, {}
    for row in generators:
        while row[0]:
            j = row[0].bit_length() - 1
            if j not in translations:
                translations[j] = row
                break
            row = multiply(row, translations[j])
        else:
            _, v, k = row
            assert not k % 2
            rhs = k // 2
            while v:
                j = v.bit_length() - 1
                if j not in constraints:
                    constraints[j] = (v, rhs)
                    break
                u, b = constraints[j]
                v, rhs = v ^ u, rhs ^ b
    base = 0
    for j, (v, rhs) in sorted(constraints.items()):
        if parity(base & v) != rhs:
            base |= 1 << j
    return Support(base, translations)


def monomial_image(word, address):
    phase = 0
    phases = {"t": 1, "td": -1, "s": 2, "sd": -2, "z": 4}
    for op, *w in word:
        if op in phases:
            if address & (1 << w[0]):
                phase += phases[op]
        elif op in ("x", "cx", "ccx"):
            if all(address & (1 << j) for j in w[:-1]):
                address ^= 1 << w[-1]
        else:
            raise ValueError(f"unknown monomial gate {op}")
    return address, phase % 8


def positive_surd(a, b):
    """Compare a+b*sqrt(2) with zero using integers."""
    if not a:
        return b > 0
    if not b:
        return a > 0
    if (a > 0) == (b > 0):
        return a > 0
    return a*a > 2*b*b if a > 0 else 2*b*b > a*a


def validate_word(n, word, arities):
    for gate in word:
        if not gate or len(gate)-1 != arities.get(gate[0], -1):
            raise ValueError(f"unsupported gate or incorrect arity: {gate}")
        wires = gate[1:]
        if len(set(wires)) != len(wires) or any(not 0 <= wire < n for wire in wires):
            raise ValueError(f"invalid operands: {gate}")


def select_endpoint(n, first, core, last):
    """Return 0 for I, 1 for the tag permutation, on the 1/4 promise."""
    if n < 2:
        raise ValueError("the center uses two distinguished wires")
    clifford = {"x": 1, "z": 1, "s": 1, "sd": 1, "h": 1, "cx": 2}
    monomial = {"x": 1, "s": 1, "sd": 1, "t": 1, "td": 1, "z": 1, "cx": 2, "ccx": 3}
    validate_word(n, first, clifford)
    validate_word(n, core, monomial)
    validate_word(n, last, clifford)
    inverse_last = inverse(last)
    K = stabilizer_column(n, inverse(first) + inverse_last, 0)
    if K.rows:
        return 1
    left = stabilizer_column(n, inverse_last, 1)
    if len(left.rows) > 3:
        return 0
    right = stabilizer_column(n, first, 0)
    undo_core = inverse(core)
    phases = []
    for y in left.labels():
        x, inverse_phase = monomial_image(undo_core, y)
        right_phase = right.relative_phase(x)
        if right_phase is not None:
            phases.append((2*(right_phase - left.relative_phase(y)) - inverse_phase) % 8)
    # Twice |sum omega^e|^2; the imaginary terms cancel between ordered pairs.
    twice_cos = ((2, 0), (0, 1), (0, 0), (0, -1),
                 (-2, 0), (0, -1), (0, 0), (0, 1))
    a = b = 0
    for e in phases:
        for f in phases:
            u, v = twice_cos[(e-f) % 8]
            a += u
            b += v
    denominator = 1 << (len(left.rows) + len(right.rows))
    return int(positive_surd(4*a - 2*denominator, 4*b))


def exact_output(n, first, core, last, basis_input, wire):
    """Determine an exactly deterministic output bit on one basis input."""
    if not 0 <= wire < n or not 0 <= basis_input < (1 << n):
        raise ValueError("invalid input address or output bit")
    state = stabilizer_column(n, first, basis_input)
    y, phase = monomial_image(core, state.base)
    row = (0, 1 << wire, 0)
    for gate in inverse(last):
        row = conjugate(row, gate)
    u, v, k = row
    x, backward_phase = monomial_image(inverse(core), y ^ u)
    relative = state.relative_phase(x)
    if relative is None:
        raise ValueError("output bit is not deterministic")
    delta = 2*relative - backward_phase - phase
    result_phase = (2*k + 4*parity(v & y) - delta) % 8
    if result_phase not in (0, 4):
        raise ValueError("output bit is not deterministic")
    return result_phase // 4


def select_gate_word(n, word):
    """Find the literal split in a gate list; reject gates outside the fragment."""
    block = [i for i, gate in enumerate(word) if gate and gate[0] in ("t", "td", "ccx")]
    if not block:
        return select_endpoint(n, word, [], [])
    left, right = block[0], block[-1] + 1
    return select_endpoint(n, word[:left], word[left:right], word[right:])


# Independent checks below use full columns over Z[omega]/sqrt(2)^h.

def rotated(coefficient, exponent):
    values = [0]*4
    for i, value in enumerate(coefficient):
        j = (i + exponent) % 8
        values[j % 4] += value if j < 4 else -value
    return tuple(values)


def full_column(n, word, address):
    zero = (0, 0, 0, 0)
    values = [zero] * (1 << n)
    values[address] = (1, 0, 0, 0)
    h = 0
    for gate in word:
        op, *w = gate
        mask = 1 << w[0]
        if op == "h":
            for x in range(1 << n):
                if x & mask:
                    continue
                lo, hi = values[x], values[x | mask]
                values[x] = tuple(u + v for u, v in zip(lo, hi))
                values[x | mask] = tuple(u - v for u, v in zip(lo, hi))
            h += 1
        elif op in ("x", "cx", "ccx"):
            for x in range(1 << n):
                dest = 1 << w[-1]
                if not x & dest and all(x & (1 << wire) for wire in w[:-1]):
                    values[x], values[x | dest] = values[x | dest], values[x]
        else:
            exponent = {"s": 2, "sd": -2, "t": 1, "td": -1, "z": 4}[op]
            for x in range(1 << n):
                if x & mask:
                    values[x] = rotated(values[x], exponent)
    return values, h


def multix(controls, target, borrowed):
    """An all-address borrowed-wire realization of a multiple-control X."""
    if len(controls) <= 2:
        return [(("x", "cx", "ccx")[len(controls)], *controls, target)]
    k = (len(controls) + 1)//2
    a, b = controls[:k], controls[k:]
    toggle = multix(a, borrowed, b[0])
    use = multix(b+[borrowed], target, a[0])
    return (toggle + use)*2


def center(n, tag_h):
    work = list(range(2, n))
    flip = [("x", j) for j in work]
    if not tag_h:
        body = multix(work, 0, 1)
    else:
        # CZ between the dirty wire and tag, before and after the dirty XOR,
        # produces the required conditional sign and restores the dirty bit.
        cz = [("s", 0), ("s", 1), ("cx", 0, 1), ("sd", 1), ("cx", 0, 1)]
        toggle = multix(work, 1, 0)
        body = toggle + cz + toggle + cz
    return flip + body + flip


def random_clifford(n, rng, allow_h):
    gates = []
    for _ in range(2*n+3):
        a, b = rng.sample(range(n), 2)
        ops = [("cx", a, b), ("x", a), ("s", b)]
        if allow_h:
            ops.append(("h", a))
        gates.append(rng.choice(ops))
    return gates


def small_hierarchy_checks():
    for n in range(2, 5):
        dimension = 1 << n

        def center_label(x):
            return x ^ (1 if x < 4 else 0)

        for j in range(n):
            # Conjugating X_j gives a basis permutation affine over F_2.
            action = [center_label(center_label(x) ^ (1 << j)) for x in range(dimension)]
            shifts = [action[1 << k] ^ action[0] for k in range(n)]
            for x in range(dimension):
                y = action[0]
                for k, shift in enumerate(shifts):
                    if x & (1 << k):
                        y ^= shift
                assert action[x] == y
            # Conjugating Z_j gives a diagonal quadratic Boolean sign.
            anf = [(center_label(x) >> j) & 1 for x in range(dimension)]
            for k in range(n):
                for x in range(dimension):
                    if x & (1 << k):
                        anf[x] ^= anf[x ^ (1 << k)]
            assert all(not coefficient or bin(x).count("1") <= 2
                       for x, coefficient in enumerate(anf))


def check(cases=48):
    small_hierarchy_checks()
    rng = Random(70923)
    for i in range(cases):
        n = 2 + i % 4
        wanted = (i // 4) % 2
        tag_h = (i // 8) % 2
        B = random_clifford(n, rng, False)
        L = random_clifford(n, rng, False)
        if wanted:
            last = B + ([("h", 0)] if tag_h else []) + [("h", 1)]
            J = B + center(n, tag_h) + inverse(B)
        else:
            last = random_clifford(n, rng, True)
            J = []
        first = inverse(last) + inverse(L)
        tcurve = [("t", 0), ("cx", 1, 0), ("td", 0), ("cx", 1, 0)]
        core = tcurve + inverse(tcurve) + L + J
        assert select_endpoint(n, first, core, last) == wanted
        assert select_gate_word(n, first + core + last) == wanted
        for x in range(1 << n):
            out, h = full_column(n, first + core + last, x)
            assert h % 2 == 0
            dest = x ^ (1 if wanted and x < 4 else 0)
            for j in range(n):
                assert exact_output(n, first, core, last, x, j) == (dest >> j) & 1
            assert out[dest] == (1 << (h//2), 0, 0, 0)
            assert all(not any(v) for j, v in enumerate(out) if j != dest)
        # Directly verify affine support and all relative phases on a fresh state.
        word = random_clifford(n, rng, True)
        st = stabilizer_column(n, word, x)
        values, _ = full_column(n, word, x)
        for j, v in enumerate(values):
            phase = st.relative_phase(j)
            if phase is None:
                assert not any(v)
            else:
                assert v == rotated(values[st.base], 2*phase)
    # A promised three-wire instance with nonmonomial K. The center here
    # is a negative-control CNOT, so it fits in the Clifford frame itself.
    pi3 = [("x", 2), ("cx", 2, 0), ("x", 2)]
    first = pi3 + [("h", 2)]
    last = [("h", 2)]
    assert stabilizer_column(3, inverse(first) + inverse(last), 0).rows
    assert select_endpoint(3, first, [], last) == 1

    # Compare the sparse transition-amplitude threshold even off promise
    # against the direct matrix entry, including genuine eighth-root sums.
    for _ in range(96):
        n = 3
        last = random_clifford(n, rng, True)
        first = inverse(last) + inverse(random_clifford(n, rng, False))
        core = []
        for _ in range(12):
            a, b, c = rng.sample(range(n), 3)
            core.append(rng.choice([("ccx", a, b, c), ("t", a), ("td", a), ("x", b)]))
        values, h = full_column(n, first + core + last, 0)
        a, b, c, d = values[1]
        const = 4*(a*a + b*b + c*c + d*d) - (1 << h)
        radical = 4*(a*(b-d) + c*(b+d))
        assert select_endpoint(n, first, core, last) == int(positive_surd(const, radical))
    # Exercise the large-support cutoff and an actual large borrowed-wire core.
    spread = [("h", i) for i in range(128)]
    assert select_endpoint(128, inverse(spread), [], spread) == 0
    assert select_endpoint(128, [], center(128, False), []) == 1
    print(f"{cases} full-matrix endpoint checks, one diffuse-frame endpoint, "
          "96 exact transition checks, 18 hierarchy checks and two 128-wire calls passed.")


if __name__ == "__main__":
    check()
