"""Deterministic selector on promised words with outer single-qubit H layers.

The width is explicit, the last wire is the tag, and every other bit starts at
zero for the selected transition. Pi flips the tag at work zero, independently
of one spare answer bit. None denotes an exhausted user-supplied sparse cap.
"""

import argparse
import cmath
import json
import math
import random
import sys

from two_point_reflection import gate_permutation, mcx, zero_reflection


ZERO = (0, 0, 0, 0)
ONE = (1, 0, 0, 0)
ARITY = {"H": 1, "X": 1, "S": 1, "Sdg": 1, "T": 1, "Tdg": 1,
         "CNOT": 2, "CCX": 3}
PHASE = {"T": 1, "Tdg": -1, "S": 2, "Sdg": -2}


def weight(mask):
    return bin(mask).count("1")


def add_to(values, key, coefficients, sign=1):
    old = values.get(key, ZERO)
    new = tuple(x + sign * y for x, y in zip(old, coefficients))
    if new == ZERO:
        values.pop(key, None)
    else:
        values[key] = new


def rotate_phase(coefficients, exponent):
    rotated = [0] * 4
    for i, value in enumerate(coefficients):
        power = (i + exponent) % 8
        rotated[power % 4] = value if power < 4 else -value
    return tuple(rotated)


def apply_gate(state, gate, *, adjoint=False):
    op, *wires = gate
    mask = 1 << wires[0]
    if op in PHASE:
        exponent = -PHASE[op] if adjoint else PHASE[op]
        return {label: rotate_phase(value, exponent) if label & mask else value
                for label, value in state.items()}
    if op != "H":
        return {gate_permutation(gate, label): value for label, value in state.items()}
    result = {}
    for label, value in state.items():
        low = label & ~mask
        add_to(result, low, value)
        add_to(result, low | mask, value, -1 if label & mask else 1)
    return result


def nonnegative(a, b):
    """Exact sign of a+b*sqrt(2), including opposite signs."""
    if b == 0 or a == 0:
        return a + b >= 0
    if (a > 0) == (b > 0):
        return a > 0
    return a * a >= 2 * b * b if a > 0 else 2 * b * b >= a * a


def norm_at_least_half(vector, denominator_bits):
    a, b, c, d = vector
    rational = a*a + b*b + c*c + d*d
    radical = a*(b-d) + c*(b+d)
    return nonnegative(2*rational - (1 << denominator_bits), 2*radical)


def hadamard_column(mask, label):
    """Sparse integer numerator of H_mask |label>, denominator sqrt(2)^popcount."""
    state = {label: ONE}
    while mask:
        bit = mask & -mask
        state = apply_gate(state, ("H", bit.bit_length()-1))
        mask ^= bit
    return state


def select_endpoint(width, gates, cap=None):
    """Zero means I, one means Pi. Correctness assumes the endpoint/rank promise."""
    if width < 2:
        raise ValueError("expected a register with tag and spare bits")
    for gate in gates:
        op, *wires = gate
        if (op not in ARITY or len(wires) != ARITY[op] or len(set(wires)) != len(wires)
                or any(w < 0 or w >= width for w in wires)):
            raise ValueError("invalid gate")
    if cap is None:
        cap = (len(gates) + width + 1)**2
    if cap < 1:
        raise ValueError("expected a positive cap")
    start, stop = 0, len(gates)
    left_mask = right_mask = 0
    while start < stop and gates[start][0] == "H":
        left_mask ^= 1 << gates[start][1]
        start += 1
    while stop > start and gates[stop-1][0] == "H":
        stop -= 1
        right_mask ^= 1 << gates[stop][1]
    middle = gates[start:stop]
    middle_h = sum(gate[0] == "H" for gate in middle)
    middle_width = 1 << min(middle_h, width)
    difference_width = 1 << weight(left_mask ^ right_mask)
    if 15 * difference_width > 16 * middle_width:
        return 1, "input frame", 0
    tag = 1 << (width-1)
    minus_width = 1 << (weight(right_mask & ~tag) + int(not (right_mask & tag)))
    defect_rows = 2 * (middle_width + difference_width)
    if 63 * minus_width > 64 * defect_rows:
        return 0, "reference support", 0

    if (1 << weight(right_mask)) > cap:
        return None, "sparse cap", 0
    state = hadamard_column(right_mask, tag)
    peak = len(state)
    for gate in reversed(middle):
        state = apply_gate(state, gate, adjoint=True)
        peak = max(peak, len(state))
        if len(state) > cap:
            return None, "sparse cap", peak
    total = [0] * 4
    for label, value in state.items():
        if not (label & ~left_mask):
            for i, coefficient in enumerate(value):
                total[i] += coefficient
    denominator_bits = weight(left_mask) + middle_h + weight(right_mask)
    return int(norm_at_least_half(total, denominator_bits)), "transition", peak


def exact_pi(width):
    target, tag = width - 2, width - 1
    work = tuple(range(target))
    invert = [("X", i) for i in work]
    return invert + mcx(work, tag, target) + invert


