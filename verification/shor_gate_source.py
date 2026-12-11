"""Gate-level check of the modular order-finding source for selected-bit estimates.

The arithmetic circuit uses X, CNOT and Toffoli. Its generator depends only on
the public modulus, base and register width. The Fourier circuit uses ideal
dyadic controlled phases, H and SWAP. This standalone Python gate interpreter
uses complex floating point for the Fourier stage and exact bits for arithmetic.
Pass --scaffold CHECKOUT to compile the three-bit case with its stage2 binary
and verify the emitted OpenQASM against an exact cyclotomic Fourier sum.
"""

import argparse
import cmath
import hashlib
import subprocess
import sys
from collections import defaultdict
from fractions import Fraction
from math import gcd, sqrt, tau
from pathlib import Path

from shor_selected_bits import selected_probability


class BooleanCircuit:
    """Compute Boolean expressions into fresh wires initially set to zero."""

    def __init__(self, data_wires):
        self.zero, self.one = data_wires, data_wires + 1
        self.width = data_wires + 2
        self.gates = [("x", self.one)]

    def fresh(self):
        wire = self.width
        self.width += 1
        return wire

    def xor(self, x, y):
        if x == y:
            return self.zero
        if self.zero in (x, y):
            return y if x == self.zero else x
        z = self.fresh()
        self.gates.extend([("cx", x, z), ("cx", y, z)])
        return z

    def both(self, x, y):
        if self.zero in (x, y):
            return self.zero
        if x == y or y == self.one:
            return x
        if x == self.one:
            return y
        z = self.fresh()
        self.gates.append(("ccx", x, y, z))
        return z

    def select(self, control, off, on):
        return [self.xor(x, self.both(control, self.xor(x, y))) for x, y in zip(off, on)]

    def add_constant(self, word, value):
        """Ripple addition modulo 2^len(word), least significant bit first."""
        carry = self.zero
        result = []
        for i, x in enumerate(word):
            odd = self.xor(x, carry)
            carry = self.both(x, carry)
            if (value >> i) & 1:
                carry = self.xor(carry, odd)  # x OR carry-in
                result.append(self.xor(odd, self.one))
            else:
                result.append(odd)
        return result

    def add_mod(self, word, value, modulus):
        # Both inputs are below N. After subtracting N in n+1 bits, the
        # high bit is set exactly when the unreduced sum was below N.
        total = self.add_constant([*word, self.zero], value)
        reduced = self.add_constant(total, (1 << len(total)) - modulus)
        return self.select(reduced[-1], reduced[:-1], total[:-1])


def modular_exponentiation(modulus, base, m):
    """Synthesize |x,z,0> -> |x,z XOR (base^x mod modulus),0>.

    Each of m public repeated-squaring constants costs n controlled modular
    additions of O(n) gates, for n = ceil(log2(modulus)). Intermediate wires
    are cleared by copying the result and running the Boolean gates in reverse.
    """
    if modulus < 2 or not 0 <= base < modulus or gcd(modulus, base) != 1 or m < 0:
        raise ValueError("expected a modular unit and nonnegative register width")
    n = (modulus - 1).bit_length()
    circuit = BooleanCircuit(m + n)
    current = [circuit.one] + [circuit.zero] * (n - 1)
    multiplier = base
    for control in range(m):
        result = [circuit.zero] * n
        addend = multiplier
        for bit in current:
            result = circuit.select(bit, result, circuit.add_mod(result, addend, modulus))
            addend = 2 * addend % modulus
        current = circuit.select(control, current, result)
        multiplier = multiplier**2 % modulus
    copy = [("cx", bit, m + j) for j, bit in enumerate(current)]
    return circuit.width, circuit.gates + copy + list(reversed(circuit.gates))


