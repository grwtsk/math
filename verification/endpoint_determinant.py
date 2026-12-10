"""Exact midpoint determinants, exterior traces, and modular count recovery."""

from fractions import Fraction
from itertools import combinations, product
from math import comb, prod


def determinant(matrix):
    """Fractional elimination, also covering singular matrices and the empty minor."""
    data = [list(map(Fraction, row)) for row in matrix]
    value = Fraction(1)
    for j in range(len(data)):
        pivot = next((r for r in range(j, len(data)) if data[r][j]), None)
        if pivot is None:
            return Fraction(0)
        if pivot != j:
            data[pivot], data[j] = data[j], data[pivot]
            value = -value
        factor = data[j][j]
        value *= factor
        for r in range(j + 1, len(data)):
            scale = data[r][j] / factor
            if scale:
                for c in range(j + 1, len(data)):
                    data[r][c] -= scale * data[j][c]
    return value


def active_word(table):
    # Prepare uniform coins, reversibly copy the table value to an answer,
    # copy the answer to a target, and undo the preparation. The cleaned
    # answer is zero. Final coin amplitudes are the two Walsh transforms.
    count = len(table)
    psi = [Fraction(sum((-1) ** bin(s & t).count("1") for t, bit in enumerate(table)
                        if bit == target), count)
           for target in range(2) for s in range(count)]
    assert sum(v*v for v in psi) == 1
    # Multiply R_psi by R_0. The omitted answer/tag subspaces are identities;
    # the endpoint basis conjugation preserves determinants and exterior traces.
    return [[(int(i == j) - 2*left*right) * (-1 if j == 0 else 1)
             for j, right in enumerate(psi)] for i, left in enumerate(psi)]


def check_wedge(table):
    A = active_word(table)
    active = len(A)
    dimension = 4 * active
    p = Fraction(sum(table), len(table))
    midpoint = [[(x + int(i == j))/2 for j, x in enumerate(row)]
                for i, row in enumerate(A)]
    assert determinant(midpoint) == (1 - p)**2
    assert determinant(A) == 1

    # Trace of an exterior power is the sum of its principal minors.
    minor_sums = []
    for k in range(active+1):
        value = sum(determinant([[A[i][j] for j in S] for i in S])
                    for S in combinations(range(active), k))
        minor_sums.append(value)
    for k in range(dimension + 1):
        actual = sum(comb(dimension - active, k-j) * v for j, v in enumerate(minor_sums)
                     if 0 <= k-j <= dimension-active)
        expected = 1 - Fraction(4*k*(dimension-k), dimension*(dimension-1)) * (1-(1-p)**2)
        assert actual / comb(dimension, k) == expected
    return dimension + 1


def endpoint_factors():
    # For |z|=1, the squared modulus of (1+z)/2 is (1+Re z)/2.
    # Choose independent phases, including both sharp distance boundaries.
    for target in (-1, 1):
        real_parts = [target * x for x in (Fraction(1), Fraction(31,32), Fraction(127,128))]
        for x, y in product(real_parts, repeat=2):
            assert max(2-2*target*x, 2-2*target*y) <= Fraction(1,16)
            squared = (1+x)*(1+y)/4
            if target == 1:
                assert squared >= Fraction(63,64)**2
            else:
                assert squared <= Fraction(1,64)**2
            if x == y == target * Fraction(31,32):
                assert squared == (Fraction(63 if target == 1 else 1,64))**2


def residue(value, modulus):
    return value.numerator * pow(value.denominator, -1, modulus) % modulus


def count_by_two_traces(D, data, modulus):
    dimension1, trace1 = data[0]
    dimension2, trace2 = data[1]
    diff = (residue(trace2, modulus) - dimension2 - residue(trace1, modulus) + dimension1)
    return ((D*D*diff - 12 + 8*D) * pow(8, -1, modulus)) % modulus


def crt(residues, moduli):
    modulus = prod(moduli)
    return sum(r * (modulus // m) * pow(modulus // m, -1, m)
               for r, m in zip(residues, moduli)) % modulus


def shifted_trials():
    primes = (3, 5, 7, 11, 13)
    for variables in range(7):
        assignments = 1 << variables
        D = 1 << (variables + 10)
        for s in range(assignments + 1):
            data = []
            for c in (1, 2):
                # Truth tables accepting exactly s ordinary strings. The
                # sentinel prefix selects c additional disjoint dummy strings.
                ordinary = [x for x in range(assignments) if x < s]
                dummy = [assignments + i for i in range(c)]
                assert len(set(ordinary + dummy)) == s + c and max(dummy) < D
                p = Fraction(len(ordinary + dummy), D)
                assert 4*(1-(1-p)**2) <= Fraction(1, 16)
                # In basis (u,psi) on their two-plane, multiply the two
                # reflection matrices. Traces of square matrices need no
                # orthonormal basis. Here 0<p<1, so this basis is independent.
                t = 1-p
                first = [[-1, -2*t], [0, 1]]
                second = [[1, 0], [-2*t, -1]]
                d = 4*D*(2**c)
                trace = (d-2) + sum(first[i][k]*second[k][i] for i in range(2) for k in range(2))
                data.append((d, trace))
            residues = [count_by_two_traces(D, data, m) for m in primes]
            assert crt(residues, primes) == s
            for m in (9, 15, 21, 25):
                assert count_by_two_traces(D, data, m) == s % m


if __name__ == "__main__":
    levels = 0
    for size in (1, 2, 4):
        for table in product(range(2), repeat=size):
            levels += check_wedge(table)
    endpoint_factors()
    shifted_trials()
    print(f"22 Boolean preparations, {levels} exterior traces, 18 endpoint phase pairs,")
    print("134 padded counts by shifts, CRT and composite odd moduli verified.")
