"""Exact dyadic checks for the paired modular-order threshold on a finite slice.

A word consists of three unsigned, big-endian 3-bit fields (N,a,t), in that
order. All 512 words have a unique decoding; N<2, a>=N and nonunits reject.
Pair validity is a separate event. Its weight is never renormalized.
"""

from collections import Counter
from fractions import Fraction
from functools import lru_cache
from itertools import product
from math import gcd, prod
from random import Random

from paired_probability import paired_probability
from smooth_residue_order import recover_order

WIDTH = 9
BOUND = 2
ERROR = Fraction(1, 64)
HALF = Fraction(1, 2)


def word(modulus, base, threshold):
    return (modulus << 6) | (base << 3) | threshold


def fields(x):
    return x >> 6, (x >> 3) & 7, x & 7


@lru_cache(None)
def exact_bit(x):
    modulus, base, threshold = fields(x)
    if modulus < 2 or base >= modulus or gcd(modulus, base) != 1:
        return 0
    # Check the threshold directly without using an order-finding routine.
    residue = 1
    for _ in range(threshold):
        residue = residue * base % modulus
        if residue == 1:
            return 1
    return 0


@lru_cache(None)
def completion(x):
    """Endpoints and reason for the bracket, without querying the true bit."""
    modulus, base, threshold = fields(x)
    if modulus < 2 or base >= modulus or gcd(modulus, base) != 1:
        return 0, 0, 'malformed'
    if threshold == 0 or threshold >= modulus:
        bit = int(threshold >= modulus)
        return bit, bit, 'trivial threshold'
    result = recover_order(modulus, base, BOUND, saturate=True)
    if result.order is not None:
        bit = int(result.order <= threshold)
        return bit, bit, 'exact order'
    if threshold <= BOUND * result.rough_divisor:
        return 0, 0, 'lower bound'
    return 0, 1, 'unresolved'


def vertex(x):
    return [((x >> i) & 1, 1 - ((x >> i) & 1)) for i in reversed(range(WIDTH))]


def atom_distribution(pairs):
    """Enumerate physical Y,Z outcomes; discard pairs with equal bits.

    Fixed or impossible outcomes incur no branching. In particular this oracle
    does not use paired prefix pruning, square-root budgets, or a sorted list.
    """
    atoms = []
    for p, q in pairs:
        atoms.append([(y, z, (p if y else 1-p) * (q if z else 1-q))
                      for y, z in product(range(2), repeat=2)
                      if (p if y else 1-p) and (q if z else 1-q)])
    masses = {}
    for outcome in product(*atoms):
        if all(y != z for y, z, _ in outcome):
            x = sum(y << (WIDTH-1-i) for i, (y, _, _) in enumerate(outcome))
            masses[x] = Fraction(prod(weight for _, _, weight in outcome))
    return masses


def top_two(pairs):
    frontier = [(0, Fraction(1))]
    valid = Fraction(1)
    for p, q in pairs:
        factors = ((1-p)*q, p*(1-q))
        valid *= sum(factors)
        children = [(2*prefix+bit, weight*factor)
                    for prefix, weight in frontier
                    for bit, factor in enumerate(factors) if factor]
        frontier = sorted(children, key=lambda atom: (-atom[1], atom[0]))[:2]
    return valid, frontier


def clipped(value):
    return min(Fraction(1), max(Fraction(0), value))