def run_boolean_columns(gates, width, data_wires):
    """Run each gate on every input column in parallel; all scratch starts clean."""
    columns = 1 << data_wires
    ones = (1 << columns) - 1
    wires = [0] * width
    for j in range(data_wires):
        # A binary digit alternates runs of 2^j zeroes and 2^j ones.
        run = 1 << j
        wires[j] = (ones // ((1 << (2 * run)) - 1)) * (((1 << run) - 1) << run)
    for name, *operands in gates:
        assert len(set(operands)) == len(operands)
        target = operands[-1]
        if name == "x":
            wires[target] ^= ones
        elif name == "cx":
            wires[target] ^= wires[operands[0]]
        elif name == "ccx":
            wires[target] ^= wires[operands[0]] & wires[operands[1]]
        else:
            raise ValueError(name)
    assert not any(wires[data_wires:]), "nonzero scratch in a basis column"
    return [sum(((wires[j] >> x) & 1) << j for j in range(data_wires))
            for x in range(columns)]


def fourier_gates(m):
    """Positive Fourier transform with integer labels in little-endian wire order."""
    for target in reversed(range(m)):
        yield "h", target
        for other in range(target):
            yield "cp", other, target, target - other + 1  # angle 2π / 2^denominator_bits
    for wire in range(m // 2):
        yield "swap", wire, m - 1 - wire


def evolve(state, gates):
    for name, *args in gates:
        result = defaultdict(complex)
        mask = 1 << args[0]
        if name == "h":
            for word, amplitude in state.items():
                low = word & ~mask
                result[low] += amplitude / sqrt(2)
                result[low | mask] += (-amplitude if word & mask else amplitude) / sqrt(2)
        elif name == "cp":
            other = 1 << args[1]
            phase = cmath.exp(1j * tau / (1 << args[2]))
            for word, amplitude in state.items():
                result[word] = amplitude * phase if word & mask and word & other else amplitude
        elif name == "swap":
            other = 1 << args[1]
            for word, amplitude in state.items():
                if bool(word & mask) != bool(word & other):
                    word ^= mask | other
                result[word] = amplitude
        else:
            raise ValueError(name)
        state = result
    return state


def check_source(modulus, base, m):
    n = (modulus - 1).bit_length()
    window = 1 << m
    width, arithmetic = modular_exponentiation(modulus, base, m)
    image = run_boolean_columns(arithmetic, width, m + n)
    # Compare independently on every exponent and every output background,
    # including unoccupied residue labels. The circuit simulation uses image.
    residues = [pow(base, x, modulus) for x in range(window)]
    for word, observed in enumerate(image):
        assert observed == word ^ (residues[word % window] << m)

    state = evolve({0: 1}, (("h", i) for i in range(m)))
    state = {image[word]: amplitude for word, amplitude in state.items()}
    state = evolve(state, fourier_gates(m))
    roots = [cmath.exp(1j * tau * j / window) / window for j in range(window)]
    marginal = []
    for y in range(window):
        # Direct signed complex DFT by residue, independent of the gate QFT.
        reference = defaultdict(complex)
        for x, residue in enumerate(residues):
            reference[residue] += roots[x*y % window]
        probability = 0.0
        for z in range(1 << n):
            amplitude = state.get(y | (z << m), 0)
            assert abs(amplitude - reference[z]) < 1e-12
            probability += abs(amplitude)**2
        marginal.append(probability)
    assert abs(sum(marginal) - 1) < 1e-12
    if m >= 3:
        for low in (0, 1):
            for high in (0, 1):
                probability = sum(p for y, p in enumerate(marginal)
                                  if y & 1 == low and (y >> 2) & 1 == high)
                estimate = selected_probability(modulus, base, m, [(0, low), (2, high)],
                                                Fraction(1, 8))
                assert abs(float(estimate) - probability) < 1/8
    return len(image), window << n, len(arithmetic), width, marginal


def toffoli(a, b, c):
    # H on c turns the CCZ phase (-1)^(abc) into a target flip. Its
    # exponent 4abc mod 8 is the signed sum of the seven nonempty parities.
    return [("h", c), ("cx", b, c), ("tdg", c), ("cx", a, c), ("t", c),
            ("cx", b, c), ("tdg", c), ("cx", a, c), ("cx", a, b), ("tdg", b),
            ("cx", a, b), ("t", a), ("t", b), ("t", c), ("h", c)]


def lower_clifford_t(gates, scratch):
    for gate in gates:
        if gate[0] == "ccx":
            yield from toffoli(*gate[1:])
        elif gate[0] == "cp":
            _, a, b, power = gate
            if power == 2:  # 2ab = a + b - (a XOR b)
                yield from [("t", a), ("t", b), ("cx", a, b), ("tdg", b), ("cx", a, b)]
            elif power == 3:
                compute = toffoli(a, b, scratch)
                yield from compute
                yield "t", scratch
                # The whole Toffoli is its own inverse, including phases.
                yield from compute
            else:
                raise ValueError("exact lowering covers controlled-S and controlled-T")
        else:
            yield gate


def check_native(checkout):
    checkout = checkout.resolve()
    binary = checkout / "target/selfhost/stage2"
    sys.path.insert(0, str(checkout / "compiler/analysis"))
    from acceptance import parse_qasm
    from sparse_state import advance

    modulus, base, m = 7, 2, 3
    window = 1 << m
    width, arithmetic = modular_exponentiation(modulus, base, m)
    gates = [*(("h", i) for i in range(m)), *arithmetic, *fourier_gates(m)]
    native = list(lower_clifford_t(gates, width))
    source = [f"width {width + 1}", *(" ".join(map(str, g)) for g in native)]
    emitted = subprocess.run([binary, "circuit"], input="\n".join(source) + "\n",
                             stdout=subprocess.PIPE, text=True, check=True).stdout
    measured_width, instructions = parse_qasm(emitted)
    assert measured_width == width + 1
    state, h = {0: (1, 0, 0, 0)}, 0
    for gate in instructions:
        state, h = advance(state, h, gate)
    data_wires = m + (modulus - 1).bit_length()
    assert all(word < 1 << data_wires for word in state), "nonzero final scratch amplitude"

    # The joint amplitude is a sum of omega^(xy)/8 over x with the designated
    # residue. Compare each of its four integer coefficients, including signs.
    denominator = 1 << (h // 2)
    for word in range(1 << data_wires):
        y, residue = word % window, word >> m
        reference = [0] * 4
        for x in range(window):
            if pow(base, x, modulus) == residue:
                j = x*y % window
                reference[j % 4] += 1 if j < 4 else -1
        if h % 2:
            # The sparse ket denominator is sqrt(2)^h; sqrt(2) = omega - omega^3.
            a, b, c, d = reference
            reference = [b-d, a+c, b+d, c-a]
        vector = state.get(word, (0, 0, 0, 0))
        assert all(window*u == denominator*v for u, v in zip(vector, reference))

    # The four probabilities for (bit 2, bit 0) are rational here. Accumulate
    # the constant and sqrt(2) coefficients of each |amplitude|^2 separately.
    masses = [[0, 0] for _ in range(4)]
    for word, (a, b, c, d) in state.items():
        row = masses[(word & 1) | ((word >> 1) & 2)]
        row[0] += a*a + b*b + c*c + d*d
        row[1] += b*(a+c) + d*(c-a)
    assert all(radical == 0 for _, radical in masses)
    observed = [Fraction(rational, 1 << h) for rational, _ in masses]
    assert observed == [Fraction(k, 32) for k in (13, 8, 3, 8)]
    revision = subprocess.check_output(["git", "-C", checkout, "rev-parse", "HEAD"],
                                       text=True).strip()
    digest = hashlib.sha256(binary.read_bytes()).hexdigest()
    print(f"Native N=7, a=2, m=3: {len(native)} input gates, {len(instructions)} emitted; "
          f"{measured_width} wires, all {measured_width - data_wires} scratch wires clean; "
          f"64 exact joint amplitudes; selected masses 13/32, 8/32, 3/32, 8/32.\n"
          f"Scaffold checkout {revision}; stage2 SHA-256 {digest}.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--scaffold", type=Path, help="checkout with target/selfhost/stage2")
    args = parser.parse_args()
    columns = amplitudes = patterns = largest_width = largest_circuit = 0
    # Includes prime and composite moduli, an even modulus, odd order, mixed
    # order and a Fourier window meeting Q >= 2*N^2 at N=9.
    cases = [(2, 1, 0), (5, 2, 4), (7, 2, 5), (9, 2, 8), (14, 3, 5), (21, 2, 5)]
    for modulus, base, m in cases:
        inputs, count, gates, width, p = check_source(modulus, base, m)
        columns += inputs
        amplitudes += count
        patterns += 4 if m >= 3 else 0
        largest_width = max(largest_width, width)
        largest_circuit = max(largest_circuit, gates)
        if (modulus, base, m) == (7, 2, 5):
            joint = sum(prob for y, prob in enumerate(p) if y & 5 == 0)
            product = sum(p[::2]) * sum(prob for y, prob in enumerate(p) if y & 4 == 0)
            assert abs(joint - 13/32) < 1e-12 and abs(product - 21/64) < 1e-12
    print(f"{len(cases)} circuits; {columns} clean basis columns; {amplitudes} DFT amplitudes; "
          f"{patterns} selected patterns; joint 13/32, marginal product 21/64; "
          f"maximum {largest_circuit} reversible gates and {largest_width} wires.")
    if args.scaffold:
        check_native(args.scaffold)


if __name__ == "__main__":
    main()
