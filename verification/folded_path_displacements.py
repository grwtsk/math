"""Exact real-circuit Z expectation using paired forward paths and quadratic sums."""

import argparse
import json
import subprocess
import sys
from fractions import Fraction
from itertools import combinations
from pathlib import Path
from random import Random

from compile_echo_code import GATE_ARITY, compile_amplitude, product_phase, signed_count
from doubly_even_echo import direct
from echo_character_elimination import eliminate, parity
from quadratic_pivot_obstruction import contract, contractions, polar_rows, value
from simon_polynomial_periods import basis, linear_combination, nullspace


def forward_paths(n, gates, source):
    """Return the sign ANF and final affine labels for the H-path expansion."""
    wires = [(source >> i) & 1 for i in range(n)]
    phase = set()
    h = 0
    for name, *indices in gates:
        inputs = [wires[i] for i in indices]
        if name == 'H':
            h += 1
            wires[indices[0]] = 1 << h
            phase ^= product_phase(inputs[0], 1 << h)
        elif name == 'X':
            wires[indices[0]] ^= 1
        elif name == 'CX':
            wires[indices[1]] ^= inputs[0]
        elif name in ('Z', 'CZ', 'CCZ'):
            phase ^= product_phase(*inputs)
        else:
            raise ValueError(name)
    return h, {m >> 1 for m in phase}, wires


def affine_solutions(equations, width):
    """Solve (row dot v = bit) equations, returning an offset and kernel basis."""
    pivots = basis([(row << 1) | bit for row, bit in equations])
    if 1 in pivots:
        return None
    offset = 1
    for row in pivots:
        if parity(row & offset):
            offset |= 1 << (row.bit_length()-1)
    return offset >> 1, nullspace([row >> 1 for row in pivots], width)


def quadratic_gap(width, evaluate):
    """Reconstruct a known quadratic from O(width^2) values, then sum it."""
    constant = evaluate(0)
    terms = {0} if constant else set()
    axes = [1 << i for i in range(width)]
    linear = {axis: constant ^ evaluate(axis) for axis in axes}
    terms.update(axis for axis, coefficient in linear.items() if coefficient)
    for a, b in combinations(axes, 2):
        if evaluate(a | b) ^ constant ^ linear[a] ^ linear[b]:
            terms.add(a | b)
    result = eliminate(terms, (1 << width)-1)
    if result is None:
        return 0
    rest, active, pairs, free = result
    assert not active
    return (-1 if 0 in rest else 1) * (1 << (pairs + free))


def folded(n, gates, wire=0, source=0):
    h, phi, wires = forward_paths(n, gates, source)
    observable = wires[wire]
    directions = nullspace([form >> 1 for form in wires], h)
    tensor = contractions([m for m in phi if bin(m).count('1') == 3], h)
    mixed_rows = [row for v in directions for row in polar_rows(contract(tensor, v), h)]
    witnesses = nullspace(mixed_rows, h)

    at_zero = value(phi, 0)
    at_direction = [value(phi, v) for v in directions]
    equations = []
    for w in witnesses:
        fixed = value(phi, w) ^ at_zero
        row = sum(1 << j for j, v in enumerate(directions)
                  if value(phi, v ^ w) ^ fixed ^ at_direction[j])
        equations.append((row, parity((observable >> 1) & w)))
    solution = affine_solutions(equations, len(directions))
    if solution is None:
        return Fraction(0), (len(directions), None, 0)
    origin, tangent = solution
    origin = linear_combination(origin, directions)
    tangent = [linear_combination(v, directions) for v in tangent]

    # The freely summed radical coordinates and the enumerated complement.
    constraint_rows = {}
    for j, v in enumerate(tangent):
        for pair in contract(tensor, v):
            constraint_rows[pair] = constraint_rows.get(pair, 0) | (1 << j)
    rows = basis(constraint_rows.values())
    axes = [tangent[row.bit_length() - 1] for row in rows]
    radical = [linear_combination(v, tangent) for v in nullspace(rows, len(tangent))]
    xmask = (1 << h)-1
    total = 0
    for choice in range(1 << len(axes)):
        v = origin ^ linear_combination(choice, axes)

        def evaluation(point):
            x = point & xmask
            u = linear_combination(point >> h, radical)
            return (value(phi, x) ^ value(phi, x ^ v ^ u)
                    ^ (observable & 1) ^ parity((observable >> 1) & x))

        total += quadratic_gap(h + len(radical), evaluation)
    return Fraction(total, 1 << h), (len(directions), len(tangent), len(axes))


