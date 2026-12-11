"""Exact spectra of folded AND parity gates, using the emitted generator matrices."""

from collections import Counter
from fractions import Fraction
from math import comb
from random import Random

from compile_echo_code import compile_amplitude


def parity(value):
    return bin(value).count("1") % 2


def add(f, g, sign=1):
    result = f.copy()
    for j, c in g.items():
        result[j] = result.get(j, 0) + sign * c
    return {j: c for j, c in result.items() if c}


def multiply(f, g):
    result = Counter()
    for j, c in f.items():
        for i, a in g.items():
            result[i + j] += a * c
    return {j: c for j, c in result.items() if c}


def power(f, r):
    result = {0: 1}
    while r:
        if r % 2:
            result = multiply(result, f)
        f = multiply(f, f)
        r //= 2
    return result


def enumerate_block(dimension, columns, mask):
    weight = Counter()
    signed = Counter()
    for y in range(1 << dimension):
        w = sum(parity(y & c) for c in columns)
        weight[w] += 1
        signed[w] += (-1)**parity(y & mask)
    return dict(weight), {w: c for w, c in signed.items() if c}


def folded_circuit(r, negative):
    unitary = []
    source = 0
    for i in range(r):
        j = 5 * i
        source |= (7 if negative and i == r - 1 else 3) << j
        for u, v, target in [(j, j + 1, j + 3), (j + 3, j + 2, j + 4)]:
            unitary += [("H", target), ("CCZ", u, v, target), ("H", target)]
    measurement = 5 * r
    unitary.extend(("CX", 5 * i + 4, measurement) for i in range(r))
    return 5 * r + 1, unitary + [("Z", measurement)] + unitary[::-1], source


def basis_coordinates(columns):
    """Gaussian elimination with the column basis elements as coordinate labels."""
    rows = {}
    for c in columns:
        rem = c
        label = 0
        while rem:
            i = rem.bit_length() - 1
            if i not in rows:
                rows[i] = rem, label ^ (1 << len(rows))
                break
            v, b = rows[i]
            rem ^= v
            label ^= b

    def coords(c):
        label = 0
        while c:
            term = rows.get(c.bit_length() - 1)
            if term is None:
                return None
            c ^= term[0]
            label ^= term[1]
        return label
    return coords, len(rows)


def components(dimension, cols):
    """Join basis vectors in the same fundamental circuit."""
    groups = [1 << i for i in range(dimension)]
    for c in cols:
        overlap = [g for g in groups if g & c]
        if len(overlap) > 1:
            groups = [g for g in groups if not g & c] + [sum(overlap)]
    return groups


def compress(c, group):
    out = 0
    index = 0
    while group:
        bit = group & -group
        if c & bit:
            out |= 1 << index
        group ^= bit
        index += 1
    return out


def recover_enumerator(dimension, columns, budget):
    """Find a repeated mask whose deletion leaves small independent components."""
    freq = Counter(columns)
    for global_mask, count in sorted(freq.items()):
        if not global_mask or count < 2:
            continue
        local = [c for c in columns if c != global_mask]
        convert, rank = basis_coordinates(local)
        coordinates = [convert(c) for c in local]
        groups = components(rank, coordinates)
        if any(bin(g).count("1") > budget for g in groups):
            continue
        global_label = convert(global_mask)
        if rank + int(global_label is None) != dimension:
            raise ValueError("row dimension disagrees with generator matrix")
        W = {0: 1}
        T = {} if global_label is None else {0: 1}
        for group in groups:
            local_cols = [compress(c, group) for c in coordinates if c & group]
            label = compress(global_label or 0, group)
            w, t = enumerate_block(bin(group).count("1"), local_cols, label)
            W = multiply(W, w)
            T = multiply(T, t)
        scale = 2 if global_label is None else 1
        doubled = add(multiply({0: 1, count: 1}, W), multiply({0: 1, count: -1}, T))
        assert all(scale * c % 2 == 0 for c in doubled.values())
        return {j: scale * c // 2 for j, c in doubled.items()}
    raise ValueError("no repeated mask meets the component budget")


def scrambled(columns, d, rng):
    """Shuffle coordinates and apply invertible generator row operations."""
    columns = list(columns)
    for _ in range(4 * d):
        i, j = rng.sample(range(d), 2)
        columns = [c ^ (((c >> i) & 1) << j) for c in columns]
    rng.shuffle(columns)
    return columns


def main():
    rng = Random(701919)
    # The variable indexes actual Hamming weight throughout the fixture.
    W = {0: 1, 8: 4, 12: 2, 16: 7, 20: 2}
    positive = {0: 1, 12: -2, 16: 3, 20: -2}
    negative = {0: 1, 12: 2, 16: -5, 20: 2}
    assert sum(Fraction(c*c, 16*W[w]) for w, c in positive.items()) == Fraction(11, 28)
    for r in [1, 2, 3, 4, 6, 8, 12, 20]:
        spectra = []
        for minus in [False, True]:
            n, gates, source = folded_circuit(r, minus)
            d, k, columns = compile_amplitude(n, gates, source, source)
            assert (d, k, len(columns), columns.count(0)) == (4*r, 6*r, 34*r+4, 8*r)
            if r == 1:
                assert enumerate_block(d, columns[:-4], columns[-1]) == (
                    W, negative if minus else positive)
            spectrum = recover_enumerator(d, scrambled(columns, d, rng), 4)
            if r <= 3:
                assert spectrum == enumerate_block(d, columns, 0)[0]
            signed_product = multiply(power(positive, r - 1), negative if minus else positive)
            expected = add(multiply({0: 1, 4: 1}, power(W, r)),
                           multiply({0: 1, 4: -1}, signed_product))
            assert {i: 2*c for i, c in spectrum.items()} == expected
            assert all(w % 4 == 0 for w in spectrum)
            assert sum((-1)**(w//4) * c for w, c in spectrum.items()) == (-1)**minus * 8**r
            spectra.append(spectrum)
        difference = add(*spectra, sign=-1)
        assert sum(abs(c) for c in difference.values()) == 2 * 8**r
        for spectrum in spectra:
            assert sum(w*c for w, c in spectrum.items()) == (13*r+2) * 16**r
        assert sum(w*abs(c) for w, c in difference.items()) == (14*r+4) * 2 * 8**r
        assert all(sum(comb(w, j) * c for w, c in difference.items()) == 0
                   for j in range(r + 2))
        assert sum(comb(w, r + 2) * c for w, c in difference.items()) != 0
    # A removed mask can also contribute an independent message bit.
    assert recover_enumerator(2, [1, 1, 1, 2, 2], 1) == {0: 1, 2: 1, 3: 1, 5: 1}
    for _ in range(32):
        cols = [1, 2, 4, 8, 1] + [rng.randrange(16) for _ in range(11)]
        assert recover_enumerator(4, cols, 4) == enumerate_block(4, cols, 0)[0]
    print("Verified 16 emitted full spectra through 20 folded blocks, including "
          "6 exhaustive weight histograms, exact moment orders and total variation.")


if __name__ == "__main__":
    main()
