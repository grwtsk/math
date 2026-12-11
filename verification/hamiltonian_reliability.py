"""Weighted model counts for the anchored Hamiltonian-cycle 3-CNF.

Uses paired_probability.paired_probability for honest independent biases.
The algebraic slice and probability bound are developed in
GRWTSK/QuantumTheory/QuantumComputation/{HamiltonianReliability,PairedProbability}.lean.
"""

from collections import Counter
from fractions import Fraction as F
from itertools import combinations, permutations, product
from math import factorial, prod
from operator import add, mul, neg, pow as power
from random import Random

from paired_probability import paired_probability
from sparse_shift_coset import FiniteField


class AnchoredCNF:
    """Variable blocks are Y, S, their respective complements, X, and W."""

    def __init__(self, n):
        if n < 1:
            raise ValueError('the anchored cycle needs at least one vertex')
        self.n = n
        self.m = 2 * n**2
        self.w = 2 * self.m + n**2 + 1
        clauses = [(self.y(0, 0),), (self.w,)]
        for bit in range(1, self.m + 1):
            clauses.extend([(bit, bit + self.m), (-bit, -(bit + self.m))])
        for i in range(n):
            for j, k in combinations(range(n), 2):
                clauses.extend([(-self.y(i, j), -self.y(i, k)), (-self.y(j, i), -self.y(k, i))])
            initial, bit = self.s(i, 0), self.y(i, 0)
            clauses.extend([(-initial, bit), (initial, -bit), (self.s(i, n-1),)])
            for j in range(1, n):
                old, bit, new = self.s(i, j-1), self.y(i, j), self.s(i, j)
                clauses.extend([(-old, new), (-bit, new), (old, bit, -new)])
            for u, v in product(range(n), repeat=2):
                clauses.append((-self.y(i, u), -self.y((i + 1) % n, v), self.edge(u, v)))
        self.clauses = [tuple(dict.fromkeys(c)) for c in clauses]
        assert all(1 <= len(c) <= 3 for c in self.clauses)

    def y(self, i, j):
        return 1 + i * self.n + j

    def s(self, i, j):
        return self.n**2 + self.y(i, j)

    def edge(self, u, v):
        return 2 * self.m + self.y(u, v)


def simplify(clauses, assignment):
    residual = []
    for clause in clauses:
        if any(assignment.get(abs(k)) == (k > 0) for k in clause):
            continue
        residual.append(tuple(k for k in clause if abs(k) not in assignment))
    return residual


def satisfying_cubes(clauses, assignment=None):
    """Enumerate disjoint Boolean cubes by branching and unit propagation."""
    assignment = dict(assignment or {})
    while True:
        clauses = simplify(clauses, assignment)
        if () in clauses:
            return
        if not clauses:
            yield assignment
            return
        units = [c[0] for c in clauses if len(c) == 1]
        if not units:
            break
        for k in units:
            bit = k > 0
            if abs(k) in assignment and assignment[abs(k)] != bit:
                return
            assignment[abs(k)] = bit
    key = min(abs(k) for c in clauses for k in c)
    for bit in (False, True):
        assignment[key] = bit
        yield from satisfying_cubes(clauses, assignment)


def cycle_monomials(cnf):
    for tail in permutations(range(1, cnf.n)):
        path = (0,) + tail
        yield tuple(sorted(cnf.edge(u, v) for u, v in zip(path, path[1:] + (0,))))


def check_symbolic(cnf, cubes):
    """Extract the actual integer monomial multiset after tied substitution."""
    monomials = []
    for cube in cubes:
        assert cube[cnf.w]
        for bit in range(1, cnf.m + 1):
            assert cube[bit] != cube[cnf.m + bit]
        for i, j in product(range(cnf.n), repeat=2):
            assert cube[cnf.s(i, j)] == any(cube[cnf.y(i, k)] for k in range(j+1))
        edges = tuple(sorted(k for k in cube if 2 * cnf.m < k < cnf.w))
        assert all(cube[k] for k in edges)
        monomials.append(edges)
    assert Counter(monomials) == Counter(cycle_monomials(cnf))


class Rationals:
    add, mul, neg, power = map(staticmethod, (add, mul, neg, power))


def weighted_sum(terms, field):
    total = 0
    for factors in terms:
        term = 1
        for value in factors:
            term = field.mul(term, value)
        total = field.add(total, term)
    return total


def cube_mass(cubes, biases, field):
    return weighted_sum(((biases[k] if bit else field.add(1, field.neg(biases[k]))
                          for k, bit in cube.items()) for cube in cubes), field)


def check_slice(cnf, cubes, field, t, gate, graph):
    biases = {**dict.fromkeys(range(1, 2 * cnf.m + 1), t), **graph, cnf.w: gate}
    actual = cube_mass(cubes, biases, field)
    hc = weighted_sum(([graph[k] for k in monomial] for monomial in cycle_monomials(cnf)), field)
    pair_factor = field.mul(t, field.add(1, field.neg(t)))
    factor = field.mul(gate, field.power(pair_factor, cnf.m))
    assert actual == field.mul(factor, hc)
    return actual