def connected(n, flip):
    hadamards = [('H', i) for i in range(n)]
    left = ((n-3)//4)*2 + 1
    layer = [('CCZ', 0, i, j) for i in range(1, left+1) for j in range(left+1, n)]
    return (hadamards + layer + [('Z', 1), ('Z', left+1)] + hadamards
            + layer + [('H', 0)] + [('X', 0)] * flip)


def check():
    rng = Random(294)
    counts = 0
    for _ in range(150):
        n = rng.randint(1, 5)
        source = rng.randrange(1 << n)
        gates = []
        names = [g for g, arity in GATE_ARITY.items() if arity <= n]
        for _ in range(rng.randrange(30)):
            name = rng.choice(names)
            gates.append((name, *rng.sample(range(n), GATE_ARITY[name])))
        amplitudes, h = direct(n, gates, source)
        for wire in range(n):
            expected = sum((-1 if x & (1 << wire) else 1) * a*a
                           for x, a in enumerate(amplitudes))
            answer, _ = folded(n, gates, wire, source)
            assert answer == Fraction(expected, 1 << h)
            counts += 1
    print(f'{counts} dense Z expectations verified')
    h4 = [('H', i) for i in range(4)]
    example = h4 + [('CCZ', 0, 1, 2), ('CZ', 0, 3)] + h4 + [('CCZ', 0, 1, 3)] + h4
    answer, ranks = folded(4, example)
    amplitudes, h = direct(4, example, 0)
    assert answer == Fraction(1, 2) and ranks == (8, 2, 1)
    assert sum((-1 if x & 1 else 1)*a*a for x, a in enumerate(amplitudes)) == answer*(1 << h)
    print('nonzero expectation verified with one grouped radical bit')

    for n in (3, 5, 7, 9, 19, 39):
        for flip in (0, 1):
            gates = connected(n, flip)
            expected = Fraction(3 if flip else -3, 4)
            answer, ranks = folded(n, gates)
            assert answer == expected and ranks == (n+1, 2, 2)
            echo = gates + [('Z', 0)] + gates[::-1]
            d, exponent, columns = compile_amplitude(n, echo)
            assert (d, exponent) == (3*n + 2*flip, 4*n + 2*flip)
            vertices = {}
            first_layer = [gate for gate in gates if gate[0] == 'CCZ']
            for index, (_, _, i, j) in enumerate(first_layer[:len(first_layer)//2]):
                _, u, v, _, _, edge, _ = columns[7*index:7*index+7]
                assert vertices.setdefault(i, u) == u and vertices.setdefault(j, v) == v
                assert edge == u ^ v
            assert len(basis(vertices.values())) == n-1
            if n <= 5:
                assert Fraction(signed_count(d, columns), 1 << (exponent//2)) == expected
            if n <= 9:
                amplitudes, h = direct(n, gates, 0)
                assert sum((-1 if x & 1 else 1)*a*a for x, a in enumerate(amplitudes)) == expected*(1 << h)
        print(f'n={n}: {n+1} displacement bits, four quadratic sums; both compiler scales verified')


def check_block_bounds():
    rng = Random(631)
    for _ in range(60):
        width = rng.randrange(3, 8)
        pairs = [a | b for a, b in combinations([1 << i for i in range(width)], 2)]
        base = {pair for pair in pairs if rng.randrange(2)}
        variation = [{pair for pair in pairs if rng.randrange(3) == 0} for _ in range(2)]
        shared = nullspace([row for diff in variation for row in polar_rows(diff, width)], width)
        reference = polar_rows(base, width)
        rho = len(basis([linear_combination(u, reference) for u in shared]))
        absolute_total = 0
        for choice in range(4):
            terms = base.copy()
            for j, diff in enumerate(variation):
                if choice & (1 << j):
                    terms ^= diff
            assert len(basis(polar_rows(terms, width))) >= rho
            terms.update(1 << j for j in range(width) if rng.randrange(2))
            absolute_total += abs(sum((-1)**value(terms, x) for x in range(1 << width)))
        assert absolute_total**2 * (1 << rho) <= (4 << width)**2
    print('60 affine blocks satisfied the common-row rank and summed error bounds')


def check_stage2(root):
    stage = root / 'target' / 'selfhost' / 'stage2'
    analyzer = root / 'compiler' / 'analysis' / 'acceptance.py'
    for n in (3, 5, 7):
        for flip in (0, 1):
            source = [f'width {n}']
            for name, *wires in connected(n, flip):
                if name == 'CCZ':
                    # 4abc = sum of singles - sum of pair parities + triple parity mod 8.
                    for degree in (1, 2, 3):
                        for subset in combinations(wires, degree):
                            target = subset[-1]
                            compute = [f'cx {j} {target}' for j in subset[:-1]]
                            source.extend(compute)
                            source.append(f"{'t' if degree % 2 else 'tdg'} {target}")
                            source.extend(reversed(compute))
                elif name == 'Z':
                    source.extend([f't {wires[0]}'] * 4)
                else:
                    source.append(f'{name.lower()} {wires[0]}')
            qasm = subprocess.run([stage, 'circuit'], input='\n'.join(source) + '\n',
                                  capture_output=True, text=True, check=True).stdout
            report = subprocess.run([sys.executable, analyzer, '--wire', '0'], input=qasm,
                                    capture_output=True, text=True, check=True)
            exact = json.loads(report.stdout)['exact']
            assert exact == {'a': 1 if flip else 7, 'b': 0, 'k': 3}
    print('six native stage2 QASM and exact acceptance checks passed')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--scaffold', type=Path, help='checkout with a built target/selfhost/stage2')
    args = parser.parse_args()
    check()
    check_block_bounds()
    if args.scaffold:
        check_stage2(args.scaffold.resolve())
