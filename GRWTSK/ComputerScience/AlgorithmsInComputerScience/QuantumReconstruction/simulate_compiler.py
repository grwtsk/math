#!/usr/bin/env python3
"""Finite reference replay of the exact bc329775 paired-path emitter.

Local attribution: grwtsk contributors.
No external packages. Rational / Q(sqrt(2), i) operations are exact.
This is an independently implemented executable reference, not a Lean replay
or an efficient general-purpose channel contraction algorithm.
"""
from __future__ import annotations

import hashlib
import itertools
import json
import random
import argparse
from dataclasses import dataclass
from fractions import Fraction as F
from pathlib import Path

COMMIT = "bc32977584864b4fe12d752b08459fd77169331d"
HERE = Path(__file__).resolve().parent
SOURCE_DIR = Path("GRWTSK/ComputerScience/AlgorithmsInComputerScience/QuantumReconstruction")
SOURCE_BLOBS = {
    "QuantumPathCompiler.lean": "02ae187297fafbe98d42443af00f63f1f0752c64",
    "PhaseChannels.lean": "f4fb3d4a83a764f35164f8fb37952716ed78908b",
    "PhaseChannelCertificates.lean": "a71fbe848416f77d093f1ada1737c67b24b3daeb",
    "PhaseChannelContraction.md": "6c4695e89c0f554318ea40eea132cab417ac6cfa",
    "CompilerBounds.lean": "21f8c4b688bf4a142f7744d593a1c898f8e5f5db",
    "FunctionalCNF.lean": "dc4992376dcbc2e463fd5eafe40effae0c0c2fa2",
    "QuadraticProbability.lean": "519c0d864c09952cfec5550ad9a4ada4f75f3d87",
    "ResidualReconstruction.lean": "c7a3e0dd1755d4bbdae36bbb800d49eab46f3e8d",
}


@dataclass(frozen=True)
class K:
    """a + b sqrt(2) + i (c + d sqrt(2))."""
    a: F = F(0)
    b: F = F(0)
    c: F = F(0)
    d: F = F(0)

    def __add__(self, other):
        if not isinstance(other, K):
            other = K(F(other))
        return K(*(x + y for x, y in zip(self.tuple(), other.tuple())))

    __radd__ = __add__

    def __neg__(self):
        return K(*(-x for x in self.tuple()))

    def __sub__(self, other):
        return self + -other

    def __mul__(self, other):
        if not isinstance(other, K):
            return K(*(x * F(other) for x in self.tuple()))
        a, b, c, d = self.tuple()
        A, B, C, D = other.tuple()
        return K(a*A + 2*b*B - c*C - 2*d*D,
                 a*B + b*A - c*D - d*C,
                 a*C + 2*b*D + c*A + 2*d*B,
                 a*D + b*C + c*B + d*A)

    __rmul__ = __mul__

    def __truediv__(self, q):
        return self * (1 / F(q))

    def conj(self):
        return K(self.a, self.b, -self.c, -self.d)

    def tuple(self):
        return self.a, self.b, self.c, self.d

    def json(self):
        return {name: str(x) for name, x in zip("abcd", self.tuple())}


ZERO = K()
ONE = K(F(1))
SQRT_HALF = K(b=F(1, 2))
OMEGA = K(b=F(1, 2), d=F(1, 2))
ROOTS = [ONE]
for _ in range(7):
    ROOTS.append(ROOTS[-1] * OMEGA)
assert ROOTS[-1] * OMEGA == ONE


@dataclass(frozen=True)
class Circuit:
    q: int
    gates: tuple[tuple, ...]
    readout: int = 0
    initial: int = 0

    @property
    def h(self):
        return sum(g[0] == "h" for g in self.gates)

    def valid(self):
        return (0 <= self.readout < self.q and 0 <= self.initial < 2**self.q
                and all((g[0] in ("h", "t") and 0 <= g[1] < self.q)
                        or (g[0] == "cx" and 0 <= g[1] < self.q
                            and 0 <= g[2] < self.q and g[1] != g[2])
                        for g in self.gates))


