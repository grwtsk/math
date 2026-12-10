"""Exact finite checks of the borrowed-tag reflection and its tagged normal form.

Run with Python 3. Each full quantum circuit below contains an even number of
Hadamards. Delaying their common normalization allows exact rational comparisons.
"""

from fractions import Fraction


def mcx(controls, target, borrowed):
    """Exact X/CNOT/Toffoli word. The borrowed bit may start in either state."""
    assert len(set((*controls, target, borrowed))) == len(controls) + 2
    if len(controls) <= 2:
        name = ("X", "CNOT", "CCX")[len(controls)]
        return [(name, *controls, target)]
    split = (len(controls) + 1) // 2
    left, right = controls[:split], controls[split:]
    toggle_scratch = mcx(left, borrowed, target)
    toggle_target = mcx((*right, borrowed), target, left[0])
    return (toggle_scratch + toggle_target) * 2


def gate_permutation(gate, basis):
    """Action of an X, CNOT or CCX on a computational basis index."""
    name, *wires = gate
    assert len(wires) == {"X": 1, "CNOT": 2, "CCX": 3}[name]
    if all(basis & (1 << wire) for wire in wires[:-1]):
        return basis ^ (1 << wires[-1])
    return basis


def check_borrowed_words():
    count = 0
    for size in range(10):
        target, tag = size, size + 1
        gates = mcx(tuple(range(size)), target, tag)
        if size >= 2:
            assert len(gates) <= 4 * (size - 1) ** 2
        mask = (1 << size) - 1
        for original in range(1 << (size + 2)):
            actual = original
            for gate in gates:
                actual = gate_permutation(gate, actual)
            expected = original ^ (1 << target) if original & mask == mask else original
            assert actual == expected
            count += 1
    return count


def column(gates, basis, dimension):
    """Compute one column using integer numerators and delayed H normalization."""
    amplitudes = [0] * dimension
    amplitudes[basis] = 1
    hadamards = 0
    for gate in gates:
        if gate[0] == "H":
            mask = 1 << gate[1]
            for lo in range(dimension):
                if lo & mask:
                    continue
                hi = lo | mask
                a, b = amplitudes[lo], amplitudes[hi]
                amplitudes[lo], amplitudes[hi] = a + b, a - b
            hadamards += 1
        else:
            next_amplitudes = [0] * dimension
            for index, amplitude in enumerate(amplitudes):
                next_amplitudes[gate_permutation(gate, index)] = amplitude
            amplitudes = next_amplitudes
    assert hadamards % 2 == 0
    return [Fraction(value, 1 << (hadamards // 2)) for value in amplitudes]


def zero_reflection(wires, borrowed):
    """I − 2|0><0| on the listed bits, including restoration of the borrowed bit."""
    last = wires[-1]
    invert = [("X", wire) for wire in wires]
    return invert + [("H", last)] + mcx(wires[:-1], last, borrowed) + [("H", last)] + invert


def check_normal_form():
    # W = U† copy U acts on four bits. K applies W on tag=0, otherwise I.
    coin0, coin1, answer, target, tag = range(5)
    wires = (coin0, coin1, answer, target)
    base_dimension, dimension = 1 << len(wires), 1 << (len(wires) + 1)
    u, v = 0, 1 << target
    z_tag = [("H", tag), ("X", tag), ("H", tag)]
    a0 = zero_reflection(wires, tag) + z_tag
    hadamards = [("H", coin0), ("H", coin1)]
    conjunction = hadamards + [("CCX", coin0, coin1, answer)]
    preparations = (
        ([], Fraction(0)), ([("X", answer)], Fraction(1)),
        (conjunction, Fraction(1, 4)),
        (conjunction + [("X", answer)], Fraction(3, 4)),
        (hadamards + [("CNOT", coin0, answer)], Fraction(1, 2)),
    )
    # H X conjugates the ideal product A1 A0 into two target-independent tag swaps.
    change_basis = [("X", tag), ("H", tag)]
    changed_back = change_basis[::-1]
    tag_off_copy = [("X", tag), ("CCX", tag, answer, target), ("X", tag)]
    # Flip the active point only in the tag=0 block. K for U=X does just this.
    swap_if_zero_tag = [("X", tag), ("CNOT", tag, target), ("X", tag)]
    a1 = swap_if_zero_tag + a0 + swap_if_zero_tag

    for U, p in preparations:
        w = column(U + [("CNOT", answer, target)] + U[::-1], u, base_dimension)
        assert w[u] == 1 - p and w[v] == p
        assert sum(a * a for a in w) == 1
        K = U + tag_off_copy + U[::-1]
        B = K + a0 + K[::-1]
        changed = changed_back + a0 + B + change_basis
        errors = [Fraction(0), Fraction(0)]
        for j in range(dimension):
            actual = column(B, j, dimension)
            transformed = column(changed, j, dimension)
            ideal_zero = column(changed_back + a0 + a0 + change_basis, j, dimension)
            ideal_one = column(changed_back + a0 + a1 + change_basis, j, dimension)
            tag_mask = 1 << tag
            work_mask = (1 << target) - 1
            for i in range(dimension):
                if i < base_dimension and j < base_dimension:
                    expected = int(i == j) - 2 * w[i] * w[j]
                elif i >= base_dimension and j >= base_dimension:
                    expected = 2 * int(i == j == base_dimension + u) - int(i == j)
                else:
                    expected = 0
                assert actual[i] == expected
                assert ideal_zero[i] == int(i == j)
                moved = j ^ tag_mask if j & work_mask == 0 else j
                assert ideal_one[i] == int(i == moved)
                errors[0] += (transformed[i] - ideal_zero[i]) ** 2
                errors[1] += (transformed[i] - ideal_one[i]) ** 2
        # Frobenius norms squared of differences of two rank-one reflections.
        assert errors == [8 * (1 - (1 - p) ** 2), 8 * (1 - p ** 2)]
    return len(preparations)


if __name__ == "__main__":
    print(f"Checked {check_borrowed_words()} full borrowed-bit basis inputs.")
    print(f"Checked {check_normal_form()} exact 32-dimensional tagged circuit matrices.")
