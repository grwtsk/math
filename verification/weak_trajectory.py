"""Exact affine-flat overlap and local gate matrix-unit checks."""

from itertools import product
from random import Random


def cosets(subspace, width):
    remaining = set(range(1 << width))
    while remaining:
        translate = min(remaining)
        coset = frozenset(translate ^ x for x in subspace)
        yield coset
        remaining.difference_update(coset)


def linear_spaces(width):
    if width == 0:
        yield frozenset({0})
        return
    top = 1 << (width - 1)
    for subspace in linear_spaces(width - 1):
        yield subspace
        for coset in cosets(subspace, width - 1):
            yield subspace.union(x | top for x in coset)


def nonnegative(a, b):
    """Sign test for a+b*sqrt(2) in the integer basis."""
    if a >= 0 and b >= 0:
        return True
    if a < 0 and b < 0:
        return False
    if a >= 0:
        return a * a >= 2 * b * b
    return 2 * b * b >= a * a


def check_magic(width):
    # Divide the amplitude bound by cos(pi/8)^width. tan(pi/8)=sqrt(2)-1.
    powers = [(1, 0)]
    for _ in range(width):
        a, b = powers[-1]
        powers.append((2 * b - a, a - b))
    seen = set()
    for space in linear_spaces(width):
        rank = len(space).bit_length() - 1
        bound = (0, 1 << (rank // 2)) if rank % 2 else (1 << (rank // 2), 0)
        for affine in cosets(space, width):
            assert affine not in seen
            seen.add(affine)
            u = sum(powers[bin(x).count("1")][0] for x in affine)
            v = sum(powers[bin(x).count("1")][1] for x in affine)
            assert nonnegative(bound[0] - u, bound[1] - v)
            if affine == frozenset(range(1 << rank)):
                assert (u, v) == bound
    return len(seen)


def selector(atom, bits):
    offset, basis, _ = atom
    for j, vec in enumerate(basis):
        if bits & (1 << j):
            offset ^= vec
    return offset


def sign(atom, bits):
    return (-1) ** (sum(bits & m == m for m in atom[2]) % 2)


def make_atom(rng, width):
    basis = []
    support = {0}
    dimension = rng.randrange(width + 1)
    for _ in range(dimension):
        vec = rng.choice(sorted(set(range(1 << width)) - support))
        support.update([x ^ vec for x in support])
        basis.append(vec)
    phase = [m for m in range(1 << dimension) if bin(m).count("1") <= 3
             and rng.randrange(2)]
    return rng.randrange(1 << width), basis, phase


def solutions(equations, nvars):
    """Binary affine-system elimination, with an inconsistent case."""
    rows = {}
    for mask, rhs in equations:
        while mask:
            pivot = mask.bit_length() - 1
            if pivot not in rows:
                rows[pivot] = (mask ^ (1 << pivot), rhs)
                break
            other, value = rows[pivot]
            mask ^= other | (1 << pivot)
            rhs ^= value
        else:
            if rhs:
                return
    free = [j for j in range(nvars) if j not in rows]
    for values in product(range(2), repeat=len(free)):
        point = sum(v << j for j, v in zip(free, values))
        for pivot, (mask, rhs) in sorted(rows.items()):
            bit = (bin(point & mask).count("1") + rhs) % 2
            point |= bit << pivot
        yield point


def local_matrix_units():
    rng = Random(20261210)
    nonzero = 0
    for _ in range(512):
        n = rng.randrange(1, 7)
        left, right = make_atom(rng, n), make_atom(rng, n)
        a, b = len(left[1]), len(right[1])
        wires = set(rng.sample(range(n), rng.randrange(1, min(3, n) + 1)))
        mask = sum(1 << j for j in wires)
        u, v = rng.randrange(1 << n) & mask, rng.randrange(1 << n) & mask
        equations = []
        for i in range(n):
            lrow = sum(((vec >> i) & 1) << j for j, vec in enumerate(left[1]))
            rrow = sum(((vec >> i) & 1) << (a+j) for j, vec in enumerate(right[1]))
            if i in wires:
                equations.append((lrow, (left[0] ^ u) >> i & 1))
                equations.append((rrow, (right[0] ^ v) >> i & 1))
            else:
                equations.append((lrow ^ rrow, (left[0] ^ right[0]) >> i & 1))
        numerator = sum(sign(left, p % (1 << a)) * sign(right, p >> a)
                        for p in solutions(equations, a + b))
        direct = 0
        for i in range(1 << a):
            x = selector(left, i)
            for j in range(1 << b):
                y = selector(right, j)
                if x & mask == u and y & mask == v and (x ^ y) & ~mask == 0:
                    direct += sign(left, i) * sign(right, j)
        assert direct == numerator
        nonzero += (direct != 0)
    assert nonzero >= 40
    return nonzero


if __name__ == "__main__":
    count = sum(check_magic(n) for n in range(1, 7))
    nonzero = local_matrix_units()
    print(f"{count} affine supports through six qubits and 512 local matrix units verified " +
          f"({nonzero} nonzero contractions).")