def check(pairs):
    masses = atom_distribution(pairs)
    valid, retained = top_two(pairs)
    assert valid == sum(masses.values())
    assert retained == sorted(masses.items(), key=lambda atom: (-atom[1], atom[0]))[:2]
    truth = sum((w*exact_bit(x) for x, w in masses.items()), Fraction(0))
    lo = sum((w*completion(x)[0] for x, w in masses.items()), Fraction(0))
    hi = sum((w*completion(x)[1] for x, w in masses.items()), Fraction(0))
    unknown = sum((w for x, w in masses.items() if completion(x)[2] == 'unresolved'), Fraction(0))
    assert lo <= truth <= hi and hi-lo == unknown
    assert abs((lo+hi)/2-truth) <= unknown/2

    # Evaluate both P completions using the dyadic pruning procedure. Check all
    # endpoint perturbations allowed for bounded two-sided approximants, too.
    approx = [paired_probability(pairs, lambda x: completion(x)[i], ERROR).probability
              for i in range(2)]
    assert 0 <= lo-approx[0] <= ERROR and 0 <= hi-approx[1] <= ERROR
    # One-sided pruning yields an observable bracket clipped to the mass of
    # all valid pairs. An upper certificate for U uses only the partial decider.
    cover_lo, cover_hi = approx[0], min(valid, approx[1]+ERROR)
    est_unknown = paired_probability(pairs, lambda x: completion(x)[2] == 'unresolved',
                                     ERROR).probability
    upper_unknown = min(valid, est_unknown+ERROR)
    assert cover_lo <= truth <= cover_hi
    assert unknown <= upper_unknown and cover_hi-cover_lo <= upper_unknown+2*ERROR
    # Every amplified acceptance function agreeing up to ERROR lies between
    # these two integrated extrema (because individual probabilities are in [0,1]).
    acceptance = ((1-ERROR)*truth, truth+ERROR*(valid-truth))
    covers = [tuple(approx), (cover_lo, cover_hi)]
    covers.extend((clipped(lo+dlo), clipped(hi+dhi))
                  for dlo, dhi in product((-ERROR, ERROR), repeat=2))
    for low, high in covers:
        midpoint = (low+high)/2
        for probability in acceptance:
            err = abs(midpoint-probability)
            assert err <= unknown/2+2*ERROR
            if unknown <= Fraction(3, 16):
                assert err <= Fraction(1, 8)

    tail = valid-sum(w for _, w in retained)
    estimate = sum(w*exact_bit(x) for x, w in retained)+tail/2
    assert tail <= Fraction(1, 8)
    assert abs(estimate-truth) <= tail/2
    for probability in acceptance:
        assert abs(estimate-probability) <= Fraction(1, 16)+ERROR
    return unknown, tail, abs(estimate-truth)


def main():
    classes = Counter()
    cases = 0
    max_tail = max_error = Fraction(0)
    for x in range(1 << WIDTH):
        lo, hi, reason = completion(x)
        classes[reason] += 1
        assert lo <= exact_bit(x) <= hi
        unknown, tail, difference = check(vertex(x))
        assert unknown == hi-lo and tail == difference == 0
        cases += 1
    assert sum(classes.values()) == 512 and len(classes) == 5
    assert {exact_bit(x) for x in range(512) if completion(x)[2] == 'unresolved'} == {0, 1}

    # Two fair rows give four equal masses of 1/16. With zero or two accepted
    # omitted words the midpoint's 1/16 bound is met, with opposite signs.
    mixed = []
    for x, sign in [(word(0, 0, 0), 1), (word(5, 1, 4), -1)]:
        pairs = vertex(x)
        pairs[-2:] = [(HALF, HALF)]*2
        valid, kept = top_two(pairs)
        assert kept == [(x, Fraction(1, 16)), (x+1, Fraction(1, 16))]
        truth = sum(w*exact_bit(y) for y, w in atom_distribution(pairs).items())
        midpoint = sum(w*exact_bit(y) for y, w in kept)+(valid-2*Fraction(1, 16))/2
        assert midpoint-truth == sign*Fraction(1, 16)
        mixed.append(pairs)

    # Force zero validity, then mix the threshold of an unresolved order-three
    # base and of an unresolved order-six base. The upper/lower covers differ.
    impossible = vertex(word(7, 2, 3))
    impossible[0] = (1, 1)
    mixed.append(impossible)
    for base in (2, 3):
        for p, q in product((Fraction(0), Fraction(1, 4), HALF, Fraction(3, 4), Fraction(1)),
                            repeat=2):
            pairs = vertex(word(7, base, 4))
            pairs[-3:] = [(p, q), (HALF, HALF), (p, 1-p)]
            mixed.append(pairs)

    rng = Random(719441)
    for i in range(192):
        pairs = vertex(rng.randrange(512))
        for j in rng.sample(range(WIDTH), 1+i%5):
            pairs[j] = (Fraction(rng.randrange(9), 8), Fraction(rng.randrange(9), 8))
        mixed.append(pairs)
    mixed.append([(HALF, HALF)]*WIDTH)
    for pairs in mixed:
        _, tail, error = check(pairs)
        max_tail = max(max_tail, tail)
        max_error = max(max_error, error)
        cases += 1
    assert max_tail == Fraction(1, 8) and max_error == Fraction(1, 16)
    print(f'{cases} dyadic points ({len(mixed)} mixed/degenerate specifications); '
          f'512 complementary vertices: {dict(classes)}; '
          f'max two-query omitted mass {max_tail}, max Boolean midpoint error {max_error}')


if __name__ == '__main__':
    main()