def invert(gates):
    adj = {"T": "Tdg", "Tdg": "T", "S": "Sdg", "Sdg": "S"}
    return [(adj.get(op, op), *wires) for op, *wires in reversed(gates)]


def near_word(width, yes):
    """An amplified fair-bit preparation inside the two-point reflection source."""
    if width < 11:
        raise ValueError("the preparation needs eight fair bits")
    answer, target, tag = 8, width-2, width-1
    # For width 11, target is bit 9. The borrowed bit is restored on every input.
    prepare = [("H", j) for j in range(8)] + mcx(tuple(range(8)), answer, target)
    if yes:
        prepare.append(("X", answer))
    conditioned_copy = [("X", tag), ("CCX", tag, answer, target), ("X", tag)]
    change = [("X", tag), ("H", tag)]
    a0 = zero_reflection(list(range(width-1)), tag) + [("H", tag), ("X", tag), ("H", tag)]
    kword = prepare + conditioned_copy + invert(prepare)
    return invert(change) + a0 + kword + a0 + invert(kword) + change


def dense_transition(width, gates):
    """Independent small-state check of a source transition with complex gates."""
    state = [0j] * (1 << width)
    state[0] = 1
    for gate in gates:
        op, *wires = gate
        mask = 1 << wires[0]
        if op == "H":
            for lo in range(len(state)):
                if not lo & mask:
                    a, b = state[lo], state[lo | mask]
                    state[lo] = (a+b) / math.sqrt(2)
                    state[lo | mask] = (a-b) / math.sqrt(2)
        elif op in PHASE:
            phase = cmath.exp(1j * math.pi * PHASE[op] / 4)
            for j in range(len(state)):
                if j & mask:
                    state[j] *= phase
        else:
            controls = sum(1 << wire for wire in wires[:-1])
            target = 1 << wires[-1]
            for j in range(len(state)):
                if j & controls == controls and not j & target:
                    state[j], state[j | target] = state[j | target], state[j]
    return abs(state[1 << (width-1)]) ** 2


def check_transition_arithmetic():
    rng = random.Random(718)
    seen = [0, 0]
    for _ in range(200):
        n = rng.randrange(3, 6)
        gates = [("X", n-1)] if rng.randrange(2) else []
        for _ in range(rng.randrange(2, 20)):
            op = rng.choice(tuple(ARITY))
            gates.append((op, *rng.sample(range(n), ARITY[op])))
        prob = dense_transition(n, gates)
        label, route, _ = select_endpoint(n, gates)
        if route == "transition" and abs(prob - 0.5) > 1e-8:
            assert label == (prob > 0.5)
            seen[label] += 1
    assert min(seen) >= 5
    print(f"{sum(seen)} unpromised transition arithmetic checks away from ties")


def validate():
    check_transition_arithmetic()
    tested = 0
    for width in (5, 8, 20, 48):
        pi = exact_pi(width)
        for yes, gates in [(False, pi + pi), (True, pi)]:
            label, _, _ = select_endpoint(width, gates)
            assert label == yes
            tested += 1
        h = [("H", i) for i in range(width)]
        label, why, _ = select_endpoint(width, h + [("T", 0), ("Tdg", 0)] + h)
        assert label == 0 and why == "reference support"
        tested += 1
    # Test sparse contraction across an actual internal H, controlled phase,
    # and adjoints. The preparation of the endpoints is reversible on all wires.
    for width in (5, 9):
        inner = [("S", 1), ("H", 0), ("CCX", 1, 2, 0), ("T", 2), ("CNOT", 0, 1)]
        for yes in (False, True):
            gates = inner + invert(inner) + (exact_pi(width) if yes else [])
            assert select_endpoint(width, gates)[0] == yes
            tested += 1
    for width in (11, 15, 24):
        for yes in (False, True):
            gates = near_word(width, yes)
            label, why, peak = select_endpoint(width, gates, cap=8192)
            assert label == yes and why == "transition"
            print(f"width={width} near-{'Pi' if yes else 'I'} gates={len(gates)} peak={peak}")
            tested += 1
    assert select_endpoint(11, near_word(11, True), cap=1)[0] is None
    return tested


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--width", type=int, help="read a promised gate word from stdin at this width")
    parser.add_argument("--cap", type=int, help="explicit sparse-state budget")
    args = parser.parse_args()
    if args.width is None:
        if args.cap is not None:
            parser.error("--cap requires --width")
        print(f"{validate()} promised gate-source decisions passed")
        return
    try:
        word = []
        for number, line in enumerate(sys.stdin, 1):
            fields = line.partition("#")[0].split()
            if fields:
                try:
                    word.append((fields[0], *map(int, fields[1:])))
                except ValueError as error:
                    raise ValueError(f"invalid operand on line {number}") from error
        decision, method, peak = select_endpoint(args.width, word, args.cap)
    except ValueError as error:
        parser.error(str(error))
    print(json.dumps({"endpoint": {0: "identity", 1: "permutation", None: None}[decision],
                      "method": method, "peak_states": peak}))


if __name__ == "__main__":
    main()