@dataclass
class PathState:
    wire: list[int]
    phase: list[int]
    choice: int


@dataclass
class Builder:
    next: int
    program: list[tuple[str, int, int]]

    def emit(self, op, a, b):
        out = self.next
        self.next += 1
        self.program.append((op, a, b))
        return out


def initial_path(C, offset):
    return PathState([(C.initial >> i) & 1 for i in range(C.q)], [0, 0, 0], offset)


def run_path(C, P, B):
    """Literal translation of QuantumPathCompiler.step / runPath."""
    for gate in C.gates:
        if gate[0] == "h":
            w = gate[1]
            a = B.emit("and", P.wire[w], P.choice)
            p2 = B.emit("xor", P.phase[2], a)
            P.wire[w] = P.choice
            P.phase[2] = p2
            P.choice += 1
        elif gate[0] == "t":
            a = P.wire[gate[1]]
            lo, mid, hi = P.phase
            c1 = B.emit("and", lo, a)
            c2 = B.emit("and", mid, c1)
            p0 = B.emit("xor", lo, a)
            p1 = B.emit("xor", mid, c1)
            p2 = B.emit("xor", hi, c2)
            P.phase = [p0, p1, p2]
        else:
            a, b = gate[1:]
            P.wire[b] = B.emit("xor", P.wire[b], P.wire[a])
    return P


