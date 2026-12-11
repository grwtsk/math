"""Exact two-tag Simon spectra for formal polynomial shifts in characteristic two."""

from collections import Counter
from fractions import Fraction
from math import gcd

from simon_polynomial_periods import parity
from sparse_shift_coset import FiniteField


def translate(poly, shift, field):
    """Formal coefficients of a univariate translate, using binary submasks."""
    result = {}
    for degree, coefficient in poly.items():
        power = degree
        while True:
            value = field.mul(coefficient, field.power(shift, degree - power))
            result[power] = field.add(result.get(power, 0), value)
            if power == 0:
                break
            power = (power - 1) & degree
    return {power: value for power, value in result.items() if value}


def evaluate(poly, x, field, embedding):
    result = 0
    for degree, coefficient in poly.items():
        result ^= field.mul(embedding[coefficient], field.power(x, degree))
    return result


def fourier_weights(labels):
    """Integer Born weights after tracing out exact labels, with total weight N²."""
    weights = []
    for y in range(len(labels)):
        amplitudes = Counter()
        for x, label in enumerate(labels):
            amplitudes[label] += (-1) ** parity(x & y)
        weights.append(sum(value * value for value in amplitudes.values()))
    assert sum(weights) == len(labels) ** 2
    return weights


def check_spectrum(left, right, base, extension_size, batches, paired=False):
    """Each batch represents that many offsets with the same label equality relation."""
    branches = [left, right]
    group_size = 2 * base.size
    formal = [tuple(sorted(translate(poly, s, base).items()))
              for poly in branches for s in range(base.size)]
    signatures = [(value, formal[x ^ base.size]) for x, value in enumerate(formal)]
    stabilizer = {h for h, signature in enumerate(signatures) if signature == signatures[0]}
    weights = [0] * group_size
    collisions = [0] * group_size
    offsets = 0
    good_offsets = 0
    for multiplicity, labels in batches:
        assert multiplicity > 0 and len(labels) == group_size
        offsets += multiplicity
        if paired:
            labels = [(value, labels[x ^ base.size]) for x, value in enumerate(labels)]
        local_weights = fourier_weights(labels)
        if paired:
            by_signature = dict(zip(signatures, labels))
            assert all(by_signature[s] == label for s, label in zip(signatures, labels))
            if len(set(by_signature.values())) == len(by_signature):
                good_offsets += multiplicity
                for x, label in enumerate(labels):
                    fiber = {u for u, other in enumerate(labels) if other == label}
                    assert fiber == {x ^ h for h in stabilizer}
                for y, weight in enumerate(local_weights):
                    perpendicular = all(parity(y & h) == 0 for h in stabilizer)
                    assert weight == (group_size * len(stabilizer) if perpendicular else 0)
        for y, weight in enumerate(local_weights):
            weights[y] += multiplicity * weight
        for direction in range(group_size):
            equal = sum(label == labels[x ^ direction] for x, label in enumerate(labels))
            collisions[direction] += multiplicity * equal
    assert offsets == extension_size
    if paired:
        assert good_offsets > 0
    denominator = offsets * group_size**2
    degree = max((*left, *right, 0))
    survival = []
    for direction in range(group_size):
        tag, shift = divmod(direction, base.size)
        identities = sum(translate(branches[b], shift, base) == branches[b ^ tag]
                         for b in range(2))
        coll = Fraction(collisions[direction], offsets * group_size)
        good_weight = sum(weight for y, weight in enumerate(weights)
                          if parity(direction & y) == 0)
        orthogonal = Fraction(good_weight, denominator)
        assert 2 * orthogonal - 1 == coll
        assert coll <= (identities + (2-identities) * Fraction(degree, offsets)) / 2
        assert (orthogonal == 1) == (identities == 2) == (direction in stabilizer)
        if paired and identities < 2:
            assert coll <= Fraction(degree, offsets)
            assert orthogonal <= Fraction(5, 8)
        if tag:
            assert identities in (0, 2)
        survival.append(orthogonal)
    return survival


def main():
    base = FiniteField(2, (1, 1, 1))
    extension = FiniteField(2, (1, 1, 0, 0, 1))
    alpha = next(x for x in range(extension.size) if extension.power(x, 2) ^ x ^ 1 == 0)
    embedding = (0, 1, alpha, alpha ^ 1)
    assert all(extension.mul(embedding[i], embedding[j]) == embedding[base.mul(i, j)]
               for i in range(base.size) for j in range(base.size))

    def verify_both(left, right, size, batches):
        return tuple(check_spectrum(left, right, base, size, batches, paired=paired)
                     for paired in (False, True))

    def explicit_spectra(left, right):
        batches = [(1, [evaluate(poly, z ^ sample, extension, embedding)
                        for poly in (left, right) for sample in embedding])
                   for z in range(extension.size)]
        return verify_both(left, right, extension.size, batches)

    linearized = {2: 1, 1: 1}
    positive, _ = explicit_spectra(linearized, {**linearized, 0: 1})
    assert [x for x, prob in enumerate(positive) if prob == 1] == [0, 1, 6, 7]
    negative, _ = explicit_spectra(linearized, {**linearized, 0: 2})
    assert [x for x, prob in enumerate(negative) if prob == 1] == [0, 1]

    # One tag can be identically periodic while the other is never periodic.
    mixed, paired_mixed = explicit_spectra({}, linearized)
    assert mixed[2] == Fraction(3, 4) and mixed[4] == Fraction(9, 16)
    assert paired_mixed[2] == Fraction(1, 2) and paired_mixed[4] == Fraction(9, 16)

    # All base-field inputs coincide. The cross tag survives only on some shots.
    alias, paired_alias = explicit_spectra({}, {4: 1, 1: 1})
    assert alias == [1] * 4 + [Fraction(5, 8)] * 4
    assert paired_alias == alias
    shots = 8
    fresh = alias[4]**shots
    reused = Fraction(1, 4) + Fraction(3, 4) * Fraction(1, 2)**shots
    assert fresh < Fraction(1, 4) < reused

    cubic, _ = explicit_spectra({3: 1, 1: 2}, {3: 1, 2: 2, 1: 1, 0: 2})
    assert [x for x, prob in enumerate(cubic) if prob == 1] == [0, 6]

    # A size-O(j) repeated-squaring circuit for X^(2^j)+X. In GF(2^ell)
    # the kernel is GF(2^gcd(j,ell)) = GF(4). Every base shift fixes it.
    # The fresh offset yields one common label at four offsets, and two separate
    # tag labels at all other offsets. Only label equality enters the transform.
    j = 4096
    ell = j + 2
    q = 1 << ell
    roots = 1 << gcd(j, ell)
    assert roots == base.size and q == 4 * (1 << j)
    cases = [(roots, [0] * 8), (q-roots, [0] * 4 + [1] * 4)]
    high, paired_high = verify_both({}, {1 << j: 1, 1: 1}, q, cases)
    assert high == [1] * 4 + [(1 + Fraction(roots, q)) / 2] * 4
    assert paired_high == high

    print("Passed ordinary and paired spectra on 5 enumerated GF(16)/GF(4) examples "
          "and one degree-2^4096 example by exact offset multiplicities: 12 spectra, "
          "96 tagged directions, and all paired fibers and Fourier weights at separating offsets.")


if __name__ == "__main__":
    main()