def check_boolean_cube(cnf, cubes):
    """Compare the literal CNF on every Boolean input to its multilinear reliability there."""
    satisfying = set()
    for cube in cubes:
        free = sorted(set(range(1, cnf.w + 1)) - cube.keys())
        base = sum(1 << (k-1) for k, bit in cube.items() if bit)
        for bits in product((0, 1), repeat=len(free)):
            satisfying.add(base + sum(b << (k-1) for k, b in zip(free, bits)))
    masks = [(sum(1 << (k-1) for k in c if k > 0), sum(1 << (-k-1) for k in c if k < 0))
             for c in cnf.clauses]
    for assignment in range(1 << cnf.w):
        literal_result = all((pos & assignment) or (negated & ~assignment) for pos, negated in masks)
        assert literal_result == (assignment in satisfying)
    return 1 << cnf.w


def conditional_terminal(cnf, message, gate, graph):
    fixed = {k: bool(message & (1 << (cnf.m-k))) for k in range(1, cnf.m + 1)}
    fixed.update({k + cnf.m: not value for k, value in tuple(fixed.items())})
    residual = simplify(cnf.clauses, fixed)
    if () in residual:
        return F(0)
    assert all(len(c) == 1 and c[0] > 2 * cnf.m for c in residual)
    return prod(gate if k == cnf.w else graph[k] for k in {c[0] for c in residual})


def check_cutoffs():
    for n in (2, 3, 10):
        cnf = AnchoredCNF(n)
        graph = {cnf.edge(i, j): F(3, 4) for i, j in product(range(n), repeat=2)}
        gate = F(2, 3)
        terminal = lambda y: conditional_terminal(cnf, y, gate, graph)
        truth = gate * factorial(n-1) * F(1, 4)**cnf.m * F(3, 4)**n
        eps = F(1, 2**cnf.m) if n == 2 else F(1, 16)
        result = paired_probability([(F(1, 2), F(1, 2))] * cnf.m, terminal, eps)
        assert 0 <= truth - result.probability <= eps
        if n == 2:
            assert result.probability == truth and result.relation_calls == 2**cnf.m
        else:
            assert result.probability == 0 < truth and result.relation_calls == 0
        if n == 3:
            chosen = next(satisfying_cubes(cnf.clauses))
            biases = [(int(chosen[k]), int(not chosen[k])) for k in range(1, cnf.m+1)]
            result = paired_probability(biases, terminal, eps)
            assert result.probability == gate * F(3, 4)**n and result.relation_calls == 1


def main():
    rng = Random(425511)
    symbolic = rational = field_cases = honest = 0
    for n in range(1, 6):
        cnf = AnchoredCNF(n)
        cubes = list(satisfying_cubes(cnf.clauses))
        check_symbolic(cnf, cubes)
        symbolic += len(cubes)
        if n <= 2:
            honest += check_boolean_cube(cnf, cubes)
        edges = [cnf.edge(i, j) for i, j in product(range(n), repeat=2)]
        graph = {e: F(rng.randrange(1, 8), 7) for e in edges}
        for t in (F(0), F(1, 2), F(2, 3), F(1), F(-2)):
            for gate in (0, F(3, 7), 1):
                check_slice(cnf, cubes, Rationals, t, gate, graph)
                rational += 1
        # In characteristic zero the rescaling may leave the probability cube.
        for t in (F(1, 2), F(2, 3)):
            scale = 1 / (t * (1 - t))**cnf.m
            projected = check_slice(cnf, cubes, Rationals, t, scale, graph)
            assert projected == sum(prod(graph[e] for e in cycle) for cycle in cycle_monomials(cnf))
            rational += 1
        for field in (FiniteField(2), FiniteField(3), FiniteField(2, (1, 1, 1))):
            single_cycle = next(cycle_monomials(cnf))
            graphs = [{e: int(e in single_cycle) for e in edges}, dict.fromkeys(edges, 1),
                      {e: rng.randrange(field.size) for e in edges}]
            for graph in graphs:
                for t, gate in product(range(field.size), repeat=2):
                    value = check_slice(cnf, cubes, field, t, gate, graph)
                    field_cases += 1
                    if not t or t == 1:
                        assert value == 0
                    elif gate == 1 and graph == graphs[0]:
                        assert value == 1  # both F3 and F4 have t(1-t)=1 here

    # Any F2 projection to edge variables or constants stays a width-three CNF
    # on Boolean inputs. No rejecting clause at the empty graph can rule out
    # every single-cycle graph consistent with its at most three zero edges.
    cnf = AnchoredCNF(5)
    edges = [cnf.edge(i, j) for i, j in product(range(5), repeat=2)]
    cycles = [set(m) for m in cycle_monomials(cnf)]
    blocked = 0
    for k in range(4):
        for zeros in combinations(edges, k):
            assert any(cycle.isdisjoint(zeros) for cycle in cycles)
            blocked += 1
    check_cutoffs()
    print(f'{symbolic} symbolic cycle cubes through n=5; {rational} rational and '
          f'{field_cases} finite-field slices; {honest} Boolean inputs; '
          f'{blocked} forbidden-zero patterns; 4 probability cutoffs through n=10')


if __name__ == '__main__':
    main()