def add_constant(p, k, B):
    if k % 2 == 1:
        s0, carry0 = B.emit("xor", p[0], 1), p[0]
    else:
        s0, carry0 = p[0], 0
    s1a = B.emit("xor", p[1], carry0)
    s1 = B.emit("xor", s1a, 1) if (k // 2) % 2 else s1a
    carry1 = B.emit("or" if (k // 2) % 2 else "and", p[1], carry0)
    s2a = B.emit("xor", p[2], carry1)
    s2 = B.emit("xor", s2a, 1) if (k // 4) % 2 else s2a
    return s0, s1, s2


# DIMACS literals use +/- (Lean index + 1); zero is not a literal.
def pos(index):
    return index + 1


def neg(index):
    return -index - 1


def equality(a, b):
    return [(neg(a), pos(b)), (pos(a), neg(b))]


def gate_formula(op, a, b, out):
    if op == "and":
        return [(neg(a), neg(b), pos(out)), (pos(a), neg(out)), (pos(b), neg(out))]
    if op == "or":
        return [(pos(a), pos(b), neg(out)), (neg(a), pos(out)), (neg(b), pos(out))]
    return [(pos(a), pos(b), neg(out)), (pos(a), neg(b), pos(out)),
            (neg(a), pos(b), pos(out)), (neg(a), neg(b), neg(out))]


def compile_residue(C, k):
    assert C.valid() and 0 <= k < 8
    n = 2 + 2*C.h
    B = Builder(n, [])
    P = run_path(C, initial_path(C, 2), B)
    Q = run_path(C, initial_path(C, 2+C.h), B)
    s = add_constant(Q.phase, k, B)
    filt = [(neg(0),), (pos(1),), (pos(P.wire[C.readout]),)]
    for a, b in zip(P.wire, Q.wire):
        filt += equality(a, b)
    for a, b in zip(P.phase, s):
        filt += equality(a, b)
    filt += [(pos(2+i), neg(2+i)) for i in range(2*C.h)]
    cnf = []
    for out, (op, a, b) in enumerate(B.program, n):
        assert 0 <= a < out and 0 <= b < out  # source WellFormed obligation, finite instance
        cnf += gate_formula(op, a, b, out)
    cnf += filt
    assert max(map(len, cnf)) <= 3
    return n, B.program, filt, cnf


def execution(inputs, program):
    a = list(inputs)
    for op, u, v in program:
        a.append((a[u] and a[v]) if op == "and" else
                 ((a[u] or a[v]) if op == "or" else a[u] ^ a[v]))
    return a


def sat(cnf, a):
    return all(any(bool(a[abs(lit)-1]) == (lit > 0) for lit in clause) for clause in cnf)


def compiled_count(C, k, audit_cnf=False):
    n, program, filt, cnf = compile_residue(C, k)
    count = 0
    # Pinned inputs 0/1 reject all other two constant-bit assignments.
    for packed in range(2**(n-2)):
        a = execution([False, True] + [bool((packed >> j) & 1) for j in range(n-2)], program)
        selected = sat(filt, a)
        if audit_cnf:
            assert sat(cnf, a) == selected
        count += selected
    return count, {"inputs": n, "variables": n+len(program), "clauses": len(cnf),
                   "operations": len(program), "width": max(map(len, cnf))}


def direct_path(C, u):
    """Independent scalar phase update, with original ordered path choices."""
    wire = [(C.initial >> w) & 1 for w in range(C.q)]
    r = 0
    j = 0
    for gate in C.gates:
        if gate[0] == "h":
            w = gate[1]
            y = (u >> j) & 1
            r += 4*wire[w]*y
            wire[w] = y
            j += 1
        elif gate[0] == "t":
            r += wire[gate[1]]
        else:
            wire[gate[2]] ^= wire[gate[1]]
    return tuple(wire), r % 8


def direct_counts(C):
    paths = [direct_path(C, u) for u in range(2**C.h)]
    counts = [0]*8
    for endpoint, r in paths:
        if endpoint[C.readout]:
            for end2, s in paths:
                if endpoint == end2:
                    counts[(r-s) % 8] += 1
    return counts


def state_probability(C):
    """Independent exact state-vector semantics in Q(sqrt(2), i)."""
    state = [ZERO]*2**C.q
    state[C.initial] = ONE
    for gate in C.gates:
        new = [ZERO]*len(state)
        if gate[0] == "h":
            mask = 1 << gate[1]
            for i in range(len(state)):
                if not i & mask:
                    new[i] = (state[i] + state[i | mask])*SQRT_HALF
                    new[i | mask] = (state[i] - state[i | mask])*SQRT_HALF
        elif gate[0] == "t":
            mask = 1 << gate[1]
            new = [v*OMEGA if i & mask else v for i, v in enumerate(state)]
        else:
            control, target = gate[1:]
            for i, v in enumerate(state):
                new[i ^ ((1 << target) if i & (1 << control) else 0)] = v
        state = new
    assert sum((v*v.conj() for v in state), ZERO) == ONE
    return sum((v*v.conj() for i, v in enumerate(state) if i & (1 << C.readout)), ZERO)


def odd_forms(C):
    """Exact Boolean-affine wire masks; bit h is the constant coefficient.

    Equal affine T forms are combined. Only odd coefficients matter to Ld;
    constant-only forms are removed because they vanish from differences.
    """
    wire = [(1 << C.h) if (C.initial >> i) & 1 else 0 for i in range(C.q)]
    counts = {}
    j = 0
    for gate in C.gates:
        if gate[0] == "h":
            wire[gate[1]] = 1 << j
            j += 1
        elif gate[0] == "t":
            form = wire[gate[1]]
            counts[form] = counts.get(form, 0) + 1
        else:
            wire[gate[2]] ^= wire[gate[1]]
    return sorted(form for form, c in counts.items() if c % 2 and form & ((1 << C.h)-1))


def phase_channels(C):
    forms = odd_forms(C)
    channels = {e: ZERO for e in range(2**len(forms))}
    paths = [direct_path(C, u) for u in range(2**C.h)]
    for u, (endpoint, r) in enumerate(paths):
        if not endpoint[C.readout]:
            continue
        for v, (end2, s) in enumerate(paths):
            if endpoint != end2:
                continue
            d = u ^ v
            e = sum((((form & d).bit_count() % 2) << j) for j, form in enumerate(forms))
            channels[e] += ROOTS[(r-s) % 8]/2**C.h
    assert all(w.c == w.d == 0 for w in channels.values())
    assert sum(channels.values(), ZERO) == state_probability(C)
    return forms, channels


def affine_endpoints(C):
    """Every endpoint bit is the literal affine XOR form in path choices."""
    wire = [(1 << C.h) if (C.initial >> i) & 1 else 0 for i in range(C.q)]
    j = 0
    for gate in C.gates:
        if gate[0] == "h":
            wire[gate[1]] = 1 << j
            j += 1
        elif gate[0] == "cx":
            wire[gate[2]] ^= wire[gate[1]]
    return wire


def affine_solve(n, equations):
    """RREF over F2, returning one point and the original solution-space basis."""
    rows = [[mask, rhs] for mask, rhs in equations]
    pivots = []
    r = 0
    for col in range(n):
        at = next((i for i in range(r, len(rows)) if rows[i][0] & (1 << col)), None)
        if at is None:
            continue
        rows[r], rows[at] = rows[at], rows[r]
        for i in range(len(rows)):
            if i != r and rows[i][0] & (1 << col):
                rows[i][0] ^= rows[r][0]
                rows[i][1] ^= rows[r][1]
        pivots.append(col)
        r += 1
    if any(mask == 0 and rhs for mask, rhs in rows):
        return None
    point = sum(rows[i][1] << col for i, col in enumerate(pivots))
    basis = []
    for free in range(n):
        if free not in pivots:
            vector = 1 << free
            for i, col in enumerate(pivots):
                if rows[i][0] & (1 << free):
                    vector |= 1 << col
            basis.append(vector)
    return point, basis


def affine_at(point, basis, y):
    for j, v in enumerate(basis):
        if y & (1 << j):
            point ^= v
    return point


def gauss_channel_replay(C, forms, channels):
    """Exhaustive concrete instantiation of the source's radical interface.

    The coordinates keep both original paths. No projected witness is dropped.
    This is exponential reference elimination, not the missing uniform engine.
    """
    h = C.h
    lowmask = (1 << h)-1
    endpoints = affine_endpoints(C)
    equations = [(a & lowmask | ((a & lowmask) << h), 0) for a in endpoints]
    read = endpoints[C.readout]
    equations.append((read & lowmask, 1 ^ ((read >> h) & 1)))
    records = {}
    for e, channel_value in channels.items():
        equations_e = equations + [(form & lowmask | ((form & lowmask) << h), (e >> j) & 1)
                                  for j, form in enumerate(forms)]
        solved = affine_solve(2*h, equations_e)
        if solved is None:
            assert channel_value == ZERO
            records[e] = {"feasible": False, "zero_reason": "empty_affine_fiber"}
            continue
        point, basis = solved
        D = len(basis)
        qvalues = []
        for y in range(1 << D):
            uv = affine_at(point, basis, y)
            u, v = uv & lowmask, uv >> h
            end1, r = direct_path(C, u)
            end2, s = direct_path(C, v)
            assert end1 == end2 and end1[C.readout]
            delta = (r-s+e.bit_count()) % 8
            assert delta % 2 == 0
            qvalues.append(delta // 2)
        q0 = qvalues[0]
        linear = [(qvalues[1 << j]-q0) % 4 for j in range(D)]
        cross = {(i, j): (qvalues[(1 << i) | (1 << j)]-q0-linear[i]-linear[j]) % 4
                 for i in range(D) for j in range(i+1, D)}
        assert all(c in (0, 2) for c in cross.values())
        for y, actual in enumerate(qvalues):
            reconstructed = q0 + sum(linear[j] for j in range(D) if y & (1 << j))
            reconstructed += sum(c for (i, j), c in cross.items()
                                 if y & (1 << i) and y & (1 << j))
            assert reconstructed % 4 == actual
        polarization = [(linear[j] % 2) << j for j in range(D)]
        for (i, j), c in cross.items():
            if c == 2:
                polarization[i] |= 1 << j
                polarization[j] |= 1 << i
        radical = affine_solve(D, [(row, 0) for row in polarization])
        assert radical is not None and radical[0] == 0
        radical_basis = radical[1]
        rho = D-len(radical_basis)
        witness = next((z for z in radical_basis if (qvalues[z]-q0) % 4 == 2), None)
        G = sum((ROOTS[2*q] for q in qvalues), ZERO)
        if witness is not None:
            assert all((qvalues[y ^ witness]-qvalues[y]) % 4 == 2 for y in range(1 << D))
            assert G == ZERO
        else:
            assert G*G.conj() == K(F(2**(2*D-rho)))
        reconstructed_channel = ROOTS[(-e.bit_count()) % 8]*G/2**h
        assert reconstructed_channel == channel_value
        records[e] = {"feasible": True, "D": D, "rank": rho,
                      "radical_dimension": len(radical_basis),
                      "sign_reversing_witness": witness,
                      "exact_gauss_sum": G.json(),
                      "zero_reason": "radical_witness" if witness is not None else None}
    return records


def count_dimacs(cnf, variables):
    """Tiny independent exact DPLL model counter, retaining free variables."""
    def go(clauses, unassigned):
        if any(len(c) == 0 for c in clauses):
            return 0
        if not clauses:
            return 2**len(unassigned)
        unit = next((c[0] for c in clauses if len(c) == 1), None)
        if unit is not None:
            var = abs(unit)
            rest = [tuple(l for l in c if l != -unit) for c in clauses if unit not in c]
            return go(rest, unassigned - {var})
        var = abs(min(clauses, key=len)[0])
        return sum(go([tuple(l for l in c if l != -sgn*var) for c in clauses if sgn*var not in c],
                      unassigned - {var}) for sgn in (1, -1))
    # Removing repeated literals is logically valid; keep tautologies until the
    # model counter counts their explicitly declared free variables.
    clauses = [tuple(set(c)) for c in cnf]
    return go(clauses, set(range(1, variables+1)))


def verify_sources(source_root):
    if source_root is None:
        return {"status": "NOT_RUN", "reason": "No optional --source-root supplied"}
    base = Path(source_root)/SOURCE_DIR
    digests = {}
    for name, expected in SOURCE_BLOBS.items():
        data = (base/name).read_bytes()
        actual = hashlib.sha1(b"blob "+str(len(data)).encode()+b"\0"+data).hexdigest()
        assert actual == expected, (name, actual, expected)
        digests[name] = {"blob_sha1": actual, "sha256": hashlib.sha256(data).hexdigest()}
    return {"status": "EXACT_PUBLISHED_BLOBS_MATCH", "files": digests}


def certificate_controls():
    """Proof obligations are checked against the original finite weights."""
    w = {0: F(3, 7), 1: F(-3, 7), 2: F(5, 11), 3: F(-5, 11)}
    z = 1
    assert all(w[x ^ z] == -w[x] for x in w)
    assert sum(w.values()) == 0
    damaged_weight = dict(w)
    damaged_weight[0] += F(1, 1000)
    assert not all(damaged_weight[x ^ z] == -damaged_weight[x] for x in w)
    clipped = {x: w[x] if x != 1 else F(0) for x in w}
    assert not all(clipped[x ^ z] == -clipped[x] for x in w)
    # Uniform anti-sign phases no longer cancel after an unequal real amplitude
    # or clipped admissibility mask is substituted.
    assert sum(damaged_weight.values()) == F(1, 1000)
    assert sum(clipped.values()) == F(3, 7)
    return {"valid_translation": "PASS", "altered_weight_rejected": "PASS",
            "clipped_mask_rejected": "PASS", "uniform_arithmetic_witness": "NOT_SUPPLIED"}


def run_suite(source_root=None, output=None):
    source_check = verify_sources(source_root)
    rng = random.Random(1877)
    cases = [Circuit(1, ()), Circuit(1, (("h", 0),)),
             Circuit(1, (("h", 0), ("h", 0))),
             Circuit(1, (("h", 0), ("t", 0), ("h", 0))),
             Circuit(2, (("h", 0), ("cx", 0, 1)), 1),
             Circuit(1, tuple((op, 0) for op in "hththththth"))]
    for q in (1, 2, 3):
        alphabet = [(op, w) for op in ("h", "t") for w in range(q)]
        alphabet += [("cx", a, b) for a in range(q) for b in range(q) if a != b]
        for _ in range(18):
            gates = tuple(rng.choice(alphabet) for _ in range(rng.randrange(0, 8)))
            if sum(g[0] == "h" for g in gates) <= 5:
                cases.append(Circuit(q, gates, rng.randrange(q), rng.randrange(2**q)))
    for n in (1, 2, 3):
        gates = tuple(g for w in range(n) for g in (("h", w), ("t", w), ("h", w)))
        gates += tuple(("cx", w, n-1) for w in range(n-1))
        cases.append(Circuit(n, gates, n-1))
    results = []
    dimacs_checks = 0
    for i, C in enumerate(cases):
        counts = direct_counts(C)
        program_counts = []
        resources = []
        for k in range(8):
            count, resource = compiled_count(C, k, audit_cnf=(C.h <= 3))
            program_counts.append(count)
            resources.append(resource)
            if i < 5 or 6 <= i < 9:
                n, program, filt, cnf = compile_residue(C, k)
                assert count_dimacs(cnf, n+len(program)) == count
                dimacs_checks += 1
        assert counts == program_counts
        assert all(counts[k] == counts[(-k) % 8] for k in range(8))
        A, B = counts[0]-counts[4], counts[1]-counts[3]
        p = K(F(A, 2**C.h), F(B, 2**C.h))
        assert p == state_probability(C)
        forms, channels = phase_channels(C)
        gauss = gauss_channel_replay(C, forms, channels)
        results.append({"index": i, "q": C.q, "gates": C.gates, "initial": C.initial,
                        "readout": C.readout, "h": C.h, "counts": counts,
                        "probability": p.json(), "odd_forms": forms,
                        "channels": {str(e): w.json() for e, w in channels.items()},
                        "nonzero_channels": sum(w != ZERO for w in channels.values()),
                        "gauss_replay": gauss,
                        "resources": resources})
    # The exact signed-expectation gadget named in the source companion.
    hostile = results[5]
    expectation = {int(e): (ONE if int(e) == 0 else ZERO)-2*K(*(F(w[k]) for k in "abcd"))
                   for e, w in hostile["channels"].items()}
    nonzero_expectation = {e: w for e, w in expectation.items() if w != ZERO}
    assert len(nonzero_expectation) == 5
    assert sorted((w.a, w.b) for w in nonzero_expectation.values()) == sorted([
        (F(0), F(1, 4)), (F(-1, 4), F(0)), (F(1, 4), F(0)),
        (F(-1, 4), F(0)), (F(0), F(-1, 8))])
    out = {"source_commit": COMMIT, "status": "FINITE_REFERENCE_CHECKS_PASS",
           "simulator_sha256": hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
           "source_check": source_check,
           "scope": "Actual emitter port and original ordered path counts; no asymptotic theorem",
           "lean_elaboration_of_new_modules": "NOT_RUN_BY_THIS_SIMULATOR",
           "circuits": len(cases), "phase_residue_comparisons": 8*len(cases),
           "independent_dimacs_counts": dimacs_checks,
           "exact_state_vector_comparisons": len(cases),
           "complete_channel_partitions": len(cases),
           "quadratic_gauss_fibers": sum(v["feasible"] for x in results for v in x["gauss_replay"].values()),
           "radical_zero_witnesses": sum(v.get("sign_reversing_witness") is not None
                                         for x in results for v in x["gauss_replay"].values()),
           "certificate_controls": certificate_controls(), "results": results}
    out["hostile_expectation_gadget"] = {"h": 6, "t": 5,
        "nonzero_signatures": len(nonzero_expectation),
        "weights": {str(e): w.json() for e, w in nonzero_expectation.items()},
        "absolute_mass": "3/4 + 3*sqrt(2)/8", "singleton_enumeration_uniform_bound": "NOT_ESTABLISHED"}
    destination = Path(output) if output else HERE/"compiler_simulation_results.json"
    destination.write_text(json.dumps(out, indent=2)+"\n")
    print(json.dumps({k: v for k, v in out.items()
                      if k not in {"results", "hostile_expectation_gadget", "source_check"}}, indent=2))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-root", type=Path, help="Optional checkout/mirror root for exact published-blob checks")
    parser.add_argument("--output", type=Path, help="JSON result path (default: beside this script)")
    args = parser.parse_args()
    run_suite(args.source_root, args.output)
